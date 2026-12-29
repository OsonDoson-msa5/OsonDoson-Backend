package com.msa.osondoson.global.security.jwt;

import lombok.Builder;

@Builder
public record JwtPayloadDTO(
    Long userId,
    String role
) {}
