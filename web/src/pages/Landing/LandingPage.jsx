import React from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Heart, Users, Sparkles, ShieldCheck, ArrowRight, BookOpen, Compass, CheckCircle } from 'lucide-react';
import Logo from '../../components/common/Logo';
import Button from '../../components/ui/Button';
import Card from '../../components/ui/Card';
import AccessibilityBar from '../../components/common/AccessibilityBar';

export default function LandingPage() {
  const navigate = useNavigate();

  return (
    <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column', backgroundColor: 'var(--color-bg-app)' }}>
      {/* Barra de Acessibilidade Superior */}
      <AccessibilityBar />

      {/* Header Público */}
      <header
        style={{
          backgroundColor: 'var(--color-bg-surface)',
          borderBottom: '1px solid var(--color-border)',
          padding: '16px 24px',
          position: 'sticky',
          top: 0,
          zIndex: 30
        }}
      >
        <div className="container" style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <Logo size="medium" showSlogan={false} />

          <nav aria-label="Navegação Institucional" style={{ display: 'flex', alignItems: 'center', gap: '24px' }}>
            <a href="#como-funciona" style={{ textDecoration: 'none', color: 'var(--color-text-body)', fontWeight: 600 }}>
              Como Funciona
            </a>
            <a href="#beneficios" style={{ textDecoration: 'none', color: 'var(--color-text-body)', fontWeight: 600 }}>
              Benefícios
            </a>
            <a href="#sobre" style={{ textDecoration: 'none', color: 'var(--color-text-body)', fontWeight: 600 }}>
              Sobre o Piloto
            </a>
          </nav>

          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <Button variant="ghost" onClick={() => navigate('/login')}>
              Entrar
            </Button>
            <Button variant="primary" onClick={() => navigate('/cadastro')}>
              Criar Conta Grátis
            </Button>
          </div>
        </div>
      </header>

      {/* Hero Section */}
      <section
        style={{
          padding: '60px 0',
          backgroundColor: 'var(--color-bg-surface)',
          borderBottom: '1px solid var(--color-border)'
        }}
      >
        <div className="container" style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))', gap: '48px', alignItems: 'center' }}>
          <div>
            <div
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                gap: '8px',
                backgroundColor: 'var(--color-secondary-light)',
                color: 'var(--color-secondary)',
                padding: '6px 14px',
                borderRadius: 'var(--radius-full)',
                fontWeight: 700,
                fontSize: 'var(--font-size-sm)',
                marginBottom: '18px'
              }}
            >
              <Sparkles size={16} />
              <span>Projeto Piloto em Sergipe</span>
            </div>

            <h1 style={{ fontSize: 'var(--font-size-4xl)', lineHeight: 1.2, marginBottom: '20px', color: 'var(--color-secondary)' }}>
              Conectando pessoas 50+ através de <span style={{ color: 'var(--color-primary)' }}>saberes, histórias</span> e colaboração.
            </h1>

            <p style={{ fontSize: 'var(--font-size-lg)', color: 'var(--color-text-body)', marginBottom: '32px', lineHeight: 1.6 }}>
              O <strong>Conecta+</strong> é o espaço seguro e acolhedor onde sua experiência de vida tem valor. Encontre pessoas em Sergipe para ensinar, aprender novas habilidades e construir amizades duradouras.
            </p>

            <div style={{ display: 'flex', flexWrap: 'wrap', gap: '16px' }}>
              <Button
                variant="primary"
                size="large"
                onClick={() => navigate('/cadastro')}
                icon={ArrowRight}
                iconPosition="right"
              >
                Quero Participar do Piloto
              </Button>
              <Button
                variant="outline"
                size="large"
                onClick={() => navigate('/login')}
              >
                Já tenho cadastro
              </Button>
            </div>

            <div style={{ display: 'flex', alignItems: 'center', gap: '20px', marginTop: '36px', color: 'var(--color-text-muted)', fontSize: 'var(--font-size-sm)' }}>
              <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <CheckCircle size={18} color="var(--color-success)" /> 100% Gratuito
              </span>
              <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <CheckCircle size={18} color="var(--color-success)" /> Letras Grandes e Claras
              </span>
              <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <CheckCircle size={18} color="var(--color-success)" /> Seguro e Acolhedor
              </span>
            </div>
          </div>

          <div>
            <img
              src="https://images.unsplash.com/photo-1516307365426-bea591f05011?auto=format&fit=crop&q=80&w=800"
              alt="Idosos sorrindo e interagindo de forma acolhedora"
              style={{
                borderRadius: 'var(--radius-lg)',
                boxShadow: 'var(--shadow-lg)',
                width: '100%',
                maxHeight: '440px',
                objectFit: 'cover',
                border: '4px solid var(--color-border)'
              }}
            />
          </div>
        </div>
      </section>

      {/* Como Funciona Section */}
      <section id="como-funciona" style={{ padding: '60px 0' }}>
        <div className="container">
          <div style={{ textAlign: 'center', maxWidth: '700px', margin: '0 auto 48px' }}>
            <h2 style={{ fontSize: 'var(--font-size-3xl)', marginBottom: '14px' }}>
              Como Funciona o Conecta+
            </h2>
            <p style={{ fontSize: 'var(--font-size-base)', color: 'var(--color-text-muted)' }}>
              Tudo foi pensado para ser simples, direto e sem complicações digitais.
            </p>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))', gap: '24px' }}>
            <Card style={{ textAlign: 'center', padding: '32px' }}>
              <div
                style={{
                  width: '60px',
                  height: '60px',
                  borderRadius: '50%',
                  backgroundColor: 'var(--color-primary-light)',
                  color: 'var(--color-primary)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  margin: '0 auto 16px'
                }}
              >
                <BookOpen size={28} />
              </div>
              <h3 style={{ fontSize: 'var(--font-size-xl)', marginBottom: '10px' }}>
                1. Compartilhe o que sabe
              </h3>
              <p style={{ color: 'var(--color-text-body)', fontSize: 'var(--font-size-base)' }}>
                Costura, culinária, jardinagem, pintura ou pequenas reformas. Toda habilidade é valiosa para alguém.
              </p>
            </Card>

            <Card style={{ textAlign: 'center', padding: '32px' }}>
              <div
                style={{
                  width: '60px',
                  height: '60px',
                  borderRadius: '50%',
                  backgroundColor: 'var(--color-secondary-light)',
                  color: 'var(--color-secondary)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  margin: '0 auto 16px'
                }}
              >
                <Sparkles size={28} />
              </div>
              <h3 style={{ fontSize: 'var(--font-size-xl)', marginBottom: '10px' }}>
                2. Sugestões Inteligentes
              </h3>
              <p style={{ color: 'var(--color-text-body)', fontSize: 'var(--font-size-base)' }}>
                Nossa tecnologia analisa o que você ensina e o que quer aprender, apresentando pessoas complementares perto de você.
              </p>
            </Card>

            <Card style={{ textAlign: 'center', padding: '32px' }}>
              <div
                style={{
                  width: '60px',
                  height: '60px',
                  borderRadius: '50%',
                  backgroundColor: 'var(--color-info-bg)',
                  color: 'var(--color-info)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  margin: '0 auto 16px'
                }}
              >
                <Compass size={28} />
              </div>
              <h3 style={{ fontSize: 'var(--font-size-xl)', marginBottom: '10px' }}>
                3. Conecte-se e Converse
              </h3>
              <p style={{ color: 'var(--color-text-body)', fontSize: 'var(--font-size-base)' }}>
                Aceite conexões e converse através de um chat seguro e fácil de ler, combinando momentos de troca e convívio.
              </p>
            </Card>
          </div>
        </div>
      </section>

      {/* Benefícios Section */}
      <section id="beneficios" style={{ padding: '60px 0', backgroundColor: 'var(--color-bg-surface)', borderTop: '1px solid var(--color-border)' }}>
        <div className="container">
          <div style={{ textAlign: 'center', maxWidth: '700px', margin: '0 auto 48px' }}>
            <h2 style={{ fontSize: 'var(--font-size-3xl)', marginBottom: '14px' }}>
              Feito sob medida para o público 50+
            </h2>
            <p style={{ fontSize: 'var(--font-size-base)', color: 'var(--color-text-muted)' }}>
              Acessibilidade de ponta a ponta para que você navegue com total conforto e autonomia.
            </p>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))', gap: '24px' }}>
            <Card style={{ display: 'flex', gap: '16px', padding: '24px' }}>
              <ShieldCheck size={36} color="var(--color-primary)" style={{ flexShrink: 0 }} />
              <div>
                <h3 style={{ fontSize: 'var(--font-size-lg)', marginBottom: '6px' }}>Ambiente Seguro</h3>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)' }}>
                  Perfis verificados e comunidade voltada ao respeito mútuo, acolhimento e valorização da terceira idade.
                </p>
              </div>
            </Card>

            <Card style={{ display: 'flex', gap: '16px', padding: '24px' }}>
              <Users size={36} color="var(--color-secondary)" style={{ flexShrink: 0 }} />
              <div>
                <h3 style={{ fontSize: 'var(--font-size-lg)', marginBottom: '6px' }}>Foco Local em Sergipe</h3>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)' }}>
                  Encontre vizinhos e moradores de Aracaju, São Cristóvão, Socorro e demais cidades sergipanas.
                </p>
              </div>
            </Card>

            <Card style={{ display: 'flex', gap: '16px', padding: '24px' }}>
              <Heart size={36} color="var(--color-primary)" style={{ flexShrink: 0 }} />
              <div>
                <h3 style={{ fontSize: 'var(--font-size-lg)', marginBottom: '6px' }}>Letras Ajustáveis e Alto Contraste</h3>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)' }}>
                  Aumente o texto com um clique e ative o contraste reforçado sempre que desejar uma leitura descansada.
                </p>
              </div>
            </Card>
          </div>
        </div>
      </section>

      {/* Footer Institucional */}
      <footer style={{ marginTop: 'auto', backgroundColor: 'var(--color-secondary)', color: '#FFFFFF', padding: '40px 0 20px' }}>
        <div className="container">
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))', gap: '32px', marginBottom: '32px' }}>
            <div>
              <span style={{ fontSize: '1.6rem', fontWeight: 800, color: '#FFFFFF', display: 'block', marginBottom: '8px' }}>
                Conecta<span style={{ color: 'var(--color-primary)' }}>+</span>
              </span>
              <p style={{ color: '#E2E8F0', fontSize: 'var(--font-size-sm)' }}>
                Plataforma de conexões sociais, colaboração e troca de habilidades para pessoas com 50 anos ou mais.
              </p>
            </div>

            <div>
              <h4 style={{ color: '#FFFFFF', fontSize: 'var(--font-size-base)', marginBottom: '12px' }}>Navegação</h4>
              <ul style={{ listStyle: 'none', display: 'flex', flexDirection: 'column', gap: '8px', fontSize: 'var(--font-size-sm)' }}>
                <li><Link to="/app" style={{ color: '#E2E8F0', textDecoration: 'none' }}>Dashboard</Link></li>
                <li><Link to="/app/explorar" style={{ color: '#E2E8F0', textDecoration: 'none' }}>Explorar Pessoas</Link></li>
                <li><Link to="/login" style={{ color: '#E2E8F0', textDecoration: 'none' }}>Entrar na Conta</Link></li>
              </ul>
            </div>

            <div id="sobre">
              <h4 style={{ color: '#FFFFFF', fontSize: 'var(--font-size-base)', marginBottom: '12px' }}>Projeto Piloto</h4>
              <p style={{ color: '#E2E8F0', fontSize: 'var(--font-size-sm)' }}>
                Desenvolvido para conectar cidadãos de Sergipe com tecnologia acessível, inteligente e humana.
              </p>
            </div>
          </div>

          <div style={{ borderTop: '1px solid rgba(255,255,255,0.15)', paddingTop: '20px', textAlign: 'center', fontSize: 'var(--font-size-sm)', color: '#CBD5E1' }}>
            © 2026 Conecta+. Todos os direitos reservados. Foco em Sergipe.
          </div>
        </div>
      </footer>
    </div>
  );
}

