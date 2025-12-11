USE RealEstateAgency;
GO

-- ============================================
-- ЗАПРОСЫ ДЛЯ ПРОЕКТА
-- ============================================

-- 1. Сформировать список всех объектов недвижимости
SELECT 
    p.property_id AS 'ID_объекта',
    p.address AS 'Адрес',
    p.property_type AS 'Тип_недвижимости',
    p.area AS 'Площадь_м2',
    FORMAT(p.price, 'N0') AS 'Цена',
    p.status AS 'Статус',
    COUNT(v.viewing_id) AS 'Количество_просмотров',
    COUNT(c.contract_id) AS 'Количество_сделок'
FROM Properties p
LEFT JOIN Viewings v ON p.property_id = v.property_id
LEFT JOIN Contracts c ON p.property_id = c.property_id
GROUP BY p.property_id, p.address, p.property_type, p.area, p.price, p.status
ORDER BY p.property_id;
GO

-- 2. Рассчитать стоимость проданных объектов недвижимости
SELECT 
    FORMAT(SUM(c.total_amount), 'N0') AS 'Общая_стоимость_проданных_объектов',
    COUNT(c.contract_id) AS 'Количество_сделок',
    FORMAT(AVG(c.total_amount), 'N0') AS 'Средняя_стоимость_сделки'
FROM Contracts c
WHERE c.contract_type = 'Купля-продажа';
GO

-- 3. Рассчитать стоимость риелторских услуг по проданным объектам недвижимости
SELECT 
    FORMAT(SUM(c.total_amount), 'N0') AS 'Общая_сумма_продаж',
    FORMAT(SUM(c.total_amount) * 0.03, 'N0') AS 'Комиссия_агентства_3%',
    FORMAT(AVG(c.total_amount) * 0.03, 'N0') AS 'Средняя_комиссия_за_сделку',
    COUNT(c.contract_id) AS 'Количество_сделок'
FROM Contracts c
WHERE c.contract_type = 'Купля-продажа';
GO

-- 4. Выдать список всех покупателей, с персональными данными
SELECT 
    c.client_id AS 'ID_клиента',
    c.full_name AS 'ФИО',
    c.phone AS 'Телефон',
    c.email AS 'Email',
    c.client_type AS 'Тип_клиента',
    COUNT(v.viewing_id) AS 'Количество_просмотров',
    COUNT(ct.contract_id) AS 'Количество_сделок',
    FORMAT(SUM(ISNULL(ct.total_amount, 0)), 'N0') AS 'Общая_сумма_сделок'
FROM Clients c
LEFT JOIN Viewings v ON c.client_id = v.client_id
LEFT JOIN Contracts ct ON c.client_id = ct.client_id
WHERE c.client_type IN ('Покупатель', 'Арендатор')
GROUP BY c.client_id, c.full_name, c.phone, c.email, c.client_type
ORDER BY c.full_name;
GO

-- 5. Выдать список всех продавцов, с персональными данными
SELECT 
    c.client_id AS 'ID_клиента',
    c.full_name AS 'ФИО',
    c.phone AS 'Телефон',
    c.email AS 'Email',
    c.client_type AS 'Тип_клиента',
    COUNT(DISTINCT p.property_id) AS 'Количество_объектов',
    STUFF((
        SELECT DISTINCT ', ' + p2.property_type
        FROM Contracts ct2 
        LEFT JOIN Properties p2 ON ct2.property_id = p2.property_id
        WHERE ct2.client_id = c.client_id
        FOR XML PATH('')
    ), 1, 2, '') AS 'Типы_объектов'
FROM Clients c
LEFT JOIN Contracts ct ON c.client_id = ct.client_id
LEFT JOIN Properties p ON ct.property_id = p.property_id
WHERE c.client_type IN ('Продавец', 'Арендодатель')
GROUP BY c.client_id, c.full_name, c.phone, c.email, c.client_type
ORDER BY c.full_name;
GO

-- 6. Выдать справку о заданном покупателе 
DECLARE @BuyerId INT = 1;

SELECT 'ИНФОРМАЦИЯ О ПОКУПАТЕЛЕ' AS [Раздел], '' AS [Данные]
UNION ALL
SELECT 'ФИО', c.full_name FROM Clients c WHERE c.client_id = @BuyerId
UNION ALL
SELECT 'Телефон', c.phone FROM Clients c WHERE c.client_id = @BuyerId
UNION ALL
SELECT 'Email', ISNULL(c.email, 'Не указан') FROM Clients c WHERE c.client_id = @BuyerId
UNION ALL
SELECT 'Тип клиента', c.client_type FROM Clients c WHERE c.client_id = @BuyerId
UNION ALL
SELECT 'ПРОСМОТРЫ ОБЪЕКТОВ', CONVERT(VARCHAR(50), COUNT(v.viewing_id)) FROM Viewings v WHERE v.client_id = @BuyerId
UNION ALL
SELECT 'СОВЕРШЕННЫЕ СДЕЛКИ', CONVERT(VARCHAR(50), COUNT(ct.contract_id)) FROM Contracts ct WHERE ct.client_id = @BuyerId
UNION ALL
SELECT 'ОБЩАЯ СУММА ПОКУПОК', FORMAT(SUM(ISNULL(ct.total_amount, 0)), 'N0') FROM Contracts ct WHERE ct.client_id = @BuyerId AND ct.contract_type = 'Купля-продажа';
GO

-- 7. Выдать справку о заданном продавце (исправленный UNION)
DECLARE @SellerId INT = 2;

SELECT 'ИНФОРМАЦИЯ О ПРОДАВЦЕ' AS [Раздел], '' AS [Данные]
UNION ALL
SELECT 'ФИО', c.full_name FROM Clients c WHERE c.client_id = @SellerId
UNION ALL
SELECT 'Телефон', c.phone FROM Clients c WHERE c.client_id = @SellerId
UNION ALL
SELECT 'Email', ISNULL(c.email, 'Не указан') FROM Clients c WHERE c.client_id = @SellerId
UNION ALL
SELECT 'Тип клиента', c.client_type FROM Clients c WHERE c.client_id = @SellerId
UNION ALL
SELECT 'ПРОДАННЫЕ ОБЪЕКТЫ', CONVERT(VARCHAR(50), COUNT(DISTINCT ct.property_id)) 
FROM Contracts ct 
JOIN Properties p ON ct.property_id = p.property_id
WHERE ct.client_id = @SellerId AND ct.contract_type = 'Купля-продажа'
UNION ALL
SELECT 'ОБЩАЯ СУММА ПРОДАЖ', FORMAT(SUM(ISNULL(ct.total_amount, 0)), 'N0') 
FROM Contracts ct WHERE ct.client_id = @SellerId AND ct.contract_type = 'Купля-продажа';
GO

-- 8. Выдать справку о заданном объекте недвижимости (исправленный, без ORDER BY в UNION)
DECLARE @PropertyId INT = 1;

-- Создаем временную таблицу для сортировки
CREATE TABLE #PropertyInfo (
    SortOrder INT,
    Section NVARCHAR(100),
    Data NVARCHAR(MAX)
);

INSERT INTO #PropertyInfo (SortOrder, Section, Data)
SELECT 1, 'ИНФОРМАЦИЯ ОБ ОБЪЕКТЕ НЕДВИЖИМОСТИ', ''
UNION ALL
SELECT 2, 'Адрес', p.address FROM Properties p WHERE p.property_id = @PropertyId
UNION ALL
SELECT 3, 'Тип недвижимости', p.property_type FROM Properties p WHERE p.property_id = @PropertyId
UNION ALL
SELECT 4, 'Площадь (м²)', CONVERT(NVARCHAR(50), p.area) FROM Properties p WHERE p.property_id = @PropertyId
UNION ALL
SELECT 5, 'Цена', FORMAT(p.price, 'N0') FROM Properties p WHERE p.property_id = @PropertyId
UNION ALL
SELECT 6, 'Статус', p.status FROM Properties p WHERE p.property_id = @PropertyId
UNION ALL
SELECT 7, 'КОЛИЧЕСТВО ПРОСМОТРОВ', CONVERT(NVARCHAR(50), COUNT(v.viewing_id)) FROM Viewings v WHERE v.property_id = @PropertyId
UNION ALL
SELECT 8, 'ИСТОРИЯ СДЕЛОК', CONVERT(NVARCHAR(50), COUNT(c.contract_id)) FROM Contracts c WHERE c.property_id = @PropertyId
UNION ALL
SELECT 9, 'ПОСЛЕДНЯЯ СДЕЛКА', 
    CASE 
        WHEN MAX(c.contract_date) IS NOT NULL 
        THEN CONVERT(NVARCHAR(50), MAX(c.contract_date), 104)
        ELSE 'Нет сделок'
    END
FROM Contracts c WHERE c.property_id = @PropertyId
UNION ALL
SELECT 10, 'ОТВЕТСТВЕННЫЙ АГЕНТ', 
    ISNULL((
        SELECT TOP 1 a.full_name 
        FROM Contracts c 
        JOIN Agents a ON c.agent_id = a.agent_id
        WHERE c.property_id = @PropertyId
        ORDER BY c.contract_date DESC
    ), 'Не назначен')
FROM Properties p WHERE p.property_id = @PropertyId;

SELECT Section AS [Раздел], Data AS [Данные] 
FROM #PropertyInfo 
ORDER BY SortOrder;

DROP TABLE #PropertyInfo;
GO

-- 9. Сформировать список объектов, проданных за заданный период времени
DECLARE @StartDate DATE = '2024-01-01';
DECLARE @EndDate DATE = '2024-12-31';

SELECT 
    p.property_id AS 'ID_объекта',
    p.address AS 'Адрес',
    p.property_type AS 'Тип_недвижимости',
    p.area AS 'Площадь_м2',
    FORMAT(p.price, 'N0') AS 'Начальная_цена',
    c.contract_date AS 'Дата_сделки',
    FORMAT(c.total_amount, 'N0') AS 'Сумма_сделки',
    cl.full_name AS 'Покупатель',
    a.full_name AS 'Агент'
FROM Contracts c
JOIN Properties p ON c.property_id = p.property_id
JOIN Clients cl ON c.client_id = cl.client_id
JOIN Agents a ON c.agent_id = a.agent_id
WHERE c.contract_type = 'Купля-продажа'
    AND c.contract_date BETWEEN @StartDate AND @EndDate
    AND p.status = 'Продан'
ORDER BY c.contract_date DESC, c.total_amount DESC;
GO

-- 10. Сформировать список объектов, не проданных в течение 6 месяцев 
SELECT 
    p.property_id AS 'ID_объекта',
    p.address AS 'Адрес',
    p.property_type AS 'Тип_недвижимости',
    p.area AS 'Площадь_м2',
    FORMAT(p.price, 'N0') AS 'Цена',
    p.status AS 'Статус',
    ISNULL(CONVERT(VARCHAR(50), MAX(v.viewing_date), 104), 'Нет просмотров') AS 'Последний_просмотр',
    COUNT(v.viewing_id) AS 'Количество_просмотров',
    DATEDIFF(DAY, 
        ISNULL(MAX(v.viewing_date), DATEADD(MONTH, -6, GETDATE())), 
        GETDATE()
    ) AS 'Дней_без_продажи',
    CASE 
        WHEN COUNT(v.viewing_id) = 0 THEN 'Нет интереса'
        WHEN COUNT(v.viewing_id) > 3 THEN 'Много просмотров, но нет продажи'
        ELSE 'Недостаточно просмотров'
    END AS 'Анализ_ситуации'
FROM Properties p
LEFT JOIN Viewings v ON p.property_id = v.property_id
WHERE p.status IN ('В продаже', 'Сдается')
    AND NOT EXISTS (
        SELECT 1 
        FROM Contracts c 
        WHERE c.property_id = p.property_id 
            AND c.contract_date >= DATEADD(MONTH, -6, GETDATE())
    )
GROUP BY p.property_id, p.address, p.property_type, p.area, p.price, p.status
HAVING DATEDIFF(DAY, 
        ISNULL(MAX(v.viewing_date), DATEADD(MONTH, -6, GETDATE())), 
        GETDATE()
    ) >= 180
    OR MAX(v.viewing_date) IS NULL
ORDER BY DATEDIFF(DAY, 
        ISNULL(MAX(v.viewing_date), DATEADD(MONTH, -6, GETDATE())), 
        GETDATE()
    ) DESC;
GO