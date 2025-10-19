-- Создание витрины данных
CREATE TABLE staff_bonus_mart (
    id SERIAL PRIMARY KEY,
    year INT NOT NULL,
    month INT NOT NULL,
    staff_id INT NOT NULL,
    staff_name VARCHAR(100) NOT NULL,
    bonus_amount DECIMAL(12,2) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    FOREIGN KEY (staff_id) REFERENCES staff(id)
);
