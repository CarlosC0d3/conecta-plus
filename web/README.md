# Web Conecta+

React + Vite. Execute `npm ci` e `npm run dev` para desenvolvimento. Copie `.env.example` para `.env` se necessário; o endereço local da API Docker é localhost:18088/api.

No Docker, `VITE_API_URL=/api` usa o proxy da própria interface. Acesse localhost:8088. A configuração completa está no [README principal](../README.md).

Não há dados simulados na interface. As listas vêm da API; estados vazios e falhas são exibidos sem inventar perfis ou mensagens.
