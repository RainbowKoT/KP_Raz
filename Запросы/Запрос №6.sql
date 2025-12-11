USE RealEstateAgency;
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