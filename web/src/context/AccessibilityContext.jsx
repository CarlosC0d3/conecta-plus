import React, { createContext, useContext, useState, useEffect } from 'react';

const AccessibilityContext = createContext(null);

export function AccessibilityProvider({ children }) {
  // Escala de fontes: 1 (normal), 1.15 (grande), 1.3 (extra grande)
  const [fontScaleIndex, setFontScaleIndex] = useState(() => {
    const saved = localStorage.getItem('conecta_font_scale_index');
    return saved !== null ? parseInt(saved, 10) : 0;
  });

  const fontScales = [
    { label: 'Normal', scale: 1 },
    { label: 'Grande', scale: 1.15 },
    { label: 'Extra Grande', scale: 1.30 }
  ];

  // Modo Alto Contraste
  const [highContrast, setHighContrast] = useState(() => {
    return localStorage.getItem('conecta_high_contrast') === 'true';
  });

  // Atualiza CSS Variables e atributos do HTML
  useEffect(() => {
    const currentScale = fontScales[fontScaleIndex].scale;
    document.documentElement.style.setProperty('--font-base-scale', currentScale);
    localStorage.setItem('conecta_font_scale_index', fontScaleIndex.toString());
  }, [fontScaleIndex]);

  useEffect(() => {
    if (highContrast) {
      document.documentElement.setAttribute('data-contrast', 'high');
      localStorage.setItem('conecta_high_contrast', 'true');
    } else {
      document.documentElement.removeAttribute('data-contrast');
      localStorage.setItem('conecta_high_contrast', 'false');
    }
  }, [highContrast]);

  const increaseFontSize = () => {
    setFontScaleIndex((prev) => Math.min(prev + 1, fontScales.length - 1));
  };

  const decreaseFontSize = () => {
    setFontScaleIndex((prev) => Math.max(prev - 1, 0));
  };

  const resetFontSize = () => {
    setFontScaleIndex(0);
  };

  const toggleContrast = () => {
    setHighContrast((prev) => !prev);
  };

  return (
    <AccessibilityContext.Provider
      value={{
        fontScaleIndex,
        currentScaleLabel: fontScales[fontScaleIndex].label,
        isMinFont: fontScaleIndex === 0,
        isMaxFont: fontScaleIndex === fontScales.length - 1,
        highContrast,
        increaseFontSize,
        decreaseFontSize,
        resetFontSize,
        toggleContrast
      }}
    >
      {children}
    </AccessibilityContext.Provider>
  );
}

export function useAccessibility() {
  const context = useContext(AccessibilityContext);
  if (!context) {
    throw new Error('useAccessibility deve ser utilizado dentro de um AccessibilityProvider');
  }
  return context;
}

