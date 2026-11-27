import React, { useState, useEffect } from 'react';
import { Type, SunMoon, Shield, Bell, Check, Ban, RefreshCw, UserCheck } from 'lucide-react';
import Card from '../../components/ui/Card';
import Button from '../../components/ui/Button';
import { useAccessibility } from '../../context/AccessibilityContext';
import api from '../../services/api';

export default function SettingsPage() {
  const {
    currentScaleLabel,
    isMinFont,
    isMaxFont,
    highContrast,
    increaseFontSize,
    decreaseFontSize,
    resetFontSize,
    toggleContrast
  } = useAccessibility();

  const [settings, setSettings] = useState({
    showInExplore: true,
    receiveAiRecommendations: true,
    highContrast: false,
    fontSizeScale: 1.0
  });

  const [blockedUsers, setBlockedUsers] = useState([]);
  const [feedback, setFeedback] = useState('');
  const [savingSettings, setSavingSettings] = useState(false);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    async function loadSettingsAndBlocks() {
      try {
        const [settingsData, blockedData] = await Promise.all([
          api.getSettings().catch(() => null),
          api.getBlockedUsers().catch(() => [])
        ]);
        if (settingsData) {
          setSettings(settingsData);
        }
        setBlockedUsers(blockedData || []);
      } catch (err) {
        console.error('Erro ao carregar configurações:', err);
      } finally {
        setIsLoading(false);
      }
    }
    loadSettingsAndBlocks();
  }, []);

  const updatePreference = async (key, value) => {
    if (savingSettings) return;
    const previous = settings;
    const updated = {...settings, [key]:value};
    setSavingSettings(true); setSettings(updated);
    try { const saved=await api.updateSettings(updated); setSettings(saved); setFeedback(key==='learningConsent'?'Autorização atualizada.':'Preferência salva.'); }
    catch(err) { setSettings(previous); setFeedback(err.message || 'Não foi possível salvar. Tente novamente.'); }
    finally { setSavingSettings(false); }
  };
  const handleToggleExplore = e => updatePreference('showInExplore', e.target.checked);
  const handleToggleAi = e => updatePreference('receiveAiRecommendations', e.target.checked);
  const handleLearningConsent = e => updatePreference('learningConsent', e.target.checked);

  const handleUnblock = async (blockedUserId, name) => {
    try {
      await api.unblockUser(blockedUserId);
      setBlockedUsers((prev) => prev.filter((b) => b.blockedUserId !== blockedUserId));
      setFeedback(`Usuário ${name} desbloqueado.`);
      setTimeout(() => setFeedback(''), 3500);
    } catch (err) {
      console.error('Erro ao desbloquear:', err);
    }
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px', maxWidth: '800px', margin: '0 auto' }}>
      <div>
        <h1 style={{ fontSize: 'var(--font-size-3xl)', marginBottom: '8px' }}>
          Configurações & Acessibilidade
        </h1>
        <p style={{ color: 'var(--color-text-muted)', fontSize: 'var(--font-size-base)' }}>
          Ajuste as opções de visualização, privacidade e notificações para a sua melhor experiência.
        </p>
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

      {/* Seção 1: Acessibilidade e Leitura (Público 50+) */}
      <Card style={{ padding: '28px' }}>
        <h2 style={{ fontSize: 'var(--font-size-xl)', display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '16px' }}>
          <Type size={22} color="var(--color-secondary)" />
          <span>Ajustes de Leitura e Contraste</span>
        </h2>
        <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', marginBottom: '20px' }}>
          Configurações projetadas para conforto visual e facilidade de leitura para pessoas 50+.
        </p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: '18px' }}>
          {/* Controle de Tamanho da Fonte */}
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '12px', padding: '12px 0', borderBottom: '1px solid var(--color-border)' }}>
            <div>
              <span style={{ fontWeight: 700, display: 'block', fontSize: 'var(--font-size-base)' }}>Tamanho do Texto</span>
              <span style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)' }}>Atual: {currentScaleLabel}</span>
            </div>

            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <Button variant="outline" size="small" onClick={decreaseFontSize} disabled={isMinFont}>
                Diminuir (A-)
              </Button>
              <Button variant="outline" size="small" onClick={resetFontSize}>
                Padrão
              </Button>
              <Button variant="secondary" size="small" onClick={increaseFontSize} disabled={isMaxFont}>
                Aumentar (A+)
              </Button>
            </div>
          </div>

          {/* Alto Contraste */}
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '12px', padding: '12px 0' }}>
            <div>
              <span style={{ fontWeight: 700, display: 'block', fontSize: 'var(--font-size-base)' }}>Modo de Alto Contraste</span>
              <span style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)' }}>Fundo preto com textos em alto brilho para máxima nitidez</span>
            </div>

            <Button
              variant={highContrast ? 'primary' : 'outline'}
              size="medium"
              onClick={toggleContrast}
              icon={SunMoon}
            >
              {highContrast ? 'Desativar Alto Contraste' : 'Ativar Alto Contraste'}
            </Button>
          </div>
        </div>
      </Card>

      {/* Seção 2: Privacidade */}
      <Card style={{ padding: '28px' }}>
        <h2 style={{ fontSize: 'var(--font-size-xl)', display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '16px' }}>
          <Shield size={22} color="var(--color-primary)" />
          <span>Privacidade e Segurança</span>
        </h2>

        <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <label style={{ display: 'flex', alignItems: 'center', gap: '12px', cursor: 'pointer' }}>
            <input
              type="checkbox" disabled={savingSettings}
              checked={settings.showInExplore}
              onChange={handleToggleExplore}
              style={{ width: '22px', height: '22px', minHeight: 'auto' }}
            />
            <div>
              <span style={{ fontWeight: 600, display: 'block' }}>Exibir meu perfil na área Explorar</span>
              <span style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)' }}>Permite que outros participantes de Sergipe encontrem seus saberes</span>
            </div>
          </label>

          <label style={{ display: 'flex', alignItems: 'center', gap: '12px', cursor: 'pointer' }}>
            <input
              type="checkbox" disabled={savingSettings}
              checked={settings.receiveAiRecommendations}
              onChange={handleToggleAi}
              style={{ width: '22px', height: '22px', minHeight: 'auto' }}
            />
            <div>
              <span style={{ fontWeight: 600, display: 'block' }}>Receber sugestões por afinidade</span>
              <span style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)' }}>Permite calcular compatibilidade com base em habilidades e interesses</span>
            </div>
          </label>
        </div>
      </Card>

      <Card><label><input type="checkbox" disabled={savingSettings} checked={settings.learningConsent===true} onChange={handleLearningConsent}/> Ajudar a melhorar as sugestões</label><p>Opcional: autoriza usar suas avaliações e os saberes e interesses dos perfis, sem nome, contato ou mensagens, em estudos de melhoria. Só coletamos quando ambas as pessoas autorizam. Você pode desativar e excluir os registros de aprendizado ainda mantidos na plataforma.</p></Card>
      {/* Seção 3: Usuários Bloqueados */}
      <Card style={{ padding: '28px' }}>
        <h2 style={{ fontSize: 'var(--font-size-xl)', display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '16px' }}>
          <Ban size={22} color="var(--color-danger)" />
          <span>Usuários Bloqueados ({blockedUsers.length})</span>
        </h2>
        <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', marginBottom: '16px' }}>
          Pessoas que você bloqueou não podem ver suas informações nem lhe enviar mensagens.
        </p>

        {blockedUsers.length === 0 ? (
          <p style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)' }}>
            Nenhum usuário bloqueado no momento.
          </p>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
            {blockedUsers.map((b) => (
              <div
                key={b.id}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                  padding: '12px 16px',
                  backgroundColor: 'var(--color-bg-app)',
                  borderRadius: 'var(--radius-md)',
                  border: '1px solid var(--color-border)'
                }}
              >
                <span style={{ fontWeight: 600 }}>{b.blockedName}</span>
                <Button
                  variant="outline"
                  size="small"
                  icon={UserCheck}
                  onClick={() => handleUnblock(b.blockedUserId, b.blockedName)}
                >
                  Desbloquear
                </Button>
              </div>
            ))}
          </div>
        )}
      </Card>
    </div>
  );
}
