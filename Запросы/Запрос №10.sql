USE RealEstateAgency;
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