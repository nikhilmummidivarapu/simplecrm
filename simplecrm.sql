USE simplecrm;

-- ============================================================
-- DROP EVERYTHING AND START FRESH
-- ============================================================
DROP TABLE IF EXISTS pdf_download_log;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS activity_log;
DROP TABLE IF EXISTS login_log;
DROP TABLE IF EXISTS requests;
DROP TABLE IF EXISTS users;

-- ============================================================
-- USERS TABLE
-- ============================================================
CREATE TABLE users (
    id         INT          AUTO_INCREMENT PRIMARY KEY,
    username   VARCHAR(100) NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,
    email      VARCHAR(255) NOT NULL,
    otp_code   VARCHAR(10)  NULL,
    is_active  TINYINT(1)   NOT NULL DEFAULT 0,
    is_admin   TINYINT(1)   NOT NULL DEFAULT 0,
    created_at DATETIME     NOT NULL DEFAULT NOW()
);

ALTER TABLE users ADD profile_pic VARCHAR(255) NULL DEFAULT NULL;

-- ============================================================
-- REQUESTS TABLE
-- ============================================================
CREATE TABLE requests (
    id          INT          AUTO_INCREMENT PRIMARY KEY,
    title       VARCHAR(255) NOT NULL,
    description LONGTEXT     NOT NULL,
    department  VARCHAR(50)  DEFAULT 'General',
    created_by  VARCHAR(100) DEFAULT NULL,
    created_at  DATETIME     NOT NULL DEFAULT NOW()
);

-- ============================================================
-- ACTIVITY LOG TABLE
-- ============================================================
CREATE TABLE activity_log (
    id           INT          AUTO_INCREMENT PRIMARY KEY,
    username     VARCHAR(100) NOT NULL,
    action       VARCHAR(20)  NOT NULL,
    record_id    INT          NULL,
    record_title VARCHAR(255) NULL,
    log_time     DATETIME     NOT NULL DEFAULT NOW()
);

-- ============================================================
-- LOGIN LOG TABLE
-- ============================================================
CREATE TABLE login_log (
    id         INT          AUTO_INCREMENT PRIMARY KEY,
    username   VARCHAR(100) NOT NULL,
    ip_address VARCHAR(50)  NULL,
    login_time DATETIME     NOT NULL DEFAULT NOW()
);

-- ============================================================
-- CUSTOMERS TABLE
-- ============================================================
CREATE TABLE customers (
    id         INT          AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,	
    email      VARCHAR(100) NOT NULL UNIQUE,
    phone      VARCHAR(20),
    department VARCHAR(50),
    created_at DATETIME     DEFAULT NOW()
);

-- ============================================================
-- PDF DOWNLOAD LOG TABLE
-- ============================================================
CREATE TABLE pdf_download_log (
    id            INT          AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(100),
    ip_address    VARCHAR(50),
    download_time DATETIME     DEFAULT NOW()
);

-- ============================================================
-- INDEXES
-- ============================================================
CREATE INDEX ix_activity_log_username ON activity_log (username);
CREATE INDEX ix_login_log_username    ON login_log    (username);

-- ============================================================
-- DEFAULT ADMIN USER
-- ============================================================
INSERT INTO users (username, password, email, is_active, is_admin)
VALUES ('admin', 'Admin@123', 'admin@gmail.com', 1, 1);

-- ============================================================
-- SAMPLE CUSTOMER
-- ============================================================
INSERT INTO customers (name, email, phone)
VALUES ('Test User', 'test@gmail.com', '9876543210');

-- ============================================================
-- VERIFY
-- ============================================================
SELECT username, is_active, is_admin FROM users;
CREATE TABLE departments (
    id          INT          AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NULL,
    created_at  DATETIME     NOT NULL DEFAULT NOW()
);

INSERT INTO departments (name) VALUES
('HR'),
('Finance'),
('IT'),
('Marketing'),
('Operations');

CREATE TABLE customer_requests (
    id           INT          AUTO_INCREMENT PRIMARY KEY,
    customer_id  INT          NOT NULL,
    requested_by VARCHAR(100) NOT NULL,
    field_name   VARCHAR(50)  NOT NULL,
    old_value    VARCHAR(255) NULL,
    new_value    VARCHAR(255) NOT NULL,
    status       VARCHAR(20)  NOT NULL DEFAULT 'Pending',
    requested_at DATETIME     NOT NULL DEFAULT NOW(),
    reviewed_at  DATETIME     NULL,
    reviewed_by  VARCHAR(100) NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);
