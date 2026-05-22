create database stock_manager;
use stock_manager;

create table products (
	product_id int primary key,
    product_name varchar(100) not null,
    sku_code varchar(100) not null unique,
    category varchar(100) not null,
    manufacture_date date 
);

create table employees (
	employee_id int primary key,
    full_name varchar(255) not null,
    `role` varchar (100) not null,
    phone_number varchar(100) not null unique,
    performance_score decimal(10, 1) check(performance_score between 0.0 and 5.0) default 5.0
);

create table stock_orders (
	order_id int primary key,
    product_id int,
    employee_id int,
    order_time datetime not null,
    quantity int check(quantity > 0),
    `status` varchar(50) check(`status` = 'Pending' or `status` = 'Completed' or `status` = 'Cancelled'),
    foreign key (product_id) references products(product_id),
    foreign key (employee_id) references employees(employee_id)
);

create table transaction_logs (
	log_id int primary key auto_increment,
    detail_id int,
    employee_id int,
    log_time datetime not null,
    note text,
    foreign key (detail_id) references order_details(detail_id),
    foreign key (employee_id) references employees(employee_id)
);

create table order_details (
	detail_id int primary key,
    order_id int,
    storage_zone varchar(20) not null,
    condition_check varchar(20) not null,
    handling_method text not null,
    detail_date datetime default current_timestamp,
    foreign key (order_id) references stock_orders(order_id)
);

insert into products values
(1, 'Laptopn Dell XPS', 'DELL01', 'Dien tu', '2023-12-03'),
(2, 'Ban phim co', 'KEY02', 'Phu kien', '1996-11-25'),
(3, 'Chuot Logitech', 'LOG03', 'Phu kien', '2001-07-08'),
(4, 'Man hinh LG 27 inch', 'LG04', 'Dien tu', '1998-01-19'),
(5, 'Tai nghe Sony', 'SONY05', 'Am thanh', '2000-09-30');

insert into employees (employee_id, full_name, `role`, phone_number, performance_score) values
(1, 'Nguyen Van Hai', 'Chu kho', '0931112223', 4.8), 
(2, 'Tran Thu Ha', 'Thu kho', '0932223334', 5.0), 
(3, 'Le Quoc Tuan', 'Tai xe', '0933334445', 4.6), 
(4, 'Pham Minh Chau', 'Kiem ke', '0934445556', 4.9), 
(5, 'Hoang Gia Bao', 'Thu kho', '0935556667', 4.7);

insert into stock_orders values
(7001, 1, 1, '2024-05-20 08:00', 200, 'Pending'),
(7002, 2, 2, '2024-05-20 09:30', 250, 'Completed'),
(7003, 3, 3, '2024-05-20 10:15', 300, 'Pending'),
(7004, 4, 5, '2024-05-21 07:00', 350, 'Completed'),
(7005, 5, 4, '2024-05-21 08:45', 220, 'Cancelled');

insert into order_details values
(8001, 7002, 'Khu A1', 'Bao bi nguyen ven', 'Nhap kho', '2024-05-20 10:00'),
(8002, 7004, 'Khu B2', 'Thung mop nhe', 'Kiem tra ki + Nhap', '2024-05-21 08:00'),
(8003, 7001, 'Khu C1', 'Dang thao do', 'Phan loai', '2024-05-20 09:00'),
(8004, 7003, 'Khu A2', 'Cho xe nang', 'Sap xep Pallet', '2024-05-20 11:00'),
(8005, 7005, 'Khu D1', 'Sai ma hang', 'Tra ve NCC', '2024-05-21 09:00');

insert into transaction_logs values
(1, 8003, 1, '2024-05-20 09:05', 'Bat dau do hang'), 
(2, 8001, 2, '2024-05-20 10:05', 'Hoan tat nhap kho'), 
(3, 8004, 3, '2024-05-20 11:10', 'Dang van chuyen noi bo'), 
(4, 8002, 5, '2024-05-21 08:10', 'Cho phe duyet ngoai le'), 
(5, 8005, 4, '2024-05-21 09:05', 'Huy do sai ma');

update stock_orders set quantity = quantity * 1.1 where `status` = 'Completed' and year(order_time) < '2000';

delete from transaction_logs where year(log_time) < 2024 and month(log_time) < 5 and date(log_time) < 20;

-- Phan 3
select full_name, `role`, performance_score from employees where performance_score > 4.7 and `role` = 'Thu kho';

select product_name, sku_code from products where manufacture_date between '1998-01-01' and '2001-12-31' and sku_code like ('L%');

select order_id, order_time, quantity from stock_orders order by quantity desc limit 2 offset 2;

-- Phan 4
select p.product_name, e.full_name, e.`role`, s.quantity, s.order_time from products p join stock_orders s join employees e;

select e.full_name, count(s.id) as total_resolved from employees e join stock_orders s on e.id = s.employees_id where s.`status` = 'Completed' group by e.id = e.full_name having sum(quantity) > 500;

-- Phan 5
create index sidx on stock_orders (`status`);
create index qidx on stock_orders(quantity);

create view employees_stock as select full_name, count(*);

-- Phan 6
DELIMITER //
create trigger updateStock_orders after update on stock_orders for each row
BEGIN
	if `status` = 'Completed' then
	insert into transaction_logs values
    (order_id, employee_id, 'Order completed', current_timestamp());
    end if;
END //
DELIMITER ;

DELIMITER //
create trigger updateKPI after update on stock_orders for each row
BEGIN
	if `status` = 'Completed' then
		update employees set performance_score = performance_score + 0.1 where stock_orders.employee_id = employees.employee_id and employees.performance_score < 5.0;
    end if;
END //
DELIMITER ;

DELIMITER //
create procedure annouceRes (IN employee_id int, OUT productivity_status VARCHAR(255))
BEGIN
	declare totalresolved int default 0;
    set totalresolved = (select sum(quantity) from stock_orders);
    if(totalresolved > 1000) then
		set productivity_status = 'High productivity';
	elseif(totalresolved = 1000) then
		set productivity_status = 'Target met';
	else
		set productivity_status = 'Normal';
	end if;
END //
DELIMITER ;

DELIMITER //
create procedure change_employee(IN p_employee_id int, IN p_order_id int)
BEGIN
start transaction;
begin
declare exit handler for sqlexception
	rollback;
end;
	update stock_orders set employee_id = p_employee_id where order_id = p_order_id;
	insert into transaction_logs(employee_id, note, log_time) values
    (p_employee_id, 'Employee reassigned', current_timestamp());
    commit;
END //
DELIMITER ;
