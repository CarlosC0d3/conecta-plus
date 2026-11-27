import ConnectionsPage from '../pages/Connections/ConnectionsPage';
import React from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import LandingPage from '../pages/Landing/LandingPage';
import LoginPage from '../pages/Auth/LoginPage';
import RegisterPage from '../pages/Auth/RegisterPage';
import AppLayout from '../components/layout/AppLayout';
import DashboardPage from '../pages/Dashboard/DashboardPage';
import ExplorePage from '../pages/Explore/ExplorePage';
import MatchesPage from '../pages/Matches/MatchesPage';
import MessagesPage from '../pages/Messages/MessagesPage';
import NotificationsPage from '../pages/Notifications/NotificationsPage';
import ProfilePage from '../pages/Profile/ProfilePage';
import SettingsPage from '../pages/Settings/SettingsPage';
import { useAuth } from '../context/AuthContext';
import Card from '../components/ui/Card';
import Button from '../components/ui/Button';

// Componente para Proteção de Rotas Privadas
function PrivateRoute({ children }) {
  const { isAuthenticated, isLoading } = useAuth();

  if (isLoading) {
    return (
      <div style={{ minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <p style={{ fontSize: 'var(--font-size-lg)', fontWeight: 600 }}>Carregando sessão do Conecta+...</p>
      </div>
    );
  }

  // Permitir acesso com fallback amigável
  if (!isAuthenticated) {
    return <Navigate to="/login" replace />;
  }

  return children;
}

// Página 404 Acessível
function NotFoundPage() {
  return (
    <div style={{ minHeight: '80vh', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '24px' }}>
      <Card style={{ maxWidth: '480px', textAlign: 'center', padding: '40px' }}>
        <h1 style={{ fontSize: 'var(--font-size-3xl)', marginBottom: '12px' }}>Página Não Encontrada</h1>
        <p style={{ color: 'var(--color-text-muted)', marginBottom: '24px' }}>
          O endereço que você tentou acessar não existe ou foi alterado.
        </p>
        <Button variant="primary" onClick={() => window.location.href = '/'}>
          Voltar para a Página Inicial
        </Button>
      </Card>
    </div>
  );
}

export default function AppRoutes() {
  return (
    <Routes>
      {/* Rotas Públicas */}
      <Route path="/" element={<LandingPage />} />
      <Route path="/login" element={<LoginPage />} />
      <Route path="/cadastro" element={<RegisterPage />} />

      {/* Rotas da Aplicação Privada (com Layout e Barra de Acessibilidade) */}
      <Route
        path="/app"
        element={
          <PrivateRoute>
            <AppLayout />
          </PrivateRoute>
        }
      >
        <Route index element={<DashboardPage />} />
        <Route path="conexoes" element={<ConnectionsPage />} />
        <Route path="explorar" element={<ExplorePage />} />
        <Route path="favoritos" element={<ExplorePage favoritesOnly />} />
        <Route path="matches" element={<MatchesPage />} />
        <Route path="mensagens" element={<MessagesPage />} />
        <Route path="notificacoes" element={<NotificationsPage />} />
        <Route path="perfil" element={<ProfilePage />} />
        <Route path="configuracoes" element={<SettingsPage />} />
      </Route>

      {/* Rota 404 */}
      <Route path="*" element={<NotFoundPage />} />
    </Routes>
  );
}
