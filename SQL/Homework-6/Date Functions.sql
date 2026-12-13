CREATE DATABASE Homework6DB;
GO
USE Homework6DB;
GO
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    FullName VARCHAR(100),
    RegistrationDate DATE,
    LastLoginDate DATE);
GO

INSERT INTO Customers (CustomerID, FullName, RegistrationDate, LastLoginDate) VALUES
(1, 'Ali Mammadov', '2024-01-15', '2025-02-20'),
(2, 'Leyla Qasimli', '2024-06-01', '2024-11-01'),
(3, 'Rasim Kerimov', '2025-01-20', '2025-02-23'),
(4, 'Nigar Huseynova', '2024-12-05', '2024-12-25'),
(5, 'Elvin Abdullayev', '2025-02-10', '2025-02-27'),
(6, 'Sevda Memmedova', '2024-09-15', '2024-12-20'),
(7, 'Turan Aliyev', '2025-02-01', '2025-02-21');
GO

/* 1. Qeydiyyatdan bu günə qədər neçə gün keçdiyini hesablayın. */

select *, datediff(day, registrationdate,getdate())
from customers;

/* 2. 90 gündən çox aktiv olmayan müştəriləri tapın. */

select * from customers
where datediff(day, lastlogindate, getdate()) >90;

/* 3. Son 7 gün ərzində login olanları çıxarın. */

select * from customers
where datediff(day, lastlogindate, getdate()) <=7;

/* 4. Qeydiyyatın hansı rübdə (quarter) olduğunu göstərin. */

select *, datepart(quarter, registrationdate) 
from customers;
----------------------------------------------------------------------------------------

USE Homework6DB;
GO
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    FullName VARCHAR(100),
    Department VARCHAR(50),
    Salary DECIMAL(10,2)
);
GO
INSERT INTO Employees (EmployeeID, FullName, Department, Salary) VALUES
(1, 'Ali Mammadov', 'IT', 5000),
(2, 'Leyla Qasimli', 'IT', 7000),
(3, 'Rasim Kerimov', 'HR', 4000),
(4, 'Nigar Huseynova', 'HR', 4500),
(5, 'Elvin Abdullayev', 'IT', 7000),
(6, 'Sevda Memmedova', 'Finance', 6000),
(7, 'Turan Aliyev', 'Finance', 6000),
(8, 'Kamran Ismayilov', 'Finance', 5500),
(9, 'Aysel Mehdiyeva', 'HR', 4500),
(10, 'Orxan Huseynli', 'IT', 5000);
GO


/* 1. Bütün işçiləri maaşa görə azalan sırala və sıra nömrəsi ver (ROW_NUMBER()).*/

select *, row_number() over(order by salary desc) as RowNum
from employees;

/* 2. Maaşa görə rank ver (RANK()). */

select *, rank() over(order by salary desc) as RankSalary
from employees;

/* 3. Eyni maaşlarda boşluq olmasın (DENSE_RANK()). */

select *, dense_rank() over(order by salary desc) as DenseRankSalary
from employees;

/* 4. Hər department daxilində ayrıca maaş reytinqi çıxarın (PARTITION BY). */

select *, rank() over(partition by department order by salary desc)
from employees;

/* 5. Hər department-də ən yüksək maaş alan işçini tapın. */

with Siralama as
            (select *,
            rank() over(partition by department order by salary desc) as ranksalary
            from employees)
select * from siralama
where ranksalary = 1;
----------------------------------------------------------------------------------------


USE Homework6DB;
GO
CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    SalesPerson VARCHAR(100),
    SaleDate DATE,
    Amount DECIMAL(10,2),
    Region VARCHAR(50));
GO
INSERT INTO Sales (SaleID, SalesPerson, SaleDate, Amount, Region) VALUES
(1, 'Ali Mammadov', '2025-01-05', 1500, 'Baku'),
(2, 'Leyla Qasimli', '2025-01-12', 2000, 'Baku'),
(3, 'Rasim Kerimov', '2025-02-03', 3000, 'Ganja'),
(4, 'Nigar Huseynova', '2025-02-15', 2500, 'Baku'),
(5, 'Elvin Abdullayev', '2025-03-01', 4000, 'Ganja'),
(6, 'Sevda Memmedova', '2025-03-18', 3500, 'Baku'),
(7, 'Turan Aliyev', '2025-04-05', 5000, 'Baku'),
(8, 'Kamran Ismayilov', '2025-04-22', 4500, 'Ganja'),
(9, 'Aysel Mehdiyeva', '2024-12-25', 3000, 'Baku'),  -- 2024-cü il, çıxarılacaq
(10, 'Orxan Huseynli', '2025-02-28', 1500, 'Ganja');
GO

select * from sales

/* 1. Yalnız 2025-ci ilə aid satışları çıxar. */

select * from sales
where year(saledate) = 2025;

/* 2. Hər ay üzrə ümumi satış məbləğini hesabla. */

select
    year(saledate) as Il,
    month(saledate) as Ay,
    sum(amount) as TotalAmount
from sales
group by
    year(saledate),
    month(saledate);

/* 3. Ayları ümumi məbləğə görə rank et. */

select
    year(saledate) as Il,
    month(saledate) as Ay,
    sum(amount) as TotalAmount,
    rank() over(order by sum(amount) desc) as MonthRank
from sales
group by
    year(saledate),
    month(saledate);

/* 4. Ən yüksək satış olan ayı tap. */

select
    top 1
        year(saledate) as Il,
        month(saledate) as Ay,
        sum(amount) as TotalAmount
from sales
group by
    year(saledate),
    month(saledate)
order by sum(amount) desc;

