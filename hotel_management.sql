create database airbnb_db;
use airbnb_db;
show databases;
create table users (user_id varchar(10) primary key NOT NULL, full_name varchar(20), 
email varchar(20), account_type enum('HOST', 'GUEST'), signup_date date);
desc users;

create table listings (listing_id varchar(10) primary key not null, 
title varchar(20), description varchar(20), price_per_night integer, 
city varchar(20), country varchar(20), no_of_bedrooms integer, 
no_of_bathrooms integer, host_id varchar(10), foreign key (host_id) references users(user_id));
desc listings;

create table bookings (booking_id varchar(10) primary key not null, guest_id varchar(10), 
listing_id varchar(10), start_date date, end_date date, total_price integer, 
booking_status enum('Confirmed', 'Cancelled'), 
foreign key (guest_id) references users(user_id),
foreign key (listing_id) references listings(listing_id));
desc bookings;

select * from bookings;

select d.host_name from (select t.host_name host_name, sum(t.sum_diff) sum_booking from (
select l.host_id host_name, sum(datediff(b.end_date, b.start_date)) sum_diff from bookings b 
join listings l on b.listing_id=l.listing_id group by l.listing_id
) t group by t.host_name) d order by sum_booking desc limit 1;

select u.user_id, count(b.booking_id)  from users u join listings l on u.user_id=l.host_id 
left join bookings as b on b.listing_id=l.listing_id
group by u.user_id having count(b.booking_id)=0; 

select monthname(start_date), count(booking_id) from bookings group by monthname(start_date);

create table reviews (review_id varchar(10) primary key not null, guest_id varchar(10), listing_id varchar(10),
ratings integer,
CONSTRAINT ratings_check CHECK (ratings BETWEEN 1 AND 5),
review_text varchar(50), review_date date,
foreign key (guest_id) references users(user_id),
foreign key (listing_id) references listings(listing_id));
desc reviews;

select listings.listing_id, round(avg(reviews.ratings),1) from listings join reviews on listings.listing_id=reviews.listing_id group by listings.listing_id;

create table payments (payment_id varchar(10) primary key not null, booking_id varchar(10),
amount_paid integer, payment_method varchar(10), payment_status varchar(10), 
foreign key (booking_id) references bookings(booking_id));
desc payments;

select u.user_id, sum(p.amount_paid) from users as u join listings as l on u.user_id=l.host_id 
join bookings as b on l.listing_id=b.listing_id join payments as p on b.booking_id=p.booking_id group by u.user_id;

select * from payments;
insert into users values ('12347', 'Dibbu Singh', 'sking1@gmail.com', 'HOST', '2025-06-09');
insert into users values ('12345', 'Saurabh Kumar Singh', 'sking@gmail.com', 'HOST', '2025-07-09'),
('54321', 'Shubham Kumar Singh', 'shumi@gmail.com', 'GUEST', '2025-07-09');
insert into users values ('78965', 'Mahima Singh', 'mahig@gmail.com', 'GUEST', '2025-07-01'),
('89453', 'Shivam Kumar Singh', 'shahi@gmail.com', 'GUEST', '2025-06-09');
select * from users;

insert into listings values ('L1230', 'Listing4', 'List 4 desc', 600, 'Chennai', 'India', 4, 6, '12347');
insert into listings values ('L1234', 'Listing1', 'List 1 desc', 500, 'Chennai', 'India', 4, 6, '12345'),
('L1233', 'Listing2', 'List 2 desc', 550, 'Pune', 'India', 4, 2, '12345'), 
('L5634', 'Listing3', 'List 3 desc', 400, 'Gydra', 'India', 7, 6, '12345');

select * from listings;
select * from listings where city='Pune';
select city, count(*) from listings group by city;

insert into bookings value ('B1234', '54321', 'L1234', '2025-07-12', '2025-07-15', 1500, 'Confirmed'),
('B1256', '78965', 'L1233', '2025-07-14', '2025-07-16', 1100, 'Cancelled'),
('B1267', '89453', 'L5634', '2025-07-11', '2025-07-15', 1600, 'Confirmed');

insert into bookings value ('B1230', '54321', 'L1230', '2025-07-12', '2025-07-15', 1500, 'Confirmed');

insert into bookings value ('B174', '54321', 'L1234', '2025-05-12', '2025-07-15', 1500, 'Confirmed'),
('B1254', '78965', 'L1233', '2025-06-14', '2025-07-16', 1100, 'Cancelled'),
('B1211', '89453', 'L5634', '2025-04-11', '2025-07-15', 1600, 'Confirmed');

select * from bookings order by total_price;
select * from bookings where guest_id='54321';
select * from bookings where total_price between 1100 and 1500;

select u.user_id, u.full_name, sum(b.total_price) total_paid from users u join bookings b on u.user_id=b.guest_id and b.booking_status='Confirmed' 
group by u.user_id having total_paid>3500;

insert into reviews values ('R1234', '54321', 'L1234', 4, 'Review text 1', '2025-07-07'),
('R1233', '78965', 'L1233', 5, 'Review text 2', '2025-07-06'),
('R5634', '89453', 'L5634', 1, 'Review text 3', '2025-07-04');

insert into reviews values ('R1298', '54321', 'L1234', 4, 'Review text 1', '2025-07-07'),
('R1083', '78965', 'L1233', 5, 'Review text 2', '2025-07-06'),
('R5534', '89453', 'L5634', 2, 'Review text 3', '2025-07-04');

select * from listings l left join reviews r on l.listing_id=r.listing_id where r.review_id is null;

insert into payments values ('P1234', 'B1234', 1500, 'UPI', 'Success'),
('P1233', 'B1256', 1100, 'NEFT', 'Fail'),
('P5634', 'B1267', 1600, 'Cash', 'Success');

insert into payments values ('P0987', 'B1234', 1500, 'UPI', 'Success');


select * from payments;
update bookings set start_date='2025-07-10', end_date='2025-07-14' where booking_id='B1267';