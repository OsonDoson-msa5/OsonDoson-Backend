
ALTER TABLE users ADD UNIQUE (email);
ALTER TABLE device_states ADD UNIQUE (device_id);
ALTER TABLE profiles ADD FOREIGN KEY (user_id) REFERENCES users (id);
ALTER TABLE homes ADD FOREIGN KEY (user_id) REFERENCES users (id);
ALTER TABLE rooms ADD FOREIGN KEY (home_id) REFERENCES homes (id);
ALTER TABLE devices ADD FOREIGN KEY (room_id) REFERENCES rooms (id);
ALTER TABLE device_states ADD FOREIGN KEY (device_id) REFERENCES devices (id);
ALTER TABLE schedules ADD FOREIGN KEY (device_id) REFERENCES devices (id);
ALTER TABLE control_logs ADD FOREIGN KEY (device_id) REFERENCES devices (id);
ALTER TABLE control_logs ADD FOREIGN KEY (profile_id) REFERENCES profiles (id);
ALTER TABLE sensor_readings ADD FOREIGN KEY (room_id) REFERENCES rooms (id);
ALTER TABLE alerts ADD FOREIGN KEY (home_id) REFERENCES homes (id);