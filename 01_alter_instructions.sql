CREATE TABLE bicycle (
    id SERIAL PRIMARY KEY,
    brand VARCHAR(50) NOT NULL,
    rent_price DECIMAL(10,2) NOT NULL  -- цена аренды
);

CREATE TABLE client (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    passport VARCHAR(50) NOT NULL,
    phone_number VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL
);

CREATE TABLE staff (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL, -- имя сотрудника
    passport VARCHAR(50) NOT NULL,
    hire_date DATE NOT NULL     -- дата начала работы
);

CREATE TABLE detail ( -- запчасти велосипеда
    id SERIAL PRIMARY KEY,
    brand VARCHAR(50) NOT NULL,
    type VARCHAR(50) NOT NULL,  -- тип детали (цепь, звезда, etc.)
    name VARCHAR(50) NOT NULL,  -- название детали
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE detail_for_bicycle ( -- список деталей подходящих к велосипедам
    bicycle_id INT NOT NULL,
    detail_id INT NOT NULL,
    FOREIGN KEY (bicycle_id) REFERENCES bicycle (id),
    FOREIGN KEY (detail_id) REFERENCES detail (id)
);

CREATE TABLE service_book ( -- сервисное обслуживание велосипедов
    id SERIAL PRIMARY KEY,
    bicycle_id INT NOT NULL,
    detail_id INT NOT NULL,
    date DATE NOT NULL,
    price DECIMAL(10,2) NOT NULL, -- цена работы
    staff_id INT NOT NULL,
    FOREIGN KEY (bicycle_id) REFERENCES bicycle (id),
    FOREIGN KEY (staff_id) REFERENCES staff (id),
    FOREIGN KEY (detail_id) REFERENCES detail (id)
);

CREATE TABLE rent_book ( -- аренда велосипеда клиентом
    id SERIAL PRIMARY KEY,
    date DATE NOT NULL,          -- дата аренды
    time INT NOT NULL,           -- время аренды в часах
    paid BOOLEAN NOT NULL,       -- true оплатил; false не оплатил 
    bicycle_id INT NOT NULL,
    client_id INT NOT NULL,
    staff_id INT NOT NULL,
    FOREIGN KEY (bicycle_id) REFERENCES bicycle (id),
    FOREIGN KEY (staff_id) REFERENCES staff (id),
    FOREIGN KEY (client_id) REFERENCES client (id)
);
--Задание1 : Изменения и улучшения структуры таблиц базы данных для системы аренды велосипедов.


-- Таблица bicycle (велосипеды)

-- Изменяем тип столбца rent_price на DECIMAL(10,2)
--   Первоначально цена могла храниться в виде целого числа (int), но в реальности стоимость аренды часто содержит копейки (например, 12.50).
--   Формат DECIMAL(10,2) обеспечивает хранение точных денежных значений  без ошибок округления, которые возможны при типе FLOAT.
ALTER TABLE bicycle
    ALTER COLUMN rent_price TYPE DECIMAL(10,2);

-- Добавляем столбец model
--   У одного бренда может быть несколько моделей велосипедов.
--   Без поля "model" невозможно различать конкретные велосипеды одной марки.
ALTER TABLE bicycle
    ADD COLUMN model VARCHAR(50);

-- Добавляем ограничение уникальности на комбинацию brand + model
--   Чтобы избежать дублирования записей — например, дважды добавить "Trek FX 3 Disc".
--   Такое ограничение гарантирует, что каждая модель бренда представлена один раз.
ALTER TABLE bicycle
    ADD CONSTRAINT bicycle_brand_model_unique UNIQUE (brand, model);



-- Таблица client (клиенты)

-- Расширяем поле name до VARCHAR(100)
--   Некоторые имена и фамилии могут быть длинными, особенно иностранные.
--   Первоначальный размер (например, 10 символов) недостаточен.
ALTER TABLE client
    ALTER COLUMN name TYPE VARCHAR(100);

-- Добавляем уникальность по паспорту
--   Паспорт — это уникальный идентификатор личности.
--   Это предотвращает создание нескольких клиентов с одинаковыми паспортными данными.
ALTER TABLE client
    ADD CONSTRAINT unique_passport UNIQUE (passport);

-- Добавляем проверку корректности телефона
--   Для обеспечения чистоты данных: номера должны содержать только цифры, скобки, дефисы и "+".
--   Регулярное выражение гарантирует, что номер телефона записан в корректной форме.
ALTER TABLE client
    ADD CONSTRAINT valid_phone CHECK (phone_number ~ '^[0-9+\-\(\) ]{6,20}$');


-- Таблица staff (сотрудники)

-- Увеличиваем длину поля name
--   Как и для клиентов, у сотрудников имена и фамилии могут быть длинными.
ALTER TABLE staff
    ALTER COLUMN name TYPE VARCHAR(100);

-- Добавляем новое поле position
--   Позволяет хранить должность (например, механик, администратор, менеджер).
--   Это важно для учёта обязанностей и начисления бонусов.
ALTER TABLE staff
    ADD COLUMN position VARCHAR(50);

-- Добавляем уникальность по паспорту
--   Исключает возможность занести одного сотрудника несколько раз с одинаковыми паспортными данными.
ALTER TABLE staff
    ADD CONSTRAINT unique_staff_passport UNIQUE (passport);

-- Переименовываем колонку hire_date в start_date
--   Название hire_date менее универсальное.
--   start_date точнее отражает дату начала работы сотрудника, улучшает читаемость .
ALTER TABLE staff
    RENAME COLUMN hire_date TO start_date;


--  Таблица detail (запчасти)


-- Изменяем тип цены на DECIMAL(10,2)
--   Аналогично полям rent_price и service_price, цена детали может содержать копейки.
ALTER TABLE detail
    ALTER COLUMN price TYPE DECIMAL(10,2);

-- Добавляем проверку на положительную цену
--   Исключает ошибки при вводе данных — цена детали не может быть нулевой или отрицательной.
ALTER TABLE detail
    ADD CONSTRAINT positive_detail_price CHECK (price > 0);


-- Таблица detail_for_bicycle (соответствие велосипедов и деталей)

-- Добавляем составной первичный ключ (bicycle_id + detail_id)
--   Один и тот же велосипед не должен иметь повторяющуюся запись о той же детали.
--   Это повышает целостность данных и предотвращает дублирование связей.
ALTER TABLE detail_for_bicycle
    ADD CONSTRAINT pk_detail_for_bicycle PRIMARY KEY (bicycle_id, detail_id);


-- Таблица service_book (сервисное обслуживание)

-- Изменяем тип поля price
--   Цена работы (ремонта) также может содержать копейки.
ALTER TABLE service_book
    ALTER COLUMN price TYPE DECIMAL(10,2);

-- Добавляем проверку на неотрицательную цену
--   Чтобы исключить логические ошибки — например, отрицательная стоимость услуги.
ALTER TABLE service_book
    ADD CONSTRAINT positive_service_price CHECK (price >= 0);

-- Добавляем поле notes
--   Позволяет хранить комментарии, например "замена тормозов" или "профилактика".
ALTER TABLE service_book
    ADD COLUMN notes TEXT;


-- Таблица rent_book (аренда велосипедов)

-- Добавляем поле total_price
--   Это итоговая сумма аренды, которая рассчитывается как время * цена аренды велосипеда.
--   Поле нужно для аналитики, отчётности и расчёта выручки.
ALTER TABLE rent_book
    ADD COLUMN total_price DECIMAL(10,2);

-- Добавляем проверку корректности времени аренды
--   Защищает от ошибок: нельзя указать 0 или отрицательное время аренды.
ALTER TABLE rent_book
    ADD CONSTRAINT valid_time CHECK (time > 0);

-- Добавляем дату возврата велосипеда
--   Поле return_date фиксирует, когда клиент вернул велосипед.
--   Это необходимо для контроля сроков аренды и расчёта штрафов при просрочке.
ALTER TABLE rent_book
    ADD COLUMN return_date DATE;




-- Bicycle — велосипеды
INSERT INTO bicycle (brand, model, rent_price)
VALUES
('Trek', 'FX 3 Disc', 15.50),
('Giant', 'Escape 2', 12.00),
('Specialized', 'Sirrus X', 17.00),
('Cube', 'Nature Pro', 14.00),
('Merida', 'Crossway 100', 13.50);


-- Client — клиенты

INSERT INTO client (name, passport, phone_number, country)
VALUES
('Иван Петров', 'AA1234567', '+79991234567', 'Россия'),
('Алия Нуркенова', 'BB9876543', '+77011234567', 'Казахстан'),
('Hans Müller', 'CC5566778', '+4915112345678', 'Германия'),
('Marco Rossi', 'DD9988776', '+393331112233', 'Италия'),
('Marie Dupont', 'EE4433221', '+33111222333', 'Франция');


-- Staff — сотрудники
INSERT INTO staff (name, passport, start_date, position)
VALUES
('Сергей Иванов', 'STF001', '2021-05-10', 'Администратор'),
('Анна Петрова', 'STF002', '2022-03-15', 'Механик'),
('James Brown', 'STF003', '2023-01-20', 'Механик'),
('Ольга Новак', 'STF004', '2022-07-01', 'Менеджер'),
('Lukas Weber', 'STF005', '2024-02-10', 'Механик');


-- Detail — запчасти
INSERT INTO detail (brand, type, name, price)
VALUES
('Shimano', 'Цепь', 'CN-HG71', 25.00),
('SRAM', 'Кассета', 'PG-1130', 45.00),
('Shimano', 'Тормоз', 'BR-MT200', 30.00),
('Continental', 'Покрышка', 'Contact Plus', 20.00),
('Shimano', 'Звезда', 'SM-RT26', 35.00);


-- DetailForBicycle — соответствие велосипедов и деталей
INSERT INTO detail_for_bicycle (bicycle_id, detail_id)
VALUES
(1, 1), (1, 3),
(2, 2), (2, 4),
(3, 1), (3, 5),
(4, 3), (4, 4),
(5, 2), (5, 5);

-- ServiceBook — обслуживание велосипедов
INSERT INTO service_book (bicycle_id, detail_id, date, price, staff_id, notes)
VALUES
(1, 1, '2024-04-01', 10.00, 2, 'Замена цепи'),
(1, 3, '2024-07-10', 15.00, 3, 'Настройка тормозов'),
(2, 4, '2024-06-05', 12.00, 2, 'Замена покрышек'),
(3, 5, '2024-08-15', 20.00, 5, 'Замена звезды'),
(5, 2, '2024-09-01', 25.00, 5, 'Замена кассеты');

-- RentBook — аренды велосипедов
INSERT INTO rent_book (date, time, paid, bicycle_id, client_id, staff_id, total_price, return_date)
VALUES
('2024-10-01', 4, TRUE, 1, 1, 1, 62.00, '2024-10-01'),
('2024-10-02', 2, TRUE, 2, 2, 1, 24.00, '2024-10-02'),
('2024-10-03', 5, FALSE, 3, 3, 4, 85.00, '2024-10-03'),
('2024-10-05', 3, TRUE, 4, 4, 2, 42.00, '2024-10-05'),
('2024-10-06', 6, TRUE, 5, 5, 1, 81.00, '2024-10-06'),
('2024-10-10', 8, TRUE, 1, 3, 4, 124.00, '2024-10-10'),
('2024-10-12', 1, TRUE, 2, 1, 2, 12.00, '2024-10-12'),
('2024-10-15', 2, FALSE, 3, 4, 5, 34.00, '2024-10-15');
