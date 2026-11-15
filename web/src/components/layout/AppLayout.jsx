import React, { useState } from 'react';
import { Outlet } from 'react-router-dom';
import Sidebar from './Sidebar';
import Header from './Header';
import AccessibilityBar from '../common/AccessibilityBar';

export default function AppLayout() {
  const [isSidebarOpen, setIsSidebarOpen] = useState(false);

  return (
    <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column', backgroundColor: 'var(--color-bg-app)' }}>
      {/* Barra de Acessibilidade Superior */}
      <AccessibilityBar />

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
    </div>
  );
}

