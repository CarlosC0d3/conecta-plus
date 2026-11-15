import React from 'react';

export default function Input({
  label,
  id,
  type = 'text',
  value,
  onChange,
  placeholder,
  error,
  helperText,
  required = false,
  icon: Icon,
  disabled = false,
  ...rest
}) {
  const inputId = id || (label ? label.toLowerCase().replace(/\s+/g, '-') : undefined);
  const errorId = inputId ? `${inputId}-error` : undefined;
  const helperId = inputId ? `${inputId}-helper` : undefined;

  return (
    <div style={{ marginBottom: '16px', width: '100%' }}>
      {label && (
        <label
          htmlFor={inputId}
          style={{
            display: 'block',
            fontWeight: 600,
            fontSize: 'var(--font-size-base)',
            color: 'var(--color-text-title)',
            marginBottom: '6px'
          }}
        >
          {label}
          {required && <span style={{ color: 'var(--color-danger)', marginLeft: '4px' }} aria-hidden="true">*</span>}
        </label>
      )}

      <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
        {Icon && (
          <div
            style={{
              position: 'absolute',
              left: '14px',
              color: 'var(--color-text-muted)',
              display: 'flex',
              alignItems: 'center',
              pointerEvents: 'none'
            }}
          >
            <Icon size={20} aria-hidden="true" />
          </div>
        )}
        <input
          id={inputId}
          type={type}
          value={value}
          onChange={onChange}
          placeholder={placeholder}
          required={required}
          disabled={disabled}
          aria-invalid={!!error}
          aria-describedby={`${error ? errorId : ''} ${helperText ? helperId : ''}`.trim() || undefined}
          style={{
            paddingLeft: Icon ? '44px' : '14px',
            borderColor: error ? 'var(--color-danger)' : 'var(--color-border)'
          }}
          {...rest}
        />
      </div>

      {helperText && !error && (
        <p id={helperId} style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-text-muted)', marginTop: '4px' }}>
          {helperText}
        </p>
      )}

      {error && (
        <p id={errorId} role="alert" style={{ fontSize: 'var(--font-size-sm)', color: 'var(--color-danger)', marginTop: '4px', fontWeight: 600 }}>
          {error}
        </p>
      )}
    </div>
  );
}

