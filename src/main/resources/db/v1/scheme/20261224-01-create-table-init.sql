-- OsonDoson DB 스키마 (MySQL 8.0 기준)
CREATE DATABASE osondoson;
USE osondoson;

-- 1. 사용자
CREATE TABLE users (
                       id          BIGINT       AUTO_INCREMENT,
                       email       VARCHAR(255) NOT NULL,
                       password    VARCHAR(255) NOT NULL,  -- 해시값 저장
                       refresh_token  VARCHAR(512),   -- 로그아웃 상태면 NULL
                       created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                       withdrawn_at DATETIME,   -- 탈퇴를 신청한 날
                       deleted_at  DATETIME,
                       PRIMARY KEY (id)
);

-- 프로필 (계정 하나를 가족이 함께 사용)
CREATE TABLE profiles (
                          id          BIGINT      AUTO_INCREMENT,
                          user_id     BIGINT      NOT NULL,
                          name        VARCHAR(50) NOT NULL,
                          created_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
                          updated_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                          deleted_at  DATETIME,
                          PRIMARY KEY (id)
);

-- 2. 집
CREATE TABLE homes (
                       id          BIGINT      AUTO_INCREMENT,
                       user_id     BIGINT      NOT NULL,
                       name        VARCHAR(50) NOT NULL,
                       template    VARCHAR(20),
                       created_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       updated_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                       deleted_at  DATETIME,
                       PRIMARY KEY (id)
);

-- 3. 방
CREATE TABLE rooms (
                       id          BIGINT      AUTO_INCREMENT,
                       home_id     BIGINT      NOT NULL,
                       name        VARCHAR(50) NOT NULL,
                       grid_x      INT         NOT NULL DEFAULT 0,
                       grid_y      INT         NOT NULL DEFAULT 0,
                       width       INT         NOT NULL DEFAULT 1,
                       height      INT         NOT NULL DEFAULT 1,
                       created_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       updated_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                       deleted_at  DATETIME,
                       PRIMARY KEY (id)
);

-- 4. 기기
CREATE TABLE devices (
                         id          BIGINT      AUTO_INCREMENT,
                         room_id     BIGINT      NOT NULL,
                         name        VARCHAR(50) NOT NULL,
                         type        VARCHAR(20) NOT NULL,
                         is_real     BOOLEAN     NOT NULL DEFAULT FALSE,
                         ip_address  VARCHAR(45),       -- 가상 기기는 NULL
                         pos_x       INT         NOT NULL DEFAULT 0,
                         pos_y       INT         NOT NULL DEFAULT 0,
                         watt        INT         NOT NULL DEFAULT 0,
                         created_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
                         updated_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                         deleted_at  DATETIME,
                         PRIMARY KEY (id)
);

-- 5. 기기 상태 (devices와 1:1)
CREATE TABLE device_states (
                               id           BIGINT   AUTO_INCREMENT,
                               device_id    BIGINT   NOT NULL,
                               power        BOOLEAN  NOT NULL DEFAULT FALSE,
                               brightness   INT,         -- 해당 기능이 없는 기기는 NULL
                               color_temp   INT,
                               target_temp  INT,
                               locked       BOOLEAN,
                               created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                               updated_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                               deleted_at   DATETIME,
                               PRIMARY KEY (id)
);

-- 6. 예약
CREATE TABLE schedules (
                           id           BIGINT      AUTO_INCREMENT,
                           device_id    BIGINT      NOT NULL,
                           profile_id   BIGINT      NOT NULL,   -- 예약을 등록한 프로필
                           run_time     TIME        NOT NULL,
                           repeat_days  VARCHAR(20) NOT NULL,
                           action       VARCHAR(30) NOT NULL,
                           enabled      BOOLEAN     NOT NULL DEFAULT TRUE,
                           created_at   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
                           updated_at   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                           deleted_at   DATETIME,
                           PRIMARY KEY (id)
);

-- 7. 제어 기록
CREATE TABLE control_logs (
                              id          BIGINT      AUTO_INCREMENT,
                              device_id   BIGINT      NOT NULL,
                              profile_id  BIGINT,       -- 조작한 프로필 (예약 실행이면 등록자)
                              via         VARCHAR(20) NOT NULL,
                              action      VARCHAR(30) NOT NULL,
                              created_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              updated_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                              deleted_at  DATETIME,
                              PRIMARY KEY (id)
);

-- 8. 센서 측정값
CREATE TABLE sensor_readings (
                                 id          BIGINT       AUTO_INCREMENT,
                                 room_id     BIGINT       NOT NULL,
                                 temp        DECIMAL(4,1),
                                 humidity    DECIMAL(4,1),
                                 created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                 updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                                 deleted_at  DATETIME,
                                 PRIMARY KEY (id)
);

-- 9. 알림
CREATE TABLE alerts (
                        id          BIGINT       AUTO_INCREMENT,
                        home_id     BIGINT       NOT NULL,
                        type        VARCHAR(20)  NOT NULL,
                        message     VARCHAR(255) NOT NULL,
                        `read`      BOOLEAN      NOT NULL DEFAULT FALSE,  -- 예약어라 백틱 필요
                        created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
                        updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                        deleted_at  DATETIME,
                        PRIMARY KEY (id)
);