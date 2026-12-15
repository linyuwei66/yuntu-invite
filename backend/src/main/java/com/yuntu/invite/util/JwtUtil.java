package com.yuntu.invite.util;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

@Component
public class JwtUtil {

    @Value("${invite.jwt-secret}")
    private String secret;

    @Value("${invite.jwt-expire-hours}")
    private long expireHours;

    private SecretKey key() {
        byte[] bytes = secret.getBytes(StandardCharsets.UTF_8);
        // jjwt 0.12 强制 HS256 密钥 >= 256 bit = 32 字节，不够自动补齐
        if (bytes.length < 32) {
            byte[] padded = new byte[32];
            System.arraycopy(bytes, 0, padded, 0, bytes.length);
            // 重复原始密钥填满剩余字节，保持确定性
            for (int i = bytes.length; i < 32; i++) {
                padded[i] = bytes[i % bytes.length];
            }
            bytes = padded;
        }
        return Keys.hmacShaKeyFor(bytes);
    }

    public String generate(long userId, String username) {
        long now = System.currentTimeMillis();
        return Jwts.builder()
                .subject(String.valueOf(userId))
                .claim("username", username)
                .issuedAt(new Date(now))
                .expiration(new Date(now + expireHours * 3600 * 1000))
                .signWith(key())
                .compact();
    }

    public Claims parse(String token) {
        return Jwts.parser().verifyWith(key()).build().parseSignedClaims(token).getPayload();
    }

    public boolean validate(String token) {
        try {
            parse(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}
