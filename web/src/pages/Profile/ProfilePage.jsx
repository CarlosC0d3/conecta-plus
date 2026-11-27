import React, { useState } from 'react';
import { User, MapPin, Mail, Save, Plus, X, Check, Award, HeartHandshake, HelpCircle } from 'lucide-react';
import Card from '../../components/ui/Card';
import Button from '../../components/ui/Button';
import Input from '../../components/ui/Input';
import Badge from '../../components/ui/Badge';
import { useAuth } from '../../context/AuthContext';

export default function ProfilePage() {
  const { user, updateProfile } = useAuth();

  const [isEditing, setIsEditing] = useState(false);
  const [feedback, setFeedback] = useState('');
  const [isLoading, setIsLoading] = useState(false);

  const [formData, setFormData] = useState({
    name: user?.name || '',
    email: user?.email || '',
    age: user?.age || '',
    birthDate: user?.birthDate || '',
    neighborhood: user?.neighborhood || '',
    city: user?.city || 'Aracaju',
    state: user?.state || 'SE',
    bio: user?.bio || '',
    skills: user?.skills || [],
    interests: user?.interests || [],
    needs: user?.needs || [],
    experiences: user?.experiences || []
  });

  const [newSkill, setNewSkill] = useState('');
  const [newInterest, setNewInterest] = useState('');
  const [newNeed, setNewNeed] = useState('');

  const handleAddSkill = (e) => {
    e.preventDefault();
    if (newSkill.trim() && !formData.skills.includes(newSkill.trim())) {
      setFormData((prev) => ({ ...prev, skills: [...prev.skills, newSkill.trim()] }));
      setNewSkill('');
    }
  };

  const handleRemoveSkill = (skill) => {
    setFormData((prev) => ({ ...prev, skills: prev.skills.filter((s) => s !== skill) }));
  };

  const handleAddInterest = (e) => {
    e.preventDefault();
    if (newInterest.trim() && !formData.interests.includes(newInterest.trim())) {
      setFormData((prev) => ({ ...prev, interests: [...prev.interests, newInterest.trim()] }));
      setNewInterest('');
    }
  };

  const handleRemoveInterest = (interest) => {
    setFormData((prev) => ({ ...prev, interests: prev.interests.filter((i) => i !== interest) }));
  };

  const handleAddNeed = (e) => {
    e.preventDefault();
    if (newNeed.trim() && !formData.needs.includes(newNeed.trim())) {
      setFormData((prev) => ({ ...prev, needs: [...prev.needs, newNeed.trim()] }));
      setNewNeed('');
    }
  };

  const handleRemoveNeed = (need) => {
    setFormData((prev) => ({ ...prev, needs: prev.needs.filter((n) => n !== need) }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setIsLoading(true);
    setFeedback('');

    try {
      const updated = await updateProfile({ ...formData, fullName: formData.name });
      setFormData(prev => ({ ...prev, age: updated.age, birthDate: updated.birthDate, neighborhood: updated.neighborhood || '' }));
      setIsEditing(false);
      setFeedback('Perfil atualizado com sucesso no sistema compartilhado!');
      setTimeout(() => setFeedback(''), 4000);
    } catch (err) {
      console.error('Erro ao atualizar perfil:', err);
      setFeedback('Erro ao atualizar perfil.');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px', maxWidth: '840px', margin: '0 auto' }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '16px' }}>
        <div>
          <h1 style={{ fontSize: 'var(--font-size-3xl)' }}>Meu Perfil</h1>
          <p style={{ color: 'var(--color-text-muted)', fontSize: 'var(--font-size-base)' }}>
            Mantenha suas informações e saberes atualizados para receber as melhores conexões.
          </p>
        </div>

        {!isEditing && (
          <Button variant="primary" onClick={() => setIsEditing(true)}>
            Editar Perfil
          </Button>
        )}
      </div>

      {feedback && (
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
          <span>{feedback}</span>
        </div>
      )}

      {/* Cartão de Resumo do Perfil */}
      <Card style={{ padding: '32px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '24px', flexWrap: 'wrap', marginBottom: '24px' }}>
          {user?.avatar ? <img
            src={user.avatar}
            alt=""
            style={{ width: '96px', height: '96px', borderRadius: '50%', objectFit: 'cover', border: '4px solid var(--color-border)' }}
          /> : <User size={64} aria-label="Perfil sem foto" />}
          <div className="profile-summary">
            <h2 style={{ fontSize: 'var(--font-size-2xl)' }}>{formData.name}, {formData.age} anos</h2>
            <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--color-text-muted)', fontSize: 'var(--font-size-sm)', marginTop: '4px' }}>
              <MapPin size={16} />
              <span>{formData.city} - {formData.state}</span>
              <span>•</span>
              <Mail size={16} />
              <span>{formData.email}</span>
            </div>
          </div>
        </div>

        {!isEditing ? (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
            <div>
              <h3 style={{ fontSize: 'var(--font-size-lg)', marginBottom: '8px' }}>Apresentação Pessoal</h3>
              <p style={{ fontSize: 'var(--font-size-base)', lineHeight: 1.6, color: 'var(--color-text-body)' }}>
                {formData.bio}
              </p>
            </div>

            <div>
              <h3 style={{ fontSize: 'var(--font-size-lg)', display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                <Award size={20} color="var(--color-secondary)" />
                <span>O que sei ensinar (Habilidades)</span>
              </h3>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
                {formData.skills.map((s, idx) => (
                  <Badge key={idx} variant="tag">{s}</Badge>
                ))}
              </div>
            </div>

            <div>
              <h3 style={{ fontSize: 'var(--font-size-lg)', display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                <HeartHandshake size={20} color="var(--color-primary)" />
                <span>O que tenho interesse em aprender</span>
              </h3>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
                {formData.interests.map((i, idx) => (
                  <Badge key={idx} variant="tag">{i}</Badge>
                ))}
              </div>
            </div>

            {formData.needs.length > 0 && (
              <div>
                <h3 style={{ fontSize: 'var(--font-size-lg)', display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                  <HelpCircle size={20} color="var(--color-warning)" />
                  <span>Necessidades ou ajuda que procuro</span>
                </h3>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
                  {formData.needs.map((n, idx) => (
                    <Badge key={idx} variant="tag">{n}</Badge>
                  ))}
                </div>
              </div>
            )}
          </div>
        ) : (
          <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
            <Input label="Bairro ou povoado" id="profile-neighborhood" maxLength={100}
              value={formData.neighborhood} onChange={e => setFormData({ ...formData, neighborhood: e.target.value })} />
            <Input
              label="Nome Completo"
              id="profile-name"
              value={formData.name}
              onChange={(e) => setFormData({ ...formData, name: e.target.value })}
              required
            />

            <div className="profile-form-row" style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px' }}>
              <Input
                label="Data de nascimento"
                id="profile-birth-date"
                type="date"
                value={formData.birthDate}
                onChange={(e) => setFormData({ ...formData, birthDate: e.target.value })}
                required
              />

              <div>
                <label htmlFor="profile-city" style={{ display: 'block', fontWeight: 600, marginBottom: '6px' }}>
                  Cidade em Sergipe
                </label>
                <select
                  id="profile-city"
                  value={formData.city}
                  onChange={(e) => setFormData({ ...formData, city: e.target.value })}
                >
                  <option value="Aracaju">Aracaju - SE</option>
                  <option value="São Cristóvão">São Cristóvão - SE</option>
                  <option value="Nossa Senhora do Socorro">Nossa Senhora do Socorro - SE</option>
                  <option value="Lagarto">Lagarto - SE</option>
                  <option value="Itabaiana">Itabaiana - SE</option>
                </select>
              </div>
            </div>

            <div>
              <label htmlFor="profile-bio" style={{ display: 'block', fontWeight: 600, marginBottom: '6px' }}>
                Apresentação Pessoal (Bio)
              </label>
              <textarea
                id="profile-bio"
                rows="4"
                value={formData.bio}
                onChange={(e) => setFormData({ ...formData, bio: e.target.value })}
                placeholder="Conte um pouco sobre sua história e o que você gosta de fazer..."
              />
            </div>

            <div>
              <label htmlFor="profile-experiences">Experiências que deseja compartilhar (uma por linha)</label>
              <textarea id="profile-experiences" rows="3" maxLength="4800" value={formData.experiences.join('\n')}
                onChange={e => setFormData({...formData, experiences:e.target.value.split('\n').slice(0,30).map(x=>x.slice(0,160))})} />
              <small>Informe somente conhecimentos práticos, sem contatos ou dados sensíveis.</small>
            </div>
            {/* Gerenciamento de Habilidades */}
            <div>
              <label style={{ display: 'block', fontWeight: 600, marginBottom: '6px' }}>
                Habilidades (O que você ensina)
              </label>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px', marginBottom: '10px' }}>
                {formData.skills.map((skill) => (
                  <span
                    key={skill}
                    style={{
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: '6px',
                      backgroundColor: 'var(--color-secondary-light)',
                      color: 'var(--color-secondary)',
                      padding: '4px 12px',
                      borderRadius: 'var(--radius-full)',
                      fontWeight: 600
                    }}
                  >
                    {skill}
                    <button
                      type="button"
                      onClick={() => handleRemoveSkill(skill)}
                      aria-label={`Remover habilidade ${skill}`}
                      style={{ minHeight: 'auto', padding: 0 }}
                    >
                      <X size={14} />
                    </button>
                  </span>
                ))}
              </div>
              <div style={{ display: 'flex', gap: '8px' }}>
                <input
                  type="text"
                  placeholder="Nova habilidade (ex: Pintura, Crochê)"
                  value={newSkill}
                  onChange={(e) => setNewSkill(e.target.value)}
                  style={{ flex: 1 }}
                />
                <Button type="button" variant="secondary" onClick={handleAddSkill} icon={Plus}>
                  Adicionar
                </Button>
              </div>
            </div>

            {/* Gerenciamento de Interesses */}
            <div>
              <label style={{ display: 'block', fontWeight: 600, marginBottom: '6px' }}>
                Interesses (O que você quer aprender)
              </label>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px', marginBottom: '10px' }}>
                {formData.interests.map((interest) => (
                  <span
                    key={interest}
                    style={{
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: '6px',
                      backgroundColor: 'var(--color-primary-light)',
                      color: 'var(--color-primary)',
                      padding: '4px 12px',
                      borderRadius: 'var(--radius-full)',
                      fontWeight: 600
                    }}
                  >
                    {interest}
                    <button
                      type="button"
                      onClick={() => handleRemoveInterest(interest)}
                      aria-label={`Remover interesse ${interest}`}
                      style={{ minHeight: 'auto', padding: 0 }}
                    >
                      <X size={14} />
                    </button>
                  </span>
                ))}
              </div>
              <div style={{ display: 'flex', gap: '8px' }}>
                <input
                  type="text"
                  placeholder="Novo interesse (ex: Jardinagem, Violão)"
                  value={newInterest}
                  onChange={(e) => setNewInterest(e.target.value)}
                  style={{ flex: 1 }}
                />
                <Button type="button" variant="primary" onClick={handleAddInterest} icon={Plus}>
                  Adicionar
                </Button>
              </div>
            </div>

            {/* Ações do Formulário */}
            <div style={{ display: 'flex', gap: '12px', marginTop: '12px' }}>
              <Button type="button" variant="ghost" onClick={() => setIsEditing(false)}>
                Cancelar
              </Button>
              <Button type="submit" variant="secondary" size="large" isLoading={isLoading} icon={Save}>
                Salvar Alterações
              </Button>
            </div>
          </form>
        )}
      </Card>
    </div>
  );
}
