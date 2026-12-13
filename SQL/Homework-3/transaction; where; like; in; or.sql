/* 1. Şərt: [sales].[customers]
Email ünvanında “yahoo” olan müştərilərin
State sütununu 'XX' olaraq dəyiş.
Əməliyyat transaction daxilində edilməlidir.
Sonda ROLLBACK mümkün olmalıdır */

use BikeStores
go
begin transaction
update sales.customers
set state = 'XX'
where email like '%yahoo%' 
select state as inside_transaction
from sales.customers
where email like '%yahoo%' 
rollback
select state as after_rollback
from sales.customers
where email like '%yahoo%';

/* 2.Aşağıdakı email-lərə sahib olan müştərilərin:
damian.dawson@hotmail.com
luis.tyler@gmail.com
casey.gill@gmail.com

Street sütunu 'Not Available' olaraq dəyişdirilməlidir.
Əməliyyat transaction daxilində aparılmalıdır.
ROLLBACK mümkün olmalıdır. */

begin transaction
update sales.customers
set street = 'Not Available'
where email in
        ('damian.dawson@hotmail.com',
        'luis.tyler@gmail.com',
        'casey.gill@gmail.com')
select street as inside_transaction
from sales.customers
where email in
        ('damian.dawson@hotmail.com',
        'luis.tyler@gmail.com',
        'casey.gill@gmail.com') 
rollback
select street as after_rollback
from sales.customers
where email in
        ('damian.dawson@hotmail.com',
        'luis.tyler@gmail.com', 
        'casey.gill@gmail.com')


/* 3. Aşağıdakı xüsusiyyətlərə malik müştərilər
silinməlidir: [sales].[customers]
Street sütununda 'St.' olanlar
 (məsələn: 7037 Aspen St.)
City sütununda birdən çox söz olanlar
 (məsələn: Palos Verdes Peninsula)
Silmə əməliyyatı transaction daxilində edilməlidir.
ROLLBACK mümkün olmalıdır. */

begin transaction
delete from sales.customers
where lower(street) like '%st.%'
or city like '% %'
select count(*) as inside_transaction
from sales.customers
where lower(street) like '%st.%'
or city like '% %'
rollback
select count(*) as after_rollback
from sales.customers
where lower(street) like '%st.%'
or city like '% %';


/* 5. Şərt: Products cədvəli yarat.
Sual 1: Electronics kateqoriyasında və
qiyməti 600-dən yuxarı olan məhsullar,
ya da stoku 0 və ya 10 olan məhsullar.
Sual 2: Supplier-i 'Furn' ilə başlayan məhsullardan
stok problemi (0 və ya 10) olanlar. */

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(100) NOT NULL,
    Category NVARCHAR(50),
    Price DECIMAL(10,2),
    Stock INT,
    Supplier NVARCHAR(50) DEFAULT 'Unknown');

ALTER TABLE Products
ADD CONSTRAINT CHK_Stock CHECK (Stock >= 0);

INSERT INTO Products (ProductName, Category, Price, Stock, Supplier)
VALUES
('Laptop Pro', 'Electronics', 1200.00, 15, 'TechCorp'),
('Smartphone X', 'Electronics', 800.00, 50, 'MobileInc'),
('Tablet Plus', 'Electronics', 500.00, 0, 'GadgetWorld'),
('Desk Chair', 'Furniture', 150.00, 20, 'FurniCo'),
('Office Desk', 'Furniture', 300.00, 10, 'FurniCo');

--Sorğu 1

select productid, productname
from Products
where (category = 'Electronics' and price > 600)
or stock in (0, 10);

--Sorğu 2

select productid, productname
from products 
where lower(supplier) like 'furn%'
and stock in (0, 10);


/* 6. Şərt: Sales cədvəli yarat
Müştəri sifarişləri arasından seç:
- müştərinin adı "Ali" ilə başlayır
- məhsul kateqoriyası Electronics, Furniture və ya Office Supplies-dir
- müştəri ölkəsi Azerbaijan və ya Turkey-dir
- sifariş məbləği 1000-dən böyükdür */

CREATE TABLE Sales (
    SaleID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName NVARCHAR(100),
    ProductCategory NVARCHAR(50),
    Country NVARCHAR(50),
    OrderAmount DECIMAL(10,2));

INSERT INTO Sales (CustomerName, ProductCategory, Country, OrderAmount)
VALUES
('Ali Mammadov', 'Electronics', 'Azerbaijan', 1500.00),
('Elvin Huseyn', 'Furniture', 'Turkey', 2000.00),
('Leyla Aliyeva', 'Office Supplies', 'Azerbaijan', 1200.00),
('Aliyev Orkhan', 'Electronics', 'Turkey', 900.00),
('Elvin Guliyev', 'Furniture', 'Germany', 2500.00),
('Ali Rzayev', 'Office Supplies', 'Azerbaijan', 1100.00),
('Nigar Hasan', 'Electronics', 'Turkey', 1300.00),
('Elvin Sadiq', 'Electronics', 'Turkey', 500.00);

--Sorğu 1

select * from sales
where customername like 'Ali%'
and productcategory in ('Electronics', 'Furniture', 'Office Supplies')
and country in ('Azerbaijan', 'Turkey')
and orderamount > 1000;