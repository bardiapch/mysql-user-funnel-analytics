CREATE DATABASE IF NOT EXISTS user_funnel_demo;
USE user_funnel_demo;

DROP TABLE IF EXISTS bets;
DROP TABLE IF EXISTS deposits;
DROP TABLE IF EXISTS kyc_verifications;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    signup_date DATE NOT NULL,
    country VARCHAR(50),
    acquisition_channel VARCHAR(50)
);

CREATE TABLE kyc_verifications (
    kyc_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    verified_at DATETIME,
    status VARCHAR(20),
    CONSTRAINT fk_kyc_user FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE deposits (
    deposit_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    deposit_time DATETIME NOT NULL,
    payment_method VARCHAR(30),
    CONSTRAINT fk_dep_user FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE bets (
    bet_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    bet_time DATETIME NOT NULL,
    stake_amount DECIMAL(10,2) NOT NULL,
    game_type VARCHAR(30),
    CONSTRAINT fk_bet_user FOREIGN KEY (user_id) REFERENCES users(user_id)
);
