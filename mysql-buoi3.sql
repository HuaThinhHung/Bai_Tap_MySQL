-- ========================================
-- 1️⃣ TẠO DATABASE
-- ========================================
CREATE DATABASE btap_sql;
USE btap_sql;

-- ========================================
-- 2️⃣ TẠO CÁC BẢNG
-- ========================================

-- Bảng user (người dùng)
CREATE TABLE user (
  user_id INT PRIMARY KEY AUTO_INCREMENT,
  full_name VARCHAR(100),
  email VARCHAR(100),
  password VARCHAR(100)
);

-- Bảng restaurant (nhà hàng)
CREATE TABLE restaurant (
  res_id INT PRIMARY KEY AUTO_INCREMENT,
  res_name VARCHAR(100),
  image VARCHAR(255),
  `desc` VARCHAR(255)
);

-- Bảng like_res (người dùng like nhà hàng)
CREATE TABLE like_res (
  user_id INT,
  res_id INT,
  date_like DATETIME,
  PRIMARY KEY (user_id, res_id),
  FOREIGN KEY (user_id) REFERENCES user(user_id),
  FOREIGN KEY (res_id) REFERENCES restaurant(res_id)
);

-- Bảng rate_res (người dùng đánh giá nhà hàng)
CREATE TABLE rate_res (
  user_id INT,
  res_id INT,
  amount INT,
  date_rate DATETIME,
  PRIMARY KEY (user_id, res_id),
  FOREIGN KEY (user_id) REFERENCES user(user_id),
  FOREIGN KEY (res_id) REFERENCES restaurant(res_id)
);

-- Bảng food_type (loại món ăn)
CREATE TABLE food_type (
  type_id INT PRIMARY KEY AUTO_INCREMENT,
  type_name VARCHAR(100)
);

-- Bảng food (món ăn)
CREATE TABLE food (
  food_id INT PRIMARY KEY AUTO_INCREMENT,
  food_name VARCHAR(100),
  image VARCHAR(255),
  price FLOAT,
  `desc` VARCHAR(255),
  type_id INT,
  FOREIGN KEY (type_id) REFERENCES food_type(type_id)
);

-- Bảng sub_food (món phụ)
CREATE TABLE sub_food (
  sub_id INT PRIMARY KEY AUTO_INCREMENT,
  sub_name VARCHAR(100),
  sub_price FLOAT,
  food_id INT,
  FOREIGN KEY (food_id) REFERENCES food(food_id)
);

-- Bảng order (đơn hàng)
CREATE TABLE `order` (
  order_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT,
  food_id INT,
  amount INT,
  code VARCHAR(50),
  arr_sub_id VARCHAR(255),
  FOREIGN KEY (user_id) REFERENCES user(user_id),
  FOREIGN KEY (food_id) REFERENCES food(food_id)
);

-- ========================================
-- 3️⃣ INSERT DỮ LIỆU MẪU
-- ========================================

-- Người dùng
INSERT INTO user (full_name, email, password)
VALUES 
('An', 'an@gmail.com', '123'),
('Bình', 'binh@gmail.com', '123'),
('Cường', 'cuong@gmail.com', '123'),
('Dũng', 'dung@gmail.com', '123'),
('Hà', 'ha@gmail.com', '123'),
('Linh', 'linh@gmail.com', '123');

-- Nhà hàng
INSERT INTO restaurant (res_name, image, `desc`)
VALUES
('Nhà hàng A', 'a.jpg', 'Ẩm thực Việt'),
('Nhà hàng B', 'b.jpg', 'Đồ ăn nhanh'),
('Nhà hàng C', 'c.jpg', 'Hải sản tươi sống');

-- Loại món ăn
INSERT INTO food_type (type_name)
VALUES ('Món chính'), ('Món phụ'), ('Tráng miệng');

-- Món ăn
INSERT INTO food (food_name, image, price, `desc`, type_id)
VALUES 
('Phở bò', 'pho.jpg', 50000, 'Phở truyền thống', 1),
('Cơm gà', 'comga.jpg', 45000, 'Cơm gà xối mỡ', 1),
('Gỏi cuốn', 'goicuon.jpg', 25000, 'Khai vị ngon', 2),
('Chè đậu xanh', 'che.jpg', 20000, 'Món tráng miệng ngọt', 3);

-- Món phụ
INSERT INTO sub_food (sub_name, sub_price, food_id)
VALUES 
('Trứng chiên', 10000, 2),
('Nước ngọt', 15000, 1),
('Canh chua', 12000, 2);

-- Like nhà hàng
INSERT INTO like_res (user_id, res_id, date_like)
VALUES
(1,1,NOW()), (1,2,NOW()),
(2,1,NOW()),
(3,1,NOW()), (3,2,NOW()), (3,3,NOW()),
(4,3,NOW()),
(5,1,NOW()), (5,3,NOW());

-- Đánh giá nhà hàng
INSERT INTO rate_res (user_id, res_id, amount, date_rate)
VALUES
(1,1,5,NOW()),
(3,2,4,NOW()),
(5,3,5,NOW());

-- Đơn hàng
INSERT INTO `order` (user_id, food_id, amount, code, arr_sub_id)
VALUES
(1,1,2,'A01','1,2'),
(1,2,1,'A02',''),
(2,3,1,'B01',''),
(3,1,3,'C01','2'),
(3,2,2,'C02','1,3'),
(3,4,1,'C03',''),
(5,1,1,'E01','');

-- ========================================
-- 4️⃣ CÁC CÂU TRUY VẤN BÀI TẬP
-- ========================================

-- 🔹 1. Tìm 5 người đã like nhà hàng nhiều nhất
SELECT u.full_name, COUNT(lr.res_id) AS total_like
FROM user u
JOIN like_res lr ON u.user_id = lr.user_id
GROUP BY u.user_id
ORDER BY total_like DESC
LIMIT 5;

-- 🔹 2. Tìm 2 nhà hàng có lượt like nhiều nhất
SELECT r.res_name, COUNT(lr.user_id) AS total_like
FROM restaurant r
JOIN like_res lr ON r.res_id = lr.res_id
GROUP BY r.res_id
ORDER BY total_like DESC
LIMIT 2;

-- 🔹 3. Tìm người đã đặt hàng nhiều nhất
SELECT u.full_name, COUNT(o.order_id) AS total_order
FROM user u
JOIN `order` o ON u.user_id = o.user_id
GROUP BY u.user_id
ORDER BY total_order DESC
LIMIT 1;

-- 🔹 4. Tìm người dùng không hoạt động (không đặt, không like, không đánh giá)
SELECT u.full_name
FROM user u
LEFT JOIN `order` o ON u.user_id = o.user_id
LEFT JOIN like_res lr ON u.user_id = lr.user_id
LEFT JOIN rate_res rr ON u.user_id = rr.user_id
WHERE o.order_id IS NULL AND lr.user_id IS NULL AND rr.user_id IS NULL;
