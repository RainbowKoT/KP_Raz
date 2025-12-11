USE RealEstateAgency;
GO

-- 8. Выдать справку о заданном объекте недвижимости 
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