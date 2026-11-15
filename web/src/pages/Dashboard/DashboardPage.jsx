import React, { useState, useEffect } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Search, MapPin, Sparkles, HelpCircle, ArrowRight, Check } from 'lucide-react';
import Card from '../../components/ui/Card';
import Button from '../../components/ui/Button';
import Badge from '../../components/ui/Badge';
import api from '../../services/api';

export default function DashboardPage() {
  const navigate = useNavigate();
  const [recommendations, setRecommendations] = useState([]);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedRegion, setSelectedRegion] = useState('all');
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [selectedAge, setSelectedAge] = useState('all');
  const [isLoading, setIsLoading] = useState(true);
  const [connectedIds, setConnectedIds] = useState([]);
  const [feedbackMessage, setFeedbackMessage] = useState('');

  useEffect(() => {
    async function loadDashboardData() {
      try {
        const data = await api.getRecommendations();
        setRecommendations(data || []);
      } catch (err) {
        console.error('Erro ao carregar recomendações:', err);
      } finally {
        setIsLoading(false);
      }
    }
    loadDashboardData();
  }, []);

  const handleConnect = async (userId, userName) => {
    try {
      await api.sendRequest(userId, 'Gostaria de me conectar para trocarmos experiências!');
      setConnectedIds((prev) => [...prev, userId]);
      setFeedbackMessage(`Solicitação enviada com sucesso para ${userName}!`);
      setTimeout(() => setFeedbackMessage(''), 4000);
    } catch (err) {
      console.error('Erro ao conectar:', err);
    }
  };

  const handleSearchSubmit = (e) => {
    e.preventDefault();
    if (searchTerm.trim()) {
      navigate(`/app/explorar?q=${encodeURIComponent(searchTerm)}`);
    }
  };

  const filteredMatches = recommendations.filter((item) => {
    if (selectedRegion !== 'all' && !item.city.toLowerCase().includes(selectedRegion.toLowerCase())) {
      return false;
    }
    if (searchTerm && !item.name.toLowerCase().includes(searchTerm.toLowerCase()) &&
        !item.skills.some(s => s.toLowerCase().includes(searchTerm.toLowerCase())) &&
        !item.interests.some(i => i.toLowerCase().includes(searchTerm.toLowerCase()))) {
      return false;
    }
    return true;
  });

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '28px' }}>
      {/* Alerta de Feedback Acessível */}
      {feedbackMessage && (
        <div
          role="status"
          aria-live="polite"
          style={{
            backgroundColor: 'var(--color-success-bg)',
            color: 'var(--color-success)',
            border: '1px solid var(--color-success)',
            padding: '12px 20px',
            borderRadius: 'var(--radius-md)',
            fontWeight: 600,
            display: 'flex',
            alignItems: 'center',
            gap: '8px'
          }}
        >
          <Check size={20} />
          <span>{feedbackMessage}</span>
        </div>
      )}

      {/* Grid Superior: Banner Hero + Card 'Faça a Diferença' */}
      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0, 2fr) minmax(0, 1fr)', gap: '20px' }} className="dashboard-hero-grid">
        {/* Banner Hero Principal */}
        <div
          style={{
            backgroundColor: '#1E2B2A',
            color: '#FFFFFF',
            borderRadius: 'var(--radius-lg)',
            padding: '36px',
            position: 'relative',
            overflow: 'hidden',
            display: 'flex',
            flexDirection: 'column',
            justifyContent: 'center',
            boxShadow: 'var(--shadow-md)',
            backgroundImage: 'linear-gradient(rgba(15, 76, 71, 0.88), rgba(20, 35, 34, 0.95)), url("https://images.unsplash.com/photo-1516307365426-bea591f05011?auto=format&fit=crop&q=80&w=1000")',
            backgroundSize: 'cover',
            backgroundPosition: 'center'
          }}
        >
          <h1 style={{ color: '#FFFFFF', fontSize: 'var(--font-size-3xl)', marginBottom: '12px', fontWeight: 800 }}>
            Aqui, cada experiência tem valor.
          </h1>
          <p style={{ color: '#E2E8F0', fontSize: 'var(--font-size-lg)', maxWidth: '520px', marginBottom: '24px', lineHeight: 1.5 }}>
            Encontre pessoas que compartilham seus interesses, ensinam o que sabem e estão dispostas a aprender.
          </p>

          {/* Barra de Busca Integrada */}
          <form onSubmit={handleSearchSubmit} style={{ maxWidth: '520px' }}>
            <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
              <input
                type="text"
                placeholder="Busque por habilidades, interesses ou pessoas..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                aria-label="Busque por habilidades, interesses ou pessoas"
                style={{
                  backgroundColor: '#FFFFFF',
                  color: 'var(--color-text-body)',
                  borderRadius: 'var(--radius-full)',
                  padding: '14px 50px 14px 20px',
                  fontSize: 'var(--font-size-base)',
                  boxShadow: '0 4px 12px rgba(0,0,0,0.15)',
                  border: 'none'
                }}
              />
              <button
                type="submit"
                aria-label="Pesquisar"
                style={{
                  position: 'absolute',
                  right: '6px',
                  backgroundColor: 'var(--color-primary)',
                  color: '#FFFFFF',
                  borderRadius: '50%',
                  width: '40px',
                  height: '40px',
                  minHeight: '40px',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center'
                }}
              >
                <Search size={20} />
              </button>
            </div>
          </form>
        </div>

        {/* Card Lateral: 'Conecte-se e faça a diferença!' */}
        <Card
          style={{
            backgroundColor: 'var(--color-bg-surface)',
            display: 'flex',
            flexDirection: 'column',
            justifyContent: 'space-between',
            textAlign: 'center',
            padding: '30px 24px',
            border: '1px solid var(--color-border)'
          }}
        >
          <div>
            <h2 style={{ fontSize: 'var(--font-size-xl)', color: 'var(--color-text-title)', marginBottom: '10px' }}>
              Conecte-se e faça a diferença!
            </h2>
            <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', lineHeight: 1.5, marginBottom: '20px' }}>
              Seja para ensinar, aprender, compartilhar ou receber ajuda, o Conecta+ é o lugar certo para novas amizades em Sergipe.
            </p>
            <div style={{ display: 'flex', justifyContent: 'center', margin: '14px 0' }}>
              <div
                style={{
                  width: '64px',
                  height: '64px',
                  borderRadius: '50%',
                  backgroundColor: 'var(--color-secondary-light)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  color: 'var(--color-secondary)'
                }}
              >
                <Sparkles size={32} />
              </div>
            </div>
          </div>

          <Button
            variant="secondary"
            fullWidth
            onClick={() => navigate('/app/explorar')}
            icon={HelpCircle}
          >
            Como funciona?
          </Button>
        </Card>
      </div>

      {/* Seção Principal: Matches em Destaque + Filtros Laterais */}
      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0, 3fr) minmax(260px, 1fr)', gap: '24px' }} className="dashboard-content-grid">
        {/* Coluna Esquerda: Lista de Matches em Destaque */}
        <section aria-labelledby="matches-heading">
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '18px' }}>
            <h2 id="matches-heading" style={{ fontSize: 'var(--font-size-2xl)', display: 'flex', alignItems: 'center', gap: '8px' }}>
              <span>Matches em destaque</span>
              <span style={{ fontSize: 'var(--font-size-sm)', fontWeight: 500, color: 'var(--color-text-muted)' }}>
                (Sugestões da IA)
              </span>
            </h2>
            <Link
              to="/app/explorar"
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                gap: '6px',
                fontWeight: 700,
                fontSize: 'var(--font-size-sm)',
                textDecoration: 'none'
              }}
            >
              <span>Ver todos</span>
              <ArrowRight size={16} />
            </Link>
          </div>

          {isLoading ? (
            <Card style={{ textAlign: 'center', padding: '40px' }}>
              <p>Carregando sugestões personalizadas...</p>
            </Card>
          ) : filteredMatches.length === 0 ? (
            <Card style={{ textAlign: 'center', padding: '40px' }}>
              <p style={{ color: 'var(--color-text-muted)' }}>Nenhum perfil encontrado com os filtros selecionados.</p>
              <Button variant="outline" size="small" onClick={() => { setSelectedRegion('all'); setSearchTerm(''); }} style={{ marginTop: '12px' }}>
                Limpar filtros
              </Button>
            </Card>
          ) : (
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(240px, 1fr))', gap: '16px' }}>
              {filteredMatches.map((person) => {
                const isSent = connectedIds.includes(person.id);
                return (
                  <Card
                    key={person.id}
                    style={{
                      display: 'flex',
                      flexDirection: 'column',
                      justifyContent: 'space-between',
                      padding: '20px',
                      position: 'relative'
                    }}
                  >
                    <div>
                      {/* Avatar e Tag de Intenção */}
                      <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', marginBottom: '12px' }}>
                        <img
                          src={person.avatar}
                          alt={`Foto de ${person.name}`}
                          style={{
                            width: '64px',
                            height: '64px',
                            borderRadius: '50%',
                            objectFit: 'cover',
                            border: '3px solid var(--color-border)'
                          }}
                        />
                        <Badge variant={person.roleType.toLowerCase()}>
                          {person.roleType}
                        </Badge>
                      </div>

                      {/* Nome, Idade e Cidade */}
                      <h3 style={{ fontSize: 'var(--font-size-lg)', marginBottom: '4px' }}>
                        {person.name}, {person.age} anos
                      </h3>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '4px', color: 'var(--color-text-muted)', fontSize: 'var(--font-size-sm)', marginBottom: '12px' }}>
                        <MapPin size={16} aria-hidden="true" />
                        <span>{person.city} - {person.state}</span>
                      </div>

                      {/* Tags de Habilidades */}
                      <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px', marginBottom: '12px' }}>
                        {person.skills.map((skill, index) => (
                          <Badge key={index} variant="tag" size="small">
                            {skill}
                          </Badge>
                        ))}
                      </div>

                      {/* Bio resumida */}
                      <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)', lineHeight: 1.4, marginBottom: '16px' }}>
                        {person.bio}
                      </p>

                      {/* Motivo do Match (IA) */}
                      {person.compatibilityReason && (
                        <div
                          style={{
                            backgroundColor: 'var(--color-secondary-light)',
                            padding: '8px 12px',
                            borderRadius: 'var(--radius-sm)',
                            fontSize: '0.8rem',
                            color: 'var(--color-secondary)',
                            marginBottom: '16px'
                          }}
                        >
                          <strong>Compatibilidade ({person.compatibility}%):</strong> {person.compatibilityReason}
                        </div>
                      )}
                    </div>

                    {/* Botões de Ação */}
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
                      <Button
                        variant={isSent ? 'outline' : 'secondary'}
                        size="medium"
                        fullWidth
                        disabled={isSent}
                        onClick={() => handleConnect(person.id, person.name)}
                      >
                        {isSent ? 'Solicitação enviada' : 'Conectar agora'}
                      </Button>
                      <Button
                        variant="ghost"
                        size="small"
                        fullWidth
                        onClick={() => navigate(`/app/explorar?id=${person.id}`)}
                      >
                        Ver perfil completo
                      </Button>
                    </div>
                  </Card>
                );
              })}
            </div>
          )}
        </section>

        {/* Coluna Direita: Filtros Rápidos (Idêntico ao mock) */}
        <aside aria-label="Filtros de busca rápida">
          <Card style={{ padding: '24px' }}>
            <h3 style={{ fontSize: 'var(--font-size-xl)', marginBottom: '18px' }}>
              Filtros
            </h3>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '18px' }}>
              {/* Filtro: Localização */}
              <div>
                <label htmlFor="filter-region" style={{ display: 'block', fontWeight: 600, fontSize: 'var(--font-size-sm)', marginBottom: '6px' }}>
                  Localização
                </label>
                <select
                  id="filter-region"
                  value={selectedRegion}
                  onChange={(e) => setSelectedRegion(e.target.value)}
                >
                  <option value="all">Todas as regiões</option>
                  <option value="Aracaju">Aracaju - SE</option>
                  <option value="São Cristóvão">São Cristóvão - SE</option>
                  <option value="Nossa Senhora do Socorro">Nossa Senhora do Socorro - SE</option>
                  <option value="Lagarto">Lagarto - SE</option>
                  <option value="Itabaiana">Itabaiana - SE</option>
                </select>
              </div>

              {/* Filtro: Categoria */}
              <div>
                <label htmlFor="filter-category" style={{ display: 'block', fontWeight: 600, fontSize: 'var(--font-size-sm)', marginBottom: '6px' }}>
                  Categoria
                </label>
                <select
                  id="filter-category"
                  value={selectedCategory}
                  onChange={(e) => setSelectedCategory(e.target.value)}
                >
                  <option value="all">Todas as categorias</option>
                  <option value="artesanato">Artesanato e Costura</option>
                  <option value="tecnologia">Informática e Celular</option>
                  <option value="culinaria">Culinária e Gastronomia</option>
                  <option value="reparos">Pequenos Reparos</option>
                  <option value="jardinagem">Jardinagem e Plantas</option>
                </select>
              </div>

              {/* Filtro: Idade */}
              <div>
                <label htmlFor="filter-age" style={{ display: 'block', fontWeight: 600, fontSize: 'var(--font-size-sm)', marginBottom: '6px' }}>
                  Idade
                </label>
                <select
                  id="filter-age"
                  value={selectedAge}
                  onChange={(e) => setSelectedAge(e.target.value)}
                >
                  <option value="all">Todas as idades</option>
                  <option value="50-59">50 a 59 anos</option>
                  <option value="60-69">60 a 69 anos</option>
                  <option value="70+">70 anos ou mais</option>
                </select>
              </div>

              <Button
                variant="secondary"
                fullWidth
                onClick={() => {
                  // Filtros aplicados em tempo real através do estado
                }}
              >
                Aplicar filtros
              </Button>
            </div>
          </Card>
        </aside>
      </div>
    </div>
  );
}

