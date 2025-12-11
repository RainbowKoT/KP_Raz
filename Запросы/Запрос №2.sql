USE RealEstateAgency;
GO

-- 2. Рассчитать стоимость проданных объектов недвижимости
SELECT 
    FORMAT(SUM(c.total_amount), 'N0') AS 'Общая_стоимость_проданных_объектов',
    COUNT(c.contract_id) AS 'Количество_сделок',
    FORMAT(AVG(c.total_amount), 'N0') AS 'Средняя_стоимость_сделки'
FROM Contracts c
WHERE c.contract_type = 'Купля-продажа';
GO