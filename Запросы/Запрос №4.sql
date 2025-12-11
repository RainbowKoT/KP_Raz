USE RealEstateAgency;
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