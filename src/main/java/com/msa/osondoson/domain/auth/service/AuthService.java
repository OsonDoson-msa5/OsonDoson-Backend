package com.msa.osondoson.domain.auth.service;

import com.msa.osondoson.domain.auth.entity.AuthSession;
import com.msa.osondoson.domain.auth.mapper.AuthSessionMapper;
import com.msa.osondoson.domain.auth.request.LoginRequestDTO;
import com.msa.osondoson.domain.auth.response.AuthResponseDTO;
import com.msa.osondoson.domain.user.entity.User;
import com.msa.osondoson.domain.user.mapper.UserMapper;
import com.msa.osondoson.global.error.constant.CustomErrorCode;
import com.msa.osondoson.global.error.custom.BusinessException;
import com.msa.osondoson.global.security.jwt.JwtPayloadDTO;
import com.msa.osondoson.global.security.jwt.JwtProvider;
import com.msa.osondoson.global.security.jwt.config.JwtProperties;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class AuthService {
    private final UserMapper userMapper;
    private final AuthSessionMapper authSessionMapper;
    private final PasswordEncoder passwordEncoder;
    private final JwtProvider jwtProvider;
    private final JwtProperties jwtProperties;

    @Transactional(rollbackFor = Exception.class)
    public AuthResponseDTO login(LoginRequestDTO loginRequestDTO) {
        // 이메일로 유저 정보 획득 & 유저 가입 여부 체크
        User user = userMapper.findByEmail(loginRequestDTO.email())
            .orElseThrow(() ->
                new BusinessException(CustomErrorCode.LOGIN_FAILED_ERROR, "아이디와 비밀번호를 확인해주세요.")
            );

        // 비밀번호 체크
        if(!passwordEncoder.matches(loginRequestDTO.password(), user.getPassword())) {
            throw new BusinessException(CustomErrorCode.LOGIN_FAILED_ERROR, "아이디와 비밀번호를 확인해주세요.");
        }

        // 탈퇴 여부 확인
        if(user.getIsWithdraw()) {
            throw new BusinessException(CustomErrorCode.LOGIN_FAILED_ERROR, "탈퇴한 회원입니다.");
        }

        // 토큰 생성 (role은 프로필 선택 전이라 담지 않음)
        String accessToken = jwtProvider.generateAccessToken(user.getId(), null);
        String refreshToken = jwtProvider.generateRefreshToken(user.getId(), null);

        // 기기별 세션 추가
        authSessionMapper.insert(user.getId(), refreshToken, this.refreshTokenExpiresAt());

        return AuthResponseDTO.from(user, accessToken, refreshToken);
    }

    @Transactional(rollbackFor = Exception.class)
    public AuthResponseDTO reissue(String refreshToken) {
        // 리프레시 토큰 검증 및 클레임 추출
        JwtPayloadDTO jwtPayloadDTO = jwtProvider.extractRefreshTokenClaims(refreshToken);

        // 로그인 세션 확인
        AuthSession session = authSessionMapper.findByRefreshToken(refreshToken)
            .orElseThrow(() -> new BusinessException(CustomErrorCode.INVALID_TOKEN_ERROR, "비로그인 상태입니다."));

        // 유저 획득 및 가입여부 확인
        User user = userMapper.findById(jwtPayloadDTO.userId())
            .orElseThrow(() -> new BusinessException(CustomErrorCode.INVALID_TOKEN_ERROR, "유효하지 않은 회원의 토큰입니다."));

        // 탈퇴 여부 확인
        if(user.getIsWithdraw()) {
            throw new BusinessException(CustomErrorCode.INVALID_TOKEN_ERROR, "탈퇴한 회원입니다.");
        }

        // 토큰 생성
        String newAccessToken = jwtProvider.generateAccessToken(user.getId(), null);
        String newRefreshToken = jwtProvider.generateRefreshToken(user.getId(), null);

        // 같은 리프레시 토큰으로 먼저 처리된 요청이 있는지 확인
        if(authSessionMapper.rotateRefreshToken(session.getId(), refreshToken, newRefreshToken, this.refreshTokenExpiresAt()) == 0) {
            throw new BusinessException(CustomErrorCode.INVALID_TOKEN_ERROR, "이미 사용한 토큰입니다.");
        }

        return AuthResponseDTO.from(user, newAccessToken, newRefreshToken);
    }

    /**
     * 현재 기기의 세션만 로그아웃
     */
    @Transactional(rollbackFor = Exception.class)
    public void logout(long userId, String refreshToken) {
        authSessionMapper.delete(userId, refreshToken);
    }

    private LocalDateTime refreshTokenExpiresAt() {
        return LocalDateTime.now().plus(Duration.ofMillis(jwtProperties.refreshTokenExpiry()));
    }
}
