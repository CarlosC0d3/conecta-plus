"""Evaluate the frozen model on its recorded holdout, without refitting."""
import argparse,json,time
from pathlib import Path
from conecta_ml.dataset import validate,digest
from conecta_ml.service import load_artifact
from conecta_ml.train import metrics

def evaluate(dataset,artifact):
    data=validate(json.loads(Path(dataset).read_text(encoding='utf-8')))
    bundle,meta=load_artifact(artifact)
    if digest(data)!=meta['datasetSha256']:raise ValueError('Evaluation dataset differs from recorded split')
    rows=[r for r in data['pairs'] if r['split']=='test'];profiles=data['profiles']
    pairs=[(profiles[r['requester']],profiles[r['candidate']]) for r in rows]
    start=time.perf_counter();x=bundle['features'].transform(pairs);scores=bundle['model'].predict_proba(x)[:,1]
    elapsed=(time.perf_counter()-start)*1000
    return {'modelVersion':meta['modelVersion'],'trainingDataOrigin':'synthetic','validatedOnRealUsers':False,
            'test':metrics(rows,[r['label'] for r in rows],scores),'featureAndPredictionBatchMs':elapsed,
            'pairs':len(rows),'warning':'Synthetic-only evaluation; not real user quality.'}

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--dataset',default='data/synthetic-v1.json');p.add_argument('--artifact',default='artifacts/synthetic-v1');a=p.parse_args()
    print(json.dumps(evaluate(a.dataset,a.artifact),ensure_ascii=False,indent=2))
