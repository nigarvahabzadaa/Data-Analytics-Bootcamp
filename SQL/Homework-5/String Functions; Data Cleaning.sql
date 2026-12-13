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