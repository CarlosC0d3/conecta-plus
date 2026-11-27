import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Mail, Lock, AlertCircle, ArrowLeft, KeyRound, CheckCircle2, X } from 'lucide-react';
import Logo from '../../components/common/Logo';
import Input from '../../components/ui/Input';
import Button from '../../components/ui/Button';
import Card from '../../components/ui/Card';
import { useAuth } from '../../context/AuthContext';
import api from '../../services/api';

export default function LoginPage() {
  const navigate = useNavigate();
  const { login } = useAuth();

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [isLoading, setIsLoading] = useState(false);

  // Estados de recuperação de senha
  const [showForgotModal, setShowForgotModal] = useState(false);
  const [forgotEmail, setForgotEmail] = useState('');
  const [forgotStep, setForgotStep] = useState(1); // 1 = solicitar email, 2 = código + nova senha
  const [resetCode, setResetCode] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [forgotBusy, setForgotBusy] = useState(false);
  const [forgotMsg, setForgotMsg] = useState(null);
  const [forgotErr, setForgotErr] = useState('');

  const handleForgotSubmit = async (e) => {
    e.preventDefault();
    setForgotErr('');
    setForgotMsg(null);
    if (!forgotEmail.trim()) {
      setForgotErr('Informe seu e-mail cadastrado.');
      return;
    }
    setForgotBusy(true);
    try {
      const res = await api.forgotPassword(forgotEmail.trim());
      setForgotMsg(res.message || 'Se houver uma conta, você receberá as instruções por e-mail.');

      setForgotStep(2);
    } catch (err) {
      setForgotErr(err.message || 'Não foi possível solicitar a recuperação. Tente novamente.');
    } finally {
      setForgotBusy(false);
    }
  };

  const handleResetSubmit = async (e) => {
    e.preventDefault();
    setForgotErr('');
    setForgotMsg(null);
    if (!resetCode.trim() || !newPassword.trim()) {
      setForgotErr('Preencha o código e a nova senha.');
      return;
    }
    if (newPassword.length < 8) {
      setForgotErr('A nova senha deve ter no mínimo 8 caracteres.');
      return;
    }
    setForgotBusy(true);
    try {
      const res = await api.resetPassword(forgotEmail.trim(), resetCode.trim(), newPassword);
      setForgotMsg(res.message || 'Senha redefinida com sucesso!');
      setEmail(forgotEmail.trim());
      setTimeout(() => {
        setShowForgotModal(false);
        setForgotStep(1);
        setForgotMsg(null);
        setNewPassword('');
        setResetCode('');
      }, 2000);
    } catch (err) {
      setForgotErr(err.message || 'Falha ao redefinir a senha. Verifique o código.');
    } finally {
      setForgotBusy(false);
    }
  };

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

      <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '32px 16px' }}>
        <div className="auth-shell" style={{ width: '100%', maxWidth: '440px' }}>
<img className="auth-photo" src="/assets/design/02-boas-vindas.jpg" alt="Pessoa usando um celular — imagem ilustrativa"/><div className="auth-content">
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

              <div style={{ textAlign: 'right', marginTop: '-8px', marginBottom: '16px' }}>
                <button
                  type="button"
                  onClick={() => {
                    setForgotEmail(email);
                    setShowForgotModal(true);
                    setForgotStep(1);
                    setForgotErr('');
                    setForgotMsg(null);
                  }}
                  style={{
                    background: 'none',
                    border: 'none',
                    color: 'var(--color-primary)',
                    fontSize: 'var(--font-size-sm)',
                    fontWeight: 600,
                    cursor: 'pointer',
                    textDecoration: 'underline'
                  }}
                >
                  Esqueceu sua senha?
                </button>
              </div>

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
        </div></div>
      </div>

      {showForgotModal && (
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="forgot-modal-title"
          style={{
            position: 'fixed',
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            backgroundColor: 'rgba(0, 0, 0, 0.6)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            padding: '16px',
            zIndex: 1000
          }}
        >
          <div
            style={{
              backgroundColor: 'var(--color-bg-card)',
              borderRadius: 'var(--radius-md)',
              maxWidth: '460px',
              width: '100%',
              padding: '28px',
              boxShadow: '0 20px 25px -5px rgba(0, 0, 0, 0.3)',
              position: 'relative'
            }}
          >
            <button
              onClick={() => setShowForgotModal(false)}
              aria-label="Fechar janela"
              style={{
                position: 'absolute',
                top: '16px',
                right: '16px',
                background: 'none',
                border: 'none',
                cursor: 'pointer',
                color: 'var(--color-text-muted)',
                padding: '8px'
              }}
            >
              <X size={22} />
            </button>

            <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '16px' }}>
              <div
                style={{
                  width: '42px',
                  height: '42px',
                  borderRadius: '50%',
                  backgroundColor: 'var(--color-primary-bg)',
                  color: 'var(--color-primary)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center'
                }}
              >
                <KeyRound size={22} />
              </div>
              <div>
                <h2 id="forgot-modal-title" style={{ fontSize: 'var(--font-size-lg)', fontWeight: 700, margin: 0 }}>
                  Recuperação de Senha
                </h2>
                <p style={{ margin: 0, fontSize: 'var(--font-size-xs)', color: 'var(--color-text-muted)' }}>
                  {forgotStep === 1 ? 'Passo 1 de 2: Confirmação de e-mail' : 'Passo 2 de 2: Nova senha'}
                </p>
              </div>
            </div>

            {forgotErr && (
              <div
                role="alert"
                style={{
                  backgroundColor: 'var(--color-danger-bg)',
                  color: 'var(--color-danger)',
                  padding: '10px 14px',
                  borderRadius: 'var(--radius-sm)',
                  marginBottom: '16px',
                  fontSize: 'var(--font-size-sm)',
                  fontWeight: 600,
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px'
                }}
              >
                <AlertCircle size={18} />
                <span>{forgotErr}</span>
              </div>
            )}

            {forgotMsg && (
              <div
                style={{
                  backgroundColor: 'var(--color-success-bg, #ecfdf5)',
                  color: 'var(--color-success, #059669)',
                  padding: '10px 14px',
                  borderRadius: 'var(--radius-sm)',
                  marginBottom: '16px',
                  fontSize: 'var(--font-size-sm)',
                  fontWeight: 600,
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px'
                }}
              >
                <CheckCircle2 size={18} />
                <span>{forgotMsg}</span>
              </div>
            )}

            {forgotStep === 1 ? (
              <form onSubmit={handleForgotSubmit}>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)', marginBottom: '16px' }}>
                  Informe o e-mail cadastrado na plataforma para gerarmos o seu código de redefinição de senha:
                </p>
                <Input
                  label="E-mail cadastrado"
                  type="email"
                  placeholder="exemplo@email.com"
                  value={forgotEmail}
                  onChange={(e) => setForgotEmail(e.target.value)}
                  icon={Mail}
                  required
                />
                <div style={{ display: 'flex', gap: '12px', marginTop: '20px' }}>
                  <Button
                    type="button"
                    variant="outline"
                    onClick={() => setShowForgotModal(false)}
                    style={{ flex: 1 }}
                  >
                    Cancelar
                  </Button>
                  <Button
                    type="submit"
                    variant="primary"
                    isLoading={forgotBusy}
                    style={{ flex: 1 }}
                  >
                    Gerar Código
                  </Button>
                </div>
              </form>
            ) : (
              <form onSubmit={handleResetSubmit}>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)', marginBottom: '16px' }}>
                  Insira o código recebido por e-mail e defina sua nova senha de acesso:
                </p>
                <Input
                  label="Código de verificação"
                  type="text"
                  placeholder="Cole o código recebido"
                  value={resetCode}
                  onChange={(e) => setResetCode(e.target.value)}
                  icon={KeyRound}
                  required
                />
                <Input
                  label="Nova Senha"
                  type="password"
                  placeholder="Mínimo de 8 caracteres"
                  value={newPassword}
                  onChange={(e) => setNewPassword(e.target.value)}
                  icon={Lock}
                  required
                />
                <div style={{ display: 'flex', gap: '12px', marginTop: '20px' }}>
                  <Button
                    type="button"
                    variant="outline"
                    onClick={() => setForgotStep(1)}
                    style={{ flex: 1 }}
                  >
                    Voltar
                  </Button>
                  <Button
                    type="submit"
                    variant="primary"
                    isLoading={forgotBusy}
                    style={{ flex: 1 }}
                  >
                    Redefinir Senha
                  </Button>
                </div>
              </form>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
