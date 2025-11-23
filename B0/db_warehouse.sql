CREATE DATABASE db_warehouse;

USE db_warehouse;

CREATE TABLE dim_brand (
    brandID INT PRIMARY KEY AUTO_INCREMENT, 
    brandName VARCHAR(100)
);

CREATE TABLE dim_phone_specs (
    specID INT PRIMARY KEY AUTO_INCREMENT,
    screenSize VARCHAR(50),
    screenTechnology VARCHAR(100),
    screenResolution VARCHAR(100),
    camera TEXT,
    chipset VARCHAR(100),
    ram VARCHAR(20),
    storage VARCHAR(20),
    battery INT,
    nfc VARCHAR(10)
);

CREATE TABLE fact_phones (
    phoneID INT PRIMARY KEY AUTO_INCREMENT,
    brandID INT,
    specID INT,
    productName VARCHAR(255),
    version VARCHAR(100),
    color VARCHAR(100),
    price DECIMAL(15, 2),
	oldPrice DECIMAL(15, 2),
    rating FLOAT,
    numReviews INT,
    link TEXT,
    releaseDate TEXT,
    FOREIGN KEY (brandID) REFERENCES dim_brand(brandID),
    FOREIGN KEY (specID) REFERENCES dim_phone_specs(specID)
);