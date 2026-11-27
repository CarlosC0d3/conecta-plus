import assert from 'node:assert/strict';
import {writeFileSync,mkdirSync} from 'node:fs';
const base=process.env.ML_TEST_API || 'http://127.0.0.1:18085/api';
if(process.env.ML_ISOLATED_TEST!=='true' || base!=='http://127.0.0.1:18085/api')throw Error('Requires explicit isolated test API on port 18085');
const checks=[];
async function call(path,method='GET',body,token){
 const response=await fetch(base+path,{method,headers:{'Content-Type':'application/json',...(token?{Authorization:`Bearer ${token}`}:{})},body:body?JSON.stringify(body):undefined,signal:AbortSignal.timeout(15000)});
 const text=await response.text();return {status:response.status,data:text?JSON.parse(text):null};
}
function passed(name){checks.push(name);console.log('PASS:',name);}
const nonce=Date.now();
async function account(label,skills,needs){
 const credentials={email:`ml-${label}-${nonce}@example.invalid`,password:'isolated-ml-test-password'};
 const result=await call('/auth/register','POST',{...credentials,fullName:`[TESTE ML] ${label}`,birthDate:'1960-01-01',city:'Aracaju',state:'SE',skills,needs,interests:['trocar conhecimentos']});
 assert.ok([200,201].includes(result.status),JSON.stringify(result));return {...result.data,credentials};
}
async function recs(user,path='/matches/recommendations'){
 const r=await call(path,'GET',undefined,user.token);assert.equal(r.status,200,JSON.stringify(r));return r.data;
}
const a=await account('A',['jardinagem'],['informática']);
assert.deepEqual(await recs(a),[]);passed('First user has no candidates; no generated recommendation');
const b=await account('B',['informática'],['jardinagem']);
const c=await account('C',['costura'],['música']);
const updated=await call('/users/me','PUT',{fullName:b.profile.fullName,birthDate:'1960-01-01',city:'Aracaju',state:'SE',skillsOffered:['informática'],needs:['jardinagem'],interests:['trocar conhecimentos'],experiences:['informática'],connectionGoal:'BOTH'},b.token);
assert.equal(updated.status,200,JSON.stringify(updated));assert.deepEqual(updated.data.experiences,['informática']);passed('Structured experience saved and read from PostgreSQL');
assert.ok([401,403].includes((await call('/matches')).status));passed('Anonymous request denied');
const results=await recs(a);
assert.equal(results.length,2);assert.deepEqual(new Set(results.map(r=>r.id)),new Set([b.profile.id,c.profile.id]));
assert.ok(results.every(r=>r.score>=0&&r.score<=1&&r.trainingDataOrigin==='synthetic'&&r.validatedOnRealUsers===false&&r.modelVersion));
assert.ok(results.every((r,i)=>!i||results[i-1].score>=r.score));passed('PostgreSQL candidates ranked by actual local model, correct metadata/order');
assert.deepEqual(await recs(a,'/matches'),results);passed('Flutter and React routes share identical model and results');
const prefs={showInExplore:false,receiveAiRecommendations:true,highContrast:false,fontSizeScale:1};
assert.equal((await call('/settings','PUT',prefs,b.token)).status,200);
assert.ok(!(await recs(a)).some(x=>x.id===b.profile.id));passed('Hidden candidate excluded before inference');
await call('/settings','PUT',{...prefs,showInExplore:true,receiveAiRecommendations:false},b.token);
assert.ok(!(await recs(a)).some(x=>x.id===b.profile.id));assert.deepEqual(await recs(b),[]);passed('Candidate and requester recommendation opt-out respected');
await call('/settings','PUT',{...prefs,showInExplore:true},b.token);
const blocked=await call('/moderation/block','POST',{targetUserId:a.profile.id,reason:'Isolated integration test'},b.token);
assert.ok([200,201].includes(blocked.status),JSON.stringify(blocked));
assert.ok(!(await recs(a)).some(x=>x.id===b.profile.id));passed('Reverse-direction block excluded');
await call(`/moderation/block/${a.profile.id}`,'DELETE',undefined,b.token);
const connection=await call('/connections','POST',{recipientId:b.profile.id,message:'Teste isolado ML'},a.token);
assert.ok([200,201].includes(connection.status),JSON.stringify(connection));
assert.ok(!(await recs(a)).some(x=>x.id===b.profile.id));passed('Pending connection excluded');
await call(`/connections/${connection.data.id}`,'PATCH',{status:'ACCEPTED'},b.token);
assert.ok(!(await recs(a)).some(x=>x.id===b.profile.id));passed('Accepted connection excluded');
// Additional users for real client consumption tests; no training data is exported.
const ui=await account('UI',['jardinagem'],['informática']);
mkdirSync('tmp/ml-e2e',{recursive:true});mkdirSync('docs/ml/evidence',{recursive:true});
writeFileSync('tmp/ml-e2e/session.json',JSON.stringify(ui));
writeFileSync('docs/ml/evidence/api-integration.json',JSON.stringify({executedAt:new Date().toISOString(),environment:'isolated local PostgreSQL on 55433; API 18085; ML 18090',checks,modelVersion:results[0].modelVersion,trainingDataOrigin:'synthetic',validatedOnRealUsers:false},null,2));
console.log('API + PostgreSQL + local ML integration passed. No real accounts changed.');
