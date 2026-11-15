import React from 'react';
import { Link } from 'react-router-dom';

export default function Logo({ size = 'medium', showSlogan = false, to = '/' }) {
  const sizeMap = {
    small: { iconWidth: 32, iconHeight: 20, fontSize: '1.25rem' },
    medium: { iconWidth: 44, iconHeight: 28, fontSize: '1.65rem' },
    large: { iconWidth: 56, iconHeight: 36, fontSize: '2.1rem' }
  };

  const { iconWidth, iconHeight, fontSize } = sizeMap[size] || sizeMap.medium;

  const content = (
    <div style={{ display: 'inline-flex', alignItems: 'center', gap: '10px', textDecoration: 'none' }}>
      <svg
        width={iconWidth}
        height={iconHeight}
        viewBox="0 0 100 60"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
        aria-hidden="true"
      >
        {/* Anel Conecta+ com gradiente de conexão */}
        <path
          d="M30 14 C18 14 10 21 10 30 C10 39 18 46 30 46 C42 46 50 35 50 30 C50 25 58 14 70 14 C82 14 90 21 90 30 C90 39 82 46 70 46 C58 46 50 35 50 30 C50 25 42 14 30 14 Z"
          stroke="var(--color-secondary)"
          strokeWidth="8"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
        <circle cx="30" cy="30" r="6" fill="var(--color-primary)" />
        <circle cx="70" cy="30" r="6" fill="var(--color-primary)" />
      </svg>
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
          Conecta<span style={{ color: 'var(--color-primary)' }}>+</span>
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

