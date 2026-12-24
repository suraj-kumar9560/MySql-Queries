use ecommerce_db;

create Table customers(
    customer_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,

    first_name VARCHAR(50) NOT NULL,

    last_name VARCHAR(50),
    email VARCHAR(255) NOT NULL UNIQUE,

    phone VARCHAR(20) UNIQUE,

    password_hash VARCHAR(255) NOT NULL,

    date_of_birth DATE,

    gender ENUM('MALE', 'FEMALE', 'OTHER','PREFER_NOT_TO_SAY'),

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_customer_first_name CHECK(CHAR_LENGTH(TRIM(first_name))>0),

    CONSTRAINT chk_customer_active CHECK(is_active IN(0,1))

)Engine=InnoDB;

show tables;

-- Insert the first 10 customer records

insert into customers(
    first_name,
    last_name,
    email,
    phone,
    password_hash,
    date_of_birth,
    gender
)
values
('Rahul','Sharma',
 'rahulsharma@gmail.com',
 '9876543210',
'Demo_not_a_real_password',
'2001-05-12',
'MALE')
,
(
    'Priya', 'Singh',
    'priya@example.com',
    '+919000000002',
    'DEMO_NOT_A_REAL_HASH',
    '2002-08-21', 'FEMALE'
),
(
    'Aman', 'Verma',
    'aman@example.com',
    NULL,
    'DEMO_NOT_A_REAL_HASH',
    '2000-11-15', 'MALE'
),
(
    'Neha', 'Gupta',
    'neha@example.com',
    '+919000000004',
    'DEMO_NOT_A_REAL_HASH',
    '2003-02-18', 'FEMALE'
),
(
    'Rohit', 'Yadav',
    'rohit@example.com',
    '+919000000005',
    'DEMO_NOT_A_REAL_HASH',
    '1999-09-25', 'MALE'
),
(
    'Anjali', 'Patel',
    'anjali@example.com',
    NULL,
    'DEMO_NOT_A_REAL_HASH',
    '2002-12-10', 'FEMALE'
),
(
    'Vikas', 'Kumar',
    'vikas@example.com',
    '+919000000007',
    'DEMO_NOT_A_REAL_HASH',
    NULL, 'MALE'
),
(
    'Sneha', 'Jain',
    'sneha@example.com',
    '+919000000008',
    'DEMO_NOT_A_REAL_HASH',
    '2001-07-14', 'FEMALE'
),
(
    'Rahul', 'Verma',
    'rahul.verma@example.com',
    NULL,
    'DEMO_NOT_A_REAL_HASH',
    '2000-03-22', 'MALE'
),
(
    'Kiran', NULL,
    'kiran@example.com',
    NULL,
    'DEMO_NOT_A_REAL_HASH',
    NULL, NULL
);
select * from customers;

select count(*) from customers;


-- Generate 990 additonal customers 
-- we will use a recurisve cte to generate numbers from 1 to 990

INSERT INTO customers (
    first_name,
    last_name,
    email,
    phone,
    password_hash,
    date_of_birth,
    gender,
    is_active,
    created_at
)
WITH RECURSIVE numbers AS (

    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM numbers
    WHERE n < 990

)
SELECT

    ELT(
        MOD(n, 20) + 1,
        'Rahul', 'Priya', 'Aman', 'Neha',
        'Rohit', 'Anjali', 'Vikas', 'Sneha',
        'Arjun', 'Pooja', 'Karan', 'Riya',
        'Mohit', 'Simran', 'Aditya', 'Kavya',
        'Vivek', 'Nisha', 'Sahil', 'Isha'
    ),

    CASE
        WHEN MOD(n, 25) = 0 THEN NULL
        ELSE ELT(
            MOD(n DIV 20, 10) + 1,
            'Sharma', 'Verma', 'Singh',
            'Gupta', 'Kumar', 'Yadav',
            'Patel', 'Jain', 'Mehta', 'Rana'
        )
    END,

    CONCAT('customer', n, '@example.com'),

    CASE
        WHEN MOD(n, 7) = 0 THEN NULL
        ELSE CONCAT('+918', LPAD(n, 9, '0'))
    END,

    'DEMO_NOT_A_REAL_HASH',

    CASE
        WHEN MOD(n, 15) = 0 THEN NULL
        ELSE DATE_ADD(
            '1970-01-01',
            INTERVAL MOD(n * 137, 13500) DAY
        )
    END,

    CASE
        WHEN MOD(n, 30) = 0 THEN NULL
        WHEN MOD(n, 29) = 0 THEN 'OTHER'
        WHEN MOD(n, 23) = 0 THEN 'PREFER_NOT_TO_SAY'
        WHEN MOD(n, 20) IN (
            0, 2, 4, 6, 8, 10, 12, 14, 16, 18
        ) THEN 'MALE'
        ELSE 'FEMALE'
    END,

    CASE
        WHEN MOD(n, 10) = 0 THEN FALSE
        ELSE TRUE
    END,

    DATE_SUB(
        CURRENT_TIMESTAMP,
        INTERVAL MOD(n * 17, 730) DAY
    )

FROM numbers;

select count(*) from customers;
select * from customers limit 100 OFFSET 900;

-- test - inspect table structure;

DESC customers;

-- display sample records

select customer_id, first_name, email , is_active 
from customers
order by customer_id
LIMIT 10;

-- verify active and inactive customers
select is_active, count(*) as total
from customers
group by is_active;

--verify missing information

select 
Count(*) - COUNT(phone) as missing_phone,
Count(*) - COUNT(date_of_birth) as missing_dob,
Count(*) - COUNT(gender) as missing_gender
from customers;

use ecommerce_db;
desc customers;

--Q1 insert a new customer using mandatory fields.
insert into customers(
    first_name,
    email,
    password_hash

)
Values
(
    'Suraj',
    'suraj@example.com',
    'DEMO_NOT_A_REAL_HASH'
)
--Q2 Attempt to insert a customer with an existing email address and observe the error
insert into customers(
    first_name,
    email,
    password_hash
)
Values
(
    'Rahul',
    'suraj@example.com',  -- This email already exists
    'DEMO_NOT_A_REAL_HASH'
);

-- inssert tow customers with null phone numbers and different email address.
insert into customers(
    first_name,
    email,
    password_hash,
    phone
)
values
(
    'Amit',
    'amit@example.com',
    'DEMO_NOT_A_REAL_HASH',
    NULL
),
(
    'Priya',
    'priya00@example.com',
    'DEMO_NOT_A_REAL_HASH',
    NULL
);

-- Update an existing customer's email and observer the created_at, and updated_at columns;

select * from customers where email ='suraj@example.com';

update customers
set email ='suraj@gmail.com'
where customer_id = 1034;

select created_at, updated_at from customers where customer_id = 1034;

-- attempt to insert a customer with is_active = 5 and observe whether MYSQL accepts it.

insert into customers(
    first_name,
    email,
    password_hash,
    is_active
)
values
(
    'Test',
    'test@gmail.com',
    'DEMO_NOT_A_REAL_HASH',
    5
);