
-- =====================================================
-- JIBI - Smart Personal Finance Manager
-- V1: Initial Database Schema
-- Database: MySQL 8+
-- Migration: Flyway
-- =====================================================

CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(180) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    preferred_currency VARCHAR(3) NOT NULL DEFAULT 'TND',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE accounts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    name VARCHAR(100) NOT NULL,
    account_type VARCHAR(30) NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'TND',
    initial_balance DECIMAL(19,4) NOT NULL DEFAULT 0.0000,
    allow_overdraft BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_accounts_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,

    INDEX idx_accounts_user (user_id)
);

CREATE TABLE categories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NULL,
    name VARCHAR(100) NOT NULL,
    category_type VARCHAR(20) NOT NULL,
    icon VARCHAR(50),
    color VARCHAR(20),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_categories_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,

    INDEX idx_categories_user (user_id)
);

CREATE TABLE transactions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    account_id BIGINT NOT NULL,
    category_id BIGINT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    amount DECIMAL(19,4) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    description VARCHAR(500),
    transaction_date DATETIME NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_transaction_amount CHECK (amount > 0),

    CONSTRAINT fk_transactions_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_transactions_account
        FOREIGN KEY (account_id) REFERENCES accounts(id),

    CONSTRAINT fk_transactions_category
        FOREIGN KEY (category_id) REFERENCES categories(id)
        ON DELETE SET NULL,

    INDEX idx_transactions_user_date (user_id, transaction_date),
    INDEX idx_transactions_account (account_id),
    INDEX idx_transactions_category (category_id)
);

CREATE TABLE budgets (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    name VARCHAR(120) NOT NULL,
    total_amount DECIMAL(19,4) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_budget_amount CHECK (total_amount > 0),
    CONSTRAINT chk_budget_dates CHECK (end_date >= start_date),

    CONSTRAINT fk_budgets_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,

    INDEX idx_budgets_user_dates (user_id, start_date, end_date)
);

CREATE TABLE budget_allocations (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    budget_id BIGINT NOT NULL,
    category_id BIGINT NOT NULL,
    allocated_amount DECIMAL(19,4) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_allocation_amount CHECK (allocated_amount >= 0),

    CONSTRAINT fk_allocations_budget
        FOREIGN KEY (budget_id) REFERENCES budgets(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_allocations_category
        FOREIGN KEY (category_id) REFERENCES categories(id),

    CONSTRAINT uq_budget_category UNIQUE (budget_id, category_id)
);

CREATE TABLE savings_goals (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    name VARCHAR(120) NOT NULL,
    description VARCHAR(500),
    target_amount DECIMAL(19,4) NOT NULL,
    current_amount DECIMAL(19,4) NOT NULL DEFAULT 0,
    currency VARCHAR(3) NOT NULL,
    deadline DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_goal_target CHECK (target_amount > 0),
    CONSTRAINT chk_goal_current CHECK (current_amount >= 0),

    CONSTRAINT fk_goals_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,

    INDEX idx_goals_user (user_id)
);

CREATE TABLE savings_contributions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    savings_goal_id BIGINT NOT NULL,
    amount DECIMAL(19,4) NOT NULL,
    contribution_date DATETIME NOT NULL,
    note VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_contribution_amount CHECK (amount > 0),

    CONSTRAINT fk_contributions_goal
        FOREIGN KEY (savings_goal_id) REFERENCES savings_goals(id)
        ON DELETE CASCADE,

    INDEX idx_contributions_goal_date (savings_goal_id, contribution_date)
);

CREATE TABLE subscriptions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    name VARCHAR(120) NOT NULL,
    amount DECIMAL(19,4) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    billing_cycle VARCHAR(20) NOT NULL,
    next_payment_date DATE NOT NULL,
    category_id BIGINT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_subscription_amount CHECK (amount > 0),

    CONSTRAINT fk_subscriptions_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_subscriptions_category
        FOREIGN KEY (category_id) REFERENCES categories(id)
        ON DELETE SET NULL,

    INDEX idx_subscriptions_user (user_id),
    INDEX idx_subscriptions_payment (next_payment_date)
);

CREATE TABLE currencies (
    code VARCHAR(3) PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    symbol VARCHAR(10) NOT NULL
);

CREATE TABLE exchange_rates (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    base_currency VARCHAR(3) NOT NULL,
    target_currency VARCHAR(3) NOT NULL,
    rate DECIMAL(19,8) NOT NULL,
    rate_date DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_exchange_rate CHECK (rate > 0),

    CONSTRAINT fk_exchange_base
        FOREIGN KEY (base_currency) REFERENCES currencies(code),

    CONSTRAINT fk_exchange_target
        FOREIGN KEY (target_currency) REFERENCES currencies(code),

    CONSTRAINT uq_exchange_rate
        UNIQUE (base_currency, target_currency, rate_date)
);

-- Default currencies
INSERT INTO currencies (code, name, symbol) VALUES
('TND', 'Tunisian Dinar', 'DT'),
('EUR', 'Euro', '€'),
('USD', 'US Dollar', '$'),
('GBP', 'British Pound', '£');

-- Default global expense categories
INSERT INTO categories (user_id, name, category_type, icon, is_default)
VALUES
(NULL, 'Housing', 'EXPENSE', 'home', TRUE),
(NULL, 'Food', 'EXPENSE', 'utensils', TRUE),
(NULL, 'Transport', 'EXPENSE', 'car', TRUE),
(NULL, 'Health', 'EXPENSE', 'heart', TRUE),
(NULL, 'Education', 'EXPENSE', 'graduation-cap', TRUE),
(NULL, 'Entertainment', 'EXPENSE', 'gamepad', TRUE),
(NULL, 'Shopping', 'EXPENSE', 'shopping-bag', TRUE),
(NULL, 'Bills', 'EXPENSE', 'receipt', TRUE),
(NULL, 'Salary', 'INCOME', 'wallet', TRUE),
(NULL, 'Freelance', 'INCOME', 'briefcase', TRUE),
(NULL, 'Other Income', 'INCOME', 'plus-circle', TRUE);
