USE RealEstateAgency;
GO

-- 7. Выдать справку о заданном продавце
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
