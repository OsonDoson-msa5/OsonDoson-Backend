package com.msa.osondoson.domain.user.entity;

import lombok.Getter;

@Getter
public class User {
    private Long id;
    private String email;
    private String password;
    private Boolean isWithdraw;
}
