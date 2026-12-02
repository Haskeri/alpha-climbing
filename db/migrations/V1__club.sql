CREATE TABLE users (
 id SERIAL PRIMARY KEY, login VARCHAR(64) NOT NULL UNIQUE,
 password_hash VARCHAR(256) NOT NULL, full_name VARCHAR(128) NOT NULL,
 role VARCHAR(16) NOT NULL, is_approved BOOLEAN NOT NULL,
 failed_attempts INTEGER NOT NULL, locked_until TIMESTAMP, created_at TIMESTAMP NOT NULL
);
CREATE TABLE peaks (
 id SERIAL PRIMARY KEY, name VARCHAR(128) NOT NULL UNIQUE,
 height INTEGER NOT NULL, country VARCHAR(128) NOT NULL
);
CREATE TABLE climbers (
 id SERIAL PRIMARY KEY, full_name VARCHAR(128) NOT NULL,
 birth_year INTEGER, rank VARCHAR(64) NOT NULL
);
CREATE TABLE climbing_groups (
 id SERIAL PRIMARY KEY, name VARCHAR(128) NOT NULL, peak_id INTEGER NOT NULL REFERENCES peaks(id),
 start_date DATE NOT NULL, end_date DATE NOT NULL, leader_id INTEGER REFERENCES users(id)
);
CREATE TABLE group_members (
 group_id INTEGER REFERENCES climbing_groups(id), climber_id INTEGER REFERENCES climbers(id),
 PRIMARY KEY (group_id, climber_id)
);
