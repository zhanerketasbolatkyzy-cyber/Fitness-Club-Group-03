-- Group 03: Fitness Club Management System
-- Database schema

-- 1. Roles
CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(30) NOT NULL UNIQUE
);

-- 2. Users
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    role_id INT NOT NULL REFERENCES roles(role_id),
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    birth_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Trainers
CREATE TABLE trainers (
    trainer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    experience_years INT CHECK (experience_years >= 0),
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    hire_date DATE NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);

-- 4. Membership plans
CREATE TABLE membership_plans (
    plan_id SERIAL PRIMARY KEY,
    plan_name VARCHAR(50) NOT NULL UNIQUE,
    duration_days INT NOT NULL CHECK (duration_days > 0),
    price NUMERIC(12, 2) NOT NULL CHECK (price > 0),
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE
);

-- 5. Memberships
CREATE TABLE memberships (
    membership_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(user_id),
    plan_id INT NOT NULL REFERENCES membership_plans(plan_id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active',

    CHECK (end_date >= start_date),
    CHECK (status IN ('active', 'expired', 'cancelled'))
);

-- 6. Workout types
CREATE TABLE workout_types (
    type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    difficulty VARCHAR(20) NOT NULL,

    CHECK (difficulty IN (
        'beginner', 'intermediate', 'advanced'
    ))
);

-- 7. Workout sessions
CREATE TABLE workout_sessions (
    session_id SERIAL PRIMARY KEY,
    trainer_id INT NOT NULL REFERENCES trainers(trainer_id),
    type_id INT NOT NULL REFERENCES workout_types(type_id),
    session_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0),
    room VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'scheduled',

    CHECK (end_time > start_time),
    CHECK (status IN (
        'scheduled', 'completed', 'cancelled'
    ))
);

-- 8. Bookings
CREATE TABLE bookings (
    booking_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(user_id),
    session_id INT NOT NULL REFERENCES workout_sessions(session_id),
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'booked',

    UNIQUE (user_id, session_id),
    CHECK (status IN (
        'booked', 'attended', 'cancelled', 'no_show'
    ))
);

-- 9. Payments
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    membership_id INT NOT NULL REFERENCES memberships(membership_id),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',

    CHECK (payment_method IN (
        'cash', 'card', 'transfer'
    )),
    CHECK (status IN (
        'paid', 'pending', 'failed', 'refunded'
    ))
);
