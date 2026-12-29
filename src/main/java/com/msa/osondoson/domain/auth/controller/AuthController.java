package com.msa.osondoson.domain.auth.controller;

import com.msa.osondoson.domain.auth.request.LoginRequestDTO;
import com.msa.osondoson.domain.auth.response.AuthResponseDTO;
import com.msa.osondoson.domain.auth.service.AuthService;
import com.msa.osondoson.global.cookie.CookieManager;
import com.msa.osondoson.global.error.constant.CustomErrorCode;
import com.msa.osondoson.global.error.custom.BusinessException;
import com.msa.osondoson.global.response.GlobalResponseDTO;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {
    private final AuthService authService;
    private final CookieManager cookieManager;

    @PostMapping("/login")
    public ResponseEntity<GlobalResponseDTO<AuthResponseDTO>> login(
        @Valid @RequestBody LoginRequestDTO loginRequestDTO,
        HttpServletResponse response
    ) {
        AuthResponseDTO result = authService.login(loginRequestDTO);

        cookieManager.setRefreshTokenCookie(response, result.refreshToken());

        return ResponseEntity.ok(GlobalResponseDTO.success(result));
    }

    @PostMapping("/reissue-token")
    public ResponseEntity<GlobalResponseDTO<AuthResponseDTO>> reissue(
        HttpServletRequest request,
        HttpServletResponse response
    ) {
        // 쿠키에서 리프레시 토큰 획득
        String refreshToken = cookieManager.getRefreshToken(request)
            .orElseThrow(() -> new BusinessException(CustomErrorCode.INVALID_TOKEN_ERROR, "리프레시 토큰 없음"));

        AuthResponseDTO result = authService.reissue(refreshToken);

        cookieManager.setRefreshTokenCookie(response, result.refreshToken());

        return ResponseEntity.ok(GlobalResponseDTO.success(result));
    }

    @PreAuthorize("isAuthenticated()") // 로그인 한 요청만 통과
    @PostMapping("/logout")
    public ResponseEntity<GlobalResponseDTO<Void>> logout(
        Authentication authentication,
        HttpServletRequest request,
        HttpServletResponse response
    ) {
        long userId = Long.parseLong(authentication.getName());

        // 현재 기기의 세션 삭제
        cookieManager.getRefreshToken(request)
            .ifPresent(refreshToken -> authService.logout(userId, refreshToken));

        // Cookie에 저장한 리프레시 토큰 파기
        cookieManager.removeRefreshToken(response);

        return ResponseEntity.ok(GlobalResponseDTO.success());
    }
}
