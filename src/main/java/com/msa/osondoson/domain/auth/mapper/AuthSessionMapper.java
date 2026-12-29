package com.msa.osondoson.domain.auth.mapper;

import com.msa.osondoson.domain.auth.entity.AuthSession;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDateTime;
import java.util.Optional;

@Mapper
public interface AuthSessionMapper {
    void insert(
        @Param("userId") long userId,
        @Param("refreshToken") String refreshToken,
        @Param("expiresAt") LocalDateTime expiresAt
    );

    Optional<AuthSession> findByRefreshToken(@Param("refreshToken") String refreshToken);

    /**
     * 기존 토큰이 일치할 때만 새 토큰으로 교체
     * @return 갱신된 행의 수 (0이면 이미 사용했거나 로그아웃된 토큰)
     */
    int rotateRefreshToken(
        @Param("id") long id,
        @Param("oldRefreshToken") String oldRefreshToken,
        @Param("newRefreshToken") String newRefreshToken,
        @Param("expiresAt") LocalDateTime expiresAt
    );

    void delete(@Param("userId") long userId, @Param("refreshToken") String refreshToken);
}
