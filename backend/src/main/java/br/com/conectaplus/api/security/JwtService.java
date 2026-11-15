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
    private final String encodedSecret;
    private final long expirationMinutes;

    public JwtService(
            @Value("${app.jwt.secret}") String encodedSecret,
            @Value("${app.jwt.expiration-minutes}") long expirationMinutes) {
        this.encodedSecret = encodedSecret;
        this.expirationMinutes = expirationMinutes;
    }

    public String create(UUID userId) {
        Instant now = Instant.now();
        return Jwts.builder()
                .subject(userId.toString())
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plus(expirationMinutes, ChronoUnit.MINUTES)))
                .signWith(signingKey())
                .compact();
    }

    public UUID userId(String token) {
        return UUID.fromString(Jwts.parser()
                .verifyWith(signingKey())
                .build()
                .parseSignedClaims(token)
                .getPayload()
                .getSubject());
    }

    private SecretKey signingKey() {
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