import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Mail, Lock, AlertCircle, ArrowLeft } from 'lucide-react';
import Logo from '../../components/common/Logo';
import Input from '../../components/ui/Input';
import Button from '../../components/ui/Button';
import Card from '../../components/ui/Card';
import AccessibilityBar from '../../components/common/AccessibilityBar';
import { useAuth } from '../../context/AuthContext';

export default function LoginPage() {
  const navigate = useNavigate();
  const { login } = useAuth();

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [isLoading, setIsLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');

    if (!email.trim() || !password.trim()) {
      setError('Por favor, preencha todos os campos obrigatórios.');
      return;
    }

    setIsLoading(true);
    try {
      await login(email, password);
      navigate('/app');
    } catch (err) {
      setError(err.message || 'E-mail ou senha incorretos. Tente novamente.');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column', backgroundColor: 'var(--color-bg-app)' }}>
      <AccessibilityBar />

      <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '32px 16px' }}>
        <div style={{ width: '100%', maxWidth: '440px' }}>
          <div style={{ marginBottom: '24px', textAlign: 'center' }}>
            <Logo size="large" showSlogan to="/" />
          </div>

          <Card style={{ padding: '36px 28px' }}>
            <h1 style={{ fontSize: 'var(--font-size-2xl)', marginBottom: '8px', textAlign: 'center' }}>
              Entrar na sua conta
            </h1>
            <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', textAlign: 'center', marginBottom: '24px' }}>
              Acesse o Conecta+ para ver suas mensagens e novos matches
            </p>

            {error && (
              <div
                role="alert"
                style={{
                  backgroundColor: 'var(--color-danger-bg)',
                  color: 'var(--color-danger)',
                  border: '1px solid var(--color-danger)',
                  padding: '12px 16px',
                  borderRadius: 'var(--radius-sm)',
                  marginBottom: '20px',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px',
                  fontSize: 'var(--font-size-sm)',
                  fontWeight: 600
                }}
              >
                <AlertCircle size={20} style={{ flexShrink: 0 }} />
                <span>{error}</span>
              </div>
            )}

            <form onSubmit={handleSubmit}>
              <Input
                label="Seu E-mail"
                id="login-email"
                type="email"
                placeholder="exemplo@email.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                icon={Mail}
                required
              />

              <Input
                label="Sua Senha"
                id="login-password"
                type="password"
                placeholder="Digite sua senha"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                icon={Lock}
                required
              />

              <Button
                type="submit"
                variant="primary"
                fullWidth
                size="large"
                isLoading={isLoading}
                style={{ marginTop: '12px' }}
              >
                Entrar no Conecta+
              </Button>
            </form>

            <div style={{ marginTop: '24px', textAlign: 'center', borderTop: '1px solid var(--color-border)', paddingTop: '20px' }}>
              <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)' }}>
                Ainda não faz parte?{' '}
                <Link to="/cadastro" style={{ fontWeight: 700 }}>
                  Criar conta gratuita
                </Link>
              </p>
            </div>
          </Card>

          <div style={{ marginTop: '16px', textAlign: 'center' }}>
            <Link to="/" style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', textDecoration: 'none' }}>
              <ArrowLeft size={16} /> Voltar para a página inicial
            </Link>
          </div>
        </div>
      </div>
    </div>
  );
}

