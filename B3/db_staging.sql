CREATE DATABASE db_staging;

USE db_staging;

CREATE TABLE stg_phones (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255),
    screenSize VARCHAR(50),
    screenTechnology VARCHAR(100),
    screenResolution VARCHAR(100),
    camera TEXT,
    chipset VARCHAR(100),
    ram VARCHAR(20),
    storage VARCHAR(20),
    battery INT,
    version VARCHAR(100),
    color VARCHAR(100),
    price DECIMAL(15, 2),
	oldPrice DECIMAL(15, 2),
	link TEXT,
    rating FLOAT,
    numReviews INT,
    nfc VARCHAR(10),
    releaseDate TEXT
);

USE db_staging;

-- Xóa dữ liệu cũ (nếu có) để test cho sạch
TRUNCATE TABLE stg_phones;

-- 1. iPhone 15 Pro Max
INSERT INTO stg_phones (
    name, screenSize, screenTechnology, screenResolution, 
    camera, chipset, ram, storage, battery, 
    version, color, price, oldPrice, link, 
    rating, numReviews, nfc, releaseDate
) 
VALUES (
    'iPhone 15 Pro Max 256GB', '6.7 inch', 'Super Retina XDR', '2796 x 1290 Pixels', 
    'Chính 48 MP & Phụ 12 MP, 12 MP', 'Apple A17 Pro 6 nhân', '8 GB', '256 GB', 4422, 
    'v1.0', 'Titan Tự Nhiên', 30000000, 32990000, 'http://example.com/iphone15promax', 
    4.5, 150, 'Có', '09/2023'
);

-- 2. Samsung Galaxy S24 Ultra
INSERT INTO stg_phones (
    name, screenSize, screenTechnology, screenResolution, 
    camera, chipset, ram, storage, battery, 
    version, color, price, oldPrice, link, 
    rating, numReviews, nfc, releaseDate
) 
VALUES (
    'Samsung Galaxy S24 Ultra 512GB', '6.8 inch', 'Dynamic AMOLED 2X', '3120 x 1440 (Quad HD+)', 
    'Chính 200 MP & Phụ 50 MP, 12 MP, 10 MP', 'Snapdragon 8 Gen 3 for Galaxy', '12 GB', '512 GB', 5000, 
    'v1.0', 'Xám Titan', 32000000, 35490000, 'http://example.com/s24ultra', 
    4.8, 210, 'Có', '01/2024'
);

-- 3. iPhone 15 Pro
INSERT INTO stg_phones (
    name, screenSize, screenTechnology, screenResolution, 
    camera, chipset, ram, storage, battery, 
    version, color, price, oldPrice, link, 
    rating, numReviews, nfc, releaseDate
) 
VALUES (
    'iPhone 15 Pro 128GB', '6.1 inch', 'Super Retina XDR', '2556 x 1179 Pixels', 
    'Chính 48 MP & Phụ 12 MP, 12 MP', 'Apple A17 Pro 6 nhân', '8 GB', '128 GB', 3274, 
    'v1.0', 'Titan Xanh', 27000000, 28990000, 'http://example.com/iphone15pro', 
    4.6, 120, 'Có', '09/2023'
);

