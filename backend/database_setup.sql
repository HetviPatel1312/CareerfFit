-- CareerFit Database Setup Script
-- PostgreSQL Database Creation and Initial Data

-- Create database
CREATE DATABASE careerfit;

-- Connect to the database
\c careerfit;

-- Create user
CREATE USER careerfit_user WITH PASSWORD 'careerfit_pass';

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE careerfit TO careerfit_user;

-- Create tables (these will be created by Hibernate, but here for reference)

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    role VARCHAR(20) DEFAULT 'USER',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Questionnaires table
CREATE TABLE IF NOT EXISTS questionnaires (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    type VARCHAR(50) NOT NULL,
    is_required BOOLEAN DEFAULT TRUE,
    sort_order INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User questionnaires table
CREATE TABLE IF NOT EXISTS user_questionnaires (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id),
    questionnaire_id BIGINT REFERENCES questionnaires(id),
    response_value TEXT,
    response_data JSON,
    submitted_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Careers table
CREATE TABLE IF NOT EXISTS careers (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    short_description TEXT,
    average_salary_min DECIMAL(10,2),
    average_salary_max DECIMAL(10,2),
    demand_score INTEGER,
    growth_rate DOUBLE PRECISION,
    experience_level VARCHAR(50),
    industry VARCHAR(100),
    work_style VARCHAR(50),
    learning_time_months INTEGER,
    ai_generated BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Career skills table
CREATE TABLE IF NOT EXISTS career_skills (
    career_id BIGINT REFERENCES careers(id),
    skill_name VARCHAR(255)
);

-- Career tools table
CREATE TABLE IF NOT EXISTS career_tools (
    career_id BIGINT REFERENCES careers(id),
    tool_name VARCHAR(255)
);

-- Career roadmaps table
CREATE TABLE IF NOT EXISTS career_roadmaps (
    id BIGSERIAL PRIMARY KEY,
    career_id BIGINT REFERENCES careers(id),
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    level VARCHAR(50) NOT NULL,
    estimated_duration_months INTEGER,
    sort_order INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Roadmap skills table
CREATE TABLE IF NOT EXISTS roadmap_skills (
    roadmap_id BIGINT REFERENCES career_roadmaps(id),
    skill_name VARCHAR(255)
);

-- Roadmap resources table
CREATE TABLE IF NOT EXISTS roadmap_resources (
    roadmap_id BIGINT REFERENCES career_roadmaps(id),
    resource_url VARCHAR(500)
);

-- Saved careers table
CREATE TABLE IF NOT EXISTS saved_careers (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id),
    career_id BIGINT REFERENCES careers(id),
    match_score INTEGER,
    notes TEXT,
    is_favorite BOOLEAN DEFAULT FALSE,
    saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User progress table
CREATE TABLE IF NOT EXISTS user_progress (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id),
    roadmap_id BIGINT REFERENCES career_roadmaps(id),
    status VARCHAR(50) DEFAULT 'NOT_STARTED',
    completion_percentage INTEGER DEFAULT 0,
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample questionnaires
INSERT INTO questionnaires (title, description, type, sort_order) VALUES
('What are your main interests?', 'Select the areas that interest you most', 'MULTI_SELECT', 1),
('What is your preferred work environment?', 'Choose your ideal work setting', 'MULTIPLE_CHOICE', 2),
('How do you prefer to learn?', 'Select your preferred learning methods', 'MULTI_SELECT', 3),
('What is your experience level?', 'Rate your current skill level', 'SLIDER', 4),
('What motivates you most?', 'Choose what drives you in your career', 'MULTIPLE_CHOICE', 5),
('How important is work-life balance?', 'Rate the importance of work-life balance', 'SLIDER', 6),
('What type of problems do you enjoy solving?', 'Select the types of challenges you find engaging', 'MULTI_SELECT', 7),
('What is your preferred team size?', 'Choose your ideal team environment', 'MULTIPLE_CHOICE', 8),
('How do you handle stress?', 'Select your stress management approach', 'MULTIPLE_CHOICE', 9),
('What are your long-term goals?', 'Describe your career aspirations', 'TEXT_INPUT', 10);

-- Insert sample careers
INSERT INTO careers (title, description, short_description, average_salary_min, average_salary_max, demand_score, growth_rate, experience_level, industry, work_style, learning_time_months, ai_generated) VALUES
('Data Scientist', 'Analyze complex data to help organizations make informed decisions', 'Extract insights from data using statistical methods and machine learning', 70000, 120000, 95, 15.0, 'ENTRY', 'Technology', 'HYBRID', 12, false),
('Software Developer', 'Design and develop software applications and systems', 'Create and maintain software solutions for various platforms', 60000, 110000, 90, 12.0, 'ENTRY', 'Technology', 'REMOTE', 10, false),
('UX Designer', 'Design user experiences for digital products and services', 'Create intuitive and engaging user interfaces', 55000, 95000, 85, 10.0, 'ENTRY', 'Design', 'HYBRID', 8, false),
('Digital Marketer', 'Promote products and services through digital channels', 'Develop and execute online marketing strategies', 45000, 80000, 80, 8.0, 'ENTRY', 'Marketing', 'REMOTE', 6, false),
('Cloud Engineer', 'Design and manage cloud infrastructure and services', 'Build and maintain scalable cloud solutions', 75000, 130000, 92, 18.0, 'INTERMEDIATE', 'Technology', 'REMOTE', 14, false),
('Product Manager', 'Lead product development from conception to launch', 'Coordinate teams to deliver successful products', 80000, 140000, 88, 12.0, 'INTERMEDIATE', 'Technology', 'HYBRID', 16, false);

-- Grant table permissions
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO careerfit_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO careerfit_user;
