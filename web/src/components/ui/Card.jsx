import React from 'react';

export default function Card({
  children,
  padding = '20px',
  bordered = true,
  elevation = 'sm', // 'none' | 'sm' | 'md' | 'lg'
  style = {},
  className = '',
  as = 'div',
  ...rest
}) {
  const Component = as;

  const getElevation = () => {
    if (elevation === 'none') return 'none';
    if (elevation === 'md') return 'var(--shadow-md)';
    if (elevation === 'lg') return 'var(--shadow-lg)';
    return 'var(--shadow-sm)';
  };

  return (
    <Component
      style={{
        backgroundColor: 'var(--color-bg-surface)',
        borderRadius: 'var(--radius-lg)',
        border: bordered ? '1px solid var(--color-border)' : 'none',
        boxShadow: getElevation(),
        padding,
        ...style
      }}
      className={`surface-card ${className}`}
      {...rest}
    >
      {children}
    </Component>
  );
}
