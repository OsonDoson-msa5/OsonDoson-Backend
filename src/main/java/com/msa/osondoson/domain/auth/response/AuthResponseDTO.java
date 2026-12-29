package com.msa.osondoson.domain.auth.response;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.msa.osondoson.domain.user.entity.User;
import com.msa.osondoson.domain.user.response.UserResponseDTO;

public record AuthResponseDTO(
    UserResponseDTO user,
    String accessToken,
    @JsonIgnore // 리프레시 토큰은 쿠키로만 전달
    String refreshToken
) {
    public static AuthResponseDTO from(User user, String accessToken, String refreshToken) {
        return new AuthResponseDTO(UserResponseDTO.from(user), accessToken, refreshToken);
    }
}
