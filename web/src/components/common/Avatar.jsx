import React, { useState } from 'react';

// Presentation-only fallback: never substitutes stock photography for a user.
export default function Avatar({ src, name = '', style = {}, ...rest }) {
  const [failedSrc, setFailedSrc] = useState(null);
  if (src && failedSrc !== src) return <img {...rest} src={src} alt={rest.alt || ''} style={{flexShrink:0,...style}} onError={() => setFailedSrc(src)} />;
  const initials = name.trim().split(/\s+/).filter(Boolean).slice(0,2).map(part=>part[0]).join('').toUpperCase() || '?';
  return <span role="img" aria-label={`Perfil de ${name || 'participante'}`} style={{display:'inline-flex',alignItems:'center',justifyContent:'center',flexShrink:0,background:'var(--color-secondary-light)',color:'var(--color-text-title)',fontWeight:700,...style}}>{initials}</span>;
}
