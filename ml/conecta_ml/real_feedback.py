"""Offline supervised training from consented, timestamped user feedback.

No automatic deployment. Ratings 1-2 are negative, 4-5 positive; 3 is unknown.
Whole users are held out, and evaluation windows follow training chronologically.
"""
import argparse
import hashlib
import json
from pathlib import Path
import joblib
import numpy as np
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import f1_score, precision_score, recall_score
from conecta_ml.features import PairFeatures

FIELDS = {'skillsOffered', 'needs', 'interests', 'experiences', 'connectionGoal'}

def validate(rows):
    from datetime import datetime, timezone
    seen = set()
    for row in rows:
        if row.get('origin') != 'real-user-feedback' or row.get('consent') is not True:
            raise ValueError('Only explicitly authorized real feedback is accepted')
        if row['reviewer'] == row['candidate'] or row['id'] in seen:
            raise ValueError('Duplicate review or self-review')
        seen.add(row['id'])
        for field in ('snapshotAt','observedAt'):
            instant=datetime.fromisoformat(row[field].replace('Z','+00:00'))
            if instant.tzinfo is None: raise ValueError('Timezone required')
            row[field]=instant.astimezone(timezone.utc).isoformat()
        if row['snapshotAt'] >= row['observedAt']:
            raise ValueError('Features must predate the outcome')
        if row['rating'] not in (1, 2, 3, 4, 5):
            raise ValueError('Invalid rating')
        for key in ('requesterProfile', 'candidateProfile'):
            if set(row[key]) - FIELDS:
                raise ValueError('Personal or unsupported fields in feature snapshot')
    return rows

def partitions(rows):
    rows = sorted([r for r in validate(rows) if r['rating'] != 3], key=lambda r:r['observedAt'])
    result = {k:[] for k in ('train','validation','test')}
    if len(rows) < 3:
        return result
    first = rows[int(len(rows)*.7)]['observedAt']
    second = rows[int(len(rows)*.85)]['observedAt']
    def cohort(uid):
        bucket = int(hashlib.sha256(uid.encode()).hexdigest()[:8],16) % 100
        return 'train' if bucket < 70 else 'validation' if bucket < 85 else 'test'
    for row in rows:
        window = 'train' if row['observedAt'] < first else 'validation' if row['observedAt'] < second else 'test'
        if cohort(row['reviewer']) == cohort(row['candidate']) == window:
            result[window].append(row)
    return result

def affinity(a,b):
    import unicodedata
    def norm(xs):
        return {' '.join(''.join(c for c in unicodedata.normalize('NFD',x.lower()) if not unicodedata.combining(c)).split()) for x in xs if x.strip()}
    def coverage(needs,skills): return len(needs & skills)/len(needs) if needs else 0
    sa,na,ia = (norm(a.get(k,[])) for k in ('skillsOffered','needs','interests'))
    sb,nb,ib = (norm(b.get(k,[])) for k in ('skillsOffered','needs','interests'))
    return .4*coverage(na,sb)+.4*coverage(nb,sa)+(.2*len(ia&ib)/len(ia|ib) if ia|ib else 0)

def train_feedback(source, output):
    output=Path(output); output.mkdir(parents=True,exist_ok=True)
    if (output/'candidate.joblib').exists():
        raise ValueError('Use a new output directory to preserve previous training artifacts')
    data=json.loads(Path(source).read_text(encoding='utf-8-sig'))
    splits=partitions(data)
    report={'origin':'real-user-feedback','automaticDeployment':False,
            'validatedOnRealUsers':False,'status':'insufficient-data',
            'labelDefinition':'Explicit usefulness ratings: 1-2 negative, 4-5 positive; 3 excluded.',
            'evaluation':'Chronological windows and disjoint user cohorts; cross-cohort pairs excluded.',
            'counts':{s:{'examples':len(rows),'positive':sum(r['rating']>=4 for r in rows),
                         'negative':sum(r['rating']<=2 for r in rows)} for s,rows in splits.items()}}
    # Operational floors, not a claim of statistical sufficiency.
    eligible=all(len(rows)>=(200 if s=='train' else 40)
                 and min(sum(r['rating']>=4 for r in rows),sum(r['rating']<=2 for r in rows))>=10
                 for s,rows in splits.items())
    if not eligible:
        report['reason']='More varied, authorized, evaluable feedback is required. No model was trained.'
        (output/'readiness.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
        return report
    fe=PairFeatures().fit([r[k] for r in splits['train'] for k in ('requesterProfile','candidateProfile')])
    pairs={s:[(r['requesterProfile'],r['candidateProfile']) for r in rows] for s,rows in splits.items()}
    X={s:fe.transform(p) for s,p in pairs.items()}
    y={s:np.array([int(r['rating']>=4) for r in rows]) for s,rows in splits.items()}
    model=LogisticRegression(max_iter=1000,random_state=2026).fit(X['train'],y['train'])
    thresholds=[.1,.2,.3,.4,.5,.6,.7,.8,.9]
    val=model.predict_proba(X['validation'])[:,1]
    baseline_val=np.array([affinity(a,b) for a,b in pairs['validation']])
    threshold=max(thresholds,key=lambda t:f1_score(y['validation'],val>=t,zero_division=0))
    baseline_threshold=max(thresholds,key=lambda t:f1_score(y['validation'],baseline_val>=t,zero_division=0))
    pred=model.predict_proba(X['test'])[:,1]>=threshold
    baseline=np.array([affinity(a,b) for a,b in pairs['test']])>=baseline_threshold
    def measured(p): return {'f1':float(f1_score(y['test'],p,zero_division=0)),
                            'precision':float(precision_score(y['test'],p,zero_division=0)),
                            'recall':float(recall_score(y['test'],p,zero_division=0))}
    report.update(status='offline-evaluated',test=measured(pred),baseline=measured(baseline),
                  threshold=threshold,baselineThreshold=baseline_threshold,
                  requiresProspectiveValidation=True,
                  limitations=['Only evaluated connections are labeled; acceptance and exposure bias remain.',
                               'Offline improvement does not demonstrate causality or production quality.'])
    report['improvesObservedF1']=report['test']['f1']>report['baseline']['f1']
    # Candidate is quarantined; no runtime path or feature flag is modified.
    joblib.dump({'model':model,'features':fe},output/'candidate.joblib')
    report['artifactSha256']=hashlib.sha256((output/'candidate.joblib').read_bytes()).hexdigest()
    (output/'readiness.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    return report

if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--input',required=True);ap.add_argument('--output',required=True)
    args=ap.parse_args();result=train_feedback(args.input,args.output)
    print(json.dumps({'status':result['status'],'counts':result['counts'],'automaticDeployment':False}))
