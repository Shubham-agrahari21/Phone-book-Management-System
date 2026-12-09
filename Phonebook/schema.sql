CREATE DATABASE IF NOT EXISTS phonebook;
USE phonebook;

CREATE TABLE IF NOT EXISTS user (
    id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    password VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_email (email)
);

CREATE TABLE IF NOT EXISTS contact (
    id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    Phno VARCHAR(45) NOT NULL,
    about TEXT,
    userid INT NOT NULL,
    image VARCHAR(255) DEFAULT NULL,
    whatsapp VARCHAR(100) DEFAULT NULL,
    linkedin VARCHAR(255) DEFAULT NULL,
    instagram VARCHAR(255) DEFAULT NULL,
    twitter VARCHAR(255) DEFAULT NULL,
    PRIMARY KEY (id),
    KEY idx_contact_userid (userid),
    CONSTRAINT fk_contact_user FOREIGN KEY (userid) REFERENCES user (id) ON DELETE CASCADE
);
