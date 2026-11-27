> Histórico anterior à substituição de IA em 21/11/2026. Consulte [ML atual](ml/execucao.md); instruções de provedores e seed abaixo são obsoletas.

ATUALIZAÇÃO: consulte [continuação e evidências](continuacao-2026-11-17.md). PostgreSQL passou a padrão e recuperação segura configurável foi implementada; as descrições abaixo registram o diagnóstico anterior.

# Conecta+ — revisão parcial de 17/11/2026

Esta revisão não conclui a finalização integral solicitada. Não publicar como produto pronto. O edital foi extraído integralmente para leitura; não foi feita conferência visual das páginas. As imagens fornecidas foram usadas como referência de intenção, sem alteração visual nesta etapa.

## Diagnóstico e alterações

- Carga de cinco usuários fictícios era automática em banco vazio. DataInitializer agora exige perfil demo e exclui prod/production. Nomes marcados [TESTE], e-mails example.invalid. Isso não isola fisicamente bancos: demo deve usar banco exclusivo. Contas antigas não foram apagadas e precisam de revisão de origem.
- Recomendações usavam heurística de sinônimos quando não havia LLM. Fallback agora desativado por padrão. Ainda pode ser habilitado explicitamente; não atende sozinho ao edital.
- Recuperação de senha retornava código fixo e aceitava qualquer texto de seis caracteres. Ambos os métodos agora retornam 503 sem acessar contas. Contenção implementada; recuperação funcional continua pendente de tokens aleatórios, expiração, uso único e entrega por e-mail.
- README corrigido quanto à carga fictícia e marcado como documento histórico ainda sujeito a verificação.
- A alteração preexistente em backend/bin/main/application.yml foi preservada.

## Matriz de conformidade

| Requisito | Estado nesta revisão | Evidência / pendência |
|---|---|---|
| MVC, 2,5 pontos | Parcialmente implementado | Controllers, services, repositories e entidades presentes; auditoria integral pendente |
| Banco normalizado, 2 pontos | Parcialmente implementado | JPA e driver PostgreSQL presentes; padrão ainda H2; migrações versionadas não encontradas no inventário |
| IA, 1,5 pontos | Parcialmente implementado | Cliente LLM existe; testes isolados, sem chamada real validada |
| Roadmap, 1 ponto | Bloqueado | Roadmap original e Canvas não localizados no inventário |
| Pitch, 1,5 pontos | Parcialmente implementado | docs/roteiro_demonstracao.md existente, não validado integralmente |
| Usabilidade, 1,5 pontos | Parcialmente implementado | Sem validação visual e de acessibilidade completa |
| React + Flutter + Spring/Hibernate | Implementado, mas não testado integralmente | Build React e verificações Flutter não comprovam integração ponta a ponta |
| PostgreSQL principal | Parcialmente implementado | Compose existente; configuração padrão ainda H2 |
| Landing, liderança e governança | Parcialmente implementado | Landing existe; informações acadêmicas não verificadas |
| Recuperação de senha | Bloqueado | Fluxo inseguro desabilitado, substituição segura pendente |
| Favoritos | Não implementado no backend inspecionado | Nenhum serviço correspondente localizado |
| Conexões, mensagens, perfis, notificações | Parcialmente implementado | Serviços existentes; autorização e persistência ponta a ponta não comprovadas |
| Logo e identidade | Implementado, mas não testado | Sem mudanças nesta etapa |

## Testes e limites

- npm run build em web: passou (Vite 6.4.6).
- Gradle: suíte inicial de 10 testes passou. Acrescentado teste para contenção da recuperação; resultado final registrado na resposta da revisão.
- flutter analyze em mobile/conecta_mobile: passou, sem problemas.
- flutter test: 2 testes passaram. São testes existentes, não prova de duas aplicações usando PostgreSQL real.
- Web não possui script lint no package.json inspecionado.
- Não executados: integração Web/Mobile real, PostgreSQL e reinicialização, inferência LLM real, builds nativos, auditoria completa de dependências, revisão de todas as telas.

## Arquitetura e IA

React e Flutter têm backend Spring Boot compartilhado com Hibernate. A execução padrão usa H2; PostgreSQL deve ser configurado explicitamente antes de demonstração acadêmica. O cliente LLM envia habilidades, necessidades, interesses, objetivo de conexão e cidade. A pontuação retornada pelo modelo é estimativa, não probabilidade calibrada. Validação estrita de respostas, timeout, consentimento e evidências reais ainda precisam de revisão. Não foi verificada disponibilidade de credenciais ou modelo local nesta etapa.

## Execução e demonstração pendentes

Backend: cd backend; gradlew.bat bootRun. Web: cd web; npm install; npm run dev. Mobile: cd mobile/conecta_mobile; flutter pub get; flutter analyze; flutter test; flutter run -d chrome.

Para PostgreSQL, usar database/compose.yaml e definir DATABASE_URL, DB_DRIVER=org.postgresql.Driver, DB_USERNAME e DB_PASSWORD de forma consistente. Definir JWT_SECRET próprio. Configurar MATCH_AI_ENDPOINT, MATCH_AI_MODEL e, quando exigida, MATCH_AI_API_KEY apenas no backend. Não habilitar fallback para comprovar IA. Não executar demo contra banco de produção.

Roteiro a validar: criar duas contas identificadas como teste em banco isolado, uma pela Web e outra pelo Flutter; completar habilidades/necessidades; obter recomendação real do LLM; solicitar e aceitar conexão; trocar mensagens; reiniciar o backend e verificar histórico nas duas interfaces. Registrar falhas e respostas sem tokens ou dados pessoais.

Prontidão: não comprovada. Restam implementação funcional, auditoria completa, documentos originais de planejamento e evidências de execução. A entrega documental final consta em 18/11/2026 no edital; a seção de datas e o cronograma apresentam datas de apresentação diferentes, devendo a equipe confirmar com a organização.
