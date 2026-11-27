import React, { createContext, useContext, useState, useEffect } from 'react';
import api from '../services/api';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => {
    const saved = localStorage.getItem('conecta_current_user');
    try { return saved ? JSON.parse(saved) : null; } catch { localStorage.removeItem('conecta_current_user'); return null; }
  });
  const [token, setToken] = useState(() => localStorage.getItem('conecta_token') || null);
  const [isLoading, setIsLoading] = useState(true);

  // Validação ou carregamento inicial de sessão
  useEffect(() => {
    let cancelled = false;
    async function loadUserSession() {
      if (token) {
        try {
          const profile = await api.getMe();
          if (cancelled) return;
          setUser(profile);
          localStorage.setItem('conecta_current_user', JSON.stringify(profile));
        } catch (error) {
          if (!cancelled && [401, 403].includes(error.status)) logout();
        }
      }
      if (!cancelled) setIsLoading(false);
    }
    loadUserSession();
    return () => { cancelled = true; };
  }, [token]);

  const login = async (email, password) => {
    const response = await api.login({ email, password });
    if (response && response.token) {
      setToken(response.token);
      setUser(response.profile);
      localStorage.setItem('conecta_token', response.token);
      localStorage.setItem('conecta_current_user', JSON.stringify(response.profile));
      return response.profile;
    }
    throw new Error('Falha no login: dados inválidos.');
  };

  const register = async (userData) => {
    const response = await api.register(userData);
    if (response && response.token) {
      setToken(response.token);
      setUser(response.profile);
      localStorage.setItem('conecta_token', response.token);
      localStorage.setItem('conecta_current_user', JSON.stringify(response.profile));
      return response.profile;
    }
    throw new Error('Falha no cadastro: não foi possível criar sua conta.');
  };

  const logout = () => {
    setToken(null);
    setUser(null);
    localStorage.removeItem('conecta_token');
    localStorage.removeItem('conecta_current_user');
  };

  const updateProfile = async (updatedData) => {
    const updated = await api.updateProfile(updatedData);
    setUser(updated);
    localStorage.setItem('conecta_current_user', JSON.stringify(updated));
    return updated;
  };

  return (
    <AuthContext.Provider
      value={{
        user,
        token,
        isAuthenticated: !!token && !!user,
        isLoading,
        login,
        register,
        logout,
        updateProfile
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth deve ser utilizado dentro de um AuthProvider');
  }
  return context;
}
