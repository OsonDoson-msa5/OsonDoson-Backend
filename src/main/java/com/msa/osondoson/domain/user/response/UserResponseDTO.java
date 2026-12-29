package com.msa.osondoson.domain.user.response;

import com.msa.osondoson.domain.user.entity.User;

public record UserResponseDTO(
    Long id,
    String email
) {
    public static UserResponseDTO from(User user) {
        return new UserResponseDTO(user.getId(), user.getEmail());
    }
}
