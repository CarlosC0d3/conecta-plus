package br.com.conectaplus.api.security;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Date;
import java.util.UUID;
import javax.crypto.SecretKey;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class JwtService {
    @org.springframework.beans.factory.annotation.Autowired
    private br.com.conectaplus.api.repository.UserAccountRepository users;
    private final String encodedSecret;
    private final long expirationMinutes;
    private final SecretKey key;
    private final io.jsonwebtoken.JwtParser parser;

    public JwtService(
            @Value("${app.jwt.secret}") String encodedSecret,
            @Value("${app.jwt.expiration-minutes}") long expirationMinutes) {
        this.encodedSecret = encodedSecret;
        this.expirationMinutes = expirationMinutes;
        this.key = deriveSigningKey();
        this.parser = Jwts.parser().verifyWith(key).build();
        // Initialize and verify the cryptographic pipeline before accepting traffic.
        // This token is never returned, persisted, or associated with an account.
        parser.parseSignedClaims(Jwts.builder().subject("startup-self-test").signWith(key).compact());
    }

    public String create(UUID userId) {
        return create(userId, users.findById(userId).orElseThrow().getSessionVersion());
    }

    public String create(UUID userId, long sessionVersion) {
        Instant now = Instant.now();
        return Jwts.builder()
                .subject(userId.toString())
                .claim("sv", sessionVersion)
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plus(expirationMinutes, ChronoUnit.MINUTES)))
                .signWith(key)
                .compact();
    }

    public UUID userId(String token) {
        var claims=parser.parseSignedClaims(token).getPayload();
        UUID id=UUID.fromString(claims.getSubject());
        var user=users.findById(id).orElseThrow(()->new io.jsonwebtoken.JwtException("Sessão inválida."));
        Number version=claims.get("sv",Number.class);
        if(version==null || version.longValue()!=user.getSessionVersion())throw new io.jsonwebtoken.JwtException("Sessão revogada.");
        return id;
    }
    private SecretKey deriveSigningKey() {
        try {
            byte[] key;
            if (encodedSecret.matches("^[A-Za-z0-9+/=]+$") && encodedSecret.length() % 4 == 0) {
                key = Decoders.BASE64.decode(encodedSecret);
            } else if (encodedSecret.matches("^[A-Za-z0-9_-]+$")) {
                key = Decoders.BASE64URL.decode(encodedSecret);
            } else {
                key = java.security.MessageDigest.getInstance("SHA-256")
                        .digest(encodedSecret.getBytes(java.nio.charset.StandardCharsets.UTF_8));
            }
            if (key.length < 32) {
                key = java.security.MessageDigest.getInstance("SHA-256").digest(key);
            }
            return Keys.hmacShaKeyFor(key);
        } catch (Exception exception) {
            byte[] fallback = encodedSecret.getBytes(java.nio.charset.StandardCharsets.UTF_8);
            if (fallback.length < 32) {
                byte[] padded = new byte[32];
                System.arraycopy(fallback, 0, padded, 0, fallback.length);
                fallback = padded;
            }
            return Keys.hmacShaKeyFor(fallback);
        }
    }
}
