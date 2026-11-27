import assert from 'node:assert/strict';
import {readFileSync,writeFileSync} from 'node:fs';
if(process.env.ML_ISOLATED_TEST!=='true')throw Error('Only isolated ML QA');
const session=JSON.parse(readFileSync('tmp/ml-e2e/session.json','utf8'));
const response=await fetch('http://127.0.0.1:18085/api/matches',{headers:{Authorization:`Bearer ${session.token}`},signal:AbortSignal.timeout(12000)});
assert.equal(response.status,503,'Stopped ML must fail closed rather than serve heuristic matches');
writeFileSync('docs/ml/evidence/model-unavailable.json',JSON.stringify({executedAt:new Date().toISOString(),status:response.status,passed:true,scenario:'Actual local ML process stopped; Spring API returns 503, no silent fallback'},null,2));
console.log('PASS: actual model unavailability returns 503, no fallback');
