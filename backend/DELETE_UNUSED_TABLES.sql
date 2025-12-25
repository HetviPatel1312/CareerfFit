-- SQL Script to Delete Unused Tables from CareerFit Database
-- 
-- This script removes tables that are not used in the application:
-- 1. career_skills - Skills are stored as JSON in careers.requiredSkills field
-- 2. roadmap_skills - Not used anywhere in the codebase (no repository, no service usage)
-- 3. skills - No entity exists for this table
--
-- IMPORTANT: 
-- - Backup your database before running this script
-- - Review the tables to ensure they are empty or contain no important data
-- - flyway_schema_history is a system table and should NOT be deleted

-- Step 1: Check if tables exist and have data (optional - run these first to verify)
-- SELECT COUNT(*) FROM career_skills;
-- SELECT COUNT(*) FROM roadmap_skills;
-- SELECT COUNT(*) FROM skills;

-- Step 2: Drop the unused tables
-- CASCADE will automatically drop any foreign key constraints
DROP TABLE IF EXISTS career_skills CASCADE;
DROP TABLE IF EXISTS roadmap_skills CASCADE;
DROP TABLE IF EXISTS skills CASCADE;

-- Verification: List remaining tables (uncomment to run)
-- SELECT table_name FROM information_schema.tables 
-- WHERE table_schema = 'public' 
-- AND table_type = 'BASE TABLE'
-- ORDER BY table_name;
