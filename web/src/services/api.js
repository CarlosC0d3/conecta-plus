/** Conecta+ — dados exclusivamente da API compartilhada. */
const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8080/api';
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

async function request(endpoint, options = {}) {
  let response;
  try {
    response = await fetch(`${API_BASE_URL}${endpoint}`, {
      ...options,
      headers: { ...getAuthHeaders(), ...(options.headers || {}) }
    });
  } catch (error) {
    if (error.name === 'AbortError') throw error;
    throw new Error('Não foi possível conectar ao servidor. Verifique sua conexão e se o Conecta+ está em funcionamento.');
  }
  if (!response.ok) {
    const error = await response.json().catch(() => ({}));
    const failure = new Error(error.message || `Não foi possível concluir a solicitação (${response.status}).`);
    failure.status = response.status;
    throw failure;
  }
  if (response.status === 204) return null;
  return response.json();
}
// Exportações das operações da API
export const api = {
  getFavorites: () => request('/favorites'),
  addFavorite: (id) => request(`/favorites/${id}`, { method: 'PUT' }),
  removeFavorite: (id) => request(`/favorites/${id}`, { method: 'DELETE' }),
  getConnections: () => request('/connections'),
  endConnection: (id) => request(`/connections/${id}`, { method: 'DELETE' }),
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
