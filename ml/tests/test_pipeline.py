import copy
import json
from pathlib import Path
import numpy as np
import pytest
from fastapi.testclient import TestClient
from conecta_ml.dataset import generate,validate,canonical,digest
from conecta_ml.features import PairFeatures,normalize
from conecta_ml.train import train
from conecta_ml.service import create_app,load_artifact

TOKEN='isolated-test-token-at-least-32-characters'
ROOT=Path(__file__).resolve().parents[1]
ART=ROOT/'artifacts/synthetic-v1'
PROFILE={'skillsOffered':['jardinagem'],'needs':['informática'],'interests':['plantas'],'connectionGoal':'BOTH'}

def test_synthetic_reproducible_and_disjoint_users():
    a=validate(generate());assert canonical(a)==canonical(generate())
    assert len(a['profiles'])==200 and len(a['pairs'])==2400
    sets=[{r[k] for r in a['pairs'] if r['split']==s for k in ['requester','candidate']} for s in ['train','validation','test']]
    assert not sets[0]&sets[1] and not sets[0]&sets[2] and not sets[1]&sets[2]

def test_leaking_reversed_pair_rejected():
    d=generate();r=d['pairs'][0];d['pairs'].append({'requester':r['candidate'],'candidate':r['requester'],'label':1,'split':'test'})
    with pytest.raises(ValueError):validate(d)

def test_real_or_identifying_training_data_rejected():
    d=generate();d['origin']='real'
    with pytest.raises(ValueError):validate(d)
    d=generate();next(iter(d['profiles'].values()))['email']='private@example.invalid'
    with pytest.raises(ValueError):validate(d)

def test_missing_fields_and_train_only_vocabulary():
    f=PairFeatures().fit([PROFILE]);before=dict(f.vectorizer.vocabulary_)
    assert np.isfinite(f.transform([({},{}),(PROFILE,{'needs':['zzzzunseenword']})])).all()
    assert f.vectorizer.vocabulary_==before
    assert normalize('  INFORMÁTICA  ')=='informatica'

def test_retraining_predictions_and_selection_reproducible(tmp_path):
    data=tmp_path/'dataset.json';data.write_bytes(canonical(generate()))
    m=train(data,tmp_path/'a');m2=train(data,tmp_path/'b')
    assert m['algorithm']==m2['algorithm'] and m['test']==m2['test']
    a,_=load_artifact(tmp_path/'a');b,_=load_artifact(tmp_path/'b')
    x=a['features'].transform([(PROFILE,PROFILE)])
    np.testing.assert_array_equal(a['model'].predict_proba(x),b['model'].predict_proba(x))
    assert not m['validatedOnRealUsers'] and m['trainingDataOrigin']=='synthetic'

def client(allowed=True,path=ART):return TestClient(create_app(path,TOKEN,allowed))
def headers():return {'X-ML-Token':TOKEN}
def payload():return copy.deepcopy({'requester':PROFILE,'candidates':[dict(PROFILE,candidateId='c0'),{'candidateId':'c1','skillsOffered':['informática'],'needs':['jardinagem']}]})

def test_private_service_authentication():
    with client() as c:
        assert c.post('/rank',json=payload()).status_code==401
        assert c.get('/health',headers=headers()).status_code==200
        assert c.get('/docs').status_code==404

def test_synthetic_requires_explicit_opt_in():
    with client(False) as c:assert c.post('/rank',json=payload(),headers=headers()).status_code==503

def test_predictions_sorted_bounded_and_grounded():
    with client() as c:
        r=c.post('/rank',json=payload(),headers=headers());assert r.status_code==200,r.text
        rows=r.json()['matches'];assert {x['candidateId'] for x in rows}=={'c0','c1'}
        assert all(0<=x['score']<=1 and not x['validatedOnRealUsers'] for x in rows)
        assert rows==sorted(rows,key=lambda x:(-x['score'],x['candidateId']))
        assert all(x['trainingDataOrigin']=='synthetic' and x['explanation'] for x in rows)

@pytest.mark.parametrize('body',[{'requester':PROFILE,'candidates':[]},{'requester':{},'candidates':[dict(PROFILE,candidateId='c0')]}])
def test_empty_profiles_or_candidates(body):
    with client() as c:assert c.post('/rank',json=body,headers=headers()).json()=={'matches':[]}

def test_input_bounds_duplicates_and_private_fields_not_echoed():
    with client() as c:
        body=payload();body['requester']['email']='private@example.invalid'
        response=c.post('/rank',json=body,headers=headers());assert response.status_code==422
        assert 'private@example.invalid' not in response.text
        body=payload();body['candidates']*=2
        assert c.post('/rank',json=body,headers=headers()).status_code==422
        assert c.post('/rank',content='x'*524289,headers=headers()).status_code==413

def test_model_missing_and_tampered_fail_closed(tmp_path):
    with client(path=tmp_path) as c:assert c.post('/rank',json=payload(),headers=headers()).status_code==503
    (tmp_path/'metadata.json').write_text((ART/'metadata.json').read_text(encoding='utf-8'),encoding='utf-8')
    (tmp_path/'model.joblib').write_bytes(b'not-a-model')
    with pytest.raises(ValueError):load_artifact(tmp_path)
