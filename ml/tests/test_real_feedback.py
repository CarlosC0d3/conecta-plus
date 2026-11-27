import json
import pytest
from conecta_ml.real_feedback import validate, partitions, train_feedback, affinity

def row(i=0):
    from datetime import datetime, timedelta, timezone
    return {'id':str(i),'reviewer':'a'+str(i),'candidate':'b'+str(i),
            'origin':'real-user-feedback','consent':True,'rating':5,
            'snapshotAt':'2026-01-01T00:00:00Z','observedAt':(datetime(2026,1,1,12,tzinfo=timezone.utc)+timedelta(days=i)).isoformat(),
            'requesterProfile':{'skillsOffered':['Costura'],'needs':['Informática'],'interests':[]},
            'candidateProfile':{'skillsOffered':['informatica'],'needs':['costura'],'interests':[]}}

def test_no_model_when_real_feedback_is_missing(tmp_path):
    source=tmp_path/'empty.json'; source.write_text('[]')
    result=train_feedback(source,tmp_path/'out')
    assert result['status']=='insufficient-data'
    assert not (tmp_path/'out'/'candidate.joblib').exists()
    assert not result['automaticDeployment']

@pytest.mark.parametrize('change',[
    {'consent':False},{'origin':'synthetic'},
    {'snapshotAt':'2027-01-01T00:00:00Z'},
    {'requesterProfile':{'email':'private@example.com'}}])
def test_rejects_unauthorized_synthetic_future_or_personal_data(change):
    example=row();example.update(change)
    with pytest.raises(ValueError):validate([example])

def test_partitions_never_reuse_users_or_future_training_outcomes():
    groups=partitions([row(i) for i in range(5000)])
    users=[{r[k] for r in rows for k in ('reviewer','candidate')} for rows in groups.values()]
    assert not users[0]&users[1] and not users[0]&users[2] and not users[1]&users[2]
    assert all(groups.values())
    assert max(r['observedAt'] for r in groups['train']) < min(r['observedAt'] for r in groups['validation'])
    assert max(r['observedAt'] for r in groups['validation']) < min(r['observedAt'] for r in groups['test'])

def test_baseline_matches_running_affinity_formula():
    example=row()
    assert affinity(example['requesterProfile'],example['candidateProfile'])==pytest.approx(.8)

def test_training_branch_writes_quarantined_candidate_only(tmp_path,monkeypatch):
    # Test fixtures exercise code paths; they are not evidence about real users.
    import conecta_ml.real_feedback as target
    groups={}
    for split,n in [('train',200),('validation',40),('test',40)]:
        rows=[]
        for i in range(n):
            r=row(i%280);r['id']=split+str(i);r['rating']=5 if i%2 else 1
            if i%2==0:r['candidateProfile']={'skillsOffered':['horta'],'needs':['jardinagem'],'interests':[]}
            rows.append(r)
        groups[split]=rows
    monkeypatch.setattr(target,'partitions',lambda _:groups)
    source=tmp_path/'fixtures.json';source.write_text('[]')
    result=train_feedback(source,tmp_path/'candidate')
    assert result['status']=='offline-evaluated'
    assert result['automaticDeployment'] is False
    assert result['validatedOnRealUsers'] is False
    assert (tmp_path/'candidate'/'candidate.joblib').exists()
