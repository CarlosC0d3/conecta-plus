import {test,expect} from '@playwright/test';
import {readFileSync} from 'node:fs';
let session=JSON.parse(readFileSync(new URL('../../../tmp/ml-e2e/session.json',import.meta.url).pathname.replace(/^\/([A-Za-z]:)/,'$1'),'utf8').replace(/^\uFEFF/,''));
// This suite is run only after verify-ml-integration.mjs against the isolated API.
test.beforeAll(async({request})=>{
 const response=await request.post('http://127.0.0.1:18085/api/auth/register',{data:{email:`ml-react-${Date.now()}@example.invalid`,password:'isolated-react-ml-test-password',fullName:'[TESTE ML] React navegador',birthDate:'1960-01-01',city:'Aracaju',state:'SE',skills:['jardinagem'],needs:['informática'],interests:['trocar conhecimentos']}});
 expect(response.ok()).toBeTruthy();session=await response.json();
});
test.beforeEach(async({page})=>{
 await page.addInitScript(({token,profile})=>{localStorage.setItem('conecta_token',token);localStorage.setItem('conecta_current_user',JSON.stringify(profile));},session);
});
test('React consumes real Spring/ML results and requests a connection',async({page})=>{
 const response=page.waitForResponse(r=>r.url().endsWith('/matches/recommendations'));
 await page.goto('/app/matches');const received=await response;expect(received.status()).toBe(200);
 const rows=await received.json();expect(rows.length).toBeGreaterThan(0);
 expect(rows.every(r=>r.trainingDataOrigin==='synthetic'&&r.validatedOnRealUsers===false)).toBeTruthy();
 await expect(page.getByText(/modelo foi treinado com dados sintéticos/i)).toBeVisible();
 await expect(page.getByText(/Índice experimental:/).first()).toBeVisible();
 await page.getByRole('button',{name:'Ver perfil recomendado'}).first().click();
 await expect(page.getByText(/Oferece:/).last()).toBeVisible();
 const request=page.waitForResponse(r=>r.url().endsWith('/matches/requests')&&r.request().method()==='POST');
 await page.getByRole('button',{name:'Solicitar conexão',exact:true}).click();expect((await request).ok()).toBeTruthy();
 await expect(page.getByText('Solicitação enviada. Aguarde o aceite para conversar.')).toBeVisible();
 await page.screenshot({path:'../docs/ml/evidence/react-recommendations.png',fullPage:true});
});
test('React renders service error distinctly from no candidates (fault injection)',async({page})=>{
 await page.route('**/matches/recommendations',route=>route.fulfill({status:503,contentType:'application/json',body:JSON.stringify({message:'Recomendações experimentais indisponíveis.'})}));
 await page.goto('/app/matches');await expect(page.getByRole('alert')).toContainText('indisponíveis');
 await expect(page.getByText(/Nenhuma recomendação disponível/)).toHaveCount(0);
});
test('React renders explicit empty state (contract fixture)',async({page})=>{
 await page.route('**/matches/recommendations',route=>route.fulfill({status:200,contentType:'application/json',body:'[]'}));
 await page.goto('/app/matches');await expect(page.getByText(/Nenhuma recomendação disponível/)).toBeVisible();
});
