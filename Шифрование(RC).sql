USE RealEstateAgency;
GO

-- 1. СОЗДАНИЕ МАСТЕР-КЛЮЧА
IF NOT EXISTS (SELECT * FROM sys.symmetric_keys WHERE name = '##MS_DatabaseMasterKey##')
BEGIN
    CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'RealEstateMasterKey123!';
    PRINT 'Мастер-ключ создан';
END
ELSE
    PRINT 'Мастер-ключ уже существует';
GO

-- 2. СОЗДАНИЕ СЕРТИФИКАТА
IF NOT EXISTS (SELECT * FROM sys.certificates WHERE name = 'RealEstateCertificate')
BEGIN
    CREATE CERTIFICATE RealEstateCertificate 
    WITH SUBJECT = 'Real Estate Agency Data Encryption';
    PRINT 'Сертификат создан';
END
ELSE
    PRINT 'Сертификат уже существует';
GO

-- 3. СОЗДАНИЕ СИММЕТРИЧНОГО КЛЮЧА
IF NOT EXISTS (SELECT * FROM sys.symmetric_keys WHERE name = 'RealEstateEncryptionKey')
BEGIN
    CREATE SYMMETRIC KEY RealEstateEncryptionKey
    WITH ALGORITHM = AES_256
    ENCRYPTION BY CERTIFICATE RealEstateCertificate;
    PRINT 'Симметричный ключ создан';
END
ELSE
    PRINT 'Симметричный ключ уже существует';
GO

-- 4. ДОБАВЛЕНИЕ ПОЛЕЙ ДЛЯ ШИФРОВАННЫХ ДАННЫХ
-- Добавляем зашифрованное поле для телефона клиентов
IF NOT EXISTS (SELECT * FROM sys.columns 
               WHERE object_id = OBJECT_ID('Clients') AND name = 'EncryptedPhone')
BEGIN
    ALTER TABLE Clients ADD EncryptedPhone VARBINARY(MAX) NULL;
    PRINT 'Добавлено поле EncryptedPhone в таблицу Clients';
END
GO

-- Добавляем зашифрованное поле для email клиентов
IF NOT EXISTS (SELECT * FROM sys.columns 
               WHERE object_id = OBJECT_ID('Clients') AND name = 'EncryptedEmail')
BEGIN
    ALTER TABLE Clients ADD EncryptedEmail VARBINARY(MAX) NULL;
    PRINT 'Добавлено поле EncryptedEmail в таблицу Clients';
END
GO

-- Добавляем зашифрованное поле для сумм в договорах
IF NOT EXISTS (SELECT * FROM sys.columns 
               WHERE object_id = OBJECT_ID('Contracts') AND name = 'EncryptedAmount')
BEGIN
    ALTER TABLE Contracts ADD EncryptedAmount VARBINARY(MAX) NULL;
    PRINT 'Добавлено поле EncryptedAmount в таблицу Contracts';
END
GO

-- 5. СОЗДАНИЕ ВРЕМЕННОЙ ТАБЛИЦЫ ДЛЯ ХРАНЕНИЯ ОРИГИНАЛЬНЫХ ДАННЫХ
IF OBJECT_ID('tempdb..#TempClientData') IS NOT NULL
    DROP TABLE #TempClientData;
GO

IF OBJECT_ID('tempdb..#TempContractData') IS NOT NULL
    DROP TABLE #TempContractData;
GO

-- Сохраняем оригинальные данные клиентов
SELECT 
    client_id,
    phone AS OriginalPhone,
    email AS OriginalEmail
INTO #TempClientData
FROM Clients;
GO

-- Сохраняем оригинальные суммы договоров
SELECT 
    contract_id,
    total_amount AS OriginalAmount
INTO #TempContractData
FROM Contracts;
GO

-- 6. ШИФРОВАНИЕ ДАННЫХ
PRINT 'Начало шифрования данных...';
GO

-- Открываем ключ для шифрования
OPEN SYMMETRIC KEY RealEstateEncryptionKey 
DECRYPTION BY CERTIFICATE RealEstateCertificate;

-- Шифруем телефоны клиентов
UPDATE c
SET EncryptedPhone = ENCRYPTBYKEY(KEY_GUID('RealEstateEncryptionKey'), 
                                  CAST(tcd.OriginalPhone AS VARCHAR(20)))
FROM Clients c
INNER JOIN #TempClientData tcd ON c.client_id = tcd.client_id;
PRINT 'Телефоны клиентов зашифрованы';

-- Шифруем email клиентов
UPDATE c
SET EncryptedEmail = ENCRYPTBYKEY(KEY_GUID('RealEstateEncryptionKey'), 
                                  CAST(tcd.OriginalEmail AS VARCHAR(255)))
FROM Clients c
INNER JOIN #TempClientData tcd ON c.client_id = tcd.client_id;
PRINT 'Email клиентов зашифрованы';

-- Шифруем суммы в договорах
UPDATE ct
SET EncryptedAmount = ENCRYPTBYKEY(KEY_GUID('RealEstateEncryptionKey'), 
                                   CAST(tctd.OriginalAmount AS VARCHAR(50)))
FROM Contracts ct
INNER JOIN #TempContractData tctd ON ct.contract_id = tctd.contract_id;
PRINT 'Суммы договоров зашифрованы';

-- Закрываем ключ
CLOSE SYMMETRIC KEY RealEstateEncryptionKey;
GO

-- 7. ПРОВЕРКА ШИФРОВАНИЯ И ДЕШИФРОВАНИЯ
PRINT '===============================================';
PRINT 'ПРОВЕРКА ШИФРОВАНИЯ ДАННЫХ:';
PRINT '===============================================';
GO

-- Открываем ключ для дешифрования
OPEN SYMMETRIC KEY RealEstateEncryptionKey 
DECRYPTION BY CERTIFICATE RealEstateCertificate;

-- Проверяем дешифрацию данных
SELECT TOP 3
    c.full_name,
    c.phone AS OriginalPhone,
    c.EncryptedPhone,
    CONVERT(VARCHAR(20), 
           DECRYPTBYKEY(c.EncryptedPhone)) AS DecryptedPhone,
    c.email AS OriginalEmail,
    c.EncryptedEmail,
    CONVERT(VARCHAR(255), 
           DECRYPTBYKEY(c.EncryptedEmail)) AS DecryptedEmail
FROM Clients c
WHERE c.EncryptedPhone IS NOT NULL
  AND c.EncryptedEmail IS NOT NULL;
GO

-- Проверяем дешифрацию сумм договоров
SELECT TOP 3
    c.contract_id,
    c.total_amount AS OriginalAmount,
    c.EncryptedAmount,
    CONVERT(VARCHAR(50), 
           DECRYPTBYKEY(c.EncryptedAmount)) AS DecryptedAmount
FROM Contracts c
WHERE c.EncryptedAmount IS NOT NULL;
GO

-- Закрываем ключ
CLOSE SYMMETRIC KEY RealEstateEncryptionKey;
GO

-- 8. СОЗДАНИЕ ПРЕДСТАВЛЕНИЯ ДЛЯ РАБОТЫ С ДЕШИФРОВАННЫМИ ДАННЫМИ
IF OBJECT_ID('vw_DecryptedClients', 'V') IS NOT NULL
    DROP VIEW vw_DecryptedClients;
GO

CREATE VIEW vw_DecryptedClients
AS
SELECT 
    client_id,
    full_name,
    CONVERT(VARCHAR(20), 
           DECRYPTBYKEY(EncryptedPhone)) AS DecryptedPhone,
    CONVERT(VARCHAR(255), 
           DECRYPTBYKEY(EncryptedEmail)) AS DecryptedEmail,
    client_type
FROM Clients
WHERE EncryptedPhone IS NOT NULL 
  AND EncryptedEmail IS NOT NULL;
GO

PRINT 'Создано представление vw_DecryptedClients';
GO

-- 9. СОЗДАНИЕ ХРАНИМОЙ ПРОЦЕДУРЫ ДЛЯ БЕЗОПАСНОГО ДОСТУПА К ДАННЫМ
IF OBJECT_ID('sp_GetClientDecryptedData', 'P') IS NOT NULL
    DROP PROCEDURE sp_GetClientDecryptedData;
GO

CREATE PROCEDURE sp_GetClientDecryptedData
    @ClientId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Открываем ключ
    OPEN SYMMETRIC KEY RealEstateEncryptionKey 
    DECRYPTION BY CERTIFICATE RealEstateCertificate;
    
    IF @ClientId IS NULL
    BEGIN
        -- Получаем всех клиентов
        SELECT 
            client_id,
            full_name,
            CONVERT(VARCHAR(20), 
                   DECRYPTBYKEY(EncryptedPhone)) AS Phone,
            CONVERT(VARCHAR(255), 
                   DECRYPTBYKEY(EncryptedEmail)) AS Email,
            client_type
        FROM Clients
        WHERE EncryptedPhone IS NOT NULL 
          AND EncryptedEmail IS NOT NULL;
    END
    ELSE
    BEGIN
        -- Получаем конкретного клиента
        SELECT 
            client_id,
            full_name,
            CONVERT(VARCHAR(20), 
                   DECRYPTBYKEY(EncryptedPhone)) AS Phone,
            CONVERT(VARCHAR(255), 
                   DECRYPTBYKEY(EncryptedEmail)) AS Email,
            client_type
        FROM Clients
        WHERE client_id = @ClientId
          AND EncryptedPhone IS NOT NULL 
          AND EncryptedEmail IS NOT NULL;
    END
    
    -- Закрываем ключ
    CLOSE SYMMETRIC KEY RealEstateEncryptionKey;
END;
GO

PRINT 'Создана хранимая процедура sp_GetClientDecryptedData';
GO

-- 10. ОЧИСТКА ВРЕМЕННЫХ ДАННЫХ
DROP TABLE #TempClientData;
DROP TABLE #TempContractData;

PRINT '===============================================';
PRINT 'ШИФРОВАНИЕ ДАННЫХ УСПЕШНО ЗАВЕРШЕНО!';
PRINT '===============================================';
GO

-- 11. ИНФОРМАЦИЯ О СОЗДАННЫХ КРИПТОГРАФИЧЕСКИХ ОБЪЕКТАХ (версия 2)
USE RealEstateAgency;
GO

-- Проверка созданных ключей
PRINT '===============================================';
PRINT 'СПИСОК СОЗДАННЫХ КРИПТОГРАФИЧЕСКИХ ОБЪЕКТОВ:';
PRINT '===============================================';

-- Проверяем мастер-ключ
IF EXISTS (SELECT * FROM sys.symmetric_keys WHERE name = '##MS_DatabaseMasterKey##')
    PRINT '✓ Мастер-ключ базы данных создан';
ELSE
    PRINT '✗ Мастер-ключ базы данных НЕ создан';

-- Проверяем сертификат
IF EXISTS (SELECT * FROM sys.certificates WHERE name = 'RealEstateCertificate')
    PRINT '✓ Сертификат RealEstateCertificate создан';
ELSE
    PRINT '✗ Сертификат RealEstateCertificate НЕ создан';

-- Проверяем симметричный ключ
IF EXISTS (SELECT * FROM sys.symmetric_keys WHERE name = 'RealEstateEncryptionKey')
    PRINT '✓ Симметричный ключ RealEstateEncryptionKey создан';
ELSE
    PRINT '✗ Симметричный ключ RealEstateEncryptionKey НЕ создан';
GO

-- Или простой запрос с правильными именами столбцов
SELECT 
    sk.name AS KeyName,
    'Symmetric Key' AS KeyType
FROM sys.symmetric_keys sk
WHERE sk.name LIKE '%RealEstate%' OR sk.name = '##MS_DatabaseMasterKey##'
UNION ALL
SELECT 
    c.name AS KeyName,
    'Certificate' AS KeyType
FROM sys.certificates c
WHERE c.name LIKE '%RealEstate%';
GO