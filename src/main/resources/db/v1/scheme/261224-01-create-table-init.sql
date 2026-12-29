CREATE DATABASE IF NOT EXISTS osondoson
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE osondoson;

-- 1. users (사용자)
CREATE TABLE IF NOT EXISTS users (
    `id`              BIGINT                             AUTO_INCREMENT PRIMARY KEY
    , `email`         VARCHAR(100)                       NOT NULL
    , `password`      VARCHAR(255) COLLATE utf8mb4_bin   NOT NULL COMMENT '소셜 로그인 유저는 임의의 해시값 넣을 것'
    , `provider`      VARCHAR(10)                        NOT NULL DEFAULT 'NONE'
    , `refresh_token` VARCHAR(500) COLLATE utf8mb4_bin   NULL
    , `is_withdraw`   BOOLEAN                            NOT NULL DEFAULT FALSE
    , `withdrawn_at`  DATETIME                           NULL
    , `created_at`    DATETIME                           NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at`    DATETIME                           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at`    DATETIME                           NULL
    );

-- 2. profiles (프로필)
CREATE TABLE IF NOT EXISTS profiles (
    `id`             BIGINT      AUTO_INCREMENT PRIMARY KEY
    , `user_id`      BIGINT      NOT NULL
    , `profile_name` VARCHAR(50) NOT NULL
    , `is_withdraw`  BOOLEAN     NOT NULL DEFAULT FALSE
    , `withdrawn_at` DATETIME    NULL
    , `created_at`   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at`   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at`   DATETIME    NULL
    );

-- 3. homes (집/공간)
CREATE TABLE IF NOT EXISTS homes (
    `id`           BIGINT      AUTO_INCREMENT PRIMARY KEY
    , `profile_id` BIGINT      NOT NULL
    , `home_name`  VARCHAR(50) NOT NULL
    , `template`   VARCHAR(20) NOT NULL COMMENT '원룸, 사무실, 주택, 아파트 등'
    , `created_at` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at` DATETIME    NULL
    );

-- 4. rooms (방)
CREATE TABLE IF NOT EXISTS rooms (
    `id`           BIGINT      AUTO_INCREMENT PRIMARY KEY
    , `home_id`    BIGINT      NOT NULL
    , `room_name`  VARCHAR(50) NOT NULL
    , `grid_x`     INT         NOT NULL DEFAULT 0
    , `grid_y`     INT         NOT NULL DEFAULT 0
    , `width`      INT         NOT NULL DEFAULT 1
    , `height`     INT         NOT NULL DEFAULT 1
    , `created_at` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at` DATETIME    NULL
    );

-- 5. devices (실제 기기 및 가상 기기)
CREATE TABLE IF NOT EXISTS devices (
    `id`            BIGINT      AUTO_INCREMENT PRIMARY KEY
    , `room_id`     BIGINT      NOT NULL
    , `device_name` VARCHAR(50) NOT NULL
    , `type`        VARCHAR(20) NOT NULL
    , `is_real`     BOOLEAN     NOT NULL DEFAULT FALSE
    , `ip_address`  VARCHAR(45) NULL
    , `pos_x`       INT         NOT NULL DEFAULT 0
    , `pos_y`       INT         NOT NULL DEFAULT 0
    , `watt`        INT         NOT NULL DEFAULT 0
    , `created_at`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at`  DATETIME    NULL
    );

-- 6. device_states (디바이스 상태)
CREATE TABLE IF NOT EXISTS device_states (
    `id`            BIGINT   AUTO_INCREMENT PRIMARY KEY
    , `device_id`   BIGINT   NOT NULL
    , `power`       BOOLEAN  NOT NULL DEFAULT FALSE
    , `brightness`  INT      NULL
    , `color_temp`  INT      NULL
    , `target_temp` INT      NULL
    , `locked`      BOOLEAN  NULL
    , `created_at`  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at`  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at`  DATETIME NULL
);

-- 7. schedules (스케줄/예약)
CREATE TABLE IF NOT EXISTS schedules (
    `id`            BIGINT      AUTO_INCREMENT PRIMARY KEY
    , `device_id`   BIGINT      NOT NULL
    , `profile_id`  BIGINT      NOT NULL COMMENT '예약을 등록한 프로필'
    , `run_time`    TIME        NOT NULL
    , `repeat_days` VARCHAR(20) NOT NULL
    , `action`      VARCHAR(30) NOT NULL
    , `enabled`     BOOLEAN     NOT NULL DEFAULT TRUE
    , `created_at`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at`  DATETIME    NULL
    );

-- 8. control_logs (제어 로그)
CREATE TABLE IF NOT EXISTS control_logs (
    `id`           BIGINT      AUTO_INCREMENT PRIMARY KEY
    , `device_id`  BIGINT      NOT NULL
    , `profile_id` BIGINT      NOT NULL
    , `via`        VARCHAR(20) NOT NULL COMMENT '제어 방식 구분'
    , `action`     VARCHAR(30) NOT NULL
    , `created_at` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at` DATETIME    NULL
    );

-- 9. sensor_readings (센서 측정 기록)
CREATE TABLE IF NOT EXISTS sensor_readings (
    `id`           BIGINT       AUTO_INCREMENT PRIMARY KEY
    , `room_id`    BIGINT       NOT NULL
    , `temp`       DECIMAL(4,1) NULL
    , `humidity`   DECIMAL(4,1) NULL
    , `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at` DATETIME     NULL
    );

-- 10. alerts (알림)
CREATE TABLE IF NOT EXISTS alerts (
    `id`           BIGINT       AUTO_INCREMENT PRIMARY KEY
    , `home_id`    BIGINT       NOT NULL
    , `type`       VARCHAR(20)  NOT NULL COMMENT '침입 감지, 기기 상태, 전력 사용량 초과, 예약 실행 완료, 시스템 알림'
    , `message`    VARCHAR(255) NOT NULL
    , `read`       BOOLEAN      NOT NULL DEFAULT FALSE
    , `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at` DATETIME     NULL
    );

-- 11. auth_sessions (기기별 인증 세션)
CREATE TABLE IF NOT EXISTS auth_sessions (
    `id`              BIGINT                           AUTO_INCREMENT PRIMARY KEY
    , `user_id`       BIGINT                           NOT NULL
    , `profile_id`    BIGINT                           NULL
    , `refresh_token` VARCHAR(255) COLLATE utf8mb4_bin NOT NULL
    , `device_name`   VARCHAR(100)                     NULL
    , `remember_me`   BOOLEAN                          NOT NULL DEFAULT FALSE
    , `token_version` INT                              NOT NULL DEFAULT 0
    , `expires_at`    DATETIME                         NOT NULL
    , `revoked_at`    DATETIME                         NULL
    , `created_at`    DATETIME                         NOT NULL DEFAULT CURRENT_TIMESTAMP
    , `updated_at`    DATETIME                         NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    , `deleted_at`    DATETIME                         NULL
);
