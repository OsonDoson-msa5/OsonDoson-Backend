package com.msa.osondoson.domain.auth.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record LoginRequestDTO(
    @NotBlank @Email @Size(max = 100)
    String email,

    @NotBlank
    String password
) {}
