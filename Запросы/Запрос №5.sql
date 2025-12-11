USE RealEstateAgency;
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