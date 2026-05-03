DROP DATABASE IF EXISTS cinemagic;
CREATE DATABASE cinemagic;
USE cinemagic;

CREATE TABLE movies (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title NVARCHAR(255) NOT NULL,
    duration_minutes INT,
    age_restriction INT DEFAULT 0 CHECK (age_restriction IN (0, 13, 16, 18))
);

CREATE TABLE rooms (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name NVARCHAR(50) NOT NULL,
    max_seats INT,
    status ENUM('active', 'maintenance') DEFAULT 'active'
);

CREATE TABLE showtimes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id INT,
    room_id INT,
    show_time DATETIME,
    ticket_price DECIMAL(18, 2) CHECK (ticket_price >= 0),
    FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE
);

CREATE TABLE bookings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    showtime_id INT,
    customer_name NVARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    booking_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (showtime_id) REFERENCES showtimes(id) ON DELETE CASCADE
);

INSERT INTO movies (title, duration_minutes, age_restriction) VALUES
(N'Deadpool & Wolverine', 120, 18),
(N'Dune: Part Two', 166, 13),
(N'Godzilla x Kong', 115, 13);

INSERT INTO movies (title, duration_minutes) VALUES 
(N'Kung Fu Panda 4', 94);

INSERT INTO rooms (name, max_seats) VALUES 
('IMAX 01', 200),
('3D 02', 150);

INSERT INTO rooms (name, max_seats, status) VALUES 
('VIP 03', 50, 'maintenance');

INSERT INTO showtimes (movie_id, room_id, show_time, ticket_price) VALUES
(1, 1, '2026-05-01 19:00:00', 120000),
(2, 2, '2026-05-01 20:00:00', 150000),
(3, 1, '2026-05-02 18:30:00', 100000),
(4, 2, '2026-05-02 09:00:00', 90000),
(1, 2, '2026-05-03 21:00:00', 120000);

INSERT INTO bookings (showtime_id, customer_name, phone) VALUES
(1, N'Huỳnh Nhơn Nguyên Nghiệp', '0901111222'),
(1, N'Nguyễn Văn A', '0902222333'),
(2, N'Trần Thị B', '0903333444'),
(2, N'Lê Văn C', '0904444555'),
(3, N'Phạm Minh D', '0905555666'),
(3, N'Hoàng Tuấn E', '0906666777'),
(4, N'Ngô Thị F', '0907777888'),
(4, N'Đinh Văn G', '0987654321'),
(5, N'Lý Thị H', '0909999000'),
(5, N'Trần Văn K', '0910000111');

SET SQL_SAFE_UPDATES = 0;

UPDATE rooms 
SET status = 'maintenance' 
WHERE id = 1;

UPDATE showtimes 
SET room_id = 2 
WHERE room_id = 1;

DELETE FROM bookings 
WHERE phone = '0987654321';

DELETE FROM movies 
WHERE id = 3;

SET SQL_SAFE_UPDATES = 1;
-- PHẦN MỚI: TRÍCH XUẤT DỮ LIỆU BÁO CÁO (DQL - SELECT)

--  Liệt kê các bộ phim có thời lượng từ 90 đến 120 phút
--  Sử dụng toán tử BETWEEN ... AND ... để tìm kiếm trong một khoảng. 
-- Cách này tối ưu và đọc code tự nhiên hơn so với việc dùng (duration_minutes >= 90 AND duration_minutes <= 120).
SELECT * FROM movies 
WHERE duration_minutes BETWEEN 90 AND 120;

-- Lấy danh sách khách đặt vé của lịch chiếu ID = 2, xếp ngày đặt mới nhất lên đầu
--  Sử dụng mệnh đề ORDER BY kết hợp từ khóa DESC (Descending) để sắp xếp giảm dần.
-- Thời gian mới nhất (gần hiện tại nhất) sẽ được đẩy lên trên cùng.
SELECT * FROM bookings 
WHERE showtime_id = 2 
ORDER BY booking_date DESC;

-- Phim giới hạn độ tuổi 18 HOẶC thời lượng dài hơn 150 phút
--  Sử dụng toán tử logic OR. Hệ thống sẽ lấy bản ghi đó nếu nó thỏa mãn điều kiện 1, HOẶC điều kiện 2, HOẶC cả 2.
SELECT * FROM movies 
WHERE age_restriction = 18 OR duration_minutes > 150;

-- Tìm Lịch chiếu có giá vé > 100.000 và được chiếu trong tháng/năm hiện tại
-- Thay vì fix cứng ('2026-05'), ta dùng các hàm trích xuất thời gian MONTH() và YEAR() 
SELECT * FROM showtimes 
WHERE ticket_price > 100000 
  AND MONTH(show_time) = MONTH(CURRENT_DATE())
  AND YEAR(show_time) = YEAR(CURRENT_DATE());