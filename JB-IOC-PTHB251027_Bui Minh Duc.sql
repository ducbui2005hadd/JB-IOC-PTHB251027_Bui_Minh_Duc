--1
CREATE TABLE Customer(
    customer_id VARCHAR(5) PRIMARY KEY NOT NULL,
    customer_full_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(100) NOT NULL UNIQUE,
    customer_phone VARCHAR(15) NOT NULL,
    customer_address VARCHAR(255) NOT NULL
);

CREATE TABLE Room(
    room_id VARCHAR(5) PRIMARY KEY NOT NULL,
    room_type VARCHAR(50) NOT NULL,
    room_price DECIMAL(10,2) NOT NULL,
    room_status VARCHAR(20) NOT NULL,
    room_area DECIMAL(10,2) NOT NULL
);

CREATE TABLE Booking(
    booking_id SERIAL PRIMARY KEY NOT NULL,
    customer_id VARCHAR(5) REFERENCES Customer(customer_id),
    room_id VARCHAR(5) REFERENCES Room(room_id),
    check_in_date DATE,
    check_out_date DATE,
    total_amount DECIMAL(10,2)
);

CREATE TABLE Payment(
    payment_id SERIAL PRIMARY KEY NOT NULL,
    booking_id INT NOT NULL REFERENCES Booking(booking_id),
    payment_method VARCHAR(50) NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount DECIMAL(10,2) NOT NULL
);
--2
INSERT INTO Customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address)
VALUES ('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi, Vietnam'),
       ('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Ho Chi Minh, Vietnam'),
       ('C003','Le Minh Hoang','hoang.le@example.com','0934567890','Danang, Vietnam'),
       ('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
       ('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam');

INSERT INTO Room(room_id, room_type, room_price, room_status, room_area)
VALUES ('R001','Single','100.0','Available','25'),
       ('R002','Double','150.0','Booked','40'),
       ('R003','Suite','250.0','Available','60'),
       ('R004','Single','120.0','Booked','30'),
       ('R005','Double','160.0','Available','35');

INSERT INTO Booking(booking_id,customer_id,room_id,check_in_date,check_out_date,total_amount)
VALUES ('1','C001','R001','2025-03-01','2025-03-05','400.0'),
       ('2','C002','R002','2025-03-02','2025-03-06','600.0'),
       ('3','C003','R003','2025-03-03','2025-03-07','1000.0'),
       ('4','C004','R004','2025-03-04','2025-03-08','480.0'),
       ('5','C005','R005','2025-03-05','2025-03-09','800.0');

INSERT INTO Payment(payment_id,booking_id,payment_method,payment_date,payment_amount)
VALUES ('1','1','Cash','2025-03-05','400.0'),
       ('2','2','Credit Card','2025-03-06','600.0'),
       ('3','3','Bank Transfer','2025-03-07','1000.0'),
       ('4','4','Cash','2025-03-08','480.0'),
       ('5','5','Credit Card','2025-03-09','800.0');
--3
UPDATE Booking b
SET total_amount = r.room_price * (b.check_out_date - b.check_in_date)
FROM Room r
WHERE b.room_id = r.room_id
  AND check_in_date < CURRENT_DATE
  AND r.room_status = 'Booked';
--4
DELETE FROM Payment
WHERE payment_amount < 500
AND payment_method = 'Cash';
--5
SELECT c.customer_id, c.customer_full_name, c.customer_email,c.customer_phone, c.customer_address
FROM Customer c
ORDER BY c.customer_full_name ASC;
--6
SELECT r.room_id, r.room_type, r.room_price, r.room_status, r.room_area
FROM Room r
ORDER BY r.room_price DESC;
--7
SELECT c.customer_id,c.customer_full_name, r.room_id,b.check_in_date,b.check_out_date
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id
JOIN Room r ON b.room_id = r.room_id;
--8
SELECT c.customer_id, c.customer_full_name, p.payment_method, p.payment_amount
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id
JOIN Payment p on b.booking_id = P.booking_id
ORDER BY p.payment_amount DESC;
--9
SELECT * FROM Customer
ORDER BY customer_full_name ASC
LIMIT 3 OFFSET 1;
--10
SELECT c.customer_id, c.customer_full_name, count(b.booking_id) AS so_luong_phong_da_dat
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id
JOIN Payment p ON b.booking_id = p.booking_id
GROUP BY c.customer_id,c.customer_full_name
HAVING COUNT(b.booking_id) >= 2
    AND SUM(p.payment_amount) > 1000;
--11
SELECT r.room_id, r.room_type,r.room_price,SUM(p.payment_amount) AS tong_thanh_toan
FROM Room r
JOIN Booking b ON r.room_id = b.room_id
JOIN Payment p ON p.booking_id = b.booking_id
GROUP BY r.room_id,r.room_type,r.room_price
HAVING SUM(p.payment_amount) <1000
AND COUNT(DISTINCT b.booking_id) >=3;
--12
SELECT c.customer_id, c.customer_full_name, r.room_id, p.payment_amount
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id
JOIN Room r ON r.room_id = b.room_id
JOIN Payment p ON b.booking_id = p.booking_id
GROUP BY c.customer_id, c.customer_full_name, r.room_id, p.payment_amount
HAVING SUM(p.payment_amount) > 1000;
--13
SELECT customer_id, customer_full_name, customer_email, customer_phone, customer_address
FROM Customer
WHERE customer_full_name ILIKE '%Minh%'
    OR customer_address ILIKE '%Hanoi%'
ORDER BY customer_full_name ASC;
--14
SELECT r.room_id, r.room_type, r.room_price
FROM Room r
ORDER BY room_price DESC
LIMIT 5 OFFSET 5;
--15
CREATE VIEW Room_Booked_Before_10_03 AS
SELECT r.room_id, r.room_type, c.customer_id, c.customer_full_name
FROM Room r
JOIN Booking b ON r.room_id = b.room_id
JOIN Customer c ON b.customer_id = c.customer_id
WHERE B.check_in_date < '2025-03-10';
--16
CREATE VIEW Customer_And_Room AS
SELECT c.customer_id,c.customer_full_name,r.room_id,r.room_area
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id
JOIN Room r ON b.room_id = r.room_id
WHERE R.room_area > 30;
--17
CREATE FUNCTION booking_date_checking()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.check_in_date >= NEW.check_out_date
    THEN
        RAISE EXCEPTION 'Ngày đặt phòng không thể sau ngày trả phòng được';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_insert_booking
BEFORE INSERT ON Booking
FOR EACH ROW
EXECUTE FUNCTION booking_date_checking();
--Test Trigger
INSERT INTO Booking (check_in_date,check_out_date)
VALUES ('2025-01-09','2024-01-09');
--18
CREATE FUNCTION update_room_status()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE Room
    SET room_status = 'Booked'
    WHERE room_id = NEW.room_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_room_status_on_booking
AFTER INSERT ON Booking
FOR EACH ROW
EXECUTE FUNCTION update_room_status();
--Test Trigger
INSERT INTO Booking(customer_id, room_id, check_in_date, check_out_date, total_amount)
VALUES ('C005','R001','2025-12-01','2025-12-05','400.0');

SELECT * FROM Room WHERE room_id = 'R001';
--19
CREATE PROCEDURE add_customer(
    p_customer_id VARCHAR,
    p_full_name VARCHAR,
    p_email VARCHAR,
    p_phone VARCHAR,
    p_address VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address)
    VALUES (p_customer_id,p_full_name,p_email,p_phone,p_address);
END;
$$;
--20
CREATE PROCEDURE add_payment(
    p_booking_id INT,
    p_payment_method VARCHAR,
    p_payment_amount DECIMAL,
    p_payment_date DATE
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Payment(booking_id, payment_method, payment_amount, payment_date)
    VALUES (p_booking_id,p_payment_method,p_payment_amount,p_payment_date);
END;
$$