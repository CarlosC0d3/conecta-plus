/**
 * CONECTA+ | Camada de Comunicação com a API REST Compartilhada
 * Backend: Java / Spring Boot / PostgreSQL
 * 
 * Este serviço gerencia as chamadas HTTP para o backend compartilhado e provê
 * resiliência com dados simulados consistentes quando a API local estiver offline.
 */

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8080/api';
const ENABLE_MOCK_FALLBACK = import.meta.env.VITE_ENABLE_MOCK === 'true';

// Armazenamento em memória para dados de mock durante desenvolvimento
const MOCK_STORAGE_KEY_USERS = 'conecta_mock_users';
const MOCK_STORAGE_KEY_CONNECTIONS = 'conecta_mock_connections';
const MOCK_STORAGE_KEY_MESSAGES = 'conecta_mock_messages';

// Base inicial de usuários compatíveis com o protótipo Nexo / Conecta+ (Foco Sergipe 50+)
const INITIAL_USERS = [
  {
    id: '1',
    name: 'Maria Silva',
    age: 62,
    city: 'Aracaju',
    state: 'SE',
    roleType: 'Ensina', // 'Ensina' | 'Precisa' | 'Oferece'
    avatar: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&q=80&w=250',
    bio: 'Gosta de ensinar costura e artesanato. Também quer aprender informática e uso de celular.',
    skills: ['Costura', 'Artesanato'],
    interests: ['Informática', 'Culinária'],
    needs: ['Aprender a usar smartphone e aplicativos bancários'],
    compatibility: 94,
    compatibilityReason: 'Interesse mútuo em troca: você pode ensinar informática e aprender artesanato.'
  },
  {
    id: '2',
    name: 'João Santos',
    age: 58,
    city: 'Aracaju',
    state: 'SE',
    roleType: 'Precisa',
    avatar: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&q=80&w=250',
    bio: 'Quer aprender informática e uso do celular para falar com os netos e ler notícias.',
    skills: ['Marcenaria', 'Pintura residencial'],
    interests: ['Informática', 'Tecnologia'],
    needs: ['Aulas práticas de WhatsApp e chamadas de vídeo'],
    compatibility: 89,
    compatibilityReason: 'Combina com suas competências digitais oferecidas.'
  },
  {
    id: '3',
    name: 'Ana Oliveira',
    age: 66,
    city: 'São Cristóvão',
    state: 'SE',
    roleType: 'Oferece',
    avatar: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&q=80&w=250',
    bio: 'Confecciona comidas caseiras e faz bordados típicos. Procura alguém para trocar receitas e bater papo.',
    skills: ['Culinária', 'Bordado'],
    interests: ['Jardinagem', 'Troca de receitas'],
    needs: ['Aprender cultivo de orquídeas e plantas ornamentais'],
    compatibility: 86,
    compatibilityReason: 'Alta afinidade em temas de bem-estar e gastronomia tradicional sergipana.'
  },
  {
    id: '4',
    name: 'Roberto Lima',
    age: 60,
    city: 'Aracaju',
    state: 'SE',
    roleType: 'Oferece',
    avatar: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&q=80&w=250',
    bio: 'Sabe fazer pequenos reparos elétricos e hidráulicos. Quer aprender jardinagem e cultivo de ervas.',
    skills: ['Eletricidade', 'Reparos'],
    interests: ['Jardinagem', 'Música'],
    needs: ['Orientação prática para cuidar de hortas caseiras'],
    compatibility: 82,
    compatibilityReason: 'Complementaridade prática em cuidados com a casa.'
  },
  {
    id: '5',
    name: 'Clara Menezes',
    age: 64,
    city: 'Nossa Senhora do Socorro',
    state: 'SE',
    roleType: 'Ensina',
    avatar: 'https://images.unsplash.com/photo-1567532939604-b6b5b0db2604?auto=format&fit=crop&q=80&w=250',
    bio: 'Professora aposentada, adora ensinar leitura, redação e contação de histórias para crianças e adultos.',
    skills: ['Literatura', 'Contação de Histórias'],
    interests: ['Música Clássica', 'Pintura em Tela'],
    needs: ['Companhia para caminhadas na orla e clube do livro'],
    compatibility: 78,
    compatibilityReason: 'Interesses culturais e literários alinhados.'
  }
];

// Helper para obter ou inicializar o mock storage
function getMockUsers() {
  const data = localStorage.getItem(MOCK_STORAGE_KEY_USERS);
  if (!data) {
    localStorage.setItem(MOCK_STORAGE_KEY_USERS, JSON.stringify(INITIAL_USERS));
    return INITIAL_USERS;
  }
  return JSON.parse(data);
}

// Obter token de autenticação
function getAuthHeaders() {
  const token = localStorage.getItem('conecta_token');
  const headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json'
  };
  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }
  return headers;
}

/**
 * Cliente de Requisições HTTP com Fallback Inteligente
 */
async function request(endpoint, options = {}) {
  const url = `${API_BASE_URL}${endpoint}`;
  const config = {
    ...options,
    headers: {
      ...getAuthHeaders(),
      ...(options.headers || {})
    }
  };

  try {
    const response = await fetch(url, config);
    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}));
      throw new Error(errorData.message || `Erro ${response.status}: Falha na requisição`);
    }
    return await response.json();
  } catch (error) {
    // Se a API estiver offline ou inacessível e o mock estiver habilitado
    if (ENABLE_MOCK_FALLBACK) {
      console.warn(`[Conecta+ API] Backend offline em ${url}. Utilizando fallback resiliente:`, error.message);
      return handleMockFallback(endpoint, options);
    }
    throw error;
  }
}

/**
 * Simulação de endpoints para funcionamento imediato e confiável do MVP
 */
function handleMockFallback(endpoint, options) {
  const method = options.method || 'GET';
  const body = options.body ? JSON.parse(options.body) : null;

  // 1. Autenticação
  if (endpoint === '/auth/login' && method === 'POST') {
    const user = {
      id: 'usr_carlos',
      name: body.email?.split('@')[0] || 'Carlos César',
      fullName: 'Carlos César',
      email: body.email,
      age: 61,
      city: 'Aracaju',
      state: 'SE',
      avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=250',
      bio: 'Entusiasta de tecnologia e música sergipana. Busco trocar ideias sobre projetos e histórias de vida.',
      skills: ['Informática Básica', 'Fotografia'],
      interests: ['Costura', 'Artesanato', 'Culinária'],
      needs: ['Aprender marcenaria fina']
    };
    return {
      token: 'mock-jwt-token-conecta-plus-12345',
      user
    };
  }

  if (endpoint === '/auth/register' && method === 'POST') {
    const newUser = {
      id: 'usr_' + Date.now(),
      name: body.fullName || 'Novo Usuário',
      fullName: body.fullName || 'Novo Usuário',
      email: body.email,
      age: body.age || 55,
      city: body.city || 'Aracaju',
      state: body.state || 'SE',
      avatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=250',
      bio: body.bio || '',
      skills: body.skills || [],
      interests: body.interests || [],
      needs: body.needs || []
    };
    return {
      token: 'mock-jwt-token-conecta-plus-' + Date.now(),
      user: newUser
    };
  }

  // 2. Perfil Atual
  if (endpoint === '/users/me') {
    const stored = localStorage.getItem('conecta_current_user');
    if (stored) return JSON.parse(stored);
    return {
      id: 'usr_carlos',
      name: 'Carlos César',
      fullName: 'Carlos César',
      email: 'carlos.cesar@exemplo.com',
      age: 61,
      city: 'Aracaju',
      state: 'SE',
      avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=250',
      bio: 'Entusiasta de tecnologia e música sergipana. Busco trocar ideias sobre projetos e histórias de vida.',
      skills: ['Informática Básica', 'Fotografia'],
      interests: ['Costura', 'Artesanato', 'Culinária'],
      needs: ['Aprender marcenaria fina']
    };
  }

  // 3. Usuários / Explorar
  if (endpoint.startsWith('/users')) {
    const users = getMockUsers();
    return users;
  }

  // 4. Recomendações de Matches
  if (endpoint.startsWith('/matches/recommendations')) {
    const users = getMockUsers();
    return users.slice(0, 4);
  }

  // 5. Conexões estabelecidas e solicitações
  if (endpoint.startsWith('/matches/requests')) {
    return [
      {
        id: 'req_1',
        fromUser: getMockUsers()[0], // Maria Silva
        status: 'PENDING',
        createdAt: '2026-11-10T14:30:00Z',
        message: 'Olá Carlos! Vi que você se interessa por artesanato. Adoraria conversar e ensinar costura!'
      }
    ];
  }

  if (endpoint.startsWith('/matches/connected')) {
    return [
      {
        id: 'conn_1',
        user: getMockUsers()[1], // João Santos
        connectedSince: '2026-11-08',
        lastMessage: 'Muito obrigado pela dica do celular!',
        lastMessageTime: 'Ontem, 16:40'
      }
    ];
  }

  // 6. Mensagens / Chat
  if (endpoint.startsWith('/messages/conversations')) {
    return [
      {
        id: 'conv_1',
        participant: getMockUsers()[0], // Maria Silva
        lastMessage: 'Oi! Adorei sua ideia! Quando podemos marcar uma conversa?',
        timestamp: '10:26',
        unread: 1
      },
      {
        id: 'conv_2',
        participant: getMockUsers()[1], // João Santos
        lastMessage: 'Muito obrigado pela explicação sobre a câmera do celular!',
        timestamp: 'Ontem',
        unread: 0
      }
    ];
  }

  if (endpoint.startsWith('/messages')) {
    return [
      {
        id: 'msg_1',
        senderId: '1', // Maria Silva
        text: 'Olá! Vi que você também gosta de costura. Que tal trocarmos ideias e receitas?',
        timestamp: '10:24',
        isMe: false
      },
      {
        id: 'msg_2',
        senderId: 'usr_carlos',
        text: 'Oi! Adorei sua ideia! Eu também adoro costura e tenho algumas receitas para compartilhar.',
        timestamp: '10:26',
        isMe: true
      }
    ];
  }

  // 7. Notificações
  if (endpoint.startsWith('/notifications')) {
    return [
      {
        id: 'notif_1',
        title: 'Nova solicitação de conexão',
        message: 'Maria Silva enviou uma solicitação para conectar com você.',
        time: 'Há 2 horas',
        read: false,
        type: 'request'
      },
      {
        id: 'notif_2',
        title: 'Novo match encontrado!',
        message: 'A IA identificou 94% de compatibilidade com João Santos.',
        time: 'Há 1 dia',
        read: false,
        type: 'match'
      }
    ];
  }

  return { success: true };
}

// Exportações das operações da API
export const api = {
  // Autenticação
  login: (credentials) => request('/auth/login', { method: 'POST', body: JSON.stringify(credentials) }),
  register: (userData) => request('/auth/register', { method: 'POST', body: JSON.stringify(userData) }),
  forgotPassword: (email) => request('/auth/forgot-password', { method: 'POST', body: JSON.stringify({ email }) }),
  resetPassword: (email, resetCode, newPassword) => request('/auth/reset-password', { method: 'POST', body: JSON.stringify({ email, resetCode, newPassword }) }),
  getMe: () => request('/users/me'),
  updateProfile: (profileData) => request('/users/me', { method: 'PUT', body: JSON.stringify(profileData) }),

  // Usuários & Descoberta
  getUsers: (filters = {}) => {
    const params = new URLSearchParams(filters).toString();
    return request(`/users${params ? `?${params}` : ''}`);
  },
  getUserById: (id) => request(`/users/${id}`),

  // Matches & IA
  getRecommendations: () => request('/matches/recommendations'),
  getConnectedMatches: () => request('/matches/connected'),
  getRequests: () => request('/matches/requests'),
  sendRequest: (targetUserId, message = '') => request('/matches/requests', { method: 'POST', body: JSON.stringify({ targetUserId, message }) }),
  acceptRequest: (requestId) => request(`/matches/requests/${requestId}/accept`, { method: 'POST' }),
  rejectRequest: (requestId) => request(`/matches/requests/${requestId}/reject`, { method: 'POST' }),
  getInteractionHistory: () => request('/connections/history'),

  // Mensagens
  getConversations: () => request('/messages/conversations'),
  getMessages: (conversationId) => request(`/messages/${conversationId}`),
  sendMessage: (conversationId, text) => request(`/messages/${conversationId}`, { method: 'POST', body: JSON.stringify({ text }) }),

  // Notificações
  getNotifications: () => request('/notifications'),
  markNotificationAsRead: (id) => request(`/notifications/${id}/read`, { method: 'PUT' }),
  markAllNotificationsAsRead: () => request('/notifications/read-all', { method: 'POST' }),

  // Segurança e Moderação
  blockUser: (targetUserId) => request('/moderation/block', { method: 'POST', body: JSON.stringify({ targetUserId }) }),
  unblockUser: (targetUserId) => request(`/moderation/block/${targetUserId}`, { method: 'DELETE' }),
  getBlockedUsers: () => request('/moderation/blocked'),
  reportUser: (reportedUserId, reason, details = '') => request('/moderation/report', { method: 'POST', body: JSON.stringify({ reportedUserId, reason, details }) }),

  // Avaliações de Conexões
  reviewConnection: (connectionId, rating, comment = '') => request('/reviews', { method: 'POST', body: JSON.stringify({ connectionId, rating, comment }) }),
  getUserReviews: (targetUserId) => request(`/reviews/user/${targetUserId}`),
  getMyReviews: () => request('/reviews/my'),

  // Configurações & Preferências de Privacidade
  getSettings: () => request('/settings'),
  updateSettings: (settingsData) => request('/settings', { method: 'PUT', body: JSON.stringify(settingsData) })
};

export default api;

