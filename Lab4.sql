USE PawnshopDB;

-- Потрібно додати дату видачі паспорту
ALTER TABLE Client ADD COLUMN PassportIssueDate DATE;

-- Тестові дати видачі паспорта
UPDATE Client 
SET PassportIssueDate = 
  CASE ClientID
    WHEN 1 THEN '2010-05-15'
    WHEN 2 THEN '2012-03-28'
    WHEN 3 THEN '2015-09-10'
    WHEN 4 THEN '2018-11-01'
  END;

-- 9) Вивести інформацію про клієнтів, прізвище та ім’я яких починаються із вказаних букв,
-- дата видачі паспорту знаходиться у вказаному діапазоні, а номер паспорту не починається із чисел,
-- які знаходяться у вказаному переліку (декілька трицифрових чисел).
SELECT 
    LastName, FirstName, PassportNumber, PassportIssueDate, BirthDate
FROM Client
WHERE 
    (LastName LIKE 'П%' OR FirstName LIKE 'І%')
    AND PassportIssueDate BETWEEN '2010-01-01' AND '2020-12-31'
    AND LEFT(PassportNumber, 3) NOT IN ('123', '456');

-- 10) Вивести інформацію про клієнта та опис товару, отримані комісійні за який
-- та вартість знаходяться серед вказаних наборів значень, а дата повернення знаходиться у вказаному діапазоні.
SELECT 
    c.LastName, c.FirstName, 
    i.Name AS ItemName, i.Description, 
    con.Commission, i.EstimatedValue, con.ReturnDate
FROM Contract con
JOIN Client c ON con.ClientID = c.ClientID
JOIN Item i ON con.ItemID = i.ItemID
WHERE 
    con.Commission IN (200, 400, 600)
    AND i.EstimatedValue IN (5000, 10000, 15000)
    AND con.ReturnDate BETWEEN '2025-05-01' AND '2025-08-01';

-- 11) Вивести інформацію про товари, додавши обчислюваний стовпець "Статус ціни", що приймає значення:
-- "Підвищена ціна", якщо поточна ціна більша за оціночну;
-- "Знижена ціна", якщо поточна ціна менша за оціночну;
-- "Без змін", якщо поточна ціна дорівнює оціночній. 
SELECT 
    i.ItemID,
    i.Name,
    i.EstimatedValue,
    p.PriceValue AS CurrentPrice,
    CASE
        WHEN p.PriceValue > i.EstimatedValue THEN 'Підвищена ціна'
        WHEN p.PriceValue < i.EstimatedValue THEN 'Знижена ціна'
        ELSE 'Без змін'
    END AS PriceStatus
FROM Item i
JOIN ItemPrice p ON i.ItemID = p.ItemID
WHERE p.PriceDate = (
    SELECT MAX(p2.PriceDate) 
    FROM ItemPrice p2 
    WHERE p2.ItemID = i.ItemID
);
