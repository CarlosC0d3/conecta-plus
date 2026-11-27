import argparse
import hashlib
import json
import platform
import time
from pathlib import Path
import joblib
import numpy as np
import sklearn
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import RandomForestClassifier,GradientBoostingClassifier
from sklearn.metrics import precision_recall_fscore_support,confusion_matrix
from conecta_ml.dataset import validate,digest
from conecta_ml.features import PairFeatures,FEATURE_NAMES

def metrics(rows,y,scores,threshold=.5,k=5):
    pred=np.asarray(scores)>=threshold
    p,r,f,_=precision_recall_fscore_support(y,pred,average='binary',zero_division=0)
    groups={}
    for i,row in enumerate(rows):groups.setdefault(row['requester'],[]).append(i)
    ps=[];rs=[]
    for indices in groups.values():
        top=sorted(indices,key=lambda i:(-scores[i],rows[i]['candidate']))[:k]
        hits=sum(y[i] for i in top);positives=sum(y[i] for i in indices)
        ps.append(hits/len(top))
        if positives:rs.append(hits/positives)
    return {'precision':float(p),'recall':float(r),'f1':float(f),'precision_at_5':float(np.mean(ps)),
            'recall_at_5':float(np.mean(rs)) if rs else 0.,'confusion_matrix':confusion_matrix(y,pred,labels=[0,1]).tolist(),
            'pairs':len(rows),'queries':len(groups),'recall_queries':len(rs)}

def train(dataset,output):
    data=validate(json.loads(Path(dataset).read_text(encoding='utf-8')));profiles=data['profiles']
    split={s:[r for r in data['pairs'] if r['split']==s] for s in ['train','validation','test']}
    train_ids=sorted({r[k] for r in split['train'] for k in ['requester','candidate']})
    fe=PairFeatures().fit([profiles[i] for i in train_ids])
    pairs={s:[(profiles[r['requester']],profiles[r['candidate']]) for r in rows] for s,rows in split.items()}
    X={s:fe.transform(ps) for s,ps in pairs.items()}; y={s:np.array([r['label'] for r in rows]) for s,rows in split.items()}
    models={'logistic_regression':LogisticRegression(C=1.,max_iter=1000,random_state=2026),
            'random_forest':RandomForestClassifier(n_estimators=80,max_depth=5,min_samples_leaf=8,random_state=2026,n_jobs=1),
            'gradient_boosting':GradientBoostingClassifier(n_estimators=60,max_depth=2,random_state=2026)}
    validation={}
    for name,model in models.items():
        model.fit(X['train'],y['train'])
        validation[name]=metrics(split['validation'],y['validation'],model.predict_proba(X['validation'])[:,1])
    # Predeclared choice: validation F1 then stable model name. Never choose on test.
    selected=sorted(models,key=lambda name:(-validation[name]['f1'],name))[0]
    # Baseline: TF-IDF cosine of the two complete profiles; threshold selected on validation only.
    thresholds=[.1,.2,.3,.4,.5,.6,.7,.8,.9]
    bt=max(thresholds,key=lambda t:metrics(split['validation'],y['validation'],X['validation'][:,5],t)['f1'])
    start=time.perf_counter();scores=models[selected].predict_proba(X['test'])[:,1];elapsed=(time.perf_counter()-start)*1000
    dataset_hash=digest(data)
    source_hash=hashlib.sha256(b''.join((Path(__file__).parent/f).read_bytes() for f in ['dataset.py','features.py','train.py'])).hexdigest()
    version='synthetic-v1-'+hashlib.sha256((dataset_hash+source_hash+selected+sklearn.__version__).encode()).hexdigest()[:12]
    report={'schemaVersion':1,'modelVersion':version,'trainingDataOrigin':'synthetic','validatedOnRealUsers':False,
            'warning':'Dados sintéticos: métricas demonstram apenas o pipeline, não qualidade com usuários reais.',
            'algorithm':selected,'datasetSha256':dataset_hash,'pipelineSha256':source_hash,'seed':2026,'features':FEATURE_NAMES,
            'python':platform.python_version(),'sklearn':sklearn.__version__,'split_counts':{s:len(rows) for s,rows in split.items()},
            'validation':validation,'test':metrics(split['test'],y['test'],scores),
            'baseline':{'name':'tfidf_cosine','threshold':bt,'test':metrics(split['test'],y['test'],X['test'][:,5],bt)},
            'scoreMeaning':'Uncalibrated classifier output, ranking only; not real-world compatibility probability.',
            'predictionBatchMs':elapsed,'predictionPairs':len(scores),'threshold':.5}
    path=Path(output);path.mkdir(parents=True,exist_ok=True)
    joblib.dump({'features':fe,'model':models[selected],'metadata':report},path/'model.joblib')
    report['artifactSha256']=hashlib.sha256((path/'model.joblib').read_bytes()).hexdigest()
    (path/'metadata.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
    (path/'split-manifest.json').write_text(json.dumps({s:sorted({r[k] for r in rows for k in ['requester','candidate']}) for s,rows in split.items()},indent=2),encoding='utf-8')
    return report

if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--dataset',default='data/synthetic-v1.json');ap.add_argument('--output',default='artifacts/synthetic-v1');a=ap.parse_args()
    print(json.dumps(train(a.dataset,a.output),ensure_ascii=False,indent=2))
