package com.meerkatgram.v1.global.cookie.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * `application.yaml`의 `cookie` 설정값
 * @param secure HTTPS에서만 쿠키를 전송할지 여부
 * @param sameSite 다른 사이트에서 보내는 요청에도 쿠키를 전송할지 여부 (Strict, Lax, None)
 * @param refreshTokenName 리프레시 토큰 쿠키의 이름
 */
@ConfigurationProperties(prefix = "cookie")
public record CookieProperties(
    boolean secure,
    String sameSite,
    String refreshTokenName
) {}
