package com.msa.osondoson.domain.auth.entity;

import lombok.Getter;

/**
 * 기기별 로그인 세션 (`auth_sessions`)
 */
@Getter
public class AuthSession {
    private Long id;
    private Long userId;
}
