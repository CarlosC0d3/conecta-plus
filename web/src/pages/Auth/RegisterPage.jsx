import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Mail, Lock, User, MapPin, Calendar, Check, ArrowRight, ArrowLeft, AlertCircle } from 'lucide-react';
import Logo from '../../components/common/Logo';
import Input from '../../components/ui/Input';
import Button from '../../components/ui/Button';
import Card from '../../components/ui/Card';
import { useAuth } from '../../context/AuthContext';

const AVAILABLE_SKILLS = [
  'Costura',
  'Culinária',
  'Informática',
  'Artesanato',
  'Música',
  'Jardinagem',
  'Reparos',
  'Fotografia',
  'Bordado',
  'Contação de Histórias'
];

export default function RegisterPage() {
  const navigate = useNavigate();
  const { register } = useAuth();

  const [step, setStep] = useState(1);
  const [formData, setFormData] = useState({
    fullName: '',
    email: '',
    password: '',
    birthDate: '',
    city: 'Aracaju',
    state: 'SE',
    neighborhood: '',
    skills: [],
    interests: []
  });
  const [error, setError] = useState('');
  const [isLoading, setIsLoading] = useState(false);

  const toggleSkill = (skill) => {
    setFormData((prev) => {
      const exists = prev.skills.includes(skill);
      return {
        ...prev,
        skills: exists ? prev.skills.filter((s) => s !== skill) : [...prev.skills, skill]
      };
    });
  };

  const toggleInterest = (interest) => {
    setFormData((prev) => {
      const exists = prev.interests.includes(interest);
      return {
        ...prev,
        interests: exists ? prev.interests.filter((i) => i !== interest) : [...prev.interests, interest]
      };
    });
  };

  const handleNextStep = (e) => {
    e.preventDefault();
    setError('');

    if (step === 1) {
      if (!formData.fullName.trim() || !formData.email.trim() || !formData.password.trim()) {
        setError('Preencha nome completo, e-mail e senha.');
        return;
      }
      if (formData.password.length < 6) {
        setError('A senha deve ter pelo menos 6 caracteres.');
        return;
      }
      if (!formData.birthDate || !formData.neighborhood.trim()) {
        setError('Preencha sua data de nascimento e seu bairro ou povoado.');
        return;
      }
      const birthday = new Date(formData.birthDate + 'T00:00:00');
      const limit = new Date();
      limit.setFullYear(limit.getFullYear() - 50);
      if (birthday > limit) {
        setError('O Conecta+ é destinado a pessoas com 50 anos ou mais.');
        return;
      }
      setStep(2);
    } else if (step === 2) {
      if (formData.skills.length === 0) {
        setError('Por favor, selecione ao menos uma habilidade que você sabe fazer.');
        return;
      }
      setStep(3);
    }
  };

  const handleFinalSubmit = async () => {
    setError('');
    setIsLoading(true);

    try {
      await register({ ...formData, neighborhood: formData.neighborhood.trim() });
      navigate('/app');
    } catch (err) {
      setError(err.message || 'Erro ao registrar sua conta.');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column', backgroundColor: 'var(--color-bg-app)' }}>

      <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '32px 16px' }}>
        <div className="auth-shell" style={{ width: '100%', maxWidth: '520px' }}>
<img className="auth-photo" src="/assets/design/02-boas-vindas.jpg" alt="Pessoa usando um celular — imagem ilustrativa"/><div className="auth-content">
          <div style={{ marginBottom: '20px', textAlign: 'center' }}>
            <Logo size="large" showSlogan to="/" />
          </div>

          <Card style={{ padding: '36px 32px' }}>
            {/* Indicador de Passos */}
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '24px' }}>
              <span style={{ fontSize: 'var(--font-size-sm)', fontWeight: 700, color: 'var(--color-secondary)' }}>
                Passo {step} de 3
              </span>
              <div style={{ display: 'flex', gap: '6px' }}>
                {[1, 2, 3].map((s) => (
                  <div
                    key={s}
                    style={{
                      width: '28px',
                      height: '6px',
                      borderRadius: '4px',
                      backgroundColor: s <= step ? 'var(--color-primary)' : 'var(--color-border)'
                    }}
                  />
                ))}
              </div>
            </div>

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
                <AlertCircle size={20} />
                <span>{error}</span>
              </div>
            )}

            {/* Passo 1: Informações Básicas */}
            {step === 1 && (
              <form onSubmit={handleNextStep}>
                <h1 style={{ fontSize: 'var(--font-size-2xl)', marginBottom: '8px' }}>
                  Criar conta no Conecta+
                </h1>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', marginBottom: '24px' }}>
                  Preencha seus dados para começar a participar do piloto
                </p>

                <Input
                  label="Nome Completo"
                  id="reg-name"
                  placeholder="Ex: Maria Silva"
                  value={formData.fullName}
                  onChange={(e) => setFormData({ ...formData, fullName: e.target.value })}
                  icon={User}
                  required
                />

                <Input
                  label="E-mail"
                  id="reg-email"
                  type="email"
                  placeholder="seuemail@exemplo.com"
                  value={formData.email}
                  onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                  icon={Mail}
                  required
                />

                <Input
                  label="Senha de Acesso"
                  id="reg-password"
                  type="password"
                  placeholder="Mínimo 6 dígitos"
                  value={formData.password}
                  onChange={(e) => setFormData({ ...formData, password: e.target.value })}
                  icon={Lock}
                  required
                />

                <Input label="Data de nascimento" id="reg-birth-date" type="date"
                  value={formData.birthDate} onChange={(e) => setFormData({ ...formData, birthDate: e.target.value })}
                  icon={Calendar} autoComplete="bday" required helperText="Para participar, você precisa ter 50 anos ou mais." />

                <div style={{ marginBottom: '16px' }}>
                  <label htmlFor="reg-city" style={{ display: 'block', fontWeight: 600, marginBottom: '6px' }}>
                    Sua Cidade em Sergipe
                  </label>
                  <select
                    id="reg-city"
                    value={formData.city}
                    onChange={(e) => setFormData({ ...formData, city: e.target.value })}
                  >
                    <option value="Aracaju">Aracaju - SE</option>
                    <option value="São Cristóvão">São Cristóvão - SE</option>
                    <option value="Nossa Senhora do Socorro">Nossa Senhora do Socorro - SE</option>
                    <option value="Lagarto">Lagarto - SE</option>
                    <option value="Itabaiana">Itabaiana - SE</option>
                    <option value="Estância">Estância - SE</option>
                  </select>
                </div>

                <Input label="Estado" id="reg-state" value="Sergipe (SE)" readOnly />
                <Input label="Bairro ou povoado" id="reg-neighborhood" placeholder="Ex: Atalaia ou nome do povoado"
                  value={formData.neighborhood} onChange={(e) => setFormData({ ...formData, neighborhood: e.target.value })}
                  icon={MapPin} maxLength={100} required />

                <Button type="submit" variant="primary" fullWidth size="large" icon={ArrowRight} iconPosition="right" style={{ marginTop: '12px' }}>
                  Avançar para Habilidades
                </Button>
              </form>
            )}

            {/* Passo 2: O que você sabe fazer? */}
            {step === 2 && (
              <div>
                <h1 style={{ fontSize: 'var(--font-size-2xl)', marginBottom: '8px' }}>
                  O que você sabe fazer?
                </h1>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', marginBottom: '24px' }}>
                  Selecione as opções ou adicione conhecimentos que você gostaria de ensinar ou trocar
                </p>

                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px', marginBottom: '24px' }}>
                  {AVAILABLE_SKILLS.map((skill) => {
                    const isSelected = formData.skills.includes(skill);
                    return (
                      <button
                        key={skill}
                        type="button"
                        onClick={() => toggleSkill(skill)}
                        aria-pressed={isSelected}
                        style={{
                          padding: '12px',
                          borderRadius: 'var(--radius-md)',
                          border: isSelected ? '2px solid var(--color-secondary)' : '1px solid var(--color-border)',
                          backgroundColor: isSelected ? 'var(--color-secondary)' : 'var(--color-bg-surface)',
                          color: isSelected ? '#FFFFFF' : 'var(--color-text-body)',
                          fontWeight: 600,
                          fontSize: 'var(--font-size-base)',
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'center',
                          gap: '6px',
                          transition: 'all var(--transition-fast)'
                        }}
                      >
                        {isSelected && <Check size={18} />}
                        <span>{skill}</span>
                      </button>
                    );
                  })}
                </div>

                <div style={{ display: 'flex', gap: '12px' }}>
                  <Button variant="ghost" onClick={() => setStep(1)} icon={ArrowLeft}>
                    Voltar
                  </Button>
                  <Button variant="primary" fullWidth size="large" onClick={handleNextStep} icon={ArrowRight} iconPosition="right">
                    Próximo: Seus Interesses
                  </Button>
                </div>
              </div>
            )}

            {/* Passo 3: O que você quer aprender? */}
            {step === 3 && (
              <div>
                <h1 style={{ fontSize: 'var(--font-size-2xl)', marginBottom: '8px' }}>
                  O que você quer aprender?
                </h1>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', marginBottom: '24px' }}>
                  Selecione áreas e assuntos sobre os quais você adoraria receber dicas e conversar
                </p>

                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px', marginBottom: '24px' }}>
                  {AVAILABLE_SKILLS.map((item) => {
                    const isSelected = formData.interests.includes(item);
                    return (
                      <button
                        key={item}
                        type="button"
                        onClick={() => toggleInterest(item)}
                        aria-pressed={isSelected}
                        style={{
                          padding: '12px',
                          borderRadius: 'var(--radius-md)',
                          border: isSelected ? '2px solid var(--color-primary)' : '1px solid var(--color-border)',
                          backgroundColor: isSelected ? 'var(--color-primary)' : 'var(--color-bg-surface)',
                          color: isSelected ? '#FFFFFF' : 'var(--color-text-body)',
                          fontWeight: 600,
                          fontSize: 'var(--font-size-base)',
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'center',
                          gap: '6px',
                          transition: 'all var(--transition-fast)'
                        }}
                      >
                        {isSelected && <Check size={18} />}
                        <span>{item}</span>
                      </button>
                    );
                  })}
                </div>

                <div style={{ display: 'flex', gap: '12px' }}>
                  <Button variant="ghost" onClick={() => setStep(2)} icon={ArrowLeft}>
                    Voltar
                  </Button>
                  <Button
                    variant="primary"
                    fullWidth
                    size="large"
                    isLoading={isLoading}
                    onClick={handleFinalSubmit}
                  >
                    Concluir Cadastro e Começar
                  </Button>
                </div>
              </div>
            )}

            <div style={{ marginTop: '24px', textAlign: 'center', borderTop: '1px solid var(--color-border)', paddingTop: '20px' }}>
              <p style={{ fontSize: 'var(--font-size-sm)' }}>
                Já tem uma conta?{' '}
                <Link to="/login" style={{ fontWeight: 700 }}>
                  Faça login aqui
                </Link>
              </p>
            </div>
          </Card>
        </div></div>
      </div>
    </div>
  );
}
