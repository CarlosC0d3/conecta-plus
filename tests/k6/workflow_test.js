import http from 'k6/http';
import {check,fail,sleep} from 'k6';
const base=__ENV.BASE_URL||'http://host.docker.internal:18085/api';
export const options={vus:3,duration:'20s',thresholds:{http_req_failed:['rate==0'],http_req_duration:['p(95)<3000'],checks:['rate==1']}};
function params(token){return {headers:{'Content-Type':'application/json',...(token?{Authorization:`Bearer ${token}`}:{})},timeout:'15s'};}
export function setup(){
 const stamp=Date.now();
 function account(s){const r=http.post(base+'/auth/register',JSON.stringify({email:`k6-flow-${stamp}-${s}@example.invalid`,password:'Local-k6-test-2026!',fullName:'Teste k6 '+s,birthDate:'1960-01-01',city:'Aracaju',state:'SE',skills:['jardinagem'],needs:['informática']}),params());if(![200,201].includes(r.status))fail('Cadastro falhou');return r.json();}
 const a=account('A'),b=account('B');
 const r=http.post(base+'/connections',JSON.stringify({recipientId:b.profile.id,message:'Teste local'}),params(a.token));if(![200,201].includes(r.status))fail('Conexão falhou');
 const accept=http.patch(base+'/connections/'+r.json().id,JSON.stringify({status:'ACCEPTED'}),params(b.token));if(accept.status!==200)fail('Aceite falhou');
 const c=http.get(base+'/messages/conversations',params(a.token));if(c.status!==200||!c.json().length)fail('Conversa ausente');
 return {token:a.token,conversation:c.json()[0].id};
}
export default function(data){
 const p=params(data.token);
 const rec=http.get(base+'/matches/recommendations',p);
 check(rec,{'recomendações retornam lista e origem nos dados dos usuários':r=>r.status===200&&Array.isArray(r.json())&&r.json().every(x=>x.trainingDataOrigin==='user-provided'&&x.validatedOnRealUsers===false)});
 const text=`Teste ${__VU}-${__ITER}`;
 const sent=http.post(base+'/messages/'+data.conversation,JSON.stringify({text}),p);
 check(sent,{'mensagem confirmada pelo servidor':r=>r.status===200&&!!r.json().id});
 const list=http.get(base+'/messages/'+data.conversation,p);
 check(list,{'mensagem persistida disponível na conversa':r=>r.status===200&&r.json().some(m=>m.id===sent.json().id)});
 sleep(1);
}
export function handleSummary(data){return {'/results/workflow-summary.json':JSON.stringify(data,null,2)};}
