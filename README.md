# Conecta+

Plataforma de troca de saberes para pessoas 50+ em Sergipe, com React, Flutter, API Spring Boot e PostgreSQL.

## Iniciar com Docker

Pré-requisito: Docker Desktop em execução. No PowerShell, na raiz do projeto:

```powershell
.\scripts\configure-local.ps1
docker compose up -d --build
```

- Web: http://localhost:8088
- Flutter Web: http://localhost:8089
- API: http://localhost:18088/api
- Caixa de e-mail local: http://localhost:8025

O primeiro build baixa as ferramentas e pode demorar. O banco usa volume persistente. Não há contas demonstrativas nem cadastro automático: crie sua conta pela interface. A instalação existente neste computador preserva os quatro cadastros reais indicados pelo responsável.

Não use `docker compose down -v` para desligar: isso apaga o volume do banco. Use `docker compose stop` ou `docker compose down` sem `-v`.

## Recursos

Cadastro com nascimento e localização, edição de perfil, busca, afinidades, favoritos, solicitações de conexão, chat após aceite, avaliações, notificações, bloqueios, denúncias, recuperação de senha e preferências de acessibilidade.

As afinidades comparam habilidades oferecidas, necessidades e interesses informados pelos participantes. Não dependem de um modelo treinado e não expressam probabilidade de sucesso.

## Aprendizado futuro

A participação é opcional em Configurações. Os dados são coletados somente quando as duas pessoas autorizam. Os atributos são registrados antes da avaliação; nomes, contatos, comentários e mensagens ficam fora da exportação. Revogar a autorização remove os registros de aprendizado mantidos na plataforma.

O pipeline offline verifica a quantidade e a diversidade das avaliações, separa usuários e períodos, compara o candidato com as afinidades e não ativa modelos automaticamente. Sem dados suficientes, retorna um diagnóstico e mantém o sistema de afinidades funcionando.

- [Uso local, backup e recuperação](docs/uso-local.md)
- [Protocolo de aprendizado supervisionado](docs/aprendizado-supervisionado.md)
- [Backend](backend/README.md)
- [Aplicativo Flutter](mobile/conecta_mobile/README.md)

## Desenvolvimento

Java 17; Node 24; Flutter 3.44.0 para o build Docker; Python 3.12 apenas para treinamento offline. O uso cotidiano não exige Python. Testes criam dados somente em ambientes isolados. Nunca execute scripts k6 ou de integração no banco de uso.

O arquivo `.env`, backups, avaliações exportadas e chaves não devem ser publicados. `.env.example` contém apenas os nomes das configurações. O histórico de experimentos anteriores está em `docs/historico` e `docs/ml`; não descreve o funcionamento padrão atual.
