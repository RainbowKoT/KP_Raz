USE RealEstateAgency;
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