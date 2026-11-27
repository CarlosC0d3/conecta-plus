import Avatar from '../../components/common/Avatar';
import React, { useState, useEffect } from 'react';
import { useSearchParams } from 'react-router-dom';
import { Search, MapPin, Heart, Check, Filter, UserCheck, X, ShieldAlert, Ban } from 'lucide-react';
import Card from '../../components/ui/Card';
import Button from '../../components/ui/Button';
import Badge from '../../components/ui/Badge';
import api from '../../services/api';

export default function ExplorePage({ favoritesOnly = false }) {
  const [searchParams] = useSearchParams();
  const initialQuery = searchParams.get('q') || '';

  const [favorites, setFavorites] = useState([]);
  const [busyFavorite, setBusyFavorite] = useState(null);
  const [users, setUsers] = useState([]);
  const [searchTerm, setSearchTerm] = useState(initialQuery);
  const [roleFilter, setRoleFilter] = useState('all'); // 'all' | 'Ensina' | 'Precisa' | 'Oferece'
  const [cityFilter, setCityFilter] = useState('all');
  const [selectedUser, setSelectedUser] = useState(null);
  const [connectedIds, setConnectedIds] = useState([]);
  const [notification, setNotification] = useState('');
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    async function loadUsers() {
      try {
        const saved = await api.getFavorites();
        setFavorites(saved.map(u => u.id));
        const data = favoritesOnly ? saved : await api.getUsers();
        setUsers(data || []);
      } catch (err) {
        setNotification(err.message);
      } finally {
        setIsLoading(false);
      }
    }
    loadUsers();
  }, [favoritesOnly]);

  const toggleFavorite = async (user) => {
    setBusyFavorite(user.id);
    try {
      if (favorites.includes(user.id)) {
        await api.removeFavorite(user.id);
        setFavorites(previous => previous.filter(id => id !== user.id));
        if (favoritesOnly) setUsers(previous => previous.filter(item => item.id !== user.id));
      } else {
        await api.addFavorite(user.id);
        setFavorites(previous => [...previous, user.id]);
      }
      setNotification('Favoritos atualizados.');
    } catch (error) { setNotification(error.message); }
    finally { setBusyFavorite(null); }
  };
  const handleConnect = async (user) => {
    try {
      await api.sendRequest(user.id, 'Olá! Vi seu perfil no Explorar do Conecta+ e gostaria de me conectar!');
      setConnectedIds((prev) => [...prev, user.id]);
      setNotification(`Solicitação de conexão enviada para ${user.name}!`);
      setTimeout(() => setNotification(''), 4000);
    } catch (err) {
      console.error('Erro ao enviar solicitação:', err);
    }
  };

  const handleBlock = async (user) => {
    if (!window.confirm(`Tem certeza que deseja bloquear ${user.name}? Você não verá mais este perfil.`)) {
      return;
    }
    try {
      await api.blockUser(user.id);
      setUsers((prev) => prev.filter((u) => u.id !== user.id));
      setSelectedUser(null);
      setNotification(`Usuário ${user.name} bloqueado.`);
      setTimeout(() => setNotification(''), 4000);
    } catch (err) {
      console.error('Erro ao bloquear:', err);
    }
  };

  const handleReport = async (user) => {
    const reason = window.prompt(`Denunciar ${user.name}:\nInforme o motivo (ex: Comportamento inadequado, perfil falso, etc.):`);
    if (!reason || !reason.trim()) return;
    try {
      await api.reportUser(user.id, reason.trim(), 'Denúncia realizada pelo portal Web');
      setSelectedUser(null);
      setNotification('Sua denúncia foi registrada e será analisada com prioridade.');
      setTimeout(() => setNotification(''), 4000);
    } catch (err) {
      console.error('Erro ao denunciar:', err);
    }
  };

  const filteredUsers = users.filter((u) => {
    if (roleFilter !== 'all' && u.roleType !== roleFilter) return false;
    if (cityFilter !== 'all' && !u.city.toLowerCase().includes(cityFilter.toLowerCase())) return false;
    if (searchTerm) {
      const q = searchTerm.toLowerCase();
      const matchName = u.name.toLowerCase().includes(q);
      const matchSkills = u.skills.some((s) => s.toLowerCase().includes(q));
      const matchInterests = u.interests.some((i) => i.toLowerCase().includes(q));
      if (!matchName && !matchSkills && !matchInterests) return false;
    }
    return true;
  });

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      {/* Cabeçalho da Página */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
        <h1 style={{ fontSize: 'var(--font-size-3xl)' }}>
          {favoritesOnly ? 'Favoritos' : 'Explorar pessoas'}
        </h1>
        <p style={{ color: 'var(--color-text-muted)', fontSize: 'var(--font-size-base)' }}>
          Descubra vizinhos e pessoas em Sergipe dispostas a compartilhar conhecimentos ou aprender com você.
        </p>
      </div>

      {/* Alerta de Feedback */}
      {notification && (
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
          <span>{notification}</span>
        </div>
      )}

      {/* Barra de Filtros e Busca */}
      <Card style={{ padding: '20px' }}>
        <div className="explore-filters" style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(min(100%, 220px), 1fr))', gap: '16px', alignItems: 'center' }}>
          {/* Campo de Busca */}
          <div style={{ position: 'relative' }}>
            <input
              type="text"
              placeholder="Buscar por nome, habilidade (ex: Costura)..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              aria-label="Buscar usuários"
              style={{ paddingLeft: '44px' }}
            />
            <Search size={20} style={{ position: 'absolute', left: '14px', top: '14px', color: 'var(--color-text-muted)' }} />
          </div>

          {/* Filtro por Intenção / Papel */}
          <div>
            <label htmlFor="filter-role" className="sr-only">Filtrar por intenção</label>
            <select
              id="filter-role"
              value={roleFilter}
              onChange={(e) => setRoleFilter(e.target.value)}
            >
              <option value="all">Todas as intenções (Todos)</option>
              <option value="Ensina">Apenas quem Ensina</option>
              <option value="Precisa">Apenas quem Precisa</option>
              <option value="Oferece">Apenas quem Oferece</option>
            </select>
          </div>

          {/* Filtro por Cidade */}
          <div>
            <label htmlFor="filter-city" className="sr-only">Filtrar por cidade</label>
            <select
              id="filter-city"
              value={cityFilter}
              onChange={(e) => setCityFilter(e.target.value)}
            >
              <option value="all">Todas as cidades de Sergipe</option>
              <option value="Aracaju">Aracaju</option>
              <option value="São Cristóvão">São Cristóvão</option>
              <option value="Nossa Senhora do Socorro">Nossa Senhora do Socorro</option>
              <option value="Lagarto">Lagarto</option>
              <option value="Itabaiana">Itabaiana</option>
            </select>
          </div>
        </div>
      </Card>

      {/* Grid de Cards de Pessoas */}
      {isLoading ? (
        <Card style={{ textAlign: 'center', padding: '40px' }}>
          <p>Buscando pessoas em Sergipe...</p>
        </Card>
      ) : filteredUsers.length === 0 ? (
        <Card style={{ textAlign: 'center', padding: '40px' }}>
          <p style={{ color: 'var(--color-text-muted)', fontSize: 'var(--font-size-lg)', marginBottom: '12px' }}>
            Nenhum perfil encontrado com os termos pesquisados.
          </p>
          <Button variant="outline" size="small" onClick={() => { setSearchTerm(''); setRoleFilter('all'); setCityFilter('all'); }}>
            Limpar todos os filtros
          </Button>
        </Card>
      ) : (
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(min(100%, 280px), 1fr))', gap: '20px' }}>
          {filteredUsers.map((user) => {
            const isConnected = connectedIds.includes(user.id);
            return (
              <Card
                key={user.id}
                style={{
                  display: 'flex',
                  flexDirection: 'column',
                  justifyContent: 'space-between',
                  padding: '24px'
                }}
              >
                <div>
                  <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', marginBottom: '14px' }}>
                    <Avatar
                      name={user.name} src={user.avatar}
                      alt={`Foto de ${user.name}`}
                      style={{
                        width: '72px',
                        height: '72px',
                        borderRadius: '50%',
                        objectFit: 'cover',
                        border: '3px solid var(--color-border)'
                      }}
                    />
                    <Badge variant={user.roleType.toLowerCase()}>
                      {user.roleType}
                    </Badge>
                  </div>

                  <h2 style={{ fontSize: 'var(--font-size-xl)', marginBottom: '4px' }}>
                    {user.name}, {user.age} anos
                  </h2>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '4px', color: 'var(--color-text-muted)', fontSize: 'var(--font-size-sm)', marginBottom: '14px' }}>
                    <MapPin size={16} aria-hidden="true" />
                    <span>{user.city} - {user.state}</span>
                  </div>

                  {/* Habilidades que oferece */}
                  <div style={{ marginBottom: '12px' }}>
                    <span style={{ fontSize: '0.75rem', fontWeight: 700, color: 'var(--color-text-muted)', textTransform: 'uppercase', display: 'block', marginBottom: '4px' }}>
                      Habilidades
                    </span>
                    <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                      {user.skills.map((s, idx) => (
                        <Badge key={idx} variant="tag" size="small">
                          {s}
                        </Badge>
                      ))}
                    </div>
                  </div>

                  {/* Interesses */}
                  <div style={{ marginBottom: '14px' }}>
                    <span style={{ fontSize: '0.75rem', fontWeight: 700, color: 'var(--color-text-muted)', textTransform: 'uppercase', display: 'block', marginBottom: '4px' }}>
                      Interesses
                    </span>
                    <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                      {user.interests.map((i, idx) => (
                        <Badge key={idx} variant="tag" size="small">
                          {i}
                        </Badge>
                      ))}
                    </div>
                  </div>

                  <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)', lineHeight: 1.4, marginBottom: '16px' }}>
                    {user.bio}
                  </p>
                </div>

                <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
                  <Button
                    variant={isConnected ? 'outline' : 'secondary'}
                    fullWidth
                    disabled={isConnected}
                    onClick={() => handleConnect(user)}
                    icon={isConnected ? UserCheck : Heart}
                  >
                    {isConnected ? 'Solicitação Enviada' : 'Solicitar Conexão'}
                  </Button>
                  <Button
                    variant="ghost"
                    size="small"
                    fullWidth
                    onClick={() => setSelectedUser(user)}
                  >
                    Ver Detalhes do Perfil
                  </Button>
                  <Button variant="outline" disabled={busyFavorite === user.id} onClick={() => toggleFavorite(user)}>
                    {favorites.includes(user.id) ? 'Remover dos favoritos' : 'Salvar nos favoritos'}
                  </Button>
                </div>
              </Card>
            );
          })}
        </div>
      )}

      {/* Modal Acessível de Perfil Detalhado */}
      {selectedUser && (
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="modal-user-title"
          style={{
            position: 'fixed',
            inset: 0,
            backgroundColor: 'rgba(0,0,0,0.65)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            zIndex: 100,
            padding: '20px'
          }}
        >
          <Card style={{ maxWidth: '540px', width: '100%', padding: '32px', position: 'relative', maxHeight: '90vh', overflowY: 'auto' }}>
            <button
              onClick={() => setSelectedUser(null)}
              aria-label="Fechar janela de detalhes"
              style={{
                position: 'absolute',
                top: '16px',
                right: '16px',
                padding: '8px',
                borderRadius: '50%',
                color: 'var(--color-text-muted)'
              }}
            >
              <X size={24} />
            </button>

            <div style={{ display: 'flex', alignItems: 'center', gap: '18px', marginBottom: '20px' }}>
              <Avatar
                name={selectedUser.name} src={selectedUser.avatar}
                alt=""
                style={{ width: '84px', height: '84px', borderRadius: '50%', objectFit: 'cover', border: '3px solid var(--color-border)' }}
              />
              <div>
                <Badge variant={selectedUser.roleType.toLowerCase()}>
                  {selectedUser.roleType}
                </Badge>
                <h2 id="modal-user-title" style={{ fontSize: 'var(--font-size-2xl)', marginTop: '6px' }}>
                  {selectedUser.name}, {selectedUser.age} anos
                </h2>
                <div style={{ display: 'flex', alignItems: 'center', gap: '4px', color: 'var(--color-text-muted)', fontSize: 'var(--font-size-sm)' }}>
                  <MapPin size={16} />
                  <span>{selectedUser.city} - {selectedUser.state}</span>
                </div>
              </div>
            </div>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '16px', marginBottom: '24px' }}>
              <div>
                <h3 style={{ fontSize: 'var(--font-size-base)', color: 'var(--color-text-title)', marginBottom: '4px' }}>Sobre</h3>
                <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)' }}>{selectedUser.bio}</p>
              </div>

              <div>
                <h3 style={{ fontSize: 'var(--font-size-base)', color: 'var(--color-text-title)', marginBottom: '6px' }}>O que sabe fazer (Habilidades)</h3>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                  {selectedUser.skills.map((s, idx) => (
                    <Badge key={idx} variant="tag">{s}</Badge>
                  ))}
                </div>
              </div>

              <div>
                <h3 style={{ fontSize: 'var(--font-size-base)', color: 'var(--color-text-title)', marginBottom: '6px' }}>O que gostaria de aprender / interesses</h3>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                  {selectedUser.interests.map((i, idx) => (
                    <Badge key={idx} variant="tag">{i}</Badge>
                  ))}
                </div>
              </div>

              {selectedUser.needs && selectedUser.needs.length > 0 && (
                <div>
                  <h3 style={{ fontSize: 'var(--font-size-base)', color: 'var(--color-text-title)', marginBottom: '4px' }}>Necessidades específicas</h3>
                  <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-body)' }}>{selectedUser.needs.join(', ')}</p>
                </div>
              )}
            </div>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
              <Button
                variant="secondary"
                fullWidth
                size="large"
                disabled={connectedIds.includes(selectedUser.id)}
                onClick={() => {
                  handleConnect(selectedUser);
                  setSelectedUser(null);
                }}
              >
                {connectedIds.includes(selectedUser.id) ? 'Solicitação Já Enviada' : 'Enviar Solicitação de Conexão'}
              </Button>

              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px', marginTop: '4px' }}>
                <Button
                  variant="outline"
                  size="small"
                  icon={ShieldAlert}
                  onClick={() => handleReport(selectedUser)}
                >
                  Denunciar
                </Button>
                <Button
                  variant="outline"
                  size="small"
                  icon={Ban}
                  onClick={() => handleBlock(selectedUser)}
                >
                  Bloquear
                </Button>
              </div>
            </div>
          </Card>
        </div>
      )}
    </div>
  );
}
