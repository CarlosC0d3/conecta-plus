import React from 'react';
import { useAccessibility } from '../../context/AccessibilityContext';
import { Type, SunMoon, RotateCcw } from 'lucide-react';

export default function AccessibilityBar() {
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

  return (
    <aside
      aria-label="Ferramentas de Acessibilidade"
      style={{
        backgroundColor: 'var(--color-secondary-light)',
        borderBottom: '1px solid var(--color-border)',
        padding: '6px 16px',
        fontSize: 'var(--font-size-sm)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        flexWrap: 'wrap',
        gap: '8px',
        color: 'var(--color-text-body)'
      }}
    >
      <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
        <span style={{ fontWeight: 600 }}>Acessibilidade:</span>
        <span>Ajuste o tamanho e contraste para uma leitura confortável</span>
      </div>

      <div style={{ display: 'flex', alignItems: 'center', gap: '12px', flexWrap: 'wrap' }}>
        {/* Controle de Tamanho de Fonte */}
        <div style={{ display: 'inline-flex', alignItems: 'center', gap: '4px', backgroundColor: 'var(--color-bg-surface)', padding: '2px 6px', borderRadius: 'var(--radius-sm)', border: '1px solid var(--color-border)' }}>
          <Type size={16} aria-hidden="true" style={{ marginRight: '4px', color: 'var(--color-secondary)' }} />
          <button
            onClick={decreaseFontSize}
            disabled={isMinFont}
            aria-label="Diminuir tamanho do texto"
            title="Diminuir texto (A-)"
            style={{
              padding: '4px 8px',
              minHeight: '32px',
              fontWeight: 700,
              borderRadius: '4px',
              color: 'var(--color-text-body)'
            }}
          >
            A-
          </button>
          <span style={{ padding: '0 4px', fontWeight: 600, fontSize: '0.85rem' }}>
            {currentScaleLabel}
          </span>
          <button
            onClick={increaseFontSize}
            disabled={isMaxFont}
            aria-label="Aumentar tamanho do texto"
            title="Aumentar texto (A+)"
            style={{
              padding: '4px 8px',
              minHeight: '32px',
              fontWeight: 700,
              borderRadius: '4px',
              color: 'var(--color-text-body)'
            }}
          >
            A+
          </button>
        </div>

        {/* Alternador de Alto Contraste */}
        <button
          onClick={toggleContrast}
          aria-pressed={highContrast}
          aria-label={highContrast ? 'Desativar alto contraste' : 'Ativar alto contraste'}
          style={{
            padding: '6px 12px',
            minHeight: '36px',
            backgroundColor: highContrast ? '#FFFF00' : 'var(--color-bg-surface)',
            color: highContrast ? '#000000' : 'var(--color-text-body)',
            border: '1px solid var(--color-border)',
            borderRadius: 'var(--radius-sm)',
            fontWeight: 600,
            gap: '6px'
          }}
        >
          <SunMoon size={16} aria-hidden="true" />
          <span>{highContrast ? 'Alto Contraste: Ativo' : 'Alto Contraste'}</span>
        </button>

        {/* Resetar preferências */}
        <button
          onClick={resetFontSize}
          aria-label="Restaurar tamanho padrão da fonte"
          title="Restaurar tamanho original"
          style={{
            padding: '4px 8px',
            minHeight: '36px',
            color: 'var(--color-text-muted)',
            gap: '4px',
            fontSize: '0.85rem'
          }}
        >
          <RotateCcw size={14} aria-hidden="true" />
          <span>Padrão</span>
        </button>
      </div>
    </aside>
  );
}

