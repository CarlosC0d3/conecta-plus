import React from 'react';
import { Link } from 'react-router-dom';
import { Bell, Menu, User } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';

export default function Header({ onToggleSidebar }) {
  const { user } = useAuth();

  return (
    <header
      style={{
        height: '70px',
        backgroundColor: 'var(--color-bg-surface)',
        borderBottom: '1px solid var(--color-border)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        padding: '0 24px',
        position: 'sticky',
        top: 0,
        zIndex: 30
      }}
    >
      {/* Botão de Menu para Telas Menores */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
        <button
          onClick={onToggleSidebar}
          aria-label="Abrir menu de navegação"
          style={{
            padding: '8px',
            borderRadius: 'var(--radius-sm)',
            border: '1px solid var(--color-border)',
            display: 'none'
          }}
          className="mobile-menu-btn"
        >
          <Menu size={24} aria-hidden="true" />
        </button>

        <span style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', fontWeight: 500 }}>
          Plataforma Conecta+ Sergipe
        </span>
      </div>

      {/* Ações da Direita: Notificações e Perfil */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
        {/* Notificações */}
        <Link
          to="/app/notificacoes"
          aria-label="Ver notificações (2 novas)"
          style={{
            position: 'relative',
            padding: '8px',
            borderRadius: 'var(--radius-full)',
            backgroundColor: 'var(--color-secondary-light)',
            color: 'var(--color-secondary)',
            display: 'inline-flex',
            alignItems: 'center',
            justifyContent: 'center',
            textDecoration: 'none'
          }}
        >
          <Bell size={20} aria-hidden="true" />
          <span
            style={{
              position: 'absolute',
              top: '4px',
              right: '4px',
              width: '10px',
              height: '10px',
              borderRadius: '50%',
              backgroundColor: 'var(--color-primary)',
              border: '2px solid #FFFFFF'
            }}
          />
        </Link>

        {/* Card do Usuário Logado */}
        <Link
          to="/app/perfil"
          aria-label={`Perfil de ${user?.name || 'Carlos César'}`}
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '10px',
            textDecoration: 'none',
            padding: '4px 10px',
            borderRadius: 'var(--radius-full)',
            border: '1px solid var(--color-border)',
            backgroundColor: 'var(--color-bg-surface)'
          }}
        >
          {user?.avatar ? (
            <img
              src={user.avatar}
              alt=""
              style={{
                width: '38px',
                height: '38px',
                borderRadius: '50%',
                objectFit: 'cover'
              }}
            />
          ) : (
            <div
              style={{
                width: '38px',
                height: '38px',
                borderRadius: '50%',
                backgroundColor: 'var(--color-secondary-light)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                color: 'var(--color-secondary)'
              }}
            >
              <User size={20} />
            </div>
          )}
          <div style={{ textAlign: 'left' }}>
            <span
              style={{
                display: 'block',
                fontWeight: 700,
                fontSize: 'var(--font-size-sm)',
                color: 'var(--color-text-title)',
                lineHeight: 1.2
              }}
            >
              {user?.name || 'Carlos César'}
            </span>
            <span
              style={{
                display: 'block',
                fontSize: '0.75rem',
                color: 'var(--color-text-muted)',
                lineHeight: 1.2
              }}
            >
              Aracaju - SE
            </span>
          </div>
        </Link>
      </div>
    </header>
  );
}

