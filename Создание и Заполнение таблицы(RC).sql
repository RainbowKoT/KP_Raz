-- ============================================
-- СОЗДАНИЕ И НАПОЛНЕНИЕ БАЗЫ ДАННЫХ
-- "АГЕНТСТВО НЕДВИЖИМОСТИ"
-- ============================================

-- 1. УДАЛЕНИЕ СТАРОЙ БАЗЫ ДАННЫХ
IF DB_ID('RealEstateAgency') IS NOT NULL
BEGIN
    ALTER DATABASE RealEstateAgency SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RealEstateAgency;
END
GO

-- 2. СОЗДАНИЕ НОВОЙ БАЗЫ ДАННЫХ
CREATE DATABASE RealEstateAgency;
GO

USE RealEstateAgency;
GO

-- 3. СОЗДАНИЕ ТАБЛИЦ

-- Создание таблицы Agents (Агенты)
CREATE TABLE Agents (
    agent_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(255) NOT NULL,
    hire_date DATE NOT NULL
);

-- Создание таблицы Properties (Объекты недвижимости)
CREATE TABLE Properties (
    property_id INT IDENTITY(1,1) PRIMARY KEY,
    address VARCHAR(500) NOT NULL,
    property_type VARCHAR(50) NOT NULL,
    area DECIMAL(10,2) NOT NULL,
    price DECIMAL(15,2) NOT NULL,
    status VARCHAR(50) NOT NULL
);

-- Создание таблицы Clients (Клиенты)
CREATE TABLE Clients (
    client_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(255),
    client_type VARCHAR(50) NOT NULL
);

-- Создание таблицы Viewings (Просмотры)
CREATE TABLE Viewings (
    viewing_id INT IDENTITY(1,1) PRIMARY KEY,
    property_id INT NOT NULL,
    client_id INT NOT NULL,
    agent_id INT NOT NULL,
    viewing_date DATETIME NOT NULL,
    feedback TEXT,
    FOREIGN KEY (property_id) REFERENCES Properties(property_id),
    FOREIGN KEY (client_id) REFERENCES Clients(client_id),
    FOREIGN KEY (agent_id) REFERENCES Agents(agent_id)
);

-- Создание таблицы Contracts (Договоры)
CREATE TABLE Contracts (
    contract_id INT IDENTITY(1,1) PRIMARY KEY,
    client_id INT NOT NULL,
    property_id INT NOT NULL,
    agent_id INT NOT NULL,
    contract_date DATE NOT NULL,
    contract_type VARCHAR(50) NOT NULL,
    total_amount DECIMAL(15,2) NOT NULL,
    FOREIGN KEY (client_id) REFERENCES Clients(client_id),
    FOREIGN KEY (property_id) REFERENCES Properties(property_id),
    FOREIGN KEY (agent_id) REFERENCES Agents(agent_id)
);
GO

-- 4. СОЗДАНИЕ ИНДЕКСОВ
CREATE INDEX idx_agents_email ON Agents(email);
CREATE INDEX idx_agents_phone ON Agents(phone);

CREATE INDEX idx_properties_price ON Properties(price);
CREATE INDEX idx_properties_status ON Properties(status);
CREATE INDEX idx_properties_type ON Properties(property_type);
CREATE INDEX idx_properties_price_area ON Properties(price, area);

CREATE INDEX idx_clients_name ON Clients(full_name);
CREATE INDEX idx_clients_phone ON Clients(phone);
CREATE INDEX idx_clients_type ON Clients(client_type);

CREATE INDEX idx_viewings_property ON Viewings(property_id);
CREATE INDEX idx_viewings_client ON Viewings(client_id);
CREATE INDEX idx_viewings_agent ON Viewings(agent_id);
CREATE INDEX idx_viewings_date ON Viewings(viewing_date);

CREATE INDEX idx_contracts_client ON Contracts(client_id);
CREATE INDEX idx_contracts_property ON Contracts(property_id);
CREATE INDEX idx_contracts_agent ON Contracts(agent_id);
CREATE INDEX idx_contracts_date ON Contracts(contract_date);
CREATE INDEX idx_contracts_type ON Contracts(contract_type);
GO

-- 5. НАПОЛНЕНИЕ БАЗЫ ДАННЫХ
PRINT 'Начало наполнения базы данных...';
GO

-- Вставка данных в таблицу Agents (исправленные даты)
INSERT INTO Agents (full_name, phone, email, hire_date) VALUES
('Иванов Александр Сергеевич', '+7 (912) 345-67-89', 'ivanov.alex@agency.ru', '2022-03-15'),
('Петрова Мария Владимировна', '+7 (923) 456-78-90', 'petrova.maria@agency.ru', '2021-08-22'),
('Сидоров Дмитрий Игоревич', '+7 (934) 567-89-01', 'sidorov.dmitry@agency.ru', '2023-01-10'),
('Козлова Анна Петровна', '+7 (945) 678-90-12', 'kozlova.anna@agency.ru', '2020-11-05'),
('Морозов Сергей Васильевич', '+7 (956) 789-01-23', 'morozov.sergey@agency.ru', '2022-06-30'),
('Николаева Ольга Андреевна', '+7 (967) 890-12-34', 'nikolaeva.olga@agency.ru', '2023-04-18'),
('Волков Павел Николаевич', '+7 (978) 901-23-45', 'volkov.pavel@agency.ru', '2021-12-03'),
('Семенова Екатерина Дмитриевна', '+7 (989) 012-34-56', 'semenova.ekaterina@agency.ru', '2022-09-25'),
('Федоров Артем Максимович', '+7 (990) 123-45-67', 'fedorov.artem@agency.ru', '2023-07-14'),
('Алексеева Татьяна Викторовна', '+7 (901) 234-56-78', 'alekseeva.tatiana@agency.ru', '2020-05-20');
GO

-- Вставка данных в таблицу Properties
INSERT INTO Properties (address, property_type, area, price, status) VALUES
('ул. Ленина, д. 15, кв. 42', 'Квартира', 65.5, 8500000.00, 'В продаже'),
('пр. Мира, д. 78, кв. 12', 'Квартира', 45.2, 6200000.00, 'В продаже'),
('ул. Садовая, д. 34', 'Дом', 120.0, 15000000.00, 'Продан'),
('ул. Центральная, д. 5, офис 7', 'Коммерческое', 85.0, 12000000.00, 'Сдается'),
('ул. Молодежная, д. 23, кв. 89', 'Квартира', 72.8, 9200000.00, 'В продаже'),
('ул. Лесная, д. 10', 'Дом', 95.5, 11500000.00, 'В продаже'),
('пр. Строителей, д. 56, кв. 34', 'Квартира', 58.3, 7500000.00, 'Сдается'),
('ул. Победы, д. 89, кв. 21', 'Квартира', 82.4, 9800000.00, 'Продан'),
('ул. Заводская, д. 12, склад', 'Коммерческое', 200.0, 18000000.00, 'В продаже'),
('ул. Речная, д. 45, кв. 67', 'Квартира', 54.6, 6800000.00, 'В продаже');
GO

-- Вставка данных в таблицу Clients
INSERT INTO Clients (full_name, phone, email, client_type) VALUES
('Смирнов Игорь Петрович', '+7 (911) 222-33-44', 'smirnov.igor@gmail.com', 'Покупатель'),
('Кузнецова Елена Васильевна', '+7 (922) 333-44-55', 'kuznetsova.elena@mail.ru', 'Продавец'),
('Попов Андрей Николаевич', '+7 (933) 444-55-66', NULL, 'Арендатор'),
('Васильева Светлана Ивановна', '+7 (944) 555-66-77', 'vasilieva.svetlana@yandex.ru', 'Покупатель'),
('Андреев Михаил Сергеевич', '+7 (955) 666-77-88', 'andreev.mikhail@gmail.com', 'Арендодатель'),
('Макарова Оксана Дмитриевна', '+7 (966) 777-88-99', 'makarova.oksana@mail.ru', 'Продавец'),
('Захаров Владимир Алексеевич', '+7 (977) 888-99-00', 'zakharov.vladimir@gmail.com', 'Покупатель'),
('Павлова Наталья Викторовна', '+7 (988) 999-00-11', 'pavlova.natalia@yandex.ru', 'Арендатор'),
('Степанов Роман Олегович', '+7 (999) 000-11-22', NULL, 'Продавец'),
('Михайлова Анастасия Петровна', '+7 (910) 111-22-33', 'mikhailova.anastasia@gmail.com', 'Покупатель');
GO

-- Вставка данных в таблицу Viewings (исправленные даты - формат YYYY-MM-DD)
INSERT INTO Viewings (property_id, client_id, agent_id, viewing_date, feedback) VALUES
(1, 1, 1, '20240115 14:30:00', 'Понравилась планировка, но кухня маленькая'),
(1, 4, 2, '20240116 11:00:00', 'Хорошее состояние, но далеко от метро'),
(2, 7, 3, '20240117 16:45:00', 'Идеальный вариант по цене и расположению'),
(3, 1, 1, '20240118 12:15:00', 'Очень понравился дом, готовы к покупке'),
(4, 3, 5, '20240119 10:00:00', 'Подходит для офиса, рассматриваем аренду'),
(5, 4, 2, '20240120 15:30:00', 'Квартира требует ремонта'),
(6, 7, 4, '20240121 13:00:00', 'Прекрасный дом с участком, но дорого'),
(7, 8, 6, '20240122 17:00:00', 'Устраивает для аренды, решим в течение недели'),
(8, 10, 7, '20240123 14:00:00', 'Отличная квартира, готовы внести задаток'),
(9, 4, 8, '20240124 11:30:00', 'Склад слишком большой для наших нужд');
GO

-- Вставка данных в таблицу Contracts (исправленные даты - формат YYYY-MM-DD)
INSERT INTO Contracts (client_id, property_id, agent_id, contract_date, contract_type, total_amount) VALUES
(1, 3, 1, '20240125', 'Купля-продажа', 15000000.00),
(4, 8, 7, '20240126', 'Купля-продажа', 9800000.00),
(3, 4, 5, '20240127', 'Аренда', 1200000.00),
(8, 7, 6, '20240128', 'Аренда', 900000.00),
(10, 1, 2, '20240129', 'Купля1продажа', 8500000.00),
(7, 2, 3, '20240130', 'Купля1продажа', 6200000.00),
(1, 6, 4, '20240131', 'Купля1продажа', 11500000.00),
(3, 5, 2, '20240201', 'Аренда', 1100000.00),
(4, 9, 8, '20240202', 'Купля1продажа', 18000000.00),
(7, 10, 9, '20240203', 'Купля1продажа', 6800000.00);
GO

-- 6. ПРОВЕРКА ДАННЫХ
PRINT '===============================================';
PRINT 'СТАТИСТИКА БАЗЫ ДАННЫХ:';
PRINT '===============================================';
GO

SELECT 'Агенты' AS Таблица, COUNT(*) AS Количество FROM Agents
UNION ALL SELECT 'Объекты', COUNT(*) FROM Properties
UNION ALL SELECT 'Клиенты', COUNT(*) FROM Clients
UNION ALL SELECT 'Просмотры', COUNT(*) FROM Viewings
UNION ALL SELECT 'Договоры', COUNT(*) FROM Contracts;
GO

PRINT '===============================================';
PRINT 'БАЗА ДАННЫХ УСПЕШНО СОЗДАНА И НАПОЛНЕНА!';
PRINT '===============================================';
GO