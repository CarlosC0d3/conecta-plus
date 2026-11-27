# Uso local

Execute os dois comandos do README. O banco inicia sem contas de exemplo; cada pessoa cria seu cadastro. Na instalação deste computador foram preservadas quatro contas reais, sem alterar senhas. Os bancos antigos e backups continuam disponíveis; conversas antigas não foram copiadas.

## Serviços

`docker compose ps` mostra os serviços. `docker compose logs --tail=100 api` mostra erros de inicialização. A API responde em `/api/health`. As duas interfaces usam proxy no mesmo endereço, evitando configuração de CORS no navegador.

A caixa Mailpit captura os e-mails de recuperação localmente. Ela não entrega e-mails na Internet. Abra localhost:8025 para encontrar o código. Para entrega externa, configure SMTP no Compose; nunca coloque credenciais no Git.

## Backup

```powershell
docker compose exec -T database pg_dump -U conecta -d conecta_plus -Fc -f /tmp/conecta.dump
docker compose cp database:/tmp/conecta.dump ./tmp/conecta.dump
```

Guarde o arquivo fora do Git. Para testar recuperação, restaure em um banco separado, nunca sobre o banco de uso:

```powershell
docker compose exec -T database createdb -U conecta conecta_restore
docker compose exec -T database pg_restore -U conecta -d conecta_restore --exit-on-error /tmp/conecta.dump
```

Se esse banco de verificação já existir, use outro nome. Compare contagens e verifique os fluxos antes de qualquer troca de banco. O volume Docker mantém os dados entre reinicializações; backup protege também contra perda desse volume.

## Android

Em `mobile/conecta_mobile`, gere com `flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:18088/api` para o emulador. Para celular USB, use localhost:18088 e `adb reverse tcp:18088 tcp:18088`. A execução nativa requer aparelho/emulador; a versão mobile no navegador fica em localhost:8089.

## Banco de testes

H2 é usado nos testes Java. Testes de integração e carga devem usar outro projeto Compose e volume; não devem popular o banco de uso. Os relatórios antigos de teste são históricos e não substituem a validação da revisão atual.
