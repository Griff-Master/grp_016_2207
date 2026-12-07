-- ============================================================
-- PARCEL DELIVERY MANAGEMENT SYSTEM
-- ============================================================

CREATE DATABASE IF NOT EXISTS parcel_delivery_db;
  

USE parcel_delivery_db;


-- ============================================================
-- 1. CUSTOMERS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT  AUTO_INCREMENT,
    full_name VARCHAR(120) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    email VARCHAR(254),
    address varchar(100),

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_customers PRIMARY KEY (customer_id),
    CONSTRAINT uq_customers_phone UNIQUE (phone_number),
    CONSTRAINT uq_customers_email UNIQUE (email),

    CONSTRAINT chk_customer_name
        CHECK (CHAR_LENGTH(TRIM(full_name)) >= 2)
);


-- ============================================================
-- 2. EMPLOYEES TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS employees (
    employee_id INT  AUTO_INCREMENT,
    full_name VARCHAR(120) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    email VARCHAR(254),
    employee_role ENUM('COUNTER_CLERK','DELIVERY_AGENT') NOT NULL,
    employment_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updatet_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_employees PRIMARY KEY (employee_id),
    CONSTRAINT uq_employees_phone UNIQUE (phone_number),
    CONSTRAINT uq_employees_email UNIQUE (email),

    
    CONSTRAINT chk_employee_status
        CHECK (employment_status IN ('ACTIVE', 'INACTIVE')),

    CONSTRAINT chk_employee_name
        CHECK (CHAR_LENGTH(TRIM(full_name)) >= 2)
);


-- ============================================================
-- 3. PRICING RATES TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS pricing_rates (
    rate_id INT  AUTO_INCREMENT,
    rate_name VARCHAR(80) NOT NULL,

    weight_rate DECIMAL(12,2) NOT NULL,
    distance_rate DECIMAL(12,2) NOT NULL,

    currency_code CHAR(3) NOT NULL DEFAULT 'KES',

    effective_from DATE NOT NULL,
    effective_until DATE,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_pricing_rates PRIMARY KEY (rate_id),

    CONSTRAINT chk_weight_rate
        CHECK (weight_rate >= 0),

    CONSTRAINT chk_distance_rate
        CHECK (distance_rate >= 0),

    CONSTRAINT chk_rate_dates
        CHECK (
            effective_until IS NULL
            OR effective_until >= effective_from
        ),

    INDEX idx_pricing_active_date (is_active,effective_from,effective_until)
);


-- ============================================================
-- 4. PARCELS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS parcels (
    parcel_id INT AUTO_INCREMENT,
    tracking_number VARCHAR(30) NOT NULL,

    sender_customer_id INT  NOT NULL,
    receiver_customer_id INT  NOT NULL,

    parcel_description varchar(100),
    parcel_weight DECIMAL(8,3) NOT NULL,
    parcel_type VARCHAR(30) NOT NULL,

    parcel_status ENUM('BOOKED','IN_TRANSIT','DELIVERED') NOT NULL DEFAULT 'BOOKED',

    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    rate_id INT  NOT NULL,

    weight_rate DECIMAL(12,2) NOT NULL,
    distance_rate DECIMAL(12,2) NOT NULL,

    weight_charge DECIMAL(12,2) NOT NULL,
    distance_charge DECIMAL(12,2) NOT NULL,
    total_cost DECIMAL(12,2) NOT NULL,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_parcels PRIMARY KEY (parcel_id),
    CONSTRAINT uq_parcels_tracking UNIQUE (tracking_number),

    CONSTRAINT fk_parcels_sender
        FOREIGN KEY (sender_customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT fk_parcels_receiver
        FOREIGN KEY (receiver_customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT fk_parcels_rate
        FOREIGN KEY (rate_id)
        REFERENCES pricing_rates(rate_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT chk_parcel_weight
        CHECK (parcel_weight > 0),

    CONSTRAINT chk_parcel_type
        CHECK (parcel_type IN (
            'DOCUMENT',
            'FRAGILE',
            'ELECTRONICS',
            'CLOTHING',
            'GENERAL',
            'OTHER'
        )),

    

    CONSTRAINT chk_parcel_charges
        CHECK (
            weight_rate >= 0
            AND distance_rate >= 0
            AND weight_charge >= 0
            AND distance_charge >= 0
            AND total_cost >= 0
        ),

    INDEX idx_parcels_sender (sender_customer_id),
    INDEX idx_parcels_receiver (receiver_customer_id),
    INDEX idx_parcels_status (parcel_status),
    INDEX idx_parcels_booking_date (booking_date)
);
-- ============================================================
-- 5. DELIVERIES TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS deliveries (
    delivery_id INT  AUTO_INCREMENT,

    parcel_id INT  NOT NULL,
    employee_id INT ,

    pickup_location VARCHAR(255) NOT NULL,
    destination VARCHAR(255) NOT NULL,

    distance_km DECIMAL(10,2) NOT NULL,

    estimated_delivery_date DATETIME,
    actual_delivery_date DATETIME,


    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_deliveries PRIMARY KEY (delivery_id),

    CONSTRAINT uq_delivery_parcel UNIQUE (parcel_id),

    CONSTRAINT fk_deliveries_parcel
        FOREIGN KEY (parcel_id)
        REFERENCES parcels(parcel_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT fk_deliveries_employee
        FOREIGN KEY (employee_id)
        REFERENCES employees(employee_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT chk_delivery_distance
        CHECK (distance_km > 0),


    INDEX idx_delivery_employee (employee_id),
    INDEX idx_delivery_estimated_date (estimated_delivery_date)
);
-- ============================================================
-- 6. INITIAL PRICING DATA
-- ============================================================


CREATE table if not EXISTS users(
    user_id int AUTO_INCREMENT PRIMARY KEY,
    employee_id int not null unique,
    password_hash varchar(255) not null,
    account_status varchar(20) not null DEFAULT 'Active',
    created_at TIMESTAMP not null DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_employee
    FOREIGN KEY(employee_id)
    REFERENCES employees(employee_id),
    CONSTRAINT chk_user_account_status
    check (account_status in ('ACTIVE','INACTIVE'))
);

-- ============================================================
-- 7. INITIAL PRICING DATA
-- ============================================================

INSERT INTO pricing_rates (
    rate_name,
    weight_rate,
    distance_rate,
    currency_code,
    effective_from,
    is_active
)
values(
    'Standard Pricing',
    100.00,
    20.00,
    'KES',
    CURRENT_DATE,
    TRUE 
    );