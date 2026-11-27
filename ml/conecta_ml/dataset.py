"""Synthetic fixtures never create application accounts or contact a database."""
import argparse
import hashlib
import json
import random
from pathlib import Path

TOPICS = [
 ('jardinagem','cultivo de plantas','hortas caseiras'),
 ('informática','computadores e internet','tecnologia digital'),
 ('costura','ajustes de roupas','artesanato em tecido'),
 ('culinária','cozinha regional','receitas caseiras'),
 ('música','violão e canto','instrumentos musicais'),
 ('fotografia','edição de fotografias','câmeras e imagens'),
 ('idiomas','conversação em inglês','línguas estrangeiras'),
 ('marcenaria','trabalhos com madeira','reparos em móveis'),
 ('pintura','desenho artístico','artes visuais'),
 ('leitura','literatura brasileira','clubes de livros'),
 ('matemática','cálculos cotidianos','raciocínio numérico'),
 ('bordado','crochê manual','trabalhos com linhas')]

def generate(seed=2026):
    rng=random.Random(seed);profiles={}; latent={};pairs=[]
    # Users are assigned BEFORE pairs are constructed: no user or reversed pair
    # can cross partitions. The same topic vocabulary may occur across splits.
    sizes={'train':120,'validation':40,'test':40}
    for split,count in sizes.items():
        ids=[]
        for i in range(count):
            uid=f'synthetic-{split}-{i:03d}';ids.append(uid)
            offers=set(rng.sample(range(len(TOPICS)),rng.randint(1,3)))
            needs=set(rng.sample(range(len(TOPICS)),rng.randint(1,3)))
            interests=set(rng.sample(range(len(TOPICS)),rng.randint(1,3)))
            text=lambda ts:[rng.choice(TOPICS[t]) for t in sorted(ts)]
            profiles[uid]={'skillsOffered':text(offers),'needs':text(needs),'interests':text(interests),
                           'experiences':text(offers) if rng.random()<.65 else [],
                           'connectionGoal':rng.choice(['LEARN','TEACH','BOTH'])}
            latent[uid]=(offers,needs,interests)
        for aid in ids:
            for bid in rng.sample([x for x in ids if x!=aid],12):
                a,b=latent[aid],latent[bid]
                # Synthetic label derived from hidden topic IDs, not from model output.
                complementary=bool(a[0]&b[1] or a[1]&b[0])
                relevant=complementary or len(a[2]&b[2])>=2
                if rng.random()<.08:relevant=not relevant
                pairs.append({'requester':aid,'candidate':bid,'label':int(relevant),'split':split})
    return {'schemaVersion':1,'origin':'synthetic','seed':seed,'profiles':profiles,'pairs':pairs,
            'labelDefinition':'Artificial topic complementarity with 8% label noise; not human feedback.'}

def validate(data):
    if data.get('origin')!='synthetic':
        raise ValueError('Real data ingestion requires a reviewed consent/label protocol; not enabled')
    profiles=data['profiles']; memberships={};seen=set()
    allowed={'skillsOffered','needs','interests','experiences','connectionGoal'}
    for p in profiles.values():
        if set(p)-allowed:raise ValueError('Personal or unsupported profile fields')
    for row in data['pairs']:
        a,b=row['requester'],row['candidate'];s=row['split']
        if a==b or a not in profiles or b not in profiles:raise ValueError('Invalid pair')
        if s not in ('train','validation','test') or row['label'] not in (0,1):raise ValueError('Invalid label/split')
        if (a,b) in seen:raise ValueError('Duplicate directed pair')
        seen.add((a,b))
        for uid in (a,b):
            if uid in memberships and memberships[uid]!=s:raise ValueError('User leakage')
            memberships[uid]=s
    for split in ('train','validation','test'):
        if {r['label'] for r in data['pairs'] if r['split']==split}!={0,1}:raise ValueError('Both classes required')
    return data

def canonical(data):return json.dumps(data,ensure_ascii=False,sort_keys=True,separators=(',',':')).encode()
def digest(data):return hashlib.sha256(canonical(data)).hexdigest()

if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--output',default='data/synthetic-v1.json');args=ap.parse_args()
    path=Path(args.output);path.parent.mkdir(parents=True,exist_ok=True)
    path.write_bytes(canonical(validate(generate())))
    print('Synthetic-only dataset:',path)
