USE RealEstateAgency;
GO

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