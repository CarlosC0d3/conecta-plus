import React, { useState, useEffect } from 'react';
import { Bell, Check, UserPlus, Heart, MessageSquare } from 'lucide-react';
import Card from '../../components/ui/Card';
import Button from '../../components/ui/Button';
import api from '../../services/api';

export default function NotificationsPage() {
  const [notifications, setNotifications] = useState([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    async function loadNotifications() {
      try {
        const data = await api.getNotifications();
        setNotifications(data || []);
      } catch (err) {
        console.error('Erro ao carregar notificações:', err);
      } finally {
        setIsLoading(false);
      }
    }
    loadNotifications();
  }, []);

  const markAllRead = async () => {
    setNotifications((prev) => prev.map((n) => ({ ...n, read: true })));
    try {
      await api.markAllNotificationsAsRead();
    } catch (err) {
      console.error(err);
    }
  };

  const getIcon = (type) => {
    if (type === 'request') return <UserPlus size={20} color="var(--color-primary)" />;
    if (type === 'match') return <Heart size={20} color="var(--color-secondary)" />;
    return <MessageSquare size={20} color="var(--color-info)" />;
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px', maxWidth: '800px', margin: '0 auto' }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '12px' }}>
        <div>
          <h1 style={{ fontSize: 'var(--font-size-3xl)' }}>Notificações</h1>
          <p style={{ color: 'var(--color-text-muted)', fontSize: 'var(--font-size-base)' }}>
            Atualizações importantes sobre suas solicitações, novos matches e mensagens.
          </p>
        </div>

        <Button variant="ghost" size="small" onClick={markAllRead} icon={Check}>
          Marcar todas como lidas
        </Button>
      </div>

      {isLoading ? (
        <Card style={{ textAlign: 'center', padding: '40px' }}>
          <p>Carregando notificações...</p>
        </Card>
      ) : notifications.length === 0 ? (
        <Card style={{ textAlign: 'center', padding: '40px' }}>
          <Bell size={40} style={{ margin: '0 auto 12px', color: 'var(--color-text-muted)' }} />
          <p style={{ color: 'var(--color-text-muted)' }}>Você não possui notificações no momento.</p>
        </Card>
      ) : (
        <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
          {notifications.map((n) => (
            <Card
              key={n.id}
              style={{
                display: 'flex',
                alignItems: 'flex-start',
                gap: '16px',
                padding: '20px',
                borderLeft: n.read ? '1px solid var(--color-border)' : '4px solid var(--color-primary)',
                backgroundColor: n.read ? 'var(--color-bg-surface)' : 'var(--color-primary-light)'
              }}
            >
              <div
                style={{
                  width: '44px',
                  height: '44px',
                  borderRadius: '50%',
                  backgroundColor: '#FFFFFF',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  boxShadow: 'var(--shadow-sm)',
                  flexShrink: 0
                }}
              >
                {getIcon(n.type)}
              </div>

              <div style={{ flex: 1 }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '4px' }}>
                  <h2 style={{ fontSize: 'var(--font-size-base)', fontWeight: 700 }}>{n.title}</h2>
                  <span style={{ fontSize: '0.75rem', color: 'var(--color-text-muted)' }}>{n.time}</span>
                </div>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)', margin: 0 }}>
                  {n.message}
                </p>
              </div>
            </Card>
          ))}
        </div>
      )}
    </div>
  );
}

