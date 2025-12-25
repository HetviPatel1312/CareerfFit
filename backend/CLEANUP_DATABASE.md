# Database Cleanup Guide

## Unused Tables Identified

After analyzing the codebase, the following tables are **NOT used** in the application and can be safely deleted:

1. **`career_skills`** - Skills are stored as JSON in `careers.requiredSkills` field instead
2. **`roadmap_skills`** - No repository or service uses this table
3. **`skills`** - No entity class exists for this table

## Tables That ARE Used (DO NOT DELETE)

- `users` - User accounts
- `questionnaires` - Questionnaire templates
- `user_questionnaires` - User questionnaire responses
- `careers` - Career information
- `user_careers` - User career associations
- `saved_careers` - Bookmarked careers
- `user_progress` - User progress tracking
- `questions` - Question templates
- `question_options` - Question options
- `career_roadmaps` - Career roadmap steps
- `roadmap_resources` - Roadmap resources
- `career_tools` - Career tools
- `flyway_schema_history` - **SYSTEM TABLE** (used by Flyway migrations - DO NOT DELETE)

## How to Delete Unused Tables

### Option 1: Using SQL Script (Recommended)

1. **Backup your database first!**
   ```sql
   pg_dump -U postgres -d careerfit > backup_before_cleanup.sql
   ```

2. Run the SQL script:
   ```sql
   -- Connect to your database
   psql -U postgres -d careerfit
   
   -- Run the script
   \i DELETE_UNUSED_TABLES.sql
   ```

### Option 2: Manual SQL Commands

Connect to your PostgreSQL database and run:

```sql
DROP TABLE IF EXISTS career_skills CASCADE;
DROP TABLE IF EXISTS roadmap_skills CASCADE;
DROP TABLE IF EXISTS skills CASCADE;
```

### Option 3: Using Database GUI Tool

1. Open your database management tool (pgAdmin, DBeaver, etc.)
2. Connect to the `careerfit` database
3. Right-click on each unused table and select "Delete/Drop"
4. Confirm deletion

## After Deletion

1. The unused entity classes have been removed from the codebase:
   - `CareerSkill.java` - DELETED
   - `RoadmapSkill.java` - DELETED

2. Restart your Spring Boot application - it should work normally without these tables.

3. Verify the app still works correctly.

## Verification

After deletion, you should have **13 tables** remaining:
- users
- questionnaires
- user_questionnaires
- careers
- user_careers
- saved_careers
- user_progress
- questions
- question_options
- career_roadmaps
- roadmap_resources
- career_tools
- flyway_schema_history

