const {chromium,expect}=require('../web/node_modules/@playwright/test');
const fs=require('node:fs');
const assert=require('node:assert/strict');
if(process.env.ML_ISOLATED_TEST!=='true')throw Error('Requires isolated QA environment');
(async()=>{
 const base='http://127.0.0.1:18085/api';
 for(let i=0;i<60;i++){
  try{if((await fetch(base+'/health')).ok)break;}catch{}
  if(i===59)throw Error('API not ready');
  await new Promise(r=>setTimeout(r,500));
 }
 const credentials={email:`ml-flutter-browser-${Date.now()}@example.invalid`,password:'isolated-flutter-ml-test-password'};
 const registered=await fetch(base+'/auth/register',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...credentials,fullName:'[TESTE ML] Flutter navegador',birthDate:'1960-01-01',city:'Aracaju',state:'SE',skills:['jardinagem'],needs:['informática'],interests:['trocar conhecimentos']})});
 assert.ok(registered.ok);
 const browser=await chromium.launch({headless:true});
 try{
  const page=await browser.newPage({viewport:{width:430,height:932}});
  await page.goto('http://localhost:18087');
  await page.locator('flt-semantics-placeholder').waitFor({timeout:30000});
  await page.locator('flt-semantics-placeholder').evaluate(el=>el.click());
  await page.getByRole('button',{name:'Já tenho uma conta'}).click();
  await page.getByRole('textbox').nth(0).fill(credentials.email);
  await page.getByRole('textbox').nth(1).fill(credentials.password);
  const response=page.waitForResponse(r=>r.url().endsWith('/matches'),{timeout:30000});
  await page.getByRole('button',{name:'Entrar',exact:true}).click();
  const incoming=await response;assert.equal(incoming.status(),200);
  const rows=await incoming.json();assert.ok(rows.length>0);
  const expected=JSON.parse(fs.readFileSync('ml/artifacts/synthetic-v1/metadata.json','utf8')).modelVersion;
  assert.ok(rows.every(r=>r.modelVersion===expected&&r.trainingDataOrigin==='synthetic'&&!r.validatedOnRealUsers));
  await expect(page.getByText('Recomendações para você')).toBeVisible();
  await expect(page.getByText('Sugestões em teste', {exact:true})).toHaveCount(0);
  await page.screenshot({path:'docs/ml/evidence/flutter-recommendations.png'});
  await page.getByRole('button',{name:'Ver detalhes e conectar'}).first().click();
  await expect(page.getByText(/Índice experimental:/)).toBeVisible();
  // Flutter semantics are virtualized: scroll its list until the action exists.
  for(let i=0;i<8 && await page.getByRole('button',{name:'Solicitar Conexão',exact:true}).count()===0;i++){
   await page.mouse.move(220,650);await page.mouse.wheel(0,450);await page.waitForTimeout(150);
  }
  const sent=page.waitForResponse(r=>r.url().endsWith('/connections')&&r.request().method()==='POST');
  await page.getByRole('button',{name:'Solicitar Conexão',exact:true}).click();assert.ok((await sent).ok());
  await expect(page.getByText('Solicitação de conexão enviada com sucesso!')).toBeVisible();
  fs.writeFileSync('docs/ml/evidence/flutter-browser.json',JSON.stringify({executedAt:new Date().toISOString(),passed:true,platform:'Flutter Web in Chromium (not native Android/iOS)',modelVersion:expected,checks:['Actual UI login','Actual API/model response','Recommendations visible; removed banner absent','Profile detail and index visible','Actual connection request accepted by API']},null,2));
  console.log('PASS: Flutter Web login, local ML recommendations, details and connection request');
 }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exit(1)});
