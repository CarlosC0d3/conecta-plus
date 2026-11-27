import React from 'react';
import { Link } from 'react-router-dom';

export default function Logo({ size = 'medium', showSlogan = false, to = '/' }) {
  const sizeMap = {
    small: { iconWidth: 32, iconHeight: 20, fontSize: '1.25rem' },
    medium: { iconWidth: 44, iconHeight: 28, fontSize: '1.65rem' },
    large: { iconWidth: 56, iconHeight: 36, fontSize: '2.1rem' }
  };

  const { iconWidth, fontSize } = sizeMap[size] || sizeMap.medium;

  const content = (
    <div style={{ display: 'inline-flex', alignItems: 'center', gap: '10px', textDecoration: 'none' }}>
      <span className="official-mark" style={{ width: iconWidth, height: iconWidth }}><img src="/assets/design/logo-oficial.png" alt="" /></span>
      <div>
        <span
          style={{
            fontSize,
            fontWeight: 800,
            color: 'var(--color-secondary)',
            letterSpacing: '-0.5px',
            lineHeight: 1
          }}
        >
          Conecta<span style={{ color: 'var(--color-orange)' }}>+</span>
        </span>
        {showSlogan && (
          <p
            style={{
              fontSize: '0.8rem',
              color: 'var(--color-text-muted)',
              marginTop: '4px',
              fontWeight: 500,
              lineHeight: 1.2
            }}
          >
            Conectando pessoas 50+ por saberes e afinidades
          </p>
        )}
      </div>
    </div>
  );

  if (to) {
    return (
      <Link to={to} style={{ textDecoration: 'none' }} aria-label="Conecta+ Página Inicial">
        {content}
      </Link>
    );
  }

  return content;
}
