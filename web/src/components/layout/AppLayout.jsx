import React, { useState } from 'react';
import { Outlet, NavLink } from 'react-router-dom';
import { Home, Search, Users, MessageSquare, User } from 'lucide-react';
import Sidebar from './Sidebar';
import Header from './Header';

export default function AppLayout() {
  const [isSidebarOpen, setIsSidebarOpen] = useState(false);

  return (
    <div className="app-shell" style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column', backgroundColor: 'var(--color-bg-app)' }}>
      {/* Barra de Acessibilidade Superior */}

      <div style={{ display: 'flex', flex: 1 }}>
        {/* Barra Lateral */}
        <Sidebar isOpen={isSidebarOpen} onClose={() => setIsSidebarOpen(false)} />

        {/* Área Principal de Conteúdo */}
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <Header onToggleSidebar={() => setIsSidebarOpen((prev) => !prev)} />
          
          <main id="main-content" tabIndex="-1" style={{ flex: 1, padding: '24px', maxWidth: '1440px', width: '100%', margin: '0 auto' }}>
            <Outlet />
          </main>
        </div>
      </div>
      <nav className="mobile-bottom-nav" aria-label="Navegação rápida">
        {[[Home,'/app','Início'],[Search,'/app/explorar','Explorar'],[Users,'/app/conexoes','Conexões'],[MessageSquare,'/app/mensagens','Conversas'],[User,'/app/perfil','Perfil']].map(([Icon,to,label]) => <NavLink key={to} to={to} end={to === '/app'}><Icon size={22} aria-hidden="true"/><span>{label}</span></NavLink>)}
      </nav>
    </div>
  );
}
