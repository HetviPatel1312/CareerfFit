-- SQL Script to Delete Unused Tables from CareerFit Database
-- 
-- This script removes tables that are not used in the application:
-- 1. saved_careers - User requested deletion (bookmarks handled via user_careers.is_bookmarked)
-- 2. user_progress - User requested deletion
-- 3. questions - User requested deletion (questions are hardcoded in frontend)
-- 4. question_options - User requested deletion (options are hardcoded in frontend)
-- 5. career_roadmaps - User requested deletion
-- 6. roadmap_resources - User requested deletion
-- 7. career_tools - User requested deletion
-- 8. user_questionnaires - Empty table, app uses 'questionnaires' table instead
--
-- IMPORTANT: 
-- - Backup your database before running this script
-- - Review the tables to ensure they are empty or contain no important data
-- - flyway_schema_history is a system table and should NOT be deleted

-- Step 1: Check if tables exist and have data (optional - run these first to verify)
-- SELECT COUNT(*) FROM saved_careers;
-- SELECT COUNT(*) FROM user_progress;
-- SELECT COUNT(*) FROM questions;
-- SELECT COUNT(*) FROM question_options;
-- SELECT COUNT(*) FROM career_roadmaps;
-- SELECT COUNT(*) FROM roadmap_resources;
-- SELECT COUNT(*) FROM career_tools;
-- SELECT COUNT(*) FROM user_questionnaires;

-- Step 2: Drop the unused tables
-- CASCADE will automatically drop any foreign key constraints
DROP TABLE IF EXISTS saved_careers CASCADE;
DROP TABLE IF EXISTS user_progress CASCADE;
DROP TABLE IF EXISTS question_options CASCADE;
DROP TABLE IF EXISTS questions CASCADE;
DROP TABLE IF EXISTS roadmap_resources CASCADE;
DROP TABLE IF EXISTS career_roadmaps CASCADE;
DROP TABLE IF EXISTS career_tools CASCADE;
DROP TABLE IF EXISTS user_questionnaires CASCADE;

-- Verification: List remaining tables (uncomment to run)
-- SELECT table_name FROM information_schema.tables 
-- WHERE table_schema = 'public' 
-- AND table_type = 'BASE TABLE'
-- ORDER BY table_name;

