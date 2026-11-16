// Conecta+ End-to-End Platform Integration Verification
// Simulates two realistic Sergipe 50+ users interacting across Web & Mobile:
// - User 1: Maria Web (Aracaju, 56y, teaches sewing & cooking, needs smartphone/IT assistance)
// - User 2: João Mobile (Aracaju, 62y, teaches basic IT & smartphone maintenance, wants to learn sewing)

const BASE_URL = 'http://localhost:8080/api';

async function req(method, path, data = null, token = null) {
  const headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  if (token) headers['Authorization'] = `Bearer ${token}`;

  const opts = { method, headers };
  if (data) opts.body = JSON.stringify(data);

  try {
    const res = await fetch(`${BASE_URL}${path}`, opts);
    const text = await res.text();
    let json = {};
    try {
      json = text ? JSON.parse(text) : {};
    } catch {
      json = { error: text };
    }
    return { status: res.status, data: json };
  } catch (err) {
    return { status: 0, data: { error: err.message } };
  }
}

async function run() {
  console.log('='.repeat(65));
  console.log('  CONECTA+ E2E INTEGRATION & ARCHITECTURE VERIFICATION TEST');
  console.log('='.repeat(65));

  const timestamp = Date.now();
  const emailMaria = `maria_web_${timestamp}@conecta.se.gov.br`;
  const emailJoao = `joao_mobile_${timestamp}@conecta.se.gov.br`;

  // Step 1: Register Maria (Web User - 56y, Aracaju)
  console.log('\n[1/9] Cadastrando Maria (Web - 56 anos, Aracaju)...');
  const r1 = await req('POST', '/auth/register', {
    email: emailMaria,
    password: 'senha-segura-maria-50',
    fullName: 'Maria Silva Resende',
    birthDate: '1968-05-14',
    city: 'Aracaju',
    state: 'SE',
  });
  if (r1.status !== 200 && r1.status !== 201) throw new Error(`Falha no cadastro da Maria: ${r1.status} ${JSON.stringify(r1.data)}`);
  const tokenMaria = r1.data.token;
  const userMaria = r1.data.user || r1.data.profile;
  const idMaria = userMaria.id || userMaria.userId;
  console.log(` -> Sucesso! Maria cadastrada com ID: ${idMaria}`);

  // Step 2: Register João (Mobile User - 62y, Aracaju)
  console.log('\n[2/9] Cadastrando João (Mobile - 62 anos, Aracaju)...');
  const r2 = await req('POST', '/auth/register', {
    email: emailJoao,
    password: 'senha-segura-joao-50',
    fullName: 'João Santos Oliveira',
    birthDate: '1962-09-20',
    city: 'Aracaju',
    state: 'SE',
  });
  if (r2.status !== 200 && r2.status !== 201) throw new Error(`Falha no cadastro do João: ${r2.status} ${JSON.stringify(r2.data)}`);
  const tokenJoao = r2.data.token;
  const userJoao = r2.data.user || r2.data.profile;
  const idJoao = userJoao.id || userJoao.userId;
  console.log(` -> Sucesso! João cadastrado com ID: ${idJoao}`);

  // Step 3: Configure Profiles with complementary skills and needs
  console.log('\n[3/9] Atualizando perfis com saberes e necessidades complementares...');
  const rProfileMaria = await req('PUT', '/profile', {
    fullName: 'Maria Silva Resende',
    city: 'Aracaju',
    state: 'SE',
    bio: 'Aposentada, costureira há 30 anos e apaixonada por culinária sergipana.',
    connectionGoal: 'BOTH',
    skillsOffered: ['Costura e reparos em roupas', 'Culinária sergipana', 'Bolo de macaxeira'],
    needs: ['Aprender a usar smartphone', 'Aplicativos de banco', 'Informática básica'],
    interests: ['Costura', 'Culinária', 'Informática'],
  }, tokenMaria);
  if (rProfileMaria.status !== 200) throw new Error(`Erro ao salvar perfil Maria: ${rProfileMaria.status}`);

  const rProfileJoao = await req('PUT', '/profile', {
    fullName: 'João Santos Oliveira',
    city: 'Aracaju',
    state: 'SE',
    bio: 'Técnico aposentado, tenho paciência para ensinar informática e smartphones.',
    connectionGoal: 'BOTH',
    skillsOffered: ['Informática básica', 'Uso seguro de smartphone', 'Ajuste de aplicativos'],
    needs: ['Ajustar roupas e costura', 'Pequenos reparos em camisas'],
    interests: ['Informática', 'Costura', 'Artesanato'],
  }, tokenJoao);
  if (rProfileJoao.status !== 200) throw new Error(`Erro ao salvar perfil João: ${rProfileJoao.status}`);
  console.log(' -> Perfis e saberes persistidos no banco de dados com sucesso!');

  // Step 4: Verify AI Matching Engine
  console.log('\n[4/9] Consultando motor de Inteligência Artificial para Maria...');
  const rMatches = await req('GET', '/matches', null, tokenMaria);
  if (rMatches.status !== 200) throw new Error(`Erro ao consultar matches: ${rMatches.status}`);
  
  const matches = Array.isArray(rMatches.data) ? rMatches.data : [];
  const joaoMatch = matches.find(m => String(m.userId || m.id) === String(idJoao));
  if (!joaoMatch) throw new Error(`A IA não recomendou João para Maria! Retornou: ${JSON.stringify(matches)}`);

  const score = joaoMatch.compatibility;
  const explanation = joaoMatch.explanation;
  console.log(` -> IA encontrou João com ${score}% de compatibilidade!`);
  console.log(` -> Justificativa gerada pela IA: "${explanation}"`);
  if (score < 70) throw new Error(`Score de compatibilidade menor que 70%: ${score}%`);
  if (!explanation || explanation.length < 10) throw new Error('Explicação de IA vazia ou insuficiente');

  // Step 5: Send Connection Request from Maria (Web) to João (Mobile)
  console.log('\n[5/9] Maria envia solicitação de conexão para João com mensagem personalizada...');
  const rConnect = await req('POST', '/connections', {
    recipientId: String(idJoao),
    message: 'Olá Sr. João! Gostaria muito de aprender a usar o celular com sua ajuda.',
  }, tokenMaria);
  if (rConnect.status !== 200 && rConnect.status !== 201) throw new Error(`Falha ao enviar conexão: ${rConnect.status} ${JSON.stringify(rConnect.data)}`);
  const connectionId = rConnect.data.id;
  console.log(` -> Solicitação criada com ID: ${connectionId}`);

  // Step 6: João checks incoming requests on Mobile and Accepts
  console.log('\n[6/9] João recebe notificação e aceita a conexão...');
  const rJoaoConns = await req('GET', '/connections', null, tokenJoao);
  if (rJoaoConns.status !== 200) throw new Error('Erro ao listar conexões de João');
  const receivedReq = rJoaoConns.data.find(c => String(c.id) === String(connectionId));
  if (!receivedReq) throw new Error('João não encontrou o pedido de Maria!');
  if (!receivedReq.incoming) throw new Error('Campo incoming incorreto para o destinatário');

  const rAccept = await req('PATCH', `/connections/${connectionId}`, { status: 'ACCEPTED' }, tokenJoao);
  if (rAccept.status !== 200) throw new Error(`Erro ao aceitar conexão: ${rAccept.status}`);
  console.log(' -> Conexão aceita com sucesso!');

  // Step 7: Chat exchange between João (Mobile) and Maria (Web)
  console.log('\n[7/9] Testando troca de mensagens no chat privado...');
  const rMsg1 = await req('POST', `/connections/${connectionId}/messages`, {
    content: 'Olá Dona Maria! Será um grande prazer poder ajudar com o celular. Quando a senhora pode?'
  }, tokenJoao);
  if (rMsg1.status !== 200 && rMsg1.status !== 201) throw new Error(`Falha ao enviar mensagem de João: ${rMsg1.status}`);

  const rMessagesMaria = await req('GET', `/connections/${connectionId}/messages`, null, tokenMaria);
  if (rMessagesMaria.status !== 200 || rMessagesMaria.data.length < 1) throw new Error('Maria não recebeu a mensagem de João');
  console.log(` -> Maria recebeu no Web: "${rMessagesMaria.data[0].content}"`);

  const rMsg2 = await req('POST', `/connections/${connectionId}/messages`, {
    content: 'Que maravilha, Sr. João! Podemos começar amanhã pela manhã!'
  }, tokenMaria);
  if (rMsg2.status !== 200 && rMsg2.status !== 201) throw new Error(`Falha ao enviar mensagem de Maria: ${rMsg2.status}`);
  console.log(' -> Mensagem de resposta enviada e confirmada.');

  // Step 8: Connection Review & Rating
  console.log('\n[8/9] Registrando avaliação da conexão (feedback comunitário)...');
  const rReview = await req('POST', '/reviews', {
    connectionId: String(connectionId),
    rating: 5,
    comment: 'Excelente paciência para ensinar, aprendi muito!',
  }, tokenMaria);
  if (rReview.status !== 200 && rReview.status !== 201) throw new Error(`Erro ao registrar review: ${rReview.status}`);
  console.log(' -> Avaliação de 5 estrelas registrada com sucesso!');

  // Step 9: Settings, Accessibility & Safety Moderation
  console.log('\n[9/9] Testando configurações de acessibilidade, privacidade e segurança...');
  const rSettings = await req('PUT', '/settings', {
    showInExplore: true,
    receiveAiRecommendations: true,
    highContrast: false,
    fontSizeScale: 1.25,
  }, tokenMaria);
  if (rSettings.status !== 200 || rSettings.data.fontSizeScale !== 1.25) throw new Error('Falha ao persistir configurações de acessibilidade');
  console.log(' -> Configurações de acessibilidade persistidas (Escala de fonte: 125%).');

  const rReport = await req('POST', '/moderation/report', {
    reportedUserId: String(idJoao),
    reason: 'Perfil de teste para validação de moderação',
    details: 'Verificação automatizada do sistema de denúncias',
  }, tokenMaria);
  if (rReport.status !== 200 && rReport.status !== 201) throw new Error(`Erro ao enviar denúncia: ${rReport.status}`);
  console.log(' -> Denúncia para moderação registrada com sucesso.');

  const rBlock = await req('POST', '/moderation/block', { targetUserId: String(idJoao) }, tokenMaria);
  if (rBlock.status !== 200 && rBlock.status !== 201) throw new Error(`Erro ao bloquear usuário: ${rBlock.status}`);
  console.log(' -> Bloqueio de segurança registrado com sucesso.');

  const rBlockedList = await req('GET', '/moderation/blocked', null, tokenMaria);
  const isBlocked = rBlockedList.data.some(b => String(b.blockedUserId || b.id) === String(idJoao));
  if (!isBlocked) throw new Error('João não está presente na lista de bloqueados');
  console.log(' -> Usuário verificado na lista de bloqueados.');

  const rUnblock = await req('DELETE', `/moderation/block/${idJoao}`, null, tokenMaria);
  if (rUnblock.status !== 204 && rUnblock.status !== 200) throw new Error('Erro ao desbloquear usuário');
  console.log(' -> Usuário desbloqueado com sucesso.');

  // Step 10: Interaction History & Reviews Verification
  console.log('\n[10/11] Validando histórico unificado de interações e avaliações recebidas...');
  const rHistory = await req('GET', '/connections/history', null, tokenMaria);
  if (rHistory.status !== 200 || !Array.isArray(rHistory.data)) throw new Error('Falha ao obter histórico de interações');
  console.log(` -> Histórico obtido com ${rHistory.data.length} registros cronológicos.`);

  const rMyReviews = await req('GET', '/reviews/my', null, tokenJoao);
  if (rMyReviews.status !== 200 || !Array.isArray(rMyReviews.data)) throw new Error('Falha ao obter avaliações recebidas por João');
  console.log(` -> Avaliações recebidas por João verificadas com sucesso (${rMyReviews.data.length} avaliações).`);

  // Step 11: Password Recovery & Security Flow
  console.log('\n[11/11] Testando fluxo completo de recuperação de senha...');
  const rForgot = await req('POST', '/auth/forgot-password', { email: emailMaria });
  if (rForgot.status !== 200 || !rForgot.data.resetCode) throw new Error('Falha na solicitação de recuperação de senha');
  console.log(` -> Solicitação confirmada com código gerado: ${rForgot.data.resetCode}`);

  const rReset = await req('POST', '/auth/reset-password', {
    email: emailMaria,
    resetCode: rForgot.data.resetCode,
    newPassword: 'nova-senha-segura-maria-50',
  });
  if (rReset.status !== 200) throw new Error('Falha ao redefinir a senha');
  console.log(' -> Senha redefinida com sucesso.');

  const rNewLogin = await req('POST', '/auth/login', {
    email: emailMaria,
    password: 'nova-senha-segura-maria-50',
  });
  if (rNewLogin.status !== 200 || !rNewLogin.data.token) throw new Error('Falha ao logar com a nova senha');
  console.log(' -> Login com nova senha autenticado com sucesso e novo JWT gerado.');

  console.log('\n' + '='.repeat(65));
  console.log('  TODOS OS 11 PASSOS DO FLUXO E2E FORAM CONCLUÍDOS COM 100% DE SUCESSO!');
  console.log('='.repeat(65));
}

run().catch(err => {
  console.error('\nTEST FAILED:', err.message);
  process.exit(1);
});
