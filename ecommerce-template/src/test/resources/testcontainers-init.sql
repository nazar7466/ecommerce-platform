DROP TABLE IF EXISTS refresh_tokens;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

CREATE TABLE categories (
    id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    id                  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name                VARCHAR(150) NOT NULL,
    description         TEXT,
    price               NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    stock               INTEGER        NOT NULL DEFAULT 0 CHECK (stock >= 0),
    category_id         BIGINT REFERENCES categories (id),
    discount_percentage NUMERIC(5, 2) CHECK (discount_percentage >= 0 AND discount_percentage <= 100),
    created_at          TIMESTAMP      NOT NULL DEFAULT now()
);

CREATE INDEX idx_products_category ON products (category_id);

CREATE TABLE users (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email         VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    role          VARCHAR(20)  NOT NULL DEFAULT 'USER' CHECK (role IN ('USER', 'ADMIN')),
    created_at    TIMESTAMP    NOT NULL DEFAULT now()
);

CREATE TABLE refresh_tokens (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    token      VARCHAR(255) NOT NULL UNIQUE,
    user_id    BIGINT       NOT NULL REFERENCES users (id),
    expires_at TIMESTAMP    NOT NULL,
    revoked    BOOLEAN      NOT NULL DEFAULT false,
    created_at TIMESTAMP    NOT NULL DEFAULT now()
);

INSERT INTO categories (name) VALUES
    ('Одежда'),
    ('Аксессуары'),
    ('Напитки');

INSERT INTO products (name, description, price, stock, category_id) VALUES
    ('Футболка Impact', 'Хлопковая футболка с логотипом Impact',                         199.00, 40, (SELECT id FROM categories WHERE name = 'Одежда')),
    ('Кофейная кружка', 'Керамическая кружка 350 мл',                                    129.00, 75, (SELECT id FROM categories WHERE name = 'Аксессуары')),
    ('Бутылка для воды 750мл', 'Многоразовая бутылка из нержавеющей стали',              159.00, 60, (SELECT id FROM categories WHERE name = 'Напитки'));



