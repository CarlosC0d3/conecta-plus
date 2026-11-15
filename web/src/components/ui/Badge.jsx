import React from 'react';

export default function Badge({
  children,
  variant = 'tag', // 'ensina' | 'precisa' | 'oferece' | 'tag' | 'success' | 'warning'
  size = 'medium'   // 'small' | 'medium'
}) {
  const getBadgeStyle = () => {
    let bg = 'var(--color-secondary-light)';
    let color = 'var(--color-secondary)';
    let border = '1px solid var(--color-border)';

    if (variant === 'ensina') {
      bg = 'var(--color-secondary)';
      color = '#FFFFFF';
      border = 'none';
    } else if (variant === 'precisa') {
      bg = 'var(--color-primary)';
      color = '#FFFFFF';
      border = 'none';
    } else if (variant === 'oferece') {
      bg = 'var(--color-accent-oferece)';
      color = '#FFFFFF';
      border = 'none';
    } else if (variant === 'success') {
      bg = 'var(--color-success-bg)';
      color = 'var(--color-success)';
      border = '1px solid var(--color-success)';
    }

    const padding = size === 'small' ? '2px 8px' : '4px 12px';
    const fontSize = size === 'small' ? '0.75rem' : '0.85rem';

    return {
      display: 'inline-flex',
      alignItems: 'center',
      gap: '4px',
      backgroundColor: bg,
      color,
      border,
      padding,
      fontSize,
      fontWeight: 600,
      borderRadius: 'var(--radius-full)',
      lineHeight: 1.2,
      whiteSpace: 'nowrap'
    };
  };

  return <span style={getBadgeStyle()}>{children}</span>;
}

