import { defineConfig } from '@playwright/test';
export default defineConfig({
 testDir:'./tests/ml',timeout:45000,workers:1,fullyParallel:false,
 reporter:[['list'],['json',{outputFile:'../docs/ml/evidence/react-browser.json'}]],
 use:{baseURL:'http://localhost:18086',headless:true,trace:'retain-on-failure'},
 webServer:{command:'npm run dev -- --host localhost --port 18086 --strictPort',url:'http://localhost:18086',reuseExistingServer:false,env:{VITE_API_URL:'http://127.0.0.1:18085/api'}},
});
