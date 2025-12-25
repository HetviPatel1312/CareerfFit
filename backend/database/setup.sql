-- Career Pathway Database Setup Script
-- PostgreSQL Database Schema

-- Create database (run this command separately)
-- CREATE DATABASE careerpathway;

-- Connect to the careerpathway database
\c careerpathway;

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create users table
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

-- Create questionnaires table
CREATE TABLE IF NOT EXISTS questionnaires (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    answers TEXT,
    completion_percentage INTEGER DEFAULT 0,
    is_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create careers table
CREATE TABLE IF NOT EXISTS careers (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(100),
    average_salary DECIMAL(10,2),
    salary_currency VARCHAR(10) DEFAULT 'USD',
    demand_score INTEGER CHECK (demand_score >= 1 AND demand_score <= 100),
    required_skills TEXT, -- JSON array
    learning_resources TEXT, -- JSON array
    roadmap_steps TEXT, -- JSON array
    minimum_learning_time_months INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create user_careers table (junction table)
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

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_questionnaires_user_id ON questionnaires(user_id);
CREATE INDEX IF NOT EXISTS idx_questionnaires_created_at ON questionnaires(created_at);
CREATE INDEX IF NOT EXISTS idx_careers_category ON careers(category);
CREATE INDEX IF NOT EXISTS idx_careers_demand_score ON careers(demand_score);
CREATE INDEX IF NOT EXISTS idx_user_careers_user_id ON user_careers(user_id);
CREATE INDEX IF NOT EXISTS idx_user_careers_career_id ON user_careers(career_id);
CREATE INDEX IF NOT EXISTS idx_user_careers_bookmarked ON user_careers(is_bookmarked);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers to automatically update updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_questionnaires_updated_at BEFORE UPDATE ON questionnaires
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_careers_updated_at BEFORE UPDATE ON careers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_careers_updated_at BEFORE UPDATE ON user_careers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Insert sample careers data
INSERT INTO careers (title, description, category, average_salary, demand_score, required_skills, learning_resources, roadmap_steps, minimum_learning_time_months) VALUES
('Data Scientist', 'Analyzes complex data to help organizations make informed decisions using statistical methods and machine learning.', 'Technology', 95000.00, 85, 
 '["Python", "SQL", "Machine Learning", "Statistics", "R", "Data Visualization"]',
 '["Coursera Data Science Course", "Kaggle Learn", "Python for Data Science", "Statistics for Data Science"]',
 '[{"title": "Learn Python Basics", "description": "Master Python programming fundamentals", "order": 1, "difficulty": "Beginner", "resources": ["Python.org tutorial", "Codecademy Python"], "estimatedTimeHours": 40}, {"title": "Data Analysis with Pandas", "description": "Learn to manipulate and analyze data using pandas library", "order": 2, "difficulty": "Beginner", "resources": ["Pandas documentation", "DataCamp course"], "estimatedTimeHours": 30}, {"title": "Statistics Fundamentals", "description": "Understand statistical concepts and their applications in data science", "order": 3, "difficulty": "Intermediate", "resources": ["Khan Academy Statistics", "Statistics book"], "estimatedTimeHours": 50}, {"title": "Machine Learning", "description": "Learn machine learning algorithms and their implementation", "order": 4, "difficulty": "Advanced", "resources": ["Scikit-learn documentation", "ML course"], "estimatedTimeHours": 80}]',
 12),

('Software Developer', 'Designs, develops, and maintains software applications using various programming languages and frameworks.', 'Technology', 85000.00, 90,
 '["Java", "Python", "JavaScript", "Git", "Agile", "Problem Solving"]',
 '["FreeCodeCamp", "The Odin Project", "CS50 Harvard", "LeetCode"]',
 '[{"title": "Learn Programming Fundamentals", "description": "Master basic programming concepts and logic", "order": 1, "difficulty": "Beginner", "resources": ["CS50 Harvard", "Codecademy"], "estimatedTimeHours": 60}, {"title": "Choose a Programming Language", "description": "Deep dive into your chosen programming language", "order": 2, "difficulty": "Beginner", "resources": ["Language documentation", "Online tutorials"], "estimatedTimeHours": 80}, {"title": "Data Structures and Algorithms", "description": "Learn fundamental computer science concepts", "order": 3, "difficulty": "Intermediate", "resources": ["LeetCode", "Algorithm books"], "estimatedTimeHours": 100}, {"title": "Build Projects", "description": "Create real-world applications and build portfolio", "order": 4, "difficulty": "Advanced", "resources": ["GitHub", "Project tutorials"], "estimatedTimeHours": 120}]',
 8),

('UX Designer', 'Creates user-centered designs for digital products, focusing on usability and user experience.', 'Design', 75000.00, 80,
 '["Figma", "User Research", "Prototyping", "Design Thinking", "Wireframing"]',
 '["Google UX Design Certificate", "Figma Academy", "Nielsen Norman Group", "UX Mastery"]',
 '[{"title": "Learn Design Principles", "description": "Understand fundamental design principles and user experience concepts", "order": 1, "difficulty": "Beginner", "resources": ["Design books", "Online courses"], "estimatedTimeHours": 40}, {"title": "Master Design Tools", "description": "Learn to use design tools like Figma, Sketch, or Adobe XD", "order": 2, "difficulty": "Beginner", "resources": ["Figma Academy", "Tool tutorials"], "estimatedTimeHours": 30}, {"title": "User Research Methods", "description": "Learn how to conduct user research and usability testing", "order": 3, "difficulty": "Intermediate", "resources": ["UX Research books", "Case studies"], "estimatedTimeHours": 50}, {"title": "Build Design Portfolio", "description": "Create a portfolio showcasing your design work", "order": 4, "difficulty": "Advanced", "resources": ["Portfolio examples", "Design communities"], "estimatedTimeHours": 60}]',
 6),

('Digital Marketer', 'Promotes products and services through digital channels using data-driven strategies.', 'Marketing', 65000.00, 75,
 '["Google Analytics", "Social Media", "Content Marketing", "SEO", "Email Marketing"]',
 '["Google Digital Marketing Course", "HubSpot Academy", "Facebook Blueprint", "SEMrush Academy"]',
 '[{"title": "Learn Marketing Fundamentals", "description": "Understand basic marketing principles and digital marketing concepts", "order": 1, "difficulty": "Beginner", "resources": ["Marketing books", "Online courses"], "estimatedTimeHours": 30}, {"title": "Master Analytics Tools", "description": "Learn to use Google Analytics, Facebook Analytics, and other tools", "order": 2, "difficulty": "Beginner", "resources": ["Google Analytics Academy", "Tool tutorials"], "estimatedTimeHours": 25}, {"title": "Content Creation", "description": "Learn to create engaging content for different platforms", "order": 3, "difficulty": "Intermediate", "resources": ["Content marketing courses", "Writing guides"], "estimatedTimeHours": 40}, {"title": "Campaign Management", "description": "Learn to plan and execute digital marketing campaigns", "order": 4, "difficulty": "Advanced", "resources": ["Campaign case studies", "Platform certifications"], "estimatedTimeHours": 50}]',
 4),

('Cloud Engineer', 'Designs, implements, and manages cloud infrastructure and services for scalable applications.', 'Technology', 105000.00, 88,
 '["AWS", "Docker", "Kubernetes", "Terraform", "Linux", "DevOps"]',
 '["AWS Training", "Docker Academy", "Kubernetes.io", "Terraform Documentation"]',
 '[{"title": "Learn Cloud Fundamentals", "description": "Understand cloud computing concepts and service models", "order": 1, "difficulty": "Beginner", "resources": ["Cloud computing courses", "AWS Fundamentals"], "estimatedTimeHours": 40}, {"title": "Master Cloud Platforms", "description": "Deep dive into AWS, Azure, or Google Cloud Platform", "order": 2, "difficulty": "Beginner", "resources": ["Platform documentation", "Hands-on labs"], "estimatedTimeHours": 60}, {"title": "Containerization", "description": "Learn Docker and container orchestration with Kubernetes", "order": 3, "difficulty": "Intermediate", "resources": ["Docker Academy", "Kubernetes tutorials"], "estimatedTimeHours": 50}, {"title": "Infrastructure as Code", "description": "Learn Terraform and other IaC tools", "order": 4, "difficulty": "Advanced", "resources": ["Terraform documentation", "IaC best practices"], "estimatedTimeHours": 70}]',
 10);

-- Create a view for career statistics
CREATE OR REPLACE VIEW career_stats AS
SELECT 
    c.id,
    c.title,
    c.category,
    c.average_salary,
    c.demand_score,
    COUNT(uc.id) as total_users,
    AVG(uc.match_score) as avg_match_score,
    COUNT(CASE WHEN uc.is_bookmarked THEN 1 END) as bookmark_count
FROM careers c
LEFT JOIN user_careers uc ON c.id = uc.career_id
GROUP BY c.id, c.title, c.category, c.average_salary, c.demand_score;

-- Grant permissions (adjust as needed for your setup)
-- GRANT ALL PRIVILEGES ON DATABASE careerpathway TO your_user;
-- GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO your_user;
-- GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO your_user;

COMMIT;
