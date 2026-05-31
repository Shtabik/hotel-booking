-- ============================================
-- СЕРВИС БРОНИРОВАНИЯ ОТЕЛЕЙ — Полная схема БД
-- ============================================

-- Типы перечислений
CREATE TYPE user_role     AS ENUM ('CUSTOMER', 'SUPPLIER', 'ADMIN');
CREATE TYPE hotel_status  AS ENUM ('PENDING', 'ACTIVE', 'REJECTED');
CREATE TYPE booking_status AS ENUM ('CONFIRMED', 'CANCELLED', 'COMPLETED');

-- Пользователи
CREATE TABLE users (
    id            SERIAL PRIMARY KEY,
    email         VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    role          user_role NOT NULL DEFAULT 'CUSTOMER',
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMP DEFAULT NOW()
);

-- Отели
CREATE TABLE hotels (
    id               SERIAL PRIMARY KEY,
    supplier_id      INT NOT NULL REFERENCES users(id),
    name             VARCHAR(255) NOT NULL,
    city             VARCHAR(100) NOT NULL,
    address          VARCHAR(500) NOT NULL,
    description      TEXT,
    rating           NUMERIC(2,1) DEFAULT 0,
    status           hotel_status NOT NULL DEFAULT 'PENDING',
    amenities        TEXT DEFAULT '',
    delete_requested BOOLEAN DEFAULT FALSE,
    created_at       TIMESTAMP DEFAULT NOW()
);

-- Номера
CREATE TABLE rooms (
    id             SERIAL PRIMARY KEY,
    hotel_id       INT NOT NULL REFERENCES hotels(id) ON DELETE CASCADE,
    room_number    VARCHAR(10) DEFAULT '',
    room_type      VARCHAR(100) NOT NULL,
    price_per_night NUMERIC(10,2) NOT NULL,
    max_guests     INT NOT NULL,
    description    TEXT
);

-- Бронирования
CREATE TABLE bookings (
    id          SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES users(id),
    room_id     INT NOT NULL REFERENCES rooms(id),
    check_in    DATE NOT NULL,
    check_out   DATE NOT NULL,
    total_price NUMERIC(10,2) NOT NULL,
    status      booking_status NOT NULL DEFAULT 'CONFIRMED',
    created_at  TIMESTAMP DEFAULT NOW()
);

-- Отзывы
CREATE TABLE reviews (
    id          SERIAL PRIMARY KEY,
    hotel_id    INT NOT NULL REFERENCES hotels(id) ON DELETE CASCADE,
    customer_id INT NOT NULL REFERENCES users(id),
    rating      INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment     TEXT,
    created_at  TIMESTAMP DEFAULT NOW(),
    UNIQUE (hotel_id, customer_id)
);

-- Фотографии отелей
CREATE TABLE hotel_images (
    id          SERIAL PRIMARY KEY,
    hotel_id    INT NOT NULL REFERENCES hotels(id) ON DELETE CASCADE,
    filename    VARCHAR(255) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT NOW()
);

-- Фотографии номеров
CREATE TABLE room_images (
    id          SERIAL PRIMARY KEY,
    room_id     INT NOT NULL REFERENCES rooms(id) ON DELETE CASCADE,
    filename    VARCHAR(255) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- Тестовый администратор
-- Email: admin@hotel.com
-- После регистрации через сайт выполни:
-- UPDATE users SET role = 'ADMIN' WHERE email = 'твой@email.com';
-- ============================================