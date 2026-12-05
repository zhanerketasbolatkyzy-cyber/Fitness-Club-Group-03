INSERT INTO roles (role_name)
VALUES
    ('Admin'),
    ('Customer');

CREATE EXTENSION IF NOT EXISTS pgcrypto;


INSERT INTO users (
    role_id, first_name, last_name,
    email, phone, password_hash,
    birth_date, created_at
)
SELECT
    CASE WHEN g = 1 THEN 1 ELSE 2 END,

    (ARRAY[
        'Ramazan', 'Alikhan', 'Dias',
        'Arman', 'Nursultan', 'Aruzhan',
        'Aigerim', 'Zhanerke', 'Amina', 'Dana'
    ])[1 + (g - 1) % 10],

    (ARRAY[
        'Akhmetov', 'Sultanov', 'Omarov',
        'Karimov', 'Sadykov', 'Nurlanova',
        'Askarova', 'Ibrayeva', 'Bekova'
    ])[1 + (g - 1) % 9],

    CASE WHEN g = 1
        THEN 'admin@example.com'
        ELSE 'customer' || g || '@example.com'
    END,

    CASE WHEN g % 10 = 0
        THEN NULL
        ELSE '+7700' || LPAD(g::TEXT, 7, '0')
    END,

    crypt('Fitness123!', gen_salt('bf')),

    DATE '1980-01-01' + (g * 137 % 9000),

    CURRENT_DATE - (200 + g)

FROM generate_series(1, 100) AS g;



INSERT INTO trainers (
    first_name, last_name, specialization,
    experience_years, phone, email,
    hire_date, is_active
)
SELECT
    (ARRAY[
        'Alikhan', 'Dias', 'Arman',
        'Aruzhan', 'Aigerim'
    ])[1 + (g - 1) % 5],
    'Trainer_' || g,
    (ARRAY[
        'Boxing', 'Yoga', 'Cardio',
        'Pilates', 'Strength Training'
    ])[1 + (g - 1) % 5],
    1 + g % 12,
    '+7701' || LPAD(g::TEXT, 7, '0'),
    'trainer' || g || '@example.com',
    CURRENT_DATE - (365 * (1 + g % 12)),
    TRUE
FROM generate_series(1, 15) AS g;




INSERT INTO membership_plans (
    plan_name, duration_days, price, description
)
VALUES
    ('Basic', 30, 15000, 'Monthly basic membership'),
    ('Standard', 30, 25000, 'Monthly standard membership'),
    ('Premium', 30, 40000, 'Monthly premium membership'),
    ('Quarterly', 90, 65000, 'Three-month membership'),
    ('Annual', 365, 220000, 'Annual membership');



INSERT INTO memberships (
    user_id, plan_id, start_date, end_date, status
)
SELECT
    2 + (g - 1) % 99,
    p.plan_id,
    CASE
        WHEN g <= 99 THEN CURRENT_DATE - 14
        ELSE CURRENT_DATE - 500 - g
    END,
    CASE
        WHEN g <= 99
            THEN CURRENT_DATE - 14 + p.duration_days - 1
        ELSE CURRENT_DATE - 500 - g + p.duration_days - 1
    END,
    CASE
        WHEN g <= 99 THEN 'active'
        ELSE 'expired'
    END

FROM generate_series(1, 150) AS g
JOIN membership_plans p
    ON p.plan_id = 1 + (g - 1) % 5;


INSERT INTO workout_types (
    type_name, description, difficulty
)
VALUES
    ('Yoga', 'Flexibility and relaxation', 'beginner'),
    ('Boxing', 'Boxing techniques', 'advanced'),
    ('Cardio', 'Cardiovascular endurance', 'beginner'),
    ('Pilates', 'Core strength and flexibility', 'beginner'),
    ('CrossFit', 'High intensity training', 'advanced'),
    ('Strength Training', 'Muscle development', 'intermediate'),
    ('Stretching', 'Muscle flexibility', 'beginner'),
    ('Functional Training', 'Full body exercises', 'intermediate');


	INSERT INTO workout_sessions (
    trainer_id, type_id, session_date,
    start_time, end_time, capacity,
    room, status
)
SELECT
    1 + (g - 1) % 15,
    1 + (g - 1) % 8,
    CURRENT_DATE - 10 + (g - 1) / 5,
    TIME '08:00' + ((g - 1) % 5) * INTERVAL '2 hours',
    TIME '09:00' + ((g - 1) % 5) * INTERVAL '2 hours',
    10 + (g % 4) * 5,
    'Room ' || (1 + (g - 1) % 4),
    CASE
        WHEN CURRENT_DATE - 10 + (g - 1) / 5 < CURRENT_DATE
            THEN 'completed'
        ELSE 'scheduled'
    END
FROM generate_series(1, 100) AS g;


INSERT INTO bookings (
    user_id, session_id, booking_date, status
)
SELECT
    2 + ((s.session_id - 1) * 5 + g - 1) % 99,
    s.session_id,
    s.session_date - INTERVAL '1 day',
    CASE
        WHEN g = 5 THEN 'cancelled'
        WHEN s.status = 'completed' AND g = 4
            THEN 'no_show'
        WHEN s.status = 'completed'
            THEN 'attended'
        ELSE 'booked'
    END
FROM workout_sessions s
CROSS JOIN generate_series(1, 5) AS g;


INSERT INTO payments (
    membership_id, amount,
    payment_date, payment_method, status
)
SELECT
    m.membership_id,

    p.price,

    m.start_date + INTERVAL '10 hours',

    CASE
        WHEN m.membership_id % 3 = 0 THEN 'cash'
        WHEN m.membership_id % 3 = 1 THEN 'card'
        ELSE 'transfer'
    END,

    'paid'

FROM memberships m
JOIN membership_plans p USING (plan_id);


SELECT 'roles' AS table_name, COUNT(*) AS total
FROM roles

UNION ALL
SELECT 'users', COUNT(*) FROM users

UNION ALL
SELECT 'trainers', COUNT(*) FROM trainers

UNION ALL
SELECT 'membership_plans', COUNT(*) FROM membership_plans

UNION ALL
SELECT 'memberships', COUNT(*) FROM memberships

UNION ALL
SELECT 'workout_types', COUNT(*) FROM workout_types

UNION ALL
SELECT 'workout_sessions', COUNT(*) FROM workout_sessions

UNION ALL
SELECT 'bookings', COUNT(*) FROM bookings

UNION ALL
SELECT 'payments', COUNT(*) FROM payments;



SELECT b.booking_id, b.user_id, s.session_date
FROM bookings b
JOIN workout_sessions s USING (session_id)
WHERE NOT EXISTS (
    SELECT 1
    FROM memberships m
    WHERE m.user_id = b.user_id
      AND s.session_date BETWEEN m.start_date
                             AND m.end_date
      AND m.status <> 'cancelled'
);



SELECT s.session_id, s.capacity,
       COUNT(b.booking_id) AS total_bookings
FROM workout_sessions s
JOIN bookings b USING (session_id)
WHERE b.status <> 'cancelled'
GROUP BY s.session_id, s.capacity
HAVING COUNT(b.booking_id) > s.capacity;


SELECT SUM(amount) AS total_revenue
FROM payments
WHERE status = 'paid';




PRIMARY KEY (user_id, session_id);























