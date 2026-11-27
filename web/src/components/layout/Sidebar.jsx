import React from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import { 
  Home, 
  Search, 
  Heart, 
  MessageSquare, 
  Bell, 
  User, 
  Settings, 
  LogOut 
} from 'lucide-react';
import Logo from '../common/Logo';
import { useAuth } from '../../context/AuthContext';

export default function Sidebar({ isOpen, onClose }) {
  const { logout } = useAuth();
  const navigate = useNavigate();

  const handleLogout = () => {
    logout();
    navigate('/');
  };

  const navLinks = [
    { to: '/app', label: 'Início', icon: Home, end: true },
    { to: '/app/explorar', label: 'Explorar pessoas', icon: Search },
    { to: '/app/matches', label: 'Afinidades', icon: Heart },
    { to: '/app/conexoes', label: 'Minhas conexões', icon: User },
    { to: '/app/favoritos', label: 'Favoritos', icon: Heart },
    { to: '/app/mensagens', label: 'Mensagens', icon: MessageSquare },
    { to: '/app/notificacoes', label: 'Notificações', icon: Bell },
    { to: '/app/perfil', label: 'Meu perfil', icon: User },
    { to: '/app/configuracoes', label: 'Configurações', icon: Settings }
  ];

  return (
    <>
      {/* Backdrop mobile */}
      {isOpen && (
        <div
          onClick={onClose}
          aria-hidden="true"
          style={{
            position: 'fixed',
            inset: 0,
            backgroundColor: 'rgba(0,0,0,0.5)',
            zIndex: 40,
            display: 'block'
          }}
        />
      )}

      <aside className={`app-sidebar ${isOpen ? 'is-open' : ''}`}
        aria-label="Navegação Principal"
        style={{
          width: '244px',
          backgroundColor: 'var(--color-bg-sidebar)',
          borderRight: '1px solid var(--color-border)',
          display: 'flex',
          flexDirection: 'column',
          height: '100dvh', flexShrink: 0,
          position: 'sticky',
          top: 0,
          zIndex: 50,
          transition: 'transform var(--transition-normal)'
        }}
      >
        {/* Topo da Sidebar com Logo */}
        <div style={{ padding: '24px 20px', borderBottom: '1px solid var(--color-border)' }}>
          <Logo size="medium" to="/app" />
        </div>

        {/* Links de Navegação */}
        <nav style={{ flex: 1, padding: '20px 12px', overflowY: 'auto' }}>
          <ul style={{ listStyle: 'none', display: 'flex', flexDirection: 'column', gap: '6px' }}>
            {navLinks.map((item) => {
              const Icon = item.icon;
              return (
                <li key={item.to}>
                  <NavLink
                    to={item.to}
                    end={item.end}
                    onClick={onClose}
                    style={({ isActive }) => ({
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'space-between',
                      padding: '12px 16px',
                      borderRadius: 'var(--radius-md)',
                      textDecoration: 'none',
                      fontSize: 'var(--font-size-base)',
                      fontWeight: isActive ? 700 : 500,
                      color: isActive ? 'var(--color-primary)' : 'var(--color-text-body)',
                      backgroundColor: isActive ? 'var(--color-primary-light)' : 'transparent',
                      transition: 'all var(--transition-fast)'
                    })}
                  >
                    <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                      <Icon size={22} aria-hidden="true" />
                      <span>{item.label}</span>
                    </div>

                    {item.badge && (
                      <span
                        style={{
                          backgroundColor: 'var(--color-primary)',
                          color: '#FFFFFF',
                          fontSize: '0.75rem',
                          fontWeight: 700,
                          borderRadius: 'var(--radius-full)',
                          padding: '2px 8px',
                          lineHeight: 1
                        }}
                      >
                        {item.badge}
                      </span>
                    )}
                  </NavLink>
                </li>
              );
            })}
          </ul>
        </nav>

        {/* Rodapé da Sidebar com Botão Sair */}
        <div style={{ padding: '16px 12px', borderTop: '1px solid var(--color-border)' }}>
          <button
            onClick={handleLogout}
            aria-label="Encerrar sessão"
            style={{
              width: '100%',
              display: 'flex',
              alignItems: 'center',
              gap: '12px',
              padding: '12px 16px',
              borderRadius: 'var(--radius-md)',
              color: 'var(--color-text-muted)',
              fontSize: 'var(--font-size-base)',
              fontWeight: 600,
              textAlign: 'left'
            }}
          >
            <LogOut size={20} aria-hidden="true" />
            <span>Sair</span>
          </button>
        </div>
      </aside>
    </>
  );
}
