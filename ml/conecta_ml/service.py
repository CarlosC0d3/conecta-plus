"""Private inference only. No DB, external API, learning, or request-body logs."""
import hashlib
import hmac
import json
import os
import threading
from pathlib import Path
from typing import Annotated,Literal
import joblib
import sklearn
from fastapi import FastAPI,Header,HTTPException,Depends
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel,ConfigDict,Field,model_validator
from conecta_ml.features import explain,document

Text=Annotated[str,Field(max_length=160)]
class ProfileInput(BaseModel):
    model_config=ConfigDict(extra='forbid')
    skillsOffered:list[Text]=Field(default_factory=list,max_length=30)
    needs:list[Text]=Field(default_factory=list,max_length=30)
    interests:list[Text]=Field(default_factory=list,max_length=30)
    experiences:list[Text]=Field(default_factory=list,max_length=30)
    connectionGoal:Literal['LEARN','TEACH','BOTH']='LEARN'

class Candidate(ProfileInput):
    candidateId:Annotated[str,Field(pattern=r'^c[0-9]{1,2}$')]

class RankRequest(BaseModel):
    model_config=ConfigDict(extra='forbid')
    requester:ProfileInput
    candidates:list[Candidate]=Field(max_length=30)
    @model_validator(mode='after')
    def unique(self):
        ids=[x.candidateId for x in self.candidates]
        if len(ids)!=len(set(ids)):raise ValueError('Duplicate candidate')
        return self

def load_artifact(path):
    path=Path(path);meta=json.loads((path/'metadata.json').read_text(encoding='utf-8'))
    if meta['sklearn']!=sklearn.__version__:raise ValueError('Model/library version mismatch')
    if hashlib.sha256((path/'model.joblib').read_bytes()).hexdigest()!=meta['artifactSha256']:raise ValueError('Artifact hash mismatch')
    # joblib is executable serialization: only load locally built, trusted files.
    bundle=joblib.load(path/'model.joblib')
    return bundle,meta


class BoundedBody:
    def __init__(self,app):self.app=app
    async def __call__(self,scope,receive,send):
        if scope['type']!='http':
            return await self.app(scope,receive,send)
        chunks=[];size=0
        while True:
            message=await receive()
            if message['type']=='http.disconnect':return
            chunk=message.get('body',b'');size+=len(chunk)
            if size>524288:
                response=JSONResponse(status_code=413,content={'detail':'Request too large'})
                return await response(scope,receive,send)
            chunks.append(chunk)
            if not message.get('more_body',False):break
        sent=False
        async def replay():
            nonlocal sent
            if not sent:
                sent=True
                return {'type':'http.request','body':b''.join(chunks),'more_body':False}
            return await receive()
        await self.app(scope,replay,send)

def create_app(artifact_path=None,token=None,allow_synthetic=None):
    app=FastAPI(docs_url=None,redoc_url=None,openapi_url=None)
    app.add_middleware(BoundedBody)
    secret=token if token is not None else os.environ.get('ML_SERVICE_TOKEN','')
    allowed=allow_synthetic if allow_synthetic is not None else os.environ.get('ML_ALLOW_SYNTHETIC','false').lower()=='true'
    path=artifact_path or os.environ.get('ML_ARTIFACT_DIR','artifacts/synthetic-v1')
    try:bundle,meta=load_artifact(path)
    except Exception:bundle,meta=None,None
    gate=threading.BoundedSemaphore(2)

    def auth(x_ml_token:str=Header(default='')):
        if len(secret)<32 or not hmac.compare_digest(secret,x_ml_token):raise HTTPException(401,'Unauthorized')
    def ready():
        if bundle is None:raise HTTPException(503,'Model unavailable')
        if meta['trainingDataOrigin']=='synthetic' and not allowed:raise HTTPException(503,'Synthetic demonstration not enabled')
    @app.exception_handler(RequestValidationError)
    async def invalid(request,exc):return JSONResponse(status_code=422,content={'detail':'Invalid inference input'})
    @app.get('/health',dependencies=[Depends(auth)])
    def health():
        ready();return {'status':'ok','modelVersion':meta['modelVersion'],'trainingDataOrigin':meta['trainingDataOrigin'],'validatedOnRealUsers':False}
    @app.post('/rank',dependencies=[Depends(auth)])
    def rank(req:RankRequest):
        ready()
        # Absorb short bursts while keeping inference concurrency and wait bounded.
        if not gate.acquire(timeout=1.0):raise HTTPException(503,'Model busy')
        try:
            requester=req.requester.model_dump();candidates=[c for c in req.candidates if document(c.model_dump())]
            if not document(requester) or not candidates:return {'matches':[]}
            ps=[(requester,c.model_dump(exclude={'candidateId'})) for c in candidates]
            scores=bundle['model'].predict_proba(bundle['features'].transform(ps))[:,1]
            matches=[{'candidateId':c.candidateId,'score':float(s),'explanation':explain(requester,c.model_dump()),
                      'modelVersion':meta['modelVersion'],'trainingDataOrigin':meta['trainingDataOrigin'],
                      'validatedOnRealUsers':False} for c,s in zip(candidates,scores)]
            matches.sort(key=lambda x:(-x['score'],x['candidateId']))
            return {'matches':matches}
        finally:gate.release()
    return app

app=create_app()
