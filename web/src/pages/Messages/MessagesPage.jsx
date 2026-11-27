import Avatar from '../../components/common/Avatar';
import React, { useState, useEffect, useRef } from 'react';
import { Send, User, Search, CheckCheck } from 'lucide-react';
import Card from '../../components/ui/Card';
import Button from '../../components/ui/Button';
import api from '../../services/api';

export default function MessagesPage() {
  const [conversations, setConversations] = useState([]);
  const [activeConvId, setActiveConvId] = useState(null);
  const [messages, setMessages] = useState([]);
  const [inputText, setInputText] = useState('');
  const [sendError, setSendError] = useState('');
  const [loadError, setLoadError] = useState('');
  const [sending, setSending] = useState(false);
  const [searchTerm, setSearchTerm] = useState('');
  const [isLoading, setIsLoading] = useState(true);
  const messagesEndRef = useRef(null);

  useEffect(() => {
    let cancelled = false;
    async function loadConversations() {
      try {
        const convList = await api.getConversations();
        if (cancelled) return;
        setConversations(convList || []);
        if (convList && convList.length > 0) {
          setActiveConvId(convList[0].id);
        }
      } catch (err) {
        if (!cancelled) setLoadError('Não foi possível carregar as conversas. Atualize a página para tentar novamente.');
      } finally {
        if (!cancelled) setIsLoading(false);
      }
    }
    loadConversations();
    return () => { cancelled = true; };
  }, []);

  useEffect(() => {
    let cancelled = false;
    let loading = false;
    setMessages([]);
    async function loadChatMessages() {
      if (!activeConvId || loading) return;
      loading = true;
      try {
        const msgs = await api.getMessages(activeConvId);
        if (cancelled) return;
        setMessages(msgs || []);
        setLoadError('');
      } catch (err) {
        if (!cancelled) setLoadError('Não foi possível atualizar as mensagens. Tentaremos novamente em instantes.');
      } finally {
        loading = false;
      }
    }
    loadChatMessages();
    const interval = setInterval(loadChatMessages, 4000);
    return () => { cancelled = true; clearInterval(interval); };
  }, [activeConvId]);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  const activeConversation = conversations.find((c) => c.id === activeConvId);

  const handleSendMessage = async (e) => {
    e.preventDefault();
    if (!inputText.trim() || sending || !activeConvId) return;
    setSending(true);
    setSendError('');
    try {
      const saved = await api.sendMessage(activeConvId, inputText.trim());
      setMessages(prev => prev.some(m => m.id === saved.id) ? prev : [...prev, saved]);
      setInputText('');
    } catch (err) {
      setSendError(err.message || 'Não foi possível enviar. Sua mensagem foi mantida; tente novamente.');
    } finally {
      setSending(false);
    }
  };

  const filteredConversations = conversations.filter((c) =>
    c.participant.name.toLowerCase().includes(searchTerm.toLowerCase())
  );

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px', height: 'calc(100vh - 150px)', minHeight: '600px' }}>
      <div>
        <h1 style={{ fontSize: 'var(--font-size-3xl)' }}>Mensagens</h1>
        <p style={{ color: 'var(--color-text-muted)', fontSize: 'var(--font-size-sm)' }}>
          Converse com seus amigos conectados e combine trocas de experiências.
        </p>
      </div>

      {loadError && <p role="alert">{loadError}</p>}
      <div className="messages-columns" style={{ display: 'grid', gridTemplateColumns: 'minmax(min(100%, 280px), 1fr) minmax(0, 2.5fr)', gap: '16px', flex: 1, minHeight: 0 }}>
        {/* Painel Esquerdo: Lista de Conversas */}
        <Card style={{ padding: '16px', display: 'flex', flexDirection: 'column', height: '100%' }}>
          <div style={{ position: 'relative', marginBottom: '14px' }}>
            <input
              type="text"
              placeholder="Buscar conversa..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              aria-label="Buscar conversa"
              style={{ paddingLeft: '38px', minHeight: '40px', fontSize: 'var(--font-size-sm)' }}
            />
            <Search size={18} style={{ position: 'absolute', left: '12px', top: '11px', color: 'var(--color-text-muted)' }} />
          </div>

          <nav aria-label="Lista de conversas" style={{ flex: 1, overflowY: 'auto' }}>
            <ul style={{ listStyle: 'none', display: 'flex', flexDirection: 'column', gap: '6px' }}>
              {filteredConversations.map((conv) => {
                const isActive = conv.id === activeConvId;
                return (
                  <li key={conv.id}>
                    <button
                      disabled={sending}
                      onClick={() => { setActiveConvId(conv.id); setSendError(''); }}
                      aria-current={isActive ? 'true' : undefined}
                      style={{
                        width: '100%',
                        display: 'flex',
                        alignItems: 'center',
                        gap: '12px',
                        padding: '12px',
                        borderRadius: 'var(--radius-md)',
                        textAlign: 'left',
                        backgroundColor: isActive ? 'var(--color-secondary-light)' : 'transparent',
                        border: isActive ? '1px solid var(--color-secondary)' : '1px solid transparent',
                        transition: 'background-color var(--transition-fast)'
                      }}
                    >
                      <Avatar
                        name={conv.participant.name} src={conv.participant.avatar}
                        alt=""
                        style={{ width: '48px', height: '48px', borderRadius: '50%', objectFit: 'cover' }}
                      />
                      <div style={{ flex: 1, minWidth: 0 }}>
                        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                          <span style={{ fontWeight: 700, fontSize: 'var(--font-size-base)', color: 'var(--color-text-title)' }}>
                            {conv.participant.name}
                          </span>
                          <span style={{ fontSize: '0.75rem', color: 'var(--color-text-muted)' }}>
                            {conv.timestamp}
                          </span>
                        </div>
                        <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', margin: 0 }}>
                          {conv.lastMessage}
                        </p>
                      </div>
                    </button>
                  </li>
                );
              })}
            </ul>
          </nav>
        </Card>

        {/* Painel Direito: Janela de Conversa Ativa */}
        <Card style={{ display: 'flex', flexDirection: 'column', height: '100%', padding: 0, overflow: 'hidden' }}>
          {activeConversation ? (
            <>
              {/* Header do Chat */}
              <div
                style={{
                  padding: '16px 20px',
                  borderBottom: '1px solid var(--color-border)',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '14px',
                  backgroundColor: 'var(--color-bg-surface)'
                }}
              >
                <Avatar
                  name={activeConversation.participant.name} src={activeConversation.participant.avatar}
                  alt=""
                  style={{ width: '44px', height: '44px', borderRadius: '50%', objectFit: 'cover' }}
                />
                <div>
                  <h2 style={{ fontSize: 'var(--font-size-lg)', margin: 0 }}>
                    {activeConversation.participant.name}
                  </h2>
                  <span style={{ fontSize: '0.75rem', color: 'var(--color-success)', fontWeight: 600 }}>
                    {activeConversation.participant.city} - SE
                  </span>
                </div>
              </div>

              {/* Histórico de Mensagens */}
              <div
                style={{
                  flex: 1,
                  padding: '20px',
                  overflowY: 'auto',
                  display: 'flex',
                  flexDirection: 'column',
                  gap: '14px',
                  backgroundColor: 'var(--color-bg-app)'
                }}
              >
                {messages.map((msg) => (
                  <div
                    key={msg.id}
                    style={{
                      alignSelf: msg.isMe ? 'flex-end' : 'flex-start',
                      maxWidth: '75%',
                      display: 'flex',
                      flexDirection: 'column',
                      alignItems: msg.isMe ? 'flex-end' : 'flex-start'
                    }}
                  >
                    <div
                      style={{
                        padding: '12px 18px',
                        borderRadius: 'var(--radius-lg)',
                        backgroundColor: msg.isMe ? 'var(--color-secondary)' : '#FFFFFF',
                        color: msg.isMe ? '#FFFFFF' : 'var(--color-text-body)',
                        fontSize: 'var(--font-size-base)',
                        lineHeight: 1.5,
                        boxShadow: 'var(--shadow-sm)',
                        border: msg.isMe ? 'none' : '1px solid var(--color-border)'
                      }}
                    >
                      {msg.text}
                    </div>
                    <span style={{ fontSize: '0.75rem', color: 'var(--color-text-muted)', marginTop: '4px', display: 'flex', alignItems: 'center', gap: '4px' }}>
                      {msg.timestamp}
                      {msg.isMe && <CheckCheck size={14} color="var(--color-secondary)" />}
                    </span>
                  </div>
                ))}
                <div ref={messagesEndRef} />
              </div>

              {sendError && <p role="alert" style={{ padding: 16, color: 'var(--color-danger)' }}>{sendError}</p>}
              {/* Formulário de Envio de Mensagem */}
              <form
                onSubmit={handleSendMessage}
                style={{
                  padding: '16px 20px',
                  backgroundColor: 'var(--color-bg-surface)',
                  borderTop: '1px solid var(--color-border)',
                  display: 'flex',
                  gap: '12px',
                  alignItems: 'center'
                }}
              >
                <input
                  type="text"
                  placeholder="Digite sua mensagem para combinar a troca..."
                  value={inputText}
                  onChange={(e) => setInputText(e.target.value)}
                  aria-label="Digite sua mensagem"
                  disabled={sending}
                  maxLength={4000}
                  style={{ flex: 1, borderRadius: 'var(--radius-full)', padding: '12px 20px' }}
                />
                <Button
                  type="submit"
                  variant="primary"
                  icon={Send}
                  ariaLabel="Enviar mensagem"
                  disabled={!inputText.trim() || !activeConvId}
                  isLoading={sending}
                >
                  Enviar
                </Button>
              </form>
            </>
          ) : (
            <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <p style={{ color: 'var(--color-text-muted)' }}>Selecione uma conversa para começar.</p>
            </div>
          )}
        </Card>
      </div>
    </div>
  );
}
