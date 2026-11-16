import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { Heart, Sparkles, MessageSquare, Check, X, Users, UserPlus, Star, History, ArrowRight } from 'lucide-react';
import Card from '../../components/ui/Card';
import Button from '../../components/ui/Button';
import Badge from '../../components/ui/Badge';
import api from '../../services/api';

export default function MatchesPage() {
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState('recommendations'); // 'recommendations' | 'connected' | 'requests' | 'history'
  const [recommendations, setRecommendations] = useState([]);
  const [connected, setConnected] = useState([]);
  const [requests, setRequests] = useState([]);
  const [historyItems, setHistoryItems] = useState([]);
  const [feedback, setFeedback] = useState('');
  const [matchModalUser, setMatchModalUser] = useState(null);
  const [reviewModalItem, setReviewModalItem] = useState(null);
  const [reviewRating, setReviewRating] = useState(5);
  const [reviewComment, setReviewComment] = useState('');
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    async function loadData() {
      try {
        const [recs, conns, reqs, hist] = await Promise.all([
          api.getRecommendations(),
          api.getConnectedMatches(),
          api.getRequests(),
          api.getInteractionHistory().catch(() => [])
        ]);
        setRecommendations(recs || []);
        setConnected(conns || []);
        setRequests(reqs || []);
        setHistoryItems(hist || []);
      } catch (err) {
        console.error('Erro ao carregar matches:', err);
      } finally {
        setIsLoading(false);
      }
    }
    loadData();
  }, []);

  const handleAcceptRequest = async (requestId) => {
    try {
      await api.acceptRequest(requestId);
      setRequests((prev) => prev.filter((r) => r.id !== requestId));
      setFeedback('Conexão aceita com sucesso! Você já pode conversar pelo chat.');
      setTimeout(() => setFeedback(''), 4000);
    } catch (err) {
      console.error('Erro ao aceitar:', err);
    }
  };

  const handleRejectRequest = async (requestId) => {
    try {
      await api.rejectRequest(requestId);
      setRequests((prev) => prev.filter((r) => r.id !== requestId));
      setFeedback('Solicitação recusada.');
      setTimeout(() => setFeedback(''), 4000);
    } catch (err) {
      console.error('Erro ao recusar:', err);
    }
  };

  const handleReviewSubmit = async (e) => {
    e.preventDefault();
    if (!reviewModalItem) return;
    try {
      await api.reviewConnection(reviewModalItem.id, reviewRating, reviewComment.trim());
      setReviewModalItem(null);
      setReviewComment('');
      setFeedback('Avaliação enviada com sucesso! Muito obrigado pelo seu feedback.');
      setTimeout(() => setFeedback(''), 4000);
    } catch (err) {
      console.error('Erro ao enviar avaliação:', err);
      setFeedback(err.message || 'Erro ao registrar avaliação.');
    }
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      <div>
        <h1 style={{ fontSize: 'var(--font-size-3xl)', marginBottom: '8px' }}>
          Meus Matches & Conexões
        </h1>
        <p style={{ color: 'var(--color-text-muted)', fontSize: 'var(--font-size-base)' }}>
          Acompanhe suas afinidades calculadas pela inteligência artificial e gerencie suas amizades no Conecta+.
        </p>
      </div>

      {feedback && (
        <div
          role="status"
          aria-live="polite"
          style={{
            backgroundColor: 'var(--color-success-bg)',
            color: 'var(--color-success)',
            border: '1px solid var(--color-success)',
            padding: '12px 20px',
            borderRadius: 'var(--radius-md)',
            fontWeight: 600,
            display: 'flex',
            alignItems: 'center',
            gap: '8px'
          }}
        >
          <Check size={20} />
          <span>{feedback}</span>
        </div>
      )}

      {/* Navegação por Abas Acessível */}
      <div
        role="tablist"
        aria-label="Abas de conexões"
        style={{
          display: 'flex',
          gap: '8px',
          borderBottom: '2px solid var(--color-border)',
          paddingBottom: '8px',
          flexWrap: 'wrap'
        }}
      >
        <button
          role="tab"
          aria-selected={activeTab === 'recommendations'}
          onClick={() => setActiveTab('recommendations')}
          style={{
            padding: '10px 18px',
            borderRadius: 'var(--radius-md)',
            fontWeight: 700,
            fontSize: 'var(--font-size-base)',
            backgroundColor: activeTab === 'recommendations' ? 'var(--color-secondary)' : 'transparent',
            color: activeTab === 'recommendations' ? '#FFFFFF' : 'var(--color-text-body)',
            gap: '8px'
          }}
        >
          <Sparkles size={18} />
          <span>Sugestões da IA ({recommendations.length})</span>
        </button>

        <button
          role="tab"
          aria-selected={activeTab === 'connected'}
          onClick={() => setActiveTab('connected')}
          style={{
            padding: '10px 18px',
            borderRadius: 'var(--radius-md)',
            fontWeight: 700,
            fontSize: 'var(--font-size-base)',
            backgroundColor: activeTab === 'connected' ? 'var(--color-secondary)' : 'transparent',
            color: activeTab === 'connected' ? '#FFFFFF' : 'var(--color-text-body)',
            gap: '8px'
          }}
        >
          <Users size={18} />
          <span>Conexões Ativas ({connected.length})</span>
        </button>

        <button
          role="tab"
          aria-selected={activeTab === 'requests'}
          onClick={() => setActiveTab('requests')}
          style={{
            padding: '10px 18px',
            borderRadius: 'var(--radius-md)',
            fontWeight: 700,
            fontSize: 'var(--font-size-base)',
            backgroundColor: activeTab === 'requests' ? 'var(--color-secondary)' : 'transparent',
            color: activeTab === 'requests' ? '#FFFFFF' : 'var(--color-text-body)',
            gap: '8px'
          }}
        >
          <UserPlus size={18} />
          <span>Solicitações Recebidas ({requests.length})</span>
        </button>

        <button
          role="tab"
          aria-selected={activeTab === 'history'}
          onClick={() => {
            setActiveTab('history');
            api.getInteractionHistory().then((h) => setHistoryItems(h || [])).catch(() => {});
          }}
          style={{
            padding: '10px 18px',
            borderRadius: 'var(--radius-md)',
            fontWeight: 700,
            fontSize: 'var(--font-size-base)',
            backgroundColor: activeTab === 'history' ? 'var(--color-secondary)' : 'transparent',
            color: activeTab === 'history' ? '#FFFFFF' : 'var(--color-text-body)',
            gap: '8px'
          }}
        >
          <History size={18} />
          <span>Histórico de Interações ({historyItems.length})</span>
        </button>
      </div>

      {/* Conteúdo da Aba 1: Recomendações de IA */}
      {activeTab === 'recommendations' && (
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(280px, 1fr))', gap: '20px' }}>
          {recommendations.map((user) => (
            <Card key={user.id} style={{ display: 'flex', flexDirection: 'column', justifyContent: 'space-between', padding: '24px' }}>
              <div>
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '12px' }}>
                  <img
                    src={user.avatar}
                    alt=""
                    style={{ width: '68px', height: '68px', borderRadius: '50%', objectFit: 'cover', border: '3px solid var(--color-border)' }}
                  />
                  <div
                    style={{
                      backgroundColor: 'var(--color-secondary-light)',
                      color: 'var(--color-secondary)',
                      padding: '4px 10px',
                      borderRadius: 'var(--radius-full)',
                      fontWeight: 800,
                      fontSize: 'var(--font-size-sm)',
                      display: 'flex',
                      alignItems: 'center',
                      gap: '4px'
                    }}
                  >
                    <Sparkles size={14} />
                    <span>{user.compatibility}% Match</span>
                  </div>
                </div>

                <h3 style={{ fontSize: 'var(--font-size-xl)', marginBottom: '4px' }}>
                  {user.name}, {user.age} anos
                </h3>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', marginBottom: '12px' }}>
                  {user.city} - {user.state}
                </p>

                <div
                  style={{
                    backgroundColor: 'var(--color-primary-light)',
                    padding: '10px 14px',
                    borderRadius: 'var(--radius-sm)',
                    fontSize: '0.85rem',
                    color: 'var(--color-primary-hover)',
                    marginBottom: '16px',
                    lineHeight: 1.4
                  }}
                >
                  <strong>Por que vocês combinam:</strong> {user.compatibilityReason}
                </div>
              </div>

              <div style={{ display: 'flex', gap: '8px' }}>
                <Button
                  variant="primary"
                  fullWidth
                  onClick={() => setMatchModalUser(user)}
                >
                  Ver Match Completo
                </Button>
              </div>
            </Card>
          ))}
        </div>
      )}

      {/* Conteúdo da Aba 2: Conexões Estabelecidas */}
      {activeTab === 'connected' && (
        <div>
          {connected.length === 0 ? (
            <Card style={{ textAlign: 'center', padding: '40px' }}>
              <p style={{ color: 'var(--color-text-muted)' }}>Você ainda não tem conexões estabelecidas.</p>
              <Button variant="primary" style={{ marginTop: '12px' }} onClick={() => setActiveTab('recommendations')}>
                Explorar recomendações
              </Button>
            </Card>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
              {connected.map((item) => (
                <Card key={item.id} style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '20px', flexWrap: 'wrap', gap: '16px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
                    <img
                      src={item.user.avatar}
                      alt=""
                      style={{ width: '60px', height: '60px', borderRadius: '50%', objectFit: 'cover' }}
                    />
                    <div>
                      <h3 style={{ fontSize: 'var(--font-size-lg)', marginBottom: '4px' }}>{item.user.name}</h3>
                      <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)' }}>
                        {item.user.city} - {item.user.state} • Conectados desde {item.connectedSince}
                      </p>
                    </div>
                  </div>

                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <Button
                      variant="outline"
                      size="small"
                      icon={Star}
                      onClick={() => setReviewModalItem(item)}
                    >
                      Avaliar
                    </Button>
                    <Button
                      variant="secondary"
                      icon={MessageSquare}
                      onClick={() => navigate('/app/mensagens')}
                    >
                      Abrir Conversa
                    </Button>
                  </div>
                </Card>
              ))}
            </div>
          )}
        </div>
      )}

      {/* Conteúdo da Aba 3: Solicitações Recebidas */}
      {activeTab === 'requests' && (
        <div>
          {requests.length === 0 ? (
            <Card style={{ textAlign: 'center', padding: '40px' }}>
              <p style={{ color: 'var(--color-text-muted)' }}>Nenhuma solicitação pendente no momento.</p>
            </Card>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
              {requests.map((req) => (
                <Card key={req.id} style={{ padding: '24px' }}>
                  <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', flexWrap: 'wrap', gap: '16px' }}>
                    <div style={{ display: 'flex', gap: '16px' }}>
                      <img
                        src={req.fromUser.avatar}
                        alt=""
                        style={{ width: '64px', height: '64px', borderRadius: '50%', objectFit: 'cover' }}
                      />
                      <div>
                        <h3 style={{ fontSize: 'var(--font-size-lg)' }}>{req.fromUser.name}, {req.fromUser.age} anos</h3>
                        <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', marginBottom: '8px' }}>
                          {req.fromUser.city} - {req.fromUser.state}
                        </p>
                        <p style={{ fontStyle: 'italic', fontSize: 'var(--font-size-base)', backgroundColor: 'var(--color-bg-app)', padding: '10px 14px', borderRadius: 'var(--radius-sm)' }}>
                          "{req.message}"
                        </p>
                      </div>
                    </div>

                    <div style={{ display: 'flex', gap: '10px' }}>
                      <Button
                        variant="secondary"
                        icon={Check}
                        onClick={() => handleAcceptRequest(req.id)}
                      >
                        Aceitar Conexão
                      </Button>
                      <Button
                        variant="outline"
                        icon={X}
                        onClick={() => handleRejectRequest(req.id)}
                      >
                        Recusar
                      </Button>
                    </div>
                  </div>
                </Card>
              ))}
            </div>
          )}
        </div>
      )}

      {/* Conteúdo da Aba 4: Histórico de Interações */}
      {activeTab === 'history' && (
        <div>
          {historyItems.length === 0 ? (
            <Card style={{ textAlign: 'center', padding: '40px' }}>
              <p style={{ color: 'var(--color-text-muted)' }}>
                Nenhum histórico registrado ainda. Conecte-se com novos membros para construir sua jornada de saberes!
              </p>
            </Card>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
              {historyItems.map((item) => (
                <Card key={item.id} style={{ padding: '20px 24px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '16px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
                      <img
                        src={item.otherUserAvatar || 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&q=80&w=250'}
                        alt=""
                        style={{ width: '56px', height: '56px', borderRadius: '50%', objectFit: 'cover' }}
                      />
                      <div>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          <h3 style={{ fontSize: 'var(--font-size-lg)', margin: 0 }}>{item.title}</h3>
                          <Badge variant={item.type === 'CONNECTION_ACCEPTED' ? 'success' : 'primary'}>
                            {item.type === 'CONNECTION_ACCEPTED' ? 'Conectado' : item.type === 'REQUEST_RECEIVED' ? 'Recebida' : 'Enviada'}
                          </Badge>
                        </div>
                        <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', marginTop: '4px', marginBottom: 0 }}>
                          {item.description}
                        </p>
                        {item.formattedDate && (
                          <span style={{ fontSize: 'var(--font-size-xs)', color: 'var(--color-text-muted)', display: 'block', marginTop: '6px' }}>
                            Data do registro: {item.formattedDate}
                          </span>
                        )}
                      </div>
                    </div>

                    <Button
                      variant="outline"
                      size="small"
                      onClick={() => navigate('/app/mensagens')}
                      icon={ArrowRight}
                    >
                      Ver no Chat
                    </Button>
                  </div>
                </Card>
              ))}
            </div>
          )}
        </div>
      )}

      {/* Modal 'É um Match!' (Idêntico ao mock da tela 4/5) */}
      {matchModalUser && (
        <div
          role="dialog"
          aria-modal="true"
          style={{
            position: 'fixed',
            inset: 0,
            backgroundColor: 'rgba(15, 76, 71, 0.85)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            zIndex: 100,
            padding: '20px'
          }}
        >
          <Card
            style={{
              maxWidth: '460px',
              width: '100%',
              padding: '36px 28px',
              textAlign: 'center',
              backgroundColor: '#FFFFFF',
              boxShadow: 'var(--shadow-lg)'
            }}
          >
            <div
              style={{
                width: '64px',
                height: '64px',
                borderRadius: '50%',
                backgroundColor: 'var(--color-primary-light)',
                color: 'var(--color-primary)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                margin: '0 auto 16px'
              }}
            >
              <Heart size={36} fill="var(--color-primary)" />
            </div>

            <h2 style={{ fontSize: 'var(--font-size-3xl)', color: 'var(--color-secondary)', marginBottom: '8px' }}>
              É um match!
            </h2>
            <p style={{ fontSize: 'var(--font-size-base)', color: 'var(--color-text-muted)', marginBottom: '24px' }}>
              A IA do Conecta+ identificou afinidades incríveis entre vocês!
            </p>

            {/* Imagens das duas pessoas conectadas */}
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '12px', marginBottom: '24px' }}>
              <img
                src="https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=250"
                alt="Seu perfil"
                style={{ width: '80px', height: '80px', borderRadius: '50%', objectFit: 'cover', border: '3px solid var(--color-primary)' }}
              />
              <span style={{ fontSize: '1.5rem', fontWeight: 800, color: 'var(--color-primary)' }}>&</span>
              <img
                src={matchModalUser.avatar}
                alt={matchModalUser.name}
                style={{ width: '80px', height: '80px', borderRadius: '50%', objectFit: 'cover', border: '3px solid var(--color-secondary)' }}
              />
            </div>

            <h3 style={{ fontSize: 'var(--font-size-xl)', marginBottom: '8px' }}>
              Você e {matchModalUser.name}
            </h3>
            <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)', marginBottom: '20px' }}>
              {matchModalUser.compatibilityReason}
            </p>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
              <Button
                variant="primary"
                fullWidth
                size="large"
                onClick={() => {
                  setMatchModalUser(null);
                  navigate('/app/mensagens');
                }}
              >
                Iniciar Conversa Agora
              </Button>
              <Button
                variant="ghost"
                fullWidth
                onClick={() => setMatchModalUser(null)}
              >
                Continuar explorando
              </Button>
            </div>
          </Card>
        </div>
      )}
      {/* Modal de Avaliação de Conexão */}
      {reviewModalItem && (
        <div
          role="dialog"
          aria-modal="true"
          style={{
            position: 'fixed',
            inset: 0,
            backgroundColor: 'rgba(0,0,0,0.65)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            zIndex: 100,
            padding: '20px'
          }}
        >
          <Card style={{ maxWidth: '440px', width: '100%', padding: '32px' }}>
            <h2 style={{ fontSize: 'var(--font-size-2xl)', marginBottom: '8px', textAlign: 'center' }}>
              Avaliar Conexão
            </h2>
            <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', textAlign: 'center', marginBottom: '20px' }}>
              Como foi a experiência de troca com {reviewModalItem.user?.name || 'este parceiro'}?
            </p>

            <form onSubmit={handleReviewSubmit}>
              <div style={{ display: 'flex', justifyContent: 'center', gap: '8px', marginBottom: '20px' }}>
                {[1, 2, 3, 4, 5].map((star) => (
                  <button
                    key={star}
                    type="button"
                    onClick={() => setReviewRating(star)}
                    aria-label={`Nota ${star}`}
                    style={{
                      background: 'none',
                      border: 'none',
                      padding: '4px',
                      cursor: 'pointer',
                      color: star <= reviewRating ? 'var(--color-primary)' : 'var(--color-border)'
                    }}
                  >
                    <Star size={32} fill={star <= reviewRating ? 'var(--color-primary)' : 'none'} />
                  </button>
                ))}
              </div>

              <div style={{ marginBottom: '20px' }}>
                <label htmlFor="review-comment" style={{ display: 'block', fontWeight: 600, fontSize: 'var(--font-size-sm)', marginBottom: '6px' }}>
                  Comentário (opcional)
                </label>
                <textarea
                  id="review-comment"
                  rows="3"
                  value={reviewComment}
                  onChange={(e) => setReviewComment(e.target.value)}
                  placeholder="Conte como foi aprender ou ensinar..."
                  style={{ width: '100%' }}
                />
              </div>

              <div style={{ display: 'flex', gap: '10px' }}>
                <Button variant="ghost" fullWidth type="button" onClick={() => setReviewModalItem(null)}>
                  Cancelar
                </Button>
                <Button variant="primary" fullWidth type="submit">
                  Enviar Avaliação
                </Button>
              </div>
            </form>
          </Card>
        </div>
      )}
    </div>
  );
}

