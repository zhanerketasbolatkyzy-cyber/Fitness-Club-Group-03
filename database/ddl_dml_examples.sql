-- Group 03: Fitness Club Management System
-- DDL and DML examples

-- 1. ALTER TABLE
-- Add a salary column to the trainers table

ALTER TABLE trainers
ADD COLUMN salary NUMERIC(12, 2)
DEFAULT 200000 CHECK (salary >= 0);

SELECT trainer_id, first_name, salary
FROM trainers;


-- 2. UPDATE
-- Calculate salaries based on experience

UPDATE trainers
SET salary = 200000 + experience_years * 15000;

SELECT trainer_id, first_name,
       experience_years, salary
FROM trainers
ORDER BY salary DESC;


-- 3. INSERT
-- Create a temporary membership plan

INSERT INTO membership_plans (
    plan_name, duration_days, price, description
)
VALUES (
    'Test Plan', 7, 5000, 'Temporary test plan'
);

SELECT *
FROM membership_plans
WHERE plan_name = 'Test Plan';


-- 4. DELETE
-- Remove the temporary membership plan

DELETE FROM membership_plans
WHERE plan_name = 'Test Plan';

SELECT *
FROM membership_plans
WHERE plan_name = 'Test Plan';
