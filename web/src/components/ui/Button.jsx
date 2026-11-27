import React from 'react';

export default function Button({
  children,
  variant = 'primary', // 'primary' | 'secondary' | 'outline' | 'ghost' | 'danger'
  size = 'medium',     // 'small' | 'medium' | 'large'
  fullWidth = false,
  isLoading = false,
  disabled = false,
  type = 'button',
  onClick,
  icon: Icon,
  iconPosition = 'left',
  ariaLabel,
  style,
  ...rest
}) {
  const getStyles = () => {
    let bg = 'var(--color-primary)';
    let color = 'var(--color-primary-contrast)';
    let border = 'none';

    if (variant === 'secondary') {
      bg = 'var(--color-secondary)';
      color = 'var(--color-secondary-contrast)';
    } else if (variant === 'outline') {
      bg = 'transparent';
      color = 'var(--color-secondary)';
      border = '2px solid var(--color-secondary)';
    } else if (variant === 'ghost') {
      bg = 'transparent';
      color = 'var(--color-text-body)';
    } else if (variant === 'danger') {
      bg = 'var(--color-danger)';
      color = 'var(--color-danger-contrast, #FFFFFF)';
    }

    let padding = '10px 20px';
    let fontSize = 'var(--font-size-base)';
    let minHeight = '48px';

    if (size === 'small') {
      padding = '6px 14px';
      fontSize = 'var(--font-size-sm)';
      minHeight = '48px';
    } else if (size === 'large') {
      padding = '14px 28px';
      fontSize = 'var(--font-size-lg)';
      minHeight = '56px';
    }

    return {
      backgroundColor: bg,
      color,
      border,
      padding,
      fontSize,
      minHeight,
      width: fullWidth ? '100%' : 'auto',
      borderRadius: 'var(--radius-md)',
      fontWeight: 600,
      display: 'inline-flex',
      alignItems: 'center',
      justifyContent: 'center',
      gap: '8px',
      cursor: disabled || isLoading ? 'not-allowed' : 'pointer',
      opacity: disabled || isLoading ? 0.65 : 1,
      transition: 'all var(--transition-fast)',
      boxShadow: variant === 'primary' || variant === 'secondary' ? 'var(--shadow-sm)' : 'none'
    };
  };

  return (
    <button
      type={type}
      onClick={onClick}
      disabled={disabled || isLoading}
      aria-label={ariaLabel}
      style={{ ...getStyles(), ...style }}
      {...rest}
    >
      {isLoading ? (
        <span style={{ display: 'inline-flex', alignItems: 'center', gap: '8px' }}>
          <span
            style={{
              width: '16px',
              height: '16px',
              border: '2px solid currentColor',
              borderTopColor: 'transparent',
              borderRadius: '50%',
              display: 'inline-block',
              animation: 'spin 0.8s linear infinite'
            }}
          />
          <span>Carregando...</span>
        </span>
      ) : (
        <>
          {Icon && iconPosition === 'left' && <Icon size={size === 'large' ? 22 : 18} aria-hidden="true" />}
          <span>{children}</span>
          {Icon && iconPosition === 'right' && <Icon size={size === 'large' ? 22 : 18} aria-hidden="true" />}
        </>
      )}
    </button>
  );
}
