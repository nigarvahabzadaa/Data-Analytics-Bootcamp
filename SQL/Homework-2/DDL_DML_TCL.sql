--DDL

/* 1. Yeni cədvəl yarat – BikeStores databazasında
sales.payments adlı cədvəl yarat:
payment_id (PK, identity)
order_id (FK → sales.orders)
payment_date (DATE, NOT NULL)
amount (DECIMAL(10,2), NOT NULL)
payment_method (VARCHAR(50)) */

use bikestores
go
create table sales.payments
(payment_id int identity(1,1) Primary key,
order_id int not null foreign key references sales.orders (order_id),
payment_date date not null,
amount decimal(10,2) not null,
payment_method varchar(50));


/* 2. Mövcud cədvələ sütun əlavə et
sales.customers cədvəlinə əlavə et:
date_of_birth DATE
created_at DATETIME DEFAULT GETDATE() */

alter table sales.customers
add date_of_birth date,
created_at datetime default getdate();


/* 3. production.products cədvəlində:
list_price sütununu DECIMAL(12,2) et. */

alter table production.products
alter column list_price decimal(12,2);


/* 4. Yeni Schemaya köçür
hr adlı schema yarat.
sales.staffs cədvəlini hr schema-ya köçür. */

create schema hr
go
alter schema hr transfer sales.staffs;


/* 5. Data type dəyişdir
sales.customers cədvəlində:
zip_code sütununu VARCHAR(10) et. */

alter table sales.customers
alter column zip_code varchar(10);


/* 6. Yeni cədvəl yarat
hr.departments adlı cədvəl yarat:
department_id INT IDENTITY(1,1) PRIMARY KEY
department_name VARCHAR(100)
created_date DATETIME */

create table hr.departments
(department_id int identity(1,1) primary key,
department_name varchar(100),
created_date datetime);


/* 7. Cədvəl sil
hr.departments cədvəlini sil. */

drop table hr.departments;


/* 8. Sütun sil
sales.customers cədvəlindən date_of_birth sütununu sil. */

alter table sales.customers
drop column date_of_birth;


--DML

/* 1. Yeni müştəri əlavə et
New York-da yaşayan test müştəri əlavə et. */

insert into
    sales.customers
        (first_name,
        last_name,
        phone,
        email,
        street,
        city,
        state,
        zip_code)
values
    ('Mike',
    'Parker',
    '(212) 555-0147',
    'parkermike@hotmail.com',
    '120 West 29th Street',
    'New York',
    'NY',
    '10001');


/* 2. Update
production.products
Model_year = 2016 olan bütün məhsulların
qiymətini 10% artır. */

update production.products
set list_price = list_price * 1.1
where model_year = 2016;


/* 3. Update
production.products
Bütün Electra brendli məhsulların qiymətini 5% artır. */

update production.products
set list_price = list_price * 1.05
where
    brand_id =
        (select brand_id
        from production.brands
        where lower(brand_name) = 'electra');


/* 4. Cədvəl təmizlə
production.stocks cədvəlindəki bütün məlumatları sil. */

truncate table production.stocks;


/* 5. Delete
Electra brendinin 2016 model məhsullarını sil. */

delete from production.products
where
    model_year = 2016 and
    brand_id =
        (select brand_id
        from production.brands
        where lower(brand_name) = 'electra');


/* 6. Insert
production.categories cədvəlinə əlavə et:
"Hybrid Bikes"
"Touring Bikes" */

insert into production.categories
    (category_name)
values
    ('Hybrid Bikes'),
    ('Touring Bikes');


/* 7. Update
sales.customers
State = 'NY' olan müştərilərin city dəyərini 'New York City' et. */

update sales.customers
set city = 'New York City'
where state = 'NY';


/* 8. Delete
City = 'Baku' olan bütün store-ları sil. */

delete from sales.stores
where city = 'Baku';


/* 9. Insert
sales.stores cədvəlinə 2 yeni store əlavə et (eyni query-də). */

insert into sales.stores
    (store_name,
    phone,
    email,
    street,
    city,
    state,
    zip_code)
values 
    ('Baku Central Bikes',
    '(012) 555-0101',
    'baku.central@bikestores.com',
    '45 Nizami Street',
    'Baku',
    'BK',
    '10002'),
    ('Sahil Bike Shop',
    '(012) 555-0102',
    'sahil@bikestores.com',
    '12 Neftchilar Avenue',
    'Baku',
    'BK',
    '10003');


--TCL

/* 1. Transaction yaz
sales.stores cədvəlinə bir store əlavə et və COMMIT et. */

begin transaction
insert into sales.stores
    (store_name,
    phone,
    email,
    street,
    city,
    state,
    zip_code)
values
    ('Sheki Bike Center',
    '(024) 555-0103',
    'sheki@bikestores.com',
    '8 Mirze Fatali Street',
    'Sheki',
    'SH',
    '10004')
commit;


/* 2. Transaction
production.products cədvəlində bir neçə məhsulun qiymətini dəyiş və COMMIT et. */

begin transaction
update production.products
set list_price = list_price + 50
where category_id = 5
commit;


/* 3. TCL ilə test
DELETE əməliyyatını transaction içində et.
 ROLLBACK edərək silinməməsini yoxla. */

select count(*) as before_delete
from production.categories
begin transaction
delete from production.categories
where category_name = 'Touring Bikes'
select count(*) as inside_transaction
from production.categories
rollback
select count(*) as after_rollback
from production.categories;


/* 4. Transaction
Yeni category əlavə et.
Yeni product əlavə et.
COMMIT et. */

begin transaction
insert into production.categories (category_name)
values ('Sun Bikes')
insert into production.products
    (product_name,
    brand_id,
    category_id,
    model_year,
    list_price)
values
    ('Sun X 2026',
    (select brand_id
    from production.brands
    where lower(brand_name) = 'sun bicycles'),
    (select category_id
    from production.categories
    where category_name = 'Sun Bikes'),
    2026,
    899.99)
commit;



/* 5. Transaction
Bir neçə UPDATE əməliyyatı et.
ROLLBACK et. */

select sum(list_price) as before_update
from production.products
begin transaction
update production.products
set list_price = list_price * 3
where category_id = 3
update production.products
set list_price = list_price - 100
where model_year = 2017
select sum(list_price) as inside_transaction
from production.products
rollback
select sum(list_price) as after_rollback
from production.products;