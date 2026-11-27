import json
from pathlib import Path
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,Table,TableStyle
from reportlab.lib.styles import getSampleStyleSheet,ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
import pypdfium2 as pdfium
root=Path(__file__).resolve().parents[1]
load=json.loads((root/'output/k6/load-summary.json').read_text())
e2e=json.loads((root/'output/k6/integration-summary.json').read_text())
def values(d,k):return d['metrics'][k]['values']
def number(x,d=2):return f'{x:,.{d}f}'.replace(',','X').replace('.',',').replace('X','.')
def passed(d):return all(t['ok'] for m in d['metrics'].values() for t in m.get('thresholds',{}).values())
styles=getSampleStyleSheet()
styles.add(ParagraphStyle(name='TitleCustom',fontName='Helvetica-Bold',fontSize=17,leading=21,spaceAfter=14,textColor=colors.HexColor('#07594b')))
styles.add(ParagraphStyle(name='BodyCustom',fontName='Helvetica',fontSize=9.5,leading=13,spaceAfter=8))
styles.add(ParagraphStyle(name='HeadingCustom',fontName='Helvetica-Bold',fontSize=11,leading=14,spaceBefore=9,spaceAfter=7))
styles.add(ParagraphStyle(name='CellCustom',fontName='Helvetica',fontSize=7.4,leading=10,alignment=TA_CENTER))
styles.add(ParagraphStyle(name='CellHead',parent=styles['CellCustom'],fontName='Helvetica-Bold',textColor=colors.white))
styles.add(ParagraphStyle(name='SmallCustom',fontSize=8,leading=11,spaceAfter=7))
story=[]
def p(text,style='BodyCustom'):story.append(Paragraph(text,styles[style]))
p('Documentação da Suíte de Testes<br/>Conecta+ API','TitleCustom')
p('Relatório de execução | 17/11/2026 | Ambiente local isolado','SmallCustom')
p('Testes de desempenho e autenticação executados com <b>Grafana k6 1.4.2</b> na API Java/Spring Boot 3.5.5, com Hibernate e PostgreSQL 17.11. Estrutura inspirada no modelo fornecido; todos os números abaixo vêm desta execução.')
p('Estrutura de scripts','HeadingCustom')
p('<b>load_test.js:</b> carga progressiva de login (POST /api/auth/login), até 50 usuários virtuais, durante 70 segundos, com pausa de 1 segundo por iteração.<br/><b>teste_integracao.js:</b> cadastro &gt; login da mesma conta &gt; rejeição de cadastro duplicado; 1 usuário virtual e 1 iteração.')
p('Resultados consolidados de desempenho','HeadingCustom')
head=['CENÁRIO','VUs<br/>MÁX.','REQUISIÇÕES','ERROS','MÉDIA','P95','STATUS']
rows=[[Paragraph(x,styles['CellHead']) for x in head]]
for name,d,lat,req,err,vu in [('Carga de login',load,'login_latency','login_requests','login_errors',50),('Cadastro / login / duplicidade',e2e,'http_req_duration','http_reqs','http_req_failed',1)]:
 row=[name,str(vu),number(values(d,req)['count'],0),number(values(d,err)['rate']*100)+'%',number(values(d,lat)['avg'])+' ms',number(values(d,lat)['p(95)'])+' ms','APROVADO' if passed(d) else 'REPROVADO']
 rows.append([Paragraph(x,styles['CellCustom']) for x in row])
t=Table(rows,colWidths=[113,36,67,46,66,66,66],repeatRows=1)
t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor('#07594b')),('GRID',(0,1),(-1,-1),.5,colors.HexColor('#cbd6d2')),('VALIGN',(0,0),(-1,-1),'MIDDLE'),('TOPPADDING',(0,0),(-1,-1),10),('BOTTOMPADDING',(0,0),(-1,-1),10),('BACKGROUND',(0,1),(-1,-1),colors.HexColor('#f7f8f5'))]))
story.append(t);story.append(Spacer(1,8))
p('Critérios definidos antes dos testes: p95 &lt; 1.500 ms; erros de login &lt; 1%; 100% dos checks aprovados. No cenário integrado, a taxa de erro deve ser zero. O HTTP 409 do cadastro duplicado é esperado e não conta como falha.','SmallCustom')
p('Destaques de arquitetura e engenharia','HeadingCustom')
l=values(load,'login_latency'); c=values(load,'checks'); e=values(e2e,'checks')
p(f'<b>Autenticação sob carga:</b> {int(c["passes"])} checks aprovados e {int(c["fails"])} reprovados. Latência média de {number(l["avg"])} ms, p95 de {number(l["p(95)"])} ms e pico de {number(l["max"])} ms. Vazão de login de {number(values(load,"login_requests")["rate"])} requisições/s no intervalo medido pelo k6.')
p(f'<b>Integridade funcional:</b> {int(e["passes"])} de {int(e["passes"]+e["fails"])} checks aprovados no fluxo integrado. Foram conferidos o token emitido, a identidade da conta no login e a rejeição de duplicidade. O p95 de {number(values(e2e,"http_req_duration")["p(95)"])} ms ultrapassou o limite de 1.500 ms; portanto, o cenário foi reprovado em desempenho, apesar do sucesso funcional.')
p(f'<b>Contabilização:</b> o teste de carga teve {int(values(load,"http_reqs")["count"])} requisições HTTP no total, incluindo uma de cadastro no setup. A tabela mostra somente as {int(values(load,"login_requests")["count"])} requisições de login. A integração teve exatamente três requisições.')
p('Como executar a suíte','HeadingCustom')
p('Com a API isolada na porta 18080, executar os comandos Docker do arquivo <b>tests/k6/README.md</b>, na raiz do projeto. A imagem utilizada foi <b>grafana/k6:1.4.2</b>. Os scripts e os resumos JSON estão disponíveis para reprodução. Código de saída 99 indica reprovação em algum critério.','BodyCustom')
p('<b>Limites da evidência:</b> teste local, sem isolamento de CPU ou aquecimento dedicado. Três amostras não caracterizam estatisticamente o p95 do fluxo integrado. Esta execução não comprova capacidade de produção, ausência de locks, resistência a falhas de infraestrutura, IA, SMTP ou funcionamento visual de React/Flutter.','SmallCustom')
p('Fontes: output/k6/load-summary.json e integration-summary.json; logs correspondentes. Referência metodológica: grafana.com/docs/k6/latest/using-k6/thresholds/.','SmallCustom')
out=root/'output/pdf/Relatorio-de-Testes-k6-Conecta-Plus.pdf'
def footer(canvas,doc):
 canvas.setFont('Helvetica',8);canvas.setFillColor(colors.HexColor('#61706b'));canvas.drawString(38,22,'Conecta+ | Evidências reais de teste | 17/11/2026');canvas.drawRightString(A4[0]-38,22,str(doc.page))
SimpleDocTemplate(str(out),pagesize=A4,rightMargin=38,leftMargin=38,topMargin=30,bottomMargin=36).build(story,onFirstPage=footer,onLaterPages=footer)
d=pdfium.PdfDocument(str(out))
for i,page in enumerate(d):page.render(scale=1.3).to_pil().save(str(root/f'output/pdf/relatorio-pagina-{i+1}.png'))
print('PDF:',out,'pages:',len(d))
