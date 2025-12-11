USE RealEstateAgency;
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