-- 1. ПРОВЕРКА И СОЗДАНИЕ БАЗЫ ДАННЫХ
USE master;
GO

IF DB_ID('RealEstateAgency') IS NULL
BEGIN
    PRINT 'Создание базы данных RealEstateAgency...';
    CREATE DATABASE RealEstateAgency;
    PRINT 'База данных RealEstateAgency создана.';
END
ELSE
BEGIN
    PRINT 'База данных RealEstateAgency уже существует.';
    -- Используем существующую базу
    USE RealEstateAgency;
    
    -- Удаляем старые таблицы если есть
    IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Contracts')
        DROP TABLE Contracts;
    
    IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Viewings')
        DROP TABLE Viewings;
    
    IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Properties')
        DROP TABLE Properties;
    
    IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Clients')
        DROP TABLE Clients;
    
    IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Agents')
        DROP TABLE Agents;
END
GO

USE RealEstateAgency;
GO

-- 2. СОЗДАНИЕ ТАБЛИЦ
PRINT 'Создание таблицы Agents...';
CREATE TABLE Agents (
    agent_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(255) NOT NULL,
    hire_date DATE NOT NULL
);
PRINT 'Таблица Agents создана.';
GO

PRINT 'Создание таблицы Clients...';
CREATE TABLE Clients (
    client_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(255),
    client_type VARCHAR(50) NOT NULL
);
PRINT 'Таблица Clients создана.';
GO

PRINT 'Создание таблицы Properties...';
CREATE TABLE Properties (
    property_id INT IDENTITY(1,1) PRIMARY KEY,
    address VARCHAR(500) NOT NULL,
    property_type VARCHAR(50) NOT NULL,
    area DECIMAL(10,2) NOT NULL,
    price DECIMAL(15,2) NOT NULL,
    status VARCHAR(50) NOT NULL
);
PRINT 'Таблица Properties создана.';
GO

PRINT 'Создание таблицы Viewings...';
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
PRINT 'Таблица Viewings создана.';
GO

PRINT 'Создание таблицы Contracts...';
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
PRINT 'Таблица Contracts создана.';
GO

-- 3. ЗАПОЛНЕНИЕ ДАННЫХ
PRINT '===============================================';
PRINT 'НАПОЛНЕНИЕ БАЗЫ ДАННЫХ:';
PRINT '===============================================';
GO

-- Отключаем проверку внешних ключей для вставки
EXEC sp_msforeachtable "ALTER TABLE ? NOCHECK CONSTRAINT ALL";
GO

-- Вставка данных в таблицу Agents
PRINT 'Добавление агентов...';
INSERT INTO Agents (full_name, phone, email, hire_date) VALUES
('Иванов Александр Сергеевич', '+7 (912) 345-67-89', 'ivanov.alex@agency.ru', '2022-03-15'),
('Петрова Мария Владимировна', '+7 (923) 456-78-90', 'petrova.maria@agency.ru', '2021-08-22'),
('Сидоров Дмитрий Игоревич', '+7 (934) 567-89-01', 'sidorov.dmitry@agency.ru', '2023-01-10'),
('Козлова Анна Петровна', '+7 (945) 678-90-12', 'kozlova.anna@agency.ru', '2020-11-05'),
('Морозов Сергей Васильевич', '+7 (956) 789-01-23', 'morozov.sergey@agency.ru', '2022-06-30');
PRINT 'Добавлено ' + CAST(@@ROWCOUNT AS VARCHAR) + ' агентов.';
GO

-- Вставка данных в таблицу Clients
PRINT 'Добавление клиентов...';
INSERT INTO Clients (full_name, phone, email, client_type) VALUES
('Смирнов Игорь Петрович', '+7 (911) 222-33-44', 'smirnov.igor@gmail.com', 'Покупатель'),
('Кузнецова Елена Васильевна', '+7 (922) 333-44-55', 'kuznetsova.elena@mail.ru', 'Продавец'),
('Попов Андрей Николаевич', '+7 (933) 444-55-66', NULL, 'Арендатор'),
('Васильева Светлана Ивановна', '+7 (944) 555-66-77', 'vasilieva.svetlana@yandex.ru', 'Покупатель'),
('Андреев Михаил Сергеевич', '+7 (955) 666-77-88', 'andreev.mikhail@gmail.com', 'Арендодатель');
PRINT 'Добавлено ' + CAST(@@ROWCOUNT AS VARCHAR) + ' клиентов.';
GO

-- Вставка данных в таблицу Properties
PRINT 'Добавление объектов недвижимости...';
INSERT INTO Properties (address, property_type, area, price, status) VALUES
('ул. Ленина, д. 15, кв. 42', 'Квартира', 65.5, 8500000.00, 'В продаже'),
('пр. Мира, д. 78, кв. 12', 'Квартира', 45.2, 6200000.00, 'В продаже'),
('ул. Садовая, д. 34', 'Дом', 120.0, 15000000.00, 'Продан'),
('ул. Центральная, д. 5, офис 7', 'Коммерческое', 85.0, 12000000.00, 'Сдается'),
('ул. Молодежная, д. 23, кв. 89', 'Квартира', 72.8, 9200000.00, 'В продаже');
PRINT 'Добавлено ' + CAST(@@ROWCOUNT AS VARCHAR) + ' объектов недвижимости.';
GO

-- Вставка данных в таблицу Viewings (простая дата)
PRINT 'Добавление просмотров...';
INSERT INTO Viewings (property_id, client_id, agent_id, viewing_date, feedback) VALUES
(1, 1, 1, '2024-01-15T14:30:00', 'Понравилась планировка, но кухня маленькая'),
(1, 4, 2, '2024-01-16T11:00:00', 'Хорошее состояние, но далеко от метро'),
(2, 1, 3, '2024-01-17T16:45:00', 'Идеальный вариант по цене и расположению'),
(3, 1, 1, '2024-01-18T12:15:00', 'Очень понравился дом, готовы к покупке'),
(4, 3, 5, '2024-01-19T10:00:00', 'Подходит для офиса, рассматриваем аренду');
PRINT 'Добавлено ' + CAST(@@ROWCOUNT AS VARCHAR) + ' просмотров.';
GO

-- Вставка данных в таблицу Contracts
PRINT 'Добавление договоров...';
INSERT INTO Contracts (client_id, property_id, agent_id, contract_date, contract_type, total_amount) VALUES
(1, 3, 1, '2024-01-25', 'Купля-продажа', 15000000.00),
(4, 1, 2, '2024-01-26', 'Купля-продажа', 8500000.00),
(3, 4, 5, '2024-01-27', 'Аренда', 1200000.00),
(1, 2, 3, '2024-01-30', 'Купля-продажа', 6200000.00),
(1, 5, 2, '2024-02-01', 'Купля-продажа', 9200000.00);
PRINT 'Добавлено ' + CAST(@@ROWCOUNT AS VARCHAR) + ' договоров.';
GO

-- Включаем проверку внешних ключей обратно
EXEC sp_msforeachtable "ALTER TABLE ? WITH CHECK CHECK CONSTRAINT ALL";
GO

-- 4. СОЗДАНИЕ ИНДЕКСОВ
PRINT '===============================================';
PRINT 'СОЗДАНИЕ ИНДЕКСОВ:';
PRINT '===============================================';
GO

CREATE INDEX idx_agents_email ON Agents(email);
PRINT 'Индекс idx_agents_email создан.';

CREATE INDEX idx_agents_phone ON Agents(phone);
PRINT 'Индекс idx_agents_phone создан.';

CREATE INDEX idx_properties_price ON Properties(price);
PRINT 'Индекс idx_properties_price создан.';

CREATE INDEX idx_properties_status ON Properties(status);
PRINT 'Индекс idx_properties_status создан.';

CREATE INDEX idx_clients_name ON Clients(full_name);
PRINT 'Индекс idx_clients_name создан.';

CREATE INDEX idx_viewings_property ON Viewings(property_id);
PRINT 'Индекс idx_viewings_property создан.';

CREATE INDEX idx_viewings_date ON Viewings(viewing_date);
PRINT 'Индекс idx_viewings_date создан.';

CREATE INDEX idx_contracts_date ON Contracts(contract_date);
PRINT 'Индекс idx_contracts_date создан.';
GO

-- 5. ПРОВЕРКА ДАННЫХ
PRINT '===============================================';
PRINT 'ПРОВЕРКА ДАННЫХ:';
PRINT '===============================================';
GO

PRINT '1. Статистика по таблицам:';
SELECT 'Agents' AS Таблица, COUNT(*) AS Количество FROM Agents
UNION ALL
SELECT 'Clients', COUNT(*) FROM Clients
UNION ALL
SELECT 'Properties', COUNT(*) FROM Properties
UNION ALL
SELECT 'Viewings', COUNT(*) FROM Viewings
UNION ALL
SELECT 'Contracts', COUNT(*) FROM Contracts;
GO

PRINT '';
PRINT '2. Объекты недвижимости:';
SELECT 
    property_id AS ID,
    address AS Адрес,
    property_type AS Тип,
    area AS Площадь,
    FORMAT(price, 'N0') AS Цена,
    status AS Статус
FROM Properties
ORDER BY property_id;
GO

PRINT '';
PRINT '3. Клиенты:';
SELECT 
    client_id AS ID,
    full_name AS ФИО,
    phone AS Телефон,
    ISNULL(email, 'нет') AS Email,
    client_type AS Тип
FROM Clients
ORDER BY client_id;
GO

PRINT '';
PRINT '4. Агенты:';
SELECT 
    agent_id AS ID,
    full_name AS ФИО,
    phone AS Телефон,
    email AS Email,
    hire_date AS Дата_найма
FROM Agents
ORDER BY agent_id;
GO

PRINT '';
PRINT '5. Сделки:';
SELECT 
    contract_id AS ID_сделки,
    contract_date AS Дата,
    contract_type AS Тип,
    FORMAT(total_amount, 'N0') AS Сумма,
    (SELECT full_name FROM Clients WHERE client_id = c.client_id) AS Клиент,
    (SELECT full_name FROM Agents WHERE agent_id = c.agent_id) AS Агент
FROM Contracts c
ORDER BY contract_date;
GO

-- 6. ПРОСТЫЕ АНАЛИТИЧЕСКИЕ ЗАПРОСЫ
PRINT '===============================================';
PRINT 'АНАЛИТИЧЕСКИЕ ЗАПРОСЫ:';
PRINT '===============================================';
GO

PRINT '1. Общая стоимость проданных объектов:';
SELECT 
    FORMAT(SUM(total_amount), 'N0') AS Общая_стоимость,
    COUNT(*) AS Количество_сделок,
    FORMAT(AVG(total_amount), 'N0') AS Средняя_цена
FROM Contracts 
WHERE contract_type = 'Купля-продажа';
GO

PRINT '';
PRINT '2. Агенты и их сделки:';
SELECT 
    a.full_name AS Агент,
    COUNT(c.contract_id) AS Количество_сделок,
    FORMAT(SUM(CASE WHEN c.contract_type = 'Купля-продажа' THEN c.total_amount ELSE 0 END), 'N0') AS Сумма_продаж,
    FORMAT(SUM(CASE WHEN c.contract_type = 'Аренда' THEN c.total_amount ELSE 0 END), 'N0') AS Сумма_аренды
FROM Agents a
LEFT JOIN Contracts c ON a.agent_id = c.agent_id
GROUP BY a.full_name
ORDER BY Количество_сделок DESC;
GO

PRINT '';
PRINT '3. Клиенты и их активность:';
SELECT 
    c.full_name AS Клиент,
    c.client_type AS Тип,
    COUNT(v.viewing_id) AS Просмотры,
    COUNT(ct.contract_id) AS Сделки,
    FORMAT(SUM(ISNULL(ct.total_amount, 0)), 'N0') AS Общая_сумма
FROM Clients c
LEFT JOIN Viewings v ON c.client_id = v.client_id
LEFT JOIN Contracts ct ON c.client_id = ct.client_id
GROUP BY c.client_id, c.full_name, c.client_type
ORDER BY Сделки DESC, Просмотры DESC;
GO

PRINT '';
PRINT '4. Объекты по статусу:';
SELECT 
    status AS Статус,
    COUNT(*) AS Количество,
    FORMAT(SUM(price), 'N0') AS Общая_стоимость,
    FORMAT(AVG(price), 'N0') AS Средняя_цена
FROM Properties
GROUP BY status
ORDER BY Количество DESC;
GO

PRINT '';
PRINT '5. Сделки по месяцам:';
SELECT 
    YEAR(contract_date) AS Год,
    MONTH(contract_date) AS Месяц,
    contract_type AS Тип_сделки,
    COUNT(*) AS Количество,
    FORMAT(SUM(total_amount), 'N0') AS Сумма
FROM Contracts
GROUP BY YEAR(contract_date), MONTH(contract_date), contract_type
ORDER BY Год DESC, Месяц DESC;
GO

PRINT '===============================================';
PRINT 'БАЗА ДАННЫХ УСПЕШНО СОЗДАНА!';
PRINT '===============================================';
GO

-- 7. ПОЛЕЗНЫЕ ЗАПРОСЫ ДЛЯ РАБОТЫ
PRINT '';
PRINT 'ПОЛЕЗНЫЕ ЗАПРОСЫ:';
PRINT '===============================================';

-- Поиск объектов по цене
PRINT 'Объекты в диапазоне 5-10 млн:';
SELECT 
    address,
    property_type,
    area,
    FORMAT(price, 'N0') AS цена,
    status
FROM Properties
WHERE price BETWEEN 5000000 AND 10000000
ORDER BY price;
GO

-- Активные объекты (в продаже или сдаются)
PRINT '';
PRINT 'Активные объекты:';
SELECT 
    address,
    property_type,
    FORMAT(price, 'N0') AS цена,
    status,
    (SELECT COUNT(*) FROM Viewings WHERE property_id = p.property_id) AS просмотры
FROM Properties p
WHERE status IN ('В продаже', 'Сдается')
ORDER BY просмотры DESC;
GO

-- Клиенты без сделок
PRINT '';
PRINT 'Клиенты без сделок:';
SELECT 
    full_name,
    phone,
    client_type,
    (SELECT COUNT(*) FROM Viewings WHERE client_id = c.client_id) AS просмотры
FROM Clients c
WHERE NOT EXISTS (SELECT 1 FROM Contracts WHERE client_id = c.client_id)
ORDER BY просмотры DESC;
GO

-- Общая статистика агентства
PRINT '';
PRINT 'Общая статистика агентства:';
SELECT 
    (SELECT COUNT(*) FROM Agents) AS всего_агентов,
    (SELECT COUNT(*) FROM Clients) AS всего_клиентов,
    (SELECT COUNT(*) FROM Properties) AS всего_объектов,
    (SELECT COUNT(*) FROM Contracts WHERE contract_type = 'Купля-продажа') AS сделок_продаж,
    (SELECT COUNT(*) FROM Contracts WHERE contract_type = 'Аренда') AS сделок_аренды,
    FORMAT((SELECT SUM(total_amount) FROM Contracts WHERE contract_type = 'Купля-продажа'), 'N0') AS общая_сумма_продаж,
    FORMAT((SELECT SUM(total_amount) FROM Contracts WHERE contract_type = 'Аренда'), 'N0') AS общая_сумма_аренды;
GO