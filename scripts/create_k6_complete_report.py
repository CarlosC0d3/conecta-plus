from pathlib import Path
import json,textwrap,hashlib,zipfile,xml.etree.ElementTree as ET
from xml.sax.saxutils import escape
from reportlab.platypus import *
from reportlab.platypus.tableofcontents import TableOfContents
from reportlab.lib.styles import getSampleStyleSheet,ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
import pypdfium2 as pdfium
from PIL import Image,ImageDraw
R=Path(__file__).resolve().parents[1];O=R/'output/pdf';O.mkdir(parents=True,exist_ok=True)
S=getSampleStyleSheet()
for name,size,lead,font in [('Body',10,15,'Helvetica'),('Section',18,23,'Helvetica-Bold'),('Sub',12,17,'Helvetica-Bold'),('Small',8,11,'Helvetica'),('CodeCustom',7.5,10,'Courier')]:
 S.add(ParagraphStyle(name=name,fontSize=size,leading=lead,fontName=font,spaceAfter=8,textColor=colors.HexColor('#153c35') if name in ['Section','Sub'] else colors.HexColor('#202c30')))
S['CodeCustom'].backColor=colors.HexColor('#f1f5f4'); S['CodeCustom'].spaceAfter=0
story=[]
def p(t,s='Body'):story.append(Paragraph(t,S[s]))
def h(t):p(t,'Sub')
def ch(t):
 if story:story.append(PageBreak())
 p(t,'Section')
def code(t):
 for line in t.splitlines():
  for x in textwrap.wrap(line,92,replace_whitespace=False,drop_whitespace=False) or [' ']:story.append(Preformatted(x,S['CodeCustom']))
def tab(head,rows,widths=None):
 t=Table([[Paragraph(escape(str(c)),S['Small']) for c in row] for row in [head]+rows],colWidths=widths or [499/len(head)]*len(head),repeatRows=1)
 t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor('#d8eae4')),('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,colors.HexColor('#f4f7f6')]),('VALIGN',(0,0),(-1,-1),'TOP'),('TOPPADDING',(0,0),(-1,-1),7),('BOTTOMPADDING',(0,0),(-1,-1),7)]));story.append(t);story.append(Spacer(1,10))
def read(f):return (R/f).read_text(encoding='utf-8-sig')
def data(f):return json.loads(read('output/k6/'+f))
def v(d,m,k):return d['metrics'][m]['values'][k]
def n(x):return f'{x:,.2f}'.replace(',','X').replace('.',',').replace('X','.')
b=data('before/integration-summary.json');c=data('cold-before/integration-summary.json');a=data('after/integration-summary.json');r=data('after-restart/integration-summary.json');l=data('after/load-summary.json');ol=data('before/load-summary.json')
class Doc(SimpleDocTemplate):
 def afterFlowable(self,f):
  if isinstance(f,Paragraph) and f.style.name=='Section' and f.getPlainText()[:1].isdigit():
   t=f.getPlainText();key='p'+str(self.page);self.canv.bookmarkPage(key);self.canv.addOutlineEntry(t,key,0);self.notify('TOCEntry',(0,t,self.page,key))
def foot(c,d):
 c.setFont('Helvetica',8);c.setFillColor(colors.HexColor('#4d6560'));c.drawString(48,26,'CONECTA+ | Dossie tecnico k6 | 17/11/2026');c.drawRightString(547,26,str(d.page))
p('CONECTA+','Section');story.append(Spacer(1,60));p('Testes com Grafana k6','Title');p('Dossiê completo: scripts, execução e evidências','Section');story.append(Spacer(1,24))
p('Documentação da suíte de autenticação e desempenho da API, com funcionamento dos scripts, critérios, resultados antes e depois da correção, regressão Java e reprodução do experimento.')
p('<b>Resultado registrado:</b> todos os critérios dos dois cenários k6 passaram na execução corrigida. O cenário integrado também passou após uma nova reinicialização.')
p('<b>Escopo:</b> cadastro, login e rejeição de cadastro duplicado. A aprovação não significa validação integral de todas as funcionalidades do Conecta+.')
p('Evidências de 17/11/2026. Este documento foi produzido pela leitura dos arquivos preservados; nenhuma nova rodada de carga foi executada para gerar este PDF.','Small')
ch('Sumário');toc=TableOfContents();toc.levelStyles=[ParagraphStyle(name='TOC',fontSize=10,leading=17,spaceBefore=5)];story.append(toc)
ch('1. Objetivo, escopo e conclusão')
p('O trabalho avaliou se o cadastro cria uma identidade autenticável, se o login retorna a mesma conta, se a duplicidade é recusada e se o login permanece correto sob uma rampa curta de carga.')
tab(['Cenário','Configuração','Critérios'],[['Integração','1 VU; 1 iteração; 3 requisições','100% dos checks; nenhum HTTP inesperado; p95 < 1.500 ms'],['Carga de login','Até 50 VUs; 70 s de estágios; pausa de 1 s','100% dos checks; erros < 1%; p95 de login < 1.500 ms']],[95,185,219])
p('O teste integrado corrigido teve 3/3 checks, p95 de 706,46 ms e zero erros inesperados. A carga teve 1.883 logins, zero falhas funcionais e p95 de 347,61 ms. A integração após reinicialização teve p95 de 1.154,15 ms e voltou a passar.')
h('O que não foi comprovado')
p('Esta suíte não testa a interface React ou Flutter, IA, SMTP, recuperação de senha, chat sob carga, TLS de produção, várias regiões de rede, milhares de contas distintas, capacidade máxima ou estabilidade por horas. Tampouco verifica assinatura JWT no próprio k6. Os testes Java complementam a regressão de autenticação.')
p('Os critérios permaneceram iguais antes e depois. A falha anterior foi preservada. O resultado é uma aprovação do experimento local, e não uma promessa de desempenho para qualquer infraestrutura ou tráfego.')
ch('2. Ambiente e arquitetura do experimento')
tab(['Item','Configuração registrada'],[['Ferramenta','Grafana k6 1.4.2 via Docker'],['API','Java 17; Spring Boot 3.5.5; Hibernate; BCrypt e JWT'],['Persistência','PostgreSQL 17.11; banco isolado conecta_flyway_copy'],['Antes da correção','Nova instância da API na porta 18083'],['Após correção','Nova instância na porta 18084; nova partida para confirmação'],['URL no container','http://host.docker.internal:18084/api'],['Recursos','Windows e Docker; CPU/RAM e isolamento de CPU não registrados']],[140,359])
p('Fluxo: k6 no container -> host.docker.internal -> API -> autenticação e PostgreSQL -> emissão de JWT -> JSON de resposta -> checks e métricas do k6.')
p('host.docker.internal aponta do container para o host. localhost dentro dele apontaria para o próprio container. Os scripts têm padrão de porta 18080; para a instância corrigida, BASE_URL foi ajustada para a porta 18084.')
p('O experimento usou o mesmo banco isolado e os mesmos critérios. Não houve aquecimento HTTP antes da integração em cada nova partida. Isso não implica banco vazio ou caches do sistema frios: JVM, conexões, sistema operacional e concorrência no host podem alterar os tempos.')
p('A instância adicional da porta 18084 foi encerrada ao fim. A API anterior na porta 18080 não foi substituída. Reproduzir agora requer iniciar novamente a versão pretendida em ambiente isolado.')
ch('3. Conceitos e métricas do k6')
tab(['Conceito','Aplicação na suíte'],[['VU','Usuário virtual que executa default. VUs também esperam; 50 VUs não implicam 50 chamadas simultâneas.'],['Iteração','Uma chamada de login na carga; três chamadas na integração.'],['Check','Condição funcional: status e conteúdo esperado. O limite checks rate==1 exige todos aprovados.'],['Threshold','Regra de aprovação de uma métrica; uma falha reprova a execução.'],['Trend','Distribuição de amostras numéricas, como login_latency.'],['Rate','Fração de amostras verdadeiras. login_errors recebe !valid.'],['Counter','Contador: login_requests soma 1 por passagem pelo fluxo.'],['Gauge','Valor observado ao longo do teste, como VUs.']],[95,404])
p('Média é o valor médio; mediana separa as amostras ordenadas; p95 é o percentil 95 calculado pelo k6; máximo é a maior amostra. P95 não garante um teto para todas as respostas. O limite p(95)&lt;1500 é estrito: igualdade reprova.')
p('http_req_duration corresponde a envio + espera + recebimento; não inclui toda a preparação de conexão. A pausa sleep(1) não entra na latência do login, mas aumenta o tempo de iteração. http_req_waiting não é uma medida isolada do banco ou de BCrypt.')
p('Checks, isoladamente, não são suficientes para reprovar o processo; nesta suíte o threshold checks rate==1 lhes dá esse efeito. Como login_errors e check usam o mesmo booleano, um login inválido já reprova checks, mesmo que a taxa de erro fique abaixo de 1%.')
ch('4. Script de carga: explicação de cada parte')
h('Imports, métricas e parâmetros')
p('http envia requisições. check registra verificações, sleep modela a pausa e fail interrompe o setup inválido. Trend, Rate e Counter criam login_latency, login_errors e login_requests. BASE_URL usa __ENV.BASE_URL ou o padrão na porta 18080. Content-Type é application/json e timeout por chamada é 10 segundos.')
h('setup: preparação única')
p('O e-mail k6-load inclui Date.now() e o domínio reservado example.invalid. Nome [TESTE K6], data de nascimento 1960-01-01 e cidade Aracaju/SE distinguem os dados de teste. O script cadastra uma conta. Status diferente de 200/201 chama fail. O retorno com e-mail e senha é entregue aos VUs; todos compartilham essa identidade.')
p('O cadastro entra nas métricas HTTP nativas, mas não em login_requests, login_errors ou login_latency. Logo 1.883 logins resultam em 1.884 requisições HTTP. O setup confere o status, não valida um contrato completo do perfil.')
h('default: uma iteração')
p('Envia POST /auth/login. Em try/catch tenta ler JSON; valid só é verdadeiro com status 200, token string maior que 20 caracteres e profile.email igual à conta criada. Resposta ilegível ou estrutura ausente deixa valid falso. O check usa valid, a Trend recebe r.timings.duration, a Rate recebe !valid e o Counter soma uma unidade. O VU espera um segundo antes de repetir.')
p('Token longo não comprova uma assinatura válida: este cenário não decodifica ou verifica JWT e não usa o token numa rota protegida. A identidade é comparada pelo e-mail retornado, não por id neste cenário.')
h('handleSummary: saída')
p('Serializa o resumo em /results/load-summary.json. O volume Docker mapeia /results para uma pasta do host. Não há entrada stdout no mapa retornado; portanto o log pode não exibir a tabela final usual. As métricas do relatório vêm do JSON, não de números digitados manualmente.')
ch('5. Estágios, duração e vazão')
tab(['Tempo acumulado','Duração','Alvo final','Ação'],[['0-10 s','10 s','10 VUs','Rampa inicial'],['10-25 s','15 s','25 VUs','Aumento'],['25-40 s','15 s','50 VUs','Aumento'],['40-60 s','20 s','50 VUs','Patamar'],['60-70 s','10 s','0 VUs','Redução']],[130,85,105,179])
p('Os estágios somam 70 segundos. Setup e término de iterações podem afetar o tempo total. O summary corrigido registra '+n(l['state']['testRunDurationMs']/1000)+' segundos. O patamar de 50 VUs dura 20 segundos; não se trata de 70 segundos com 50 usuários constantes.')
p('O modelo de execução é fechado: cada VU espera a resposta, verifica e dorme. Se a API responde mais devagar, a vazão diminui. Não há uma taxa fixa de chegadas configurada. A vazão observada foi '+n(v(l,'login_requests','rate'))+' logins por segundo; esse valor não representa o limite máximo da API.')
p('Uma única conta concentra as consultas e validações na mesma identidade. O teste não reproduz diferentes perfis, tamanhos de cadastro ou distribuição de acessos de uma população. Esse desenho é útil para um primeiro controle de desempenho do login, com limites de representatividade explícitos.')
p('Não foram gravadas séries temporais completas para reconstruir latência segundo a segundo. O summary contém agregados; não se pode atribuir o maior tempo a um estágio específico a partir dele.')
ch('6. Script integrado: sequência e validações')
tab(['Etapa','Chamada','Check'],[['Cadastro','POST /api/auth/register','200/201, profile.id e token presentes'],['Login','POST /api/auth/login','200, profile.id igual ao cadastro e token presente'],['Duplicidade','POST /api/auth/register, mesmo payload','409 exato']],[85,165,249])
p('vus:1 e iterations:1 executam uma única jornada. Um e-mail k6-e2e com Date.now() evita reutilizar a conta de uma execução usual anterior. Há três chamadas sequenciais; nenhuma delas é uma interação de interface web ou mobile.')
h('Tratamento do conflito esperado')
p('Somente a terceira chamada recebe responseCallback: http.expectedStatuses(409). Dessa forma o conflito planejado não entra como erro em http_req_failed. O check ainda exige 409, e os outros POSTs não passam a aceitar indiscriminadamente qualquer status.')
h('Latência integrada')
p('O p95 de http_req_duration mistura as três operações, não representa exclusivamente o cadastro nem o tempo total da jornada. Com apenas três amostras, é sensível a uma única resposta lenta e insuficiente para inferir um percentil estável da população. O tempo da jornada deve ser examinado em iteration_duration, não confundido com p95 HTTP.')
h('Limitações do código atual')
p('A obtenção inicial do id usa try/catch; algumas verificações seguintes chamam r.json() sem proteção. Uma resposta não JSON pode interromper a iteração em vez de produzir um diagnóstico detalhado. Date.now() não garante unicidade entre execuções concorrentes no mesmo milissegundo. Não há teardown que exclua a conta. Essas limitações foram identificadas pela leitura; não se afirma que foram corrigidas.')
ch('7. Critérios e interpretação da aprovação')
tab(['Cenário','Métrica','Limite','Resultado'],[['Carga','login_latency','p(95)<1500',n(v(l,'login_latency','p(95)'))+' ms'],['Carga','login_errors','rate<0.01','0%'],['Carga','checks','rate==1','100%'],['Integração','http_req_duration','p(95)<1500',n(v(a,'http_req_duration','p(95)'))+' ms'],['Integração','http_req_failed','rate==0','0%'],['Integração','checks','rate==1','100%']],[70,150,115,164])
p('No JSON, cada expressão fica em metrics.[métrica].thresholds e tem ok:true ou ok:false. Todos os limites finais estão true. Os valores impressos são arredondados; o k6 compara os valores completos.')
h('Por que fails pode não significar erro HTTP')
p('Rate conta amostras verdadeiras e falsas. Em http_req_failed, rate:0, passes:0 e fails:1884 significam que 1.884 amostras da condição de falha foram falsas. Não são 1.884 requisições quebradas. Em checks, passes e fails correspondem a verificações aprovadas e reprovadas. Sempre interprete o significado da métrica.')
code('metrics.login_latency.values["p(95)"]\nmetrics.login_latency.thresholds["p(95)<1500"].ok\nmetrics.checks.values.passes\nmetrics.checks.values.fails\nmetrics.http_req_failed.values.rate')
p('Os limites são critérios do experimento, não um SLO de produção demonstrado. Nenhuma falha observada não prova risco futuro zero. Código de saída 0 significa sucesso; 99 identifica threshold reprovado; outros erros também precisam ser investigados.')
ch('8. Resultados antes e depois')
rows=[]
for name,d in [('Original',b),('Nova partida anterior',c),('Corrigido',a),('Corrigido reiniciado',r)]:
 ok=all(t['ok'] for m in d['metrics'].values() for t in m.get('thresholds',{}).values());rows.append([name,n(v(d,'http_req_duration','avg')),n(v(d,'http_req_duration','p(95)')),n(v(d,'http_req_duration','max')),'PASSOU' if ok else 'FALHOU'])
tab(['Integração (3 HTTP)','Média ms','P95 ms','Máximo ms','Status'],rows,[165,83,83,84,84])
p('A reprovação original foi reproduzida com uma nova instância antes da correção. Depois, o fluxo integrado passou em uma partida nova e em outra reinicialização. Os critérios não foram afrouxados para obter esse resultado.')
tab(['Carga de login','Anterior','Corrigida'],[[label,n(v(ol,'login_latency',key)),n(v(l,'login_latency',key))] for label,key in [('Média ms','avg'),('Mediana ms','med'),('P95 ms','p(95)'),('P99 ms','p(99)'),('Máximo ms','max')]]+[['Logins',str(int(v(ol,'login_requests','count'))),str(int(v(l,'login_requests','count')))],['Erros funcionais','0%','0%']],[200,149,150])
p('O p95 de carga aumentou na execução corrigida, mas permaneceu abaixo do limite. Portanto não se afirma que todas as medidas melhoraram. A correção tratou a reprovação da integração em partida nova. As comparações não isolam efeitos de JVM, sistema operacional e atividade concorrente.')
ch('9. O que mudou no código da API')
tab(['Mudança','Funcionamento','Preservação'],[['Chave reutilizada','Derivação da chave no construtor do serviço','Assinatura continua usando a chave configurada'],['Parser reutilizado','JwtParser construído uma vez com verifyWith(key)','Verificação criptográfica continua ativa'],['Autoteste de partida','Assina e interpreta um token interno startup-self-test','Não é retornado, persistido nem associado a conta'],['Emissão com versão carregada','AuthService chama create(id, sessionVersion)','Evita consulta redundante só na emissão']],[115,205,179])
p('A validação de sessão ainda busca a conta e compara o claim sv com a versão atual. A troca de senha invalida tokens anteriores. BCrypt não foi reduzido ou removido para melhorar artificialmente o resultado.')
p('A interpretação é que inicializar e reutilizar componentes retira trabalho do caminho das primeiras requisições. O teste mostra aprovação após essas mudanças; não quantifica separadamente o ganho de cada alteração, pois não foi feito um experimento de ablação ou perfilamento.')
h('Trecho de AuthService')
code('private AuthResponse response(UserAccount user) {\n    return new AuthResponse(\n        jwtService.create(user.getId(), user.getSessionVersion()),\n        ApiMapper.profile(user));\n}')
p('O serviço JWT e os testes de regressão estão integralmente listados nos anexos. Isso documenta a correção relacionada à suíte, não uma auditoria completa de segurança criptográfica.')
ch('10. Regressão Java e confirmação da correção')
rows=[]
for f in sorted((R/'backend/build/test-results/test').glob('TEST-*.xml')):
 e=ET.parse(f).getroot();rows.append([e.attrib['name'].split('.')[-1],e.attrib['tests'],e.attrib.get('failures','0'),e.attrib.get('errors','0')])
tab(['Classe','Testes','Falhas','Erros'],rows,[280,73,73,73])
p('Os relatórios XML disponíveis totalizam 18 testes aprovados. O registro da correção informa execução de gradlew.bat test bootJar. Esta documentação não executou novamente o build.')
h('JwtServiceTest: primeiro caso')
p('Cria serviço e conta com repositório mockado. Emite token usando a versão da conta já carregada e verifica ausência de interação com repositório. Depois valida o token, altera a senha, exige rejeição do token antigo e confirma aceitação de um novo token com a nova versão.')
h('JwtServiceTest: segundo caso')
p('Cria serviços com chaves diferentes e exige JwtException quando um tenta interpretar o token assinado pelo outro. Isso protege contra uma regressão óbvia de validação de assinatura.')
h('Como se relaciona ao k6')
p('JUnit verifica comportamentos direcionados e usa mocks nesses casos. O k6 verifica respostas reais da API com PostgreSQL. São camadas complementares: teste unitário aprovado não prova latência; carga aprovada não prova toda a segurança do serviço.')
ch('11. Reprodução: preparação e execução')
p('Use somente ambiente de testes autorizado e isolado: a suíte cria contas e não as remove. Pré-requisitos: Docker ativo, API da versão escolhida conectada ao banco e pasta de resultados gravável. A porta abaixo precisa estar atendendo antes de executar.')
code('Set-Location C:\\Users\\cc005\\conecta-plus\n# Se precisar reconstruir a versao:\nPush-Location backend\n.\\gradlew.bat test bootJar\nif ($LASTEXITCODE -ne 0) { throw "Build ou testes falharam" }\nPop-Location')
p('A inicialização da API depende das variáveis DB_URL, DB_USERNAME, DB_PASSWORD e JWT_SECRET e das migrações compatíveis. Nenhum segredo real é incluído aqui. Para repetir uma partida nova, aguarde a mensagem de inicialização no log sem fazer HTTP de aquecimento, rode primeiro a integração e depois a carga. Reinicie somente a instância do experimento para a confirmação.')
code('$runId = Get-Date -Format "yyyyMMdd-HHmmss"\n$outDir = Join-Path $PWD "output/k6/run-$runId"\nNew-Item -ItemType Directory -Path $outDir | Out-Null\n$scriptDir = Join-Path $PWD "tests/k6"\n$api = "http://host.docker.internal:18084/api"\ndocker run --rm -e "BASE_URL=$api" `\n  -v "${scriptDir}:/scripts:ro" -v "${outDir}:/results" `\n  grafana/k6:1.4.2 run /scripts/teste_integracao.js\n$integrationExit = $LASTEXITCODE\ndocker run --rm -e "BASE_URL=$api" `\n  -v "${scriptDir}:/scripts:ro" -v "${outDir}:/results" `\n  grafana/k6:1.4.2 run /scripts/load_test.js\n$loadExit = $LASTEXITCODE\n"Integracao=$integrationExit; Carga=$loadExit"\nif ($integrationExit -ne 0 -or $loadExit -ne 0) {\n  throw "Suite nao aprovada; confira logs e summaries"\n}')
p('Roteiro de reprodução, não transcrição literal do terminal histórico. O volume de scripts é somente leitura; /results recebe summaries. Cada rodada ganha uma pasta para evitar sobrescrever evidências. Não use --no-thresholds para declarar aprovação. Os comandos não iniciam serviços, removem dados ou encerram processos.')
ch('12. Diagnóstico, dados e limitações')
tab(['Sintoma','Verificação'],[['Conexão recusada','API pronta, porta correta, BASE_URL com /api e acesso do container ao host.'],['Setup falha','Status do cadastro, disponibilidade do banco e validações de dados.'],['401 no login','Conta gerada, senha de teste e versão correta da API.'],['Duplicidade sem 409','Tratamento de conflito e unicidade do e-mail.'],['Check falha com HTTP 200','JSON, token e identidade retornada.'],['Latência reprovada','Partida fria/aquecida, recursos do host, SQL, BCrypt e JWT; medir sem relaxar limite.'],['Sem summary','Volume /results, permissão e erros de execução.'],['Sem tabela no terminal','handleSummary escreve arquivo; ler o JSON.']],[155,344])
p('Não há séries de CPU, memória, pool de conexões ou tracing distribuído nestes artefatos. Não é possível demonstrar ausência de locks, vazamentos ou gargalos específicos a partir de médias e percentis agregados. HTTP local também não valida TLS em produção.')
h('Credenciais de teste nos resumos')
p('O summary de carga inclui setup_data com o e-mail e a senha exclusiva de teste. Tokens não aparecem nessa estrutura, mas o arquivo não é totalmente livre de credenciais. O pacote complementar contém cópias saneadas sem setup_data; os originais preservados têm hashes distintos dessas cópias. Não reutilize a senha de teste para pessoas ou produção.')
p('As contas permanecem no banco. Uma limpeza futura precisa identificar apenas dados do experimento em base isolada. Date.now() pode colidir entre execuções concorrentes, e o script integrado precisa de tratamento JSON mais defensivo para diagnosticar respostas inesperadas.')
ch('13. Melhorias futuras, não executadas')
tab(['Proposta','Objetivo','Nova evidência necessária'],[['Tags por operação','Separar latência de cadastro/login/duplicidade','Percentis por endpoint com amostra suficiente'],['Muitas contas','Representar distribuição de identidades','Conjunto de dados controlado e resultados comparáveis'],['Rodadas mais longas','Avaliar estabilidade e variação','Séries de recursos e repetição de experimentos'],['Taxa de chegada','Controlar demanda independente da latência','Taxa-alvo, saturação e iterações descartadas'],['Rotas protegidas','Exercitar token em uso real','Aceitação autorizada e recusa de terceiros'],['Chat, busca e conexões','Ampliar cobertura funcional sob carga','Scripts e limites próprios'],['CI','Reprodução por versão','Build, script, saída e resultados arquivados'],['JSON defensivo','Melhorar diagnóstico de erros','Checks completos sem exceções acidentais']],[115,190,194])
p('Estas propostas não foram realizadas nesta documentação. Uma meta futura de capacidade deve fixar hardware, mistura de operações, tamanho da base, concorrência ou chegadas, duração, aquecimento e objetivos de serviço. Aprovar um cenário mais amplo exige novas evidências.')
ch('14. Rastreabilidade dos arquivos')
paths=['tests/k6/load_test.js','tests/k6/teste_integracao.js','docs/correcao-k6.md','output/k6/before/integration-summary.json','output/k6/before/load-summary.json','output/k6/cold-before/integration-summary.json','output/k6/after/integration-summary.json','output/k6/after/load-summary.json','output/k6/after-restart/integration-summary.json']
for f in paths:
 p(escape(f),'Small');p('SHA-256: '+hashlib.sha256((R/f).read_bytes()).hexdigest(),'Small')
p('Hashes calculados durante a geração deste documento identificam o conteúdo consultado; não são assinatura digital ou prova independente de data. Caminhos relativos têm como raiz C:/Users/cc005/conecta-plus.','Small')
h('Build registrado na correção');code(json.loads(read('output/k6/after/build-hash.json'))['Hash'])
p('Os logs ficam junto dos summaries. O JAR anterior foi preservado em output/k6/before/backend.jar. Não se afirma que qualquer JAR presente hoje corresponde ao hash histórico sem compará-lo novamente. Logs de inicialização não foram reproduzidos integralmente para evitar exposição de configuração sensível.','Small')
for title,path in [('15. Anexo A - script de carga completo','tests/k6/load_test.js'),('16. Anexo B - script integrado completo','tests/k6/teste_integracao.js'),('17. Anexo C - serviço JWT completo','backend/src/main/java/br/com/conectaplus/api/security/JwtService.java'),('18. Anexo D - testes de regressão JWT','backend/src/test/java/br/com/conectaplus/api/security/JwtServiceTest.java')]:
 ch(title);p('Fonte: '+path+'. Listagem integral do arquivo consultado. Linhas longas têm quebra visual; use o arquivo original para executar. Literais de senha/chave de testes são fixtures, não segredos de produção.','Small');code(read(path))
ch('19. Anexo E - métricas finais completas')
p('Valores numéricos dos summaries finais, arredondados para duas casas. Tempos em ms; contadores, bytes, taxas e gauges seguem a métrica. setup_data foi omitido. Esta tabela não é uma série temporal.','Small')
for label,d in [('Integração corrigida',a),('Carga corrigida',l),('Integração após reinicialização',r)]:
 h(label);rows=[]
 for metric,m in sorted(d['metrics'].items()):
  values='; '.join(k+'='+n(x) for k,x in m['values'].items());limits='; '.join(k+': '+('PASSOU' if z['ok'] else 'FALHOU') for k,z in m.get('thresholds',{}).items());rows.append([metric,m['type'],values,limits or 'Sem limite próprio'])
 tab(['Métrica','Tipo','Valores','Threshold'],rows,[135,43,226,95])
ch('20. Referências e uso do material')
p('Fontes primárias: scripts tests/k6/*.js, README da suíte, docs/correcao-k6.md, summaries e logs em output/k6, fontes Java e relatórios XML de backend/build/test-results/test. A aprovação foi calculada a partir dos registros de threshold, com números extraídos dos JSONs.')
h('Documentação oficial Grafana')
for name,url in [('Thresholds','https://grafana.com/docs/k6/latest/using-k6/thresholds/'),('Checks','https://grafana.com/docs/k6/latest/using-k6/checks/'),('Métricas nativas','https://grafana.com/docs/k6/latest/using-k6/metrics/reference/'),('Resumo customizado','https://grafana.com/docs/k6/latest/results-output/end-of-test/custom-summary/'),('Opções','https://grafana.com/docs/k6/latest/using-k6/k6-options/reference/'),('Código de reprovação','https://grafana.com/docs/learning-paths/establish-k6-baseline/validate-thresholds/')]:
 p('<b>'+name+'</b><br/><link href="'+url+'">'+url+'</link>','Small')
p('Ferramenta executada: k6 1.4.2. Documentação online consultada em 17/11/2026; páginas latest podem evoluir. Os scripts e os resultados preservados definem o experimento efetivamente realizado.','Small')
h('Para apresentação e reprodução')
p('Apresente o cenário, seus limites e amostras antes dos números. Mostre a falha anterior, explique a correção e compare os thresholds. Para reproduzir, mantenha versão, dados, carga e ambiente identificados; registre nova rodada sem substituir a evidência histórica. Não apresente aprovação desta suíte como certificação integral do produto.')
out=O/'Dossie-Completo-k6-Conecta-Plus.pdf';Doc(str(out),pagesize=A4,leftMargin=48,rightMargin=48,topMargin=48,bottomMargin=53,title='Conecta+ - Dossiê completo k6',author='Conecta+').multiBuild(story,onFirstPage=foot,onLaterPages=foot)
preview=R/'tmp/pdfs/k6-completo';preview.mkdir(parents=True,exist_ok=True);pdf=pdfium.PdfDocument(str(out));thumbs=[]
for i,page in enumerate(pdf):
 thumbs.append(page.render(scale=.45).to_pil().convert('RGB'))
 if i in [0,7,14,len(pdf)-1]:page.render(scale=1.4).to_pil().save(preview/f'page-{i+1}.png')
for start in range(0,len(thumbs),12):
 canvas=Image.new('RGB',(1120,1215),'#cbd2d0');draw=ImageDraw.Draw(canvas)
 for j,im in enumerate(thumbs[start:start+12]):
  x=(j%4)*280;y=(j//4)*405;canvas.paste(im,(x,y+18));draw.text((x+5,y+2),str(start+j+1),fill='black')
 canvas.save(preview/f'montage-{start//12+1}.png')
with zipfile.ZipFile(O/'Scripts-e-Evidencias-k6-Conecta-Plus.zip','w',zipfile.ZIP_DEFLATED) as z:
 for f in ['tests/k6/load_test.js','tests/k6/teste_integracao.js','tests/k6/README.md','docs/correcao-k6.md','backend/src/main/java/br/com/conectaplus/api/security/JwtService.java','backend/src/test/java/br/com/conectaplus/api/security/JwtServiceTest.java']:z.write(R/f,f)
 for f in paths:
  if f.endswith('summary.json'):
   obj=json.loads(read(f));obj.pop('setup_data',None);z.writestr(f,json.dumps(obj,ensure_ascii=False,indent=2))
 z.writestr('LEIA-ME.txt','Scripts originais. Summaries sao copias saneadas sem setup_data. Hashes no PDF referem-se aos originais. Sem credenciais reais, banco ou JAR. Consulte o PDF para reproducao e limites.\n')
print('PDF:',out,'PAGES:',len(pdf));print('PREVIEWS:',preview)
