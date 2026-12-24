USE osondoson;

-- ==========================================
-- 1. UNIQUE 제약조건 설정
-- ==========================================
ALTER TABLE users
    ADD CONSTRAINT uk_users_email UNIQUE (`email`);

-- ==========================================
-- 2. FOREIGN KEY 제약조건 설정
-- ==========================================

-- 2. homes -> users
ALTER TABLE homes
    ADD CONSTRAINT fk_homes_user
        FOREIGN KEY (`user_id`) REFERENCES users (`id`);

-- 3. alerts -> homes
ALTER TABLE alerts
    ADD CONSTRAINT fk_alerts_home
        FOREIGN KEY (`home_id`) REFERENCES homes (`id`);

-- 4. rooms -> homes
ALTER TABLE rooms
    ADD CONSTRAINT fk_rooms_home
        FOREIGN KEY (`home_id`) REFERENCES homes (`id`);

-- 5. sensor_readings -> rooms
ALTER TABLE sensor_readings
    ADD CONSTRAINT fk_sensor_readings_room
        FOREIGN KEY (`room_id`) REFERENCES rooms (`id`);

-- 6. devices -> rooms
ALTER TABLE devices
    ADD CONSTRAINT fk_devices_room
        FOREIGN KEY (`room_id`) REFERENCES rooms (`id`);

-- 7. device_states -> devices
ALTER TABLE device_states
    ADD CONSTRAINT fk_device_states_device
        FOREIGN KEY (`device_id`) REFERENCES devices (`id`);

-- 8. schedules -> devices
ALTER TABLE schedules
    ADD CONSTRAINT fk_schedules_device
        FOREIGN KEY (`device_id`) REFERENCES devices (`id`);

-- 9. control_logs -> devices, users
ALTER TABLE control_logs
    ADD CONSTRAINT fk_control_logs_device
        FOREIGN KEY (`device_id`) REFERENCES devices (`id`);

ALTER TABLE control_logs
    ADD CONSTRAINT fk_control_logs_user
        FOREIGN KEY (`user_id`) REFERENCES users (`id`);
