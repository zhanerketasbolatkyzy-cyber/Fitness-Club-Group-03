-- Query 1
SELECT trainer_id, first_name, last_name,
       specialization, experience_years
FROM trainers
ORDER BY experience_years DESC;

-- Query 2
SELECT plan_name, price, duration_days
FROM membership_plans
WHERE price > 20000
AND is_active = TRUE;


-- Query 3
SELECT plan_name, price
FROM membership_plans
WHERE price BETWEEN 10000 AND 50000;


-- Query 4
SELECT type_name, difficulty, description
FROM workout_types
WHERE type_name IN ('Yoga', 'Boxing', 'Cardio');


-- Query 5
SELECT user_id,
       CONCAT(first_name, ' ', last_name) AS full_name,
       email
FROM users
WHERE first_name ILIKE 'A%'
AND role_id = 2;


-- Query 6
SELECT user_id, first_name, last_name, email, phone
FROM users
WHERE phone IS NULL
AND email IS NOT NULL
AND role_id = 2;

-- Query 7
SELECT plan_name, price
FROM membership_plans
ORDER BY price DESC
LIMIT 3;


-- Query 8
SELECT user_id,
       UPPER(first_name) AS first_name,
       last_name,
       email
FROM users
WHERE role_id = 2
ORDER BY user_id
LIMIT 10 OFFSET 10;

-- Query 9
SELECT session_id, session_date,
       start_time, room, capacity
FROM workout_sessions
WHERE status = 'scheduled'
AND session_date >= CURRENT_DATE
AND (capacity >= 20 OR room = 'Room 1')
ORDER BY session_date, start_time;


-- Query 10
SELECT membership_id,
       user_id,
       start_date,
       end_date,

       GREATEST(
           end_date - CURRENT_DATE + 1, 0
       ) AS remaining_days,

       CASE
           WHEN status = 'cancelled' THEN 'Cancelled'
           WHEN end_date < CURRENT_DATE THEN 'Expired'
           WHEN start_date > CURRENT_DATE THEN 'Upcoming'
           ELSE 'Active'
       END AS membership_status

FROM memberships
ORDER BY membership_id;



















