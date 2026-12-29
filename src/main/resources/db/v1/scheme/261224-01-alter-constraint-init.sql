USE osondoson;

-- ==========================================
-- 1. UNIQUE 제약조건 설정
-- ==========================================

-- users
ALTER TABLE users
    ADD CONSTRAINT uk_users_email UNIQUE (`email`);

-- device_states (기기당 1개의 현재 상태만 유지)
ALTER TABLE device_states
    ADD CONSTRAINT uk_device_states_device_id UNIQUE (`device_id`);

-- auth_sessions
ALTER TABLE auth_sessions
    ADD CONSTRAINT uk_auth_sessions_refresh_token UNIQUE (`refresh_token`);

-- ==========================================
-- 2. FOREIGN KEY 제약조건 설정
-- ==========================================

-- profiles -> users
ALTER TABLE profiles
    ADD CONSTRAINT fk_profiles_user
        FOREIGN KEY (`user_id`) REFERENCES users (`id`);

-- homes -> profiles
ALTER TABLE homes
    ADD CONSTRAINT fk_homes_profile
        FOREIGN KEY (`profile_id`) REFERENCES profiles (`id`);

-- rooms -> homes
ALTER TABLE rooms
    ADD CONSTRAINT fk_rooms_home
        FOREIGN KEY (`home_id`) REFERENCES homes (`id`);

-- devices -> rooms
ALTER TABLE devices
    ADD CONSTRAINT fk_devices_room
        FOREIGN KEY (`room_id`) REFERENCES rooms (`id`);

-- device_states -> devices
ALTER TABLE device_states
    ADD CONSTRAINT fk_device_states_device
        FOREIGN KEY (`device_id`) REFERENCES devices (`id`);

-- schedules -> devices, profiles
ALTER TABLE schedules
    ADD CONSTRAINT fk_schedules_device
        FOREIGN KEY (`device_id`) REFERENCES devices (`id`);

ALTER TABLE schedules
    ADD CONSTRAINT fk_schedules_profile
        FOREIGN KEY (`profile_id`) REFERENCES profiles (`id`);

-- control_logs -> devices, profiles
ALTER TABLE control_logs
    ADD CONSTRAINT fk_control_logs_device
        FOREIGN KEY (`device_id`) REFERENCES devices (`id`);

ALTER TABLE control_logs
    ADD CONSTRAINT fk_control_logs_profile
        FOREIGN KEY (`profile_id`) REFERENCES profiles (`id`);

-- sensor_readings -> rooms
ALTER TABLE sensor_readings
    ADD CONSTRAINT fk_sensor_readings_room
        FOREIGN KEY (`room_id`) REFERENCES rooms (`id`);

-- alerts -> homes
ALTER TABLE alerts
    ADD CONSTRAINT fk_alerts_home
        FOREIGN KEY (`home_id`) REFERENCES homes (`id`);

-- auth_sessions -> users, profiles
ALTER TABLE auth_sessions
    ADD CONSTRAINT fk_auth_sessions_user
        FOREIGN KEY (`user_id`) REFERENCES users (`id`);

ALTER TABLE auth_sessions
    ADD CONSTRAINT fk_auth_sessions_profile
        FOREIGN KEY (`profile_id`) REFERENCES profiles (`id`);

-- ==========================================
-- 3. INDEX 설정
-- ==========================================

-- auth_sessions 조회 성능 최적화
ALTER TABLE auth_sessions
    ADD INDEX idx_auth_sessions_refresh_hash (`refresh_token`);
