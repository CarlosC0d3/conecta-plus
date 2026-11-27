import http from 'k6/http';
import {check,sleep,fail} from 'k6';
import {Trend,Rate,Counter} from 'k6/metrics';
const latency=new Trend('login_latency',true),errors=new Rate('login_errors'),requests=new Counter('login_requests');
const base=__ENV.BASE_URL||'http://host.docker.internal:18080/api';
export const options={stages:[{duration:'10s',target:10},{duration:'15s',target:25},{duration:'15s',target:50},{duration:'20s',target:50},{duration:'10s',target:0}],thresholds:{login_latency:['p(95)<1500'],login_errors:['rate<0.01'],checks:['rate==1']},summaryTrendStats:['avg','min','med','max','p(90)','p(95)','p(99)']};
const params={headers:{'Content-Type':'application/json'},timeout:'10s'};
export function setup(){const email=`k6-load-${Date.now()}@example.invalid`,password='K6-Isolated-Test-2026';const r=http.post(`${base}/auth/register`,JSON.stringify({email,password,fullName:'[TESTE K6] Carga',birthDate:'1960-01-01',city:'Aracaju',state:'SE'}),params);if(![200,201].includes(r.status))fail(`Setup falhou: HTTP ${r.status}`);return {email,password};}
export default function(data){const r=http.post(`${base}/auth/login`,JSON.stringify(data),params);let valid=false;try{const b=r.json();valid=r.status===200&&typeof b.token==='string'&&b.token.length>20&&b.profile.email===data.email;}catch(_){}check(r,{'login retorna token e conta esperados':()=>valid});latency.add(r.timings.duration);errors.add(!valid);requests.add(1);sleep(1);}
export function handleSummary(data){return {'/results/load-summary.json':JSON.stringify(data,null,2)};}
