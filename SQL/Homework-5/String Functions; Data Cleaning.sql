USE RetailSalesTrainingDB;
GO
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    FullName VARCHAR(100),
    Phone VARCHAR(20),
    Email VARCHAR(100)
);
INSERT INTO Customers (CustomerID, FullName, Phone, Email) VALUES
(1, '   ali mammadov   ', '0551234567', 'ali.mammadov@gmail.com'),
 
(2, 'LEYLA QASIMLI', '+994551112233', 'leyla.qasimli@yahoo.com'),
 
(3, '  rAsIm  kerimov', '994551234567', 'rasim.kerimovmail.com'),  -- səhv email ( @ yoxdur )
 
(4, 'nigar HUSEYNOVA   ', '0557654321', '  nigar.huseynova@mail.ru'),
 
(5, '   ELVIN   ABDULLAYEV', '+994507654321', 'elvin.abdullayev@company.az'),
 
(6, 'turan', '501234567', 'turan@gmail.com'), -- səhv telefon formatı
 
(7, '   sevda  memmedova  ', '994507778899', NULL),
 
(8, 'KAMRAN ISMAYILOV', '0550001122', 'kamran.ismayilov@outlook.com');
 GO


/* 1. Ad və soyadı təmizləyin (sağ-sol boşluqları silin). */


select trim(fullname) as CleanName
from customers;

/* 2. Ad və soyadın ilk hərfini böyük edin, qalanlarını kiçik edin. */

with t as (
    select CustomerID, trim(FullName) as nm
    from dbo.Customers),
s as (
    select CustomerID, nm, charindex(' ', nm) as pos
    from t),
p as (
    select CustomerID,
           case when pos = 0 then nm else left(nm, pos - 1) end as fn,
           case when pos = 0 then '' else trim(substring(nm, pos + 1, len(nm))) end as ln
    from s)
select CustomerID,
       upper(left(fn, 1)) + lower(substring(fn, 2, len(fn)))
       + case when ln = '' then ''
              else ' ' + upper(left(ln, 1)) + lower(substring(ln, 2, len(ln)))
         end as FullNameClean
from p;

/* 3.Bütün telefon nömrələrini vahid formata salın: +994XXXXXXXXX */

select CustomerID, Phone,
       case
           when LEFT(Phone, 4) = '+994' then phone
           when left(phone,3) = '994' then '+' + phone
           when left(phone,1) = '0' then '+994' + substring(phone, 2, len(phone))
           else '+994'+ phone
       end as CleanPhone
from customers;

/* 4.Email domain hissəsini ayrıca sütun kimi çıxarın. */

select CustomerID, Email,
       substring(Email, charindex('@', Email) + 1, len(Email)) as Domain
from customers;

/* 5. Email-də "@" olmayan səhv dataları tapın. */

select * from customers where email not like '%@%';


USE RetailSalesTrainingDB;
GO
CREATE TABLE Cards (
    CardID INT PRIMARY KEY,
    CardNumber VARCHAR(25),
    CustomerName VARCHAR(100));
INSERT INTO Cards (CardID, CardNumber, CustomerName) VALUES
(1, '5478123456789123', 'Ali Mammadov'),
(2, '547812345678912', 'Leyla Qasimli'),
(3, '54781234567891234', 'Rasim Kerimov'),
(4, '54781234A6789123', 'Nigar Huseynova'),
(5, '5478-1234-5678-9123', 'Elvin Abdullayev'),
(6, '5478 1234 5678 9123', 'Sevda Memmedova'),
(7, NULL, 'Turan Aliyev'),
(8, 'ABCDEF1234567890', 'Kamran Ismayilov');
GO

select * from cards

/* 1. Kart nömrəsinin yalnız son 4 rəqəmi görünsün:

************9123 */

select cardid, cardnumber, '************' + right(cardnumber,4) as MaskedCardNumber
from cards;

/* 2. Kart nömrəsinin uzunluğu 16 deyilsə, səhv kimi işarələyin. */

select *,
    case
        when len(cardnumber) != 16 or cardnumber is null then 'Sehv'
    else 'Duzgun'
    end Status
from cards;

/* 3.Kart nömrəsində yalnız rəqəm olub-olmadığını yoxlayın (PATINDEX istifadə edin). */

select *,
       case
           when cardnumber is null then 'Bos'
           when patindex('%[^0-9]%', cardnumber) = 0 then 'Digit'
        else 'Qarisiq'
       end as OnlyDigits
from Cards;