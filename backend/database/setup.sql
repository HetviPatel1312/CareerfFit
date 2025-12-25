-- CareerFit Database Setup Script 
-- PostgreSQL Database Creation and Initial Schema

-- Drop old conflicting tables if they exist
--DROP TABLE IF EXISTS career_skills CASCADE;
--DROP TABLE IF EXISTS skills CASCADE;
--DROP TABLE IF EXISTS user_careers CASCADE;
--DROP TABLE IF EXISTS questionnaires CASCADE;
--DROP TABLE IF EXISTS careers CASCADE;
--DROP TABLE IF EXISTS users CASCADE;

-- Create database if needed (run only once manually)
--CREATE DATABASE careerfit;

-- Connect to the database
\c careerfit;

-- Enable UUID extension (optional but useful)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

----------------------------------------------------------
-- USERS TABLE
----------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    role VARCHAR(20) DEFAULT 'USER' CHECK (role IN ('USER', 'ADMIN')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

----------------------------------------------------------
-- QUESTIONNAIRES TABLE
----------------------------------------------------------
CREATE TABLE IF NOT EXISTS questionnaires (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    answers TEXT,
    completion_percentage INTEGER DEFAULT 0,
    is_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

----------------------------------------------------------
-- CAREERS TABLE
----------------------------------------------------------
CREATE TABLE IF NOT EXISTS careers (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(100),
    average_salary DECIMAL(10,2),
    salary_currency VARCHAR(10) DEFAULT 'USD',
    demand_score INTEGER CHECK (demand_score >= 1 AND demand_score <= 100),
    required_skills TEXT,
    learning_resources TEXT,
    roadmap_steps TEXT,
    minimum_learning_time_months INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

----------------------------------------------------------
-- USER_CAREERS TABLE
----------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_careers (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    career_id BIGINT NOT NULL REFERENCES careers(id) ON DELETE CASCADE,
    match_score INTEGER CHECK (match_score >= 1 AND match_score <= 100),
    current_step INTEGER DEFAULT 0,
    is_bookmarked BOOLEAN DEFAULT FALSE,
    is_completed BOOLEAN DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, career_id)
);

----------------------------------------------------------
-- NEW: SKILLS TABLE
----------------------------------------------------------
CREATE TABLE IF NOT EXISTS skills (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL,
    category VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE
);

----------------------------------------------------------
-- NEW: CAREER_SKILLS TABLE
----------------------------------------------------------
CREATE TABLE IF NOT EXISTS career_skills (
    id BIGSERIAL PRIMARY KEY,
    career_id BIGINT NOT NULL REFERENCES careers(id) ON DELETE CASCADE,
    skill_id BIGINT NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    importance INTEGER CHECK (importance BETWEEN 1 AND 5) DEFAULT 3,
    UNIQUE (career_id, skill_id)
);

----------------------------------------------------------
-- TRIGGER FUNCTION FOR updated_at FIELDS
----------------------------------------------------------
CREATE OR REPLACE FUNCTION update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

----------------------------------------------------------
-- TRIGGERS
----------------------------------------------------------
CREATE TRIGGER update_users BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER update_questionnaires BEFORE UPDATE ON questionnaires
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER update_careers BEFORE UPDATE ON careers
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER update_user_careers BEFORE UPDATE ON user_careers
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

-- (Optional: You can add triggers for skills & career_skills later if needed)

----------------------------------------------------------
-- INDEXES
----------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_user_careers_user_id ON user_careers(user_id);
CREATE INDEX IF NOT EXISTS idx_user_careers_career_id ON user_careers(career_id);

-- NEW Indexes for performance
CREATE INDEX IF NOT EXISTS idx_skills_name ON skills(name);
CREATE INDEX IF NOT EXISTS idx_career_skills_career_id ON career_skills(career_id);
CREATE INDEX IF NOT EXISTS idx_career_skills_skill_id ON career_skills(skill_id);

----------------------------------------------------------
-- DEFAULT ADMIN SEED DATA
----------------------------------------------------------
INSERT INTO users (email, password, first_name, last_name, role) VALUES
('admin1@gmail.com', '$2a$10$AwbSjCHjUAMgzRASGkShP.xvCoh.GjJeGZpZgxGjZpb6s8a895Etm', 'Admin', 'One', 'ADMIN'),
('admin2@gmail.com', '$2a$10$AwbSjCHjUAMgzRASGkShP.xvCoh.GjJeGZpZgxGjZpb6s8a895Etm', 'Admin', 'Two', 'ADMIN')
ON CONFLICT (email) DO NOTHING;

COMMIT;
