-- Skema database Laundria, disesuaikan dengan tabel dan field yang digunakan UI/PHP.
CREATE DATABASE IF NOT EXISTS laundria2
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE laundria2;

CREATE TABLE IF NOT EXISTS users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('owner', 'employee') NOT NULL DEFAULT 'employee',
    position VARCHAR(100) NOT NULL DEFAULT 'Karyawan',
    active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS settings (
    id TINYINT UNSIGNED PRIMARY KEY,
    shop_name VARCHAR(100) NOT NULL DEFAULT 'Laundria',
    shop_address TEXT,
    shop_phone VARCHAR(30),
    receipt_footer VARCHAR(255),
    plan ENUM('basic', 'premium') NOT NULL DEFAULT 'basic',
    messaging TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS customers (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    consent TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_customers_name (name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS services (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    unit VARCHAR(20) NOT NULL DEFAULT 'kg',
    price DECIMAL(12,2) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS orders (
    id VARCHAR(20) PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL,
    amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    paid_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    status ENUM('Menunggu', 'Diproses', 'Siap Diambil', 'Selesai') NOT NULL DEFAULT 'Menunggu',
    due_date DATE NOT NULL,
    payment ENUM('Bayar saat ambil', 'Tunai', 'QRIS', 'Transfer') NOT NULL DEFAULT 'Bayar saat ambil',
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_orders_customer (customer_id),
    INDEX idx_orders_status (status),
    INDEX idx_orders_created_at (created_at),
    INDEX idx_orders_due_date (due_date)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_items (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    service_id INT UNSIGNED NOT NULL,
    quantity DECIMAL(10,2) NOT NULL DEFAULT 1,
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_order_items_service FOREIGN KEY (service_id) REFERENCES services(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_order_items_order (order_id),
    INDEX idx_order_items_service (service_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS inventory_items (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(100) NOT NULL,
    unit VARCHAR(20) NOT NULL,
    quantity DECIMAL(12,2) NOT NULL DEFAULT 0,
    minimum DECIMAL(12,2) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stock_movements (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    item_id INT UNSIGNED NOT NULL,
    type ENUM('in', 'out') NOT NULL,
    quantity DECIMAL(12,2) NOT NULL,
    before_qty DECIMAL(12,2) NOT NULL,
    after_qty DECIMAL(12,2) NOT NULL,
    note VARCHAR(255),
    actor VARCHAR(100) NOT NULL,
    role VARCHAR(30) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_stock_movements_item FOREIGN KEY (item_id) REFERENCES inventory_items(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_stock_movements_item (item_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS expenses (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    label VARCHAR(150) NOT NULL,
    amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    category VARCHAR(100) NOT NULL,
    date DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_expenses_date (date)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cash_shifts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    opened_by VARCHAR(100) NOT NULL,
    opened_at DATETIME NOT NULL,
    opening_balance DECIMAL(12,2) NOT NULL DEFAULT 0,
    closed_at DATETIME NULL,
    expected_cash DECIMAL(12,2) NULL,
    counted_cash DECIMAL(12,2) NULL,
    difference DECIMAL(12,2) NULL,
    closing_note VARCHAR(255),
    INDEX idx_cash_shifts_open (closed_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cash_movements (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    shift_id BIGINT UNSIGNED NOT NULL,
    type ENUM('in', 'out') NOT NULL,
    amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    category VARCHAR(100) NOT NULL,
    note VARCHAR(255),
    actor VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cash_movements_shift FOREIGN KEY (shift_id) REFERENCES cash_shifts(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    INDEX idx_cash_movements_shift (shift_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ai_insight (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    tipe VARCHAR(50) NOT NULL,
    judul VARCHAR(150) NOT NULL,
    isi TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Dibaca oleh halaman Pengaturan, nota, lisensi, dan AI.
INSERT INTO settings (id, shop_name)
VALUES (1, 'Laundria')
ON DUPLICATE KEY UPDATE id = id;

INSERT INTO services (name, unit, price) SELECT 'Cuci Kering', 'kg', 7000 WHERE NOT EXISTS (SELECT 1 FROM services WHERE name = 'Cuci Kering');
INSERT INTO services (name, unit, price) SELECT 'Cuci Setrika', 'kg', 10000 WHERE NOT EXISTS (SELECT 1 FROM services WHERE name = 'Cuci Setrika');
INSERT INTO services (name, unit, price) SELECT 'Setrika Saja', 'kg', 6000 WHERE NOT EXISTS (SELECT 1 FROM services WHERE name = 'Setrika Saja');
