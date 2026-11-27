import assert from 'node:assert/strict';
const base = 'http://127.0.0.1:18080/api';
async function call(path, method='GET', body, token) {
 const res = await fetch(base+path,{method,headers:{'Content-Type':'application/json',...(token?{Authorization:`Bearer ${token}`}:{})},body:body?JSON.stringify(body):undefined});
 const text=await res.text(); return {status:res.status,data:text?JSON.parse(text):null};
}
const nonce=Date.now();
async function register(label){
 const r=await call('/auth/register','POST',{email:`test-${label}-${nonce}@example.invalid`,password:'isolated-test-password',fullName:`[TESTE] ${label}`,birthDate:'1960-01-01',city:'Aracaju',state:'SE'});
 assert.ok([200,201].includes(r.status),JSON.stringify(r));return r.data;
}
const a=await register('A'),b=await register('B'),c=await register('C');
const request=await call('/connections','POST',{recipientId:b.profile.id,message:'Teste isolado'},a.token);
assert.ok([200,201].includes(request.status),JSON.stringify(request));
const id=request.data.id;
assert.notEqual((await call(`/connections/${id}/messages`,'POST',{content:'Antes do aceite'},a.token)).status,200);
const accept=await call(`/connections/${id}`,'PATCH',{status:'ACCEPTED'},b.token);
assert.equal(accept.status,200,JSON.stringify(accept));
for (const [user,text] of [[a,'Mensagem A'],[b,'Mensagem B']]) {
 const sent=await call(`/connections/${id}/messages`,'POST',{content:text},user.token);
 assert.ok([200,201].includes(sent.status),JSON.stringify(sent));assert.equal(sent.data.content,text);
}
const history=await call(`/connections/${id}/messages`,'GET',undefined,b.token);
assert.deepEqual(history.data.map(m=>m.content),['Mensagem A','Mensagem B']);
assert.ok([403,404].includes((await call(`/connections/${id}/messages`,'GET',undefined,c.token)).status));
assert.ok([401,403].includes((await call('/connections')).status));
console.log('PASS: three isolated accounts, request/accept, chat before acceptance denied, bidirectional persisted history, third-party access denied, anonymous access denied.');
console.log('This is an API integration test, not a browser/Flutter UI test.');
