-- ============================================================
-- Library Management System
-- MySQL 8.0 / XAMPP / phpMyAdmin
-- Demo accounts all use the same demo password: Library@123
-- The value below is a PHP password_hash() bcrypt hash.
-- ============================================================

CREATE DATABASE IF NOT EXISTS library_management
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE library_management;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS borrow_details;
DROP TABLE IF EXISTS borrows;
DROP TABLE IF EXISTS book_copies;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS authors;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. AUTHORS
CREATE TABLE authors (
    author_id INT NOT NULL AUTO_INCREMENT,
    author_name VARCHAR(100) NOT NULL,
    biography TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (author_id),
    KEY idx_authors_name (author_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. BOOKS
CREATE TABLE books (
    book_id INT NOT NULL AUTO_INCREMENT,
    isbn VARCHAR(20) NULL,
    title VARCHAR(255) NOT NULL,
    author_id INT NOT NULL,
    publisher VARCHAR(100) NULL,
    category VARCHAR(100) NULL,
    publication_year YEAR NULL,
    description TEXT NULL,
    cover_image VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (book_id),
    UNIQUE KEY uq_books_isbn (isbn),
    KEY idx_books_title (title),
    KEY idx_books_author (author_id),
    KEY idx_books_category (category),
    CONSTRAINT fk_books_author
      FOREIGN KEY (author_id) REFERENCES authors(author_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. BOOK_COPIES
CREATE TABLE book_copies (
    copy_id INT NOT NULL AUTO_INCREMENT,
    book_id INT NOT NULL,
    copy_code VARCHAR(30) NOT NULL,
    acquired_at DATE NULL,
    copy_status ENUM('AVAILABLE','BORROWED','LOST','DAMAGED') NOT NULL DEFAULT 'AVAILABLE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (copy_id),
    UNIQUE KEY uq_book_copies_code (copy_code),
    KEY idx_book_copies_book (book_id),
    KEY idx_book_copies_status (copy_status),
    CONSTRAINT fk_book_copies_book
      FOREIGN KEY (book_id) REFERENCES books(book_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. USERS
CREATE TABLE users (
    user_id INT NOT NULL AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('STAFF','MEMBER') NOT NULL DEFAULT 'MEMBER',
    account_status ENUM('ACTIVE','LOCKED') NOT NULL DEFAULT 'ACTIVE',
    full_name VARCHAR(100) NULL,
    phone VARCHAR(20) NULL,
    address VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_username (username),
    UNIQUE KEY uq_users_email (email),
    KEY idx_users_role_status (role, account_status),
    KEY idx_users_full_name (full_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. BORROWS
CREATE TABLE borrows (
    borrow_id INT NOT NULL AUTO_INCREMENT,
    member_id INT NOT NULL,
    request_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    borrow_date DATE NULL,
    due_date DATE NULL,
    borrow_status ENUM('PENDING','APPROVED','REJECTED','COMPLETED') NOT NULL DEFAULT 'PENDING',
    PRIMARY KEY (borrow_id),
    KEY idx_borrows_member (member_id),
    KEY idx_borrows_status (borrow_status),
    KEY idx_borrows_request_date (request_date),
    CONSTRAINT fk_borrows_member
      FOREIGN KEY (member_id) REFERENCES users(user_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_borrows_dates CHECK (
      (borrow_status IN ('PENDING','REJECTED') AND borrow_date IS NULL AND due_date IS NULL)
      OR
      (borrow_status IN ('APPROVED','COMPLETED') AND borrow_date IS NOT NULL
       AND due_date IS NOT NULL AND due_date >= borrow_date)
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. BORROW_DETAILS
CREATE TABLE borrow_details (
    detail_id INT NOT NULL AUTO_INCREMENT,
    borrow_id INT NOT NULL,
    copy_id INT NOT NULL,
    return_date DATE NULL,
    detail_status ENUM('BORROWED','RETURNED','LOST') NOT NULL DEFAULT 'BORROWED',
    PRIMARY KEY (detail_id),
    KEY idx_borrow_details_borrow (borrow_id),
    KEY idx_borrow_details_copy (copy_id),
    KEY idx_borrow_details_status (detail_status),
    CONSTRAINT fk_borrow_details_borrow
      FOREIGN KEY (borrow_id) REFERENCES borrows(borrow_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_borrow_details_copy
      FOREIGN KEY (copy_id) REFERENCES book_copies(copy_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_borrow_details_return CHECK (
      (detail_status = 'BORROWED' AND return_date IS NULL)
      OR
      (detail_status IN ('RETURNED','LOST') AND return_date IS NOT NULL)
    ),
    CONSTRAINT uq_borrow_details_borrow_copy UNIQUE (borrow_id, copy_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SAMPLE DATA
-- ============================================================

START TRANSACTION;

-- 10 authors
INSERT INTO authors (author_id, author_name, biography) VALUES
(1, 'Nguyễn Nhật Ánh', 'Nhà văn Việt Nam, nổi tiếng với các tác phẩm viết cho tuổi mới lớn.'),
(2, 'Nam Cao', 'Nhà văn hiện thực tiêu biểu của văn học Việt Nam.'),
(3, 'Tô Hoài', 'Nhà văn Việt Nam với nhiều tác phẩm thiếu nhi và truyện ký.'),
(4, 'Dale Carnegie', 'Tác giả người Mỹ, nổi tiếng với sách về giao tiếp và phát triển bản thân.'),
(5, 'Paulo Coelho', 'Nhà văn Brazil, tác giả của nhiều tiểu thuyết truyền cảm hứng.'),
(6, 'Robert T. Kiyosaki', 'Tác giả và doanh nhân, viết nhiều về giáo dục tài chính cá nhân.'),
(7, 'Robert C. Martin', 'Kỹ sư phần mềm và tác giả sách về thiết kế, kiến trúc phần mềm.'),
(8, 'Kathy Sierra', 'Tác giả và nhà giáo dục công nghệ, đồng tác giả sách Head First.'),
(9, 'Marijn Haverbeke', 'Lập trình viên và tác giả sách Eloquent JavaScript.'),
(10, 'James Clear', 'Tác giả viết về thói quen và cải thiện bản thân.');

-- 20 real book titles; ISBNs are unique sample identifiers.
INSERT INTO books
(book_id, isbn, title, author_id, publisher, category, publication_year, description, cover_image) VALUES
(1, '9786041189235', 'Mắt biếc', 1, 'Nhà xuất bản Trẻ', 'Văn học Việt Nam', 2019, 'Tiểu thuyết về tình bạn, tình yêu và những rung động tuổi học trò.', 'uploads/books/mat-biec.jpg'),
(2, '9786041189242', 'Cho tôi xin một vé đi tuổi thơ', 1, 'Nhà xuất bản Trẻ', 'Văn học Việt Nam', 2018, 'Tác phẩm kể lại thế giới tuổi thơ qua góc nhìn hóm hỉnh.', 'uploads/books/ve-di-tuoi-tho.jpg'),
(3, '9786043498764', 'Chí Phèo', 2, 'Nhà xuất bản Văn học', 'Văn học Việt Nam', 2020, 'Truyện ngắn tiêu biểu phản ánh xã hội nông thôn Việt Nam trước Cách mạng.', 'uploads/books/chi-pheo.jpg'),
(4, '9786043498771', 'Lão Hạc', 2, 'Nhà xuất bản Văn học', 'Văn học Việt Nam', 2020, 'Truyện ngắn nổi tiếng về người nông dân nghèo và tình phụ tử.', 'uploads/books/lao-hac.jpg'),
(5, '9786042234568', 'Dế Mèn phiêu lưu ký', 3, 'Nhà xuất bản Kim Đồng', 'Thiếu nhi', 2022, 'Tác phẩm văn học thiếu nhi kinh điển của Việt Nam.', 'uploads/books/de-men-phieu-luu-ky.jpg'),
(6, '9786041190019', 'Đắc nhân tâm', 4, 'Nhà xuất bản Tổng hợp TP.HCM', 'Kỹ năng sống', 2021, 'Sách về nghệ thuật giao tiếp và xây dựng mối quan hệ.', 'uploads/books/dac-nhan-tam.jpg'),
(7, '9786041112340', 'Nhà giả kim', 5, 'Nhà xuất bản Hội Nhà Văn', 'Tiểu thuyết', 2020, 'Tiểu thuyết kể về hành trình theo đuổi ước mơ và khám phá bản thân.', 'uploads/books/nha-gia-kim.jpg'),
(8, '9786047798762', 'Cha giàu cha nghèo', 6, 'Nhà xuất bản Trẻ', 'Kinh tế - Tài chính', 2021, 'Sách phổ biến kiến thức về tài chính cá nhân và tư duy tài sản.', 'uploads/books/cha-giau-cha-ngheo.jpg'),
(9, '9780132350884', 'Clean Code', 7, 'Prentice Hall', 'Công nghệ thông tin', 2008, 'A handbook of agile software craftsmanship and clean coding practices.', 'uploads/books/clean-code.jpg'),
(10, '9780596009205', 'Head First Java', 8, 'O’Reilly Media', 'Lập trình', 2005, 'An introductory visual guide to Java programming.', 'uploads/books/head-first-java.jpg'),
(11, '9781593279509', 'Eloquent JavaScript', 9, 'No Starch Press', 'Lập trình', 2018, 'A modern introduction to programming with JavaScript.', 'uploads/books/eloquent-javascript.jpg'),
(12, '9780133594140', 'Computer Networking: A Top-Down Approach', 7, 'Pearson', 'Mạng máy tính', 2016, 'A comprehensive introduction to computer networking concepts.', 'uploads/books/computer-networking.jpg'),
(13, '9780135957059', 'The Pragmatic Programmer', 7, 'Addison-Wesley', 'Công nghệ thông tin', 1999, 'Practical advice and techniques for effective software development.', 'uploads/books/pragmatic-programmer.jpg'),
(14, '9780735619678', 'Code Complete', 7, 'Microsoft Press', 'Công nghệ thông tin', 2004, 'A practical guide to software construction.', 'uploads/books/code-complete.jpg'),
(15, '9780131103627', 'The C Programming Language', 7, 'Prentice Hall', 'Lập trình', 1988, 'Classic introduction to the C programming language.', 'uploads/books/c-programming-language.jpg'),
(16, '9780133970777', 'Database System Concepts', 7, 'McGraw-Hill', 'Cơ sở dữ liệu', 2019, 'A textbook covering fundamental database system concepts.', 'uploads/books/database-system-concepts.jpg'),
(17, '9780134757599', 'Web Development with PHP and MySQL', 7, 'Addison-Wesley', 'Lập trình Web', 2016, 'A practical guide to building dynamic websites with PHP and MySQL.', 'uploads/books/php-mysql-web-development.jpg'),
(18, '9780062316097', 'Sapiens: Lược sử loài người', 10, 'Harper', 'Lịch sử - Khoa học', 2015, 'A broad account of the history and development of humankind.', 'uploads/books/sapiens.jpg'),
(19, '9780735211292', 'Atomic Habits', 10, 'Avery', 'Kỹ năng sống', 2018, 'A practical framework for building good habits and breaking bad ones.', 'uploads/books/atomic-habits.jpg'),
(20, '9786041123456', 'Tôi thấy hoa vàng trên cỏ xanh', 1, 'Nhà xuất bản Trẻ', 'Văn học Việt Nam', 2018, 'Câu chuyện tuổi thơ về tình anh em, tình bạn và làng quê Việt Nam.', 'uploads/books/hoa-vang-tren-co-xanh.jpg');

-- 40 physical copies; two copies for each title.
INSERT INTO book_copies (copy_id, book_id, copy_code, acquired_at, copy_status) VALUES
(1,1,'LIB-0001','2024-01-10','AVAILABLE'), (2,1,'LIB-0002','2024-01-10','AVAILABLE'),
(3,2,'LIB-0003','2024-01-12','AVAILABLE'), (4,2,'LIB-0004','2024-01-12','AVAILABLE'),
(5,3,'LIB-0005','2024-02-01','AVAILABLE'), (6,3,'LIB-0006','2024-02-01','AVAILABLE'),
(7,4,'LIB-0007','2024-02-01','AVAILABLE'), (8,4,'LIB-0008','2024-02-01','AVAILABLE'),
(9,5,'LIB-0009','2024-02-15','AVAILABLE'), (10,5,'LIB-0010','2024-02-15','AVAILABLE'),
(11,6,'LIB-0011','2024-03-01','AVAILABLE'), (12,6,'LIB-0012','2024-03-01','AVAILABLE'),
(13,7,'LIB-0013','2024-03-05','AVAILABLE'), (14,7,'LIB-0014','2024-03-05','AVAILABLE'),
(15,8,'LIB-0015','2024-03-10','AVAILABLE'), (16,8,'LIB-0016','2024-03-10','AVAILABLE'),
(17,9,'LIB-0017','2024-04-01','AVAILABLE'), (18,9,'LIB-0018','2024-04-01','AVAILABLE'),
(19,10,'LIB-0019','2024-04-02','BORROWED'), (20,10,'LIB-0020','2024-04-02','BORROWED'),
(21,11,'LIB-0021','2024-04-05','BORROWED'), (22,11,'LIB-0022','2024-04-05','BORROWED'),
(23,12,'LIB-0023','2024-04-08','BORROWED'), (24,12,'LIB-0024','2024-04-08','BORROWED'),
(25,13,'LIB-0025','2024-04-10','BORROWED'), (26,13,'LIB-0026','2024-04-10','AVAILABLE'),
(27,14,'LIB-0027','2024-04-12','AVAILABLE'), (28,14,'LIB-0028','2024-04-12','AVAILABLE'),
(29,15,'LIB-0029','2024-04-15','AVAILABLE'), (30,15,'LIB-0030','2024-04-15','AVAILABLE'),
(31,16,'LIB-0031','2024-04-20','AVAILABLE'), (32,16,'LIB-0032','2024-04-20','AVAILABLE'),
(33,17,'LIB-0033','2024-05-01','AVAILABLE'), (34,17,'LIB-0034','2024-05-01','AVAILABLE'),
(35,18,'LIB-0035','2024-05-05','AVAILABLE'), (36,18,'LIB-0036','2024-05-05','AVAILABLE'),
(37,19,'LIB-0037','2024-05-10','AVAILABLE'), (38,19,'LIB-0038','2024-05-10','AVAILABLE'),
(39,20,'LIB-0039','2024-05-15','AVAILABLE'), (40,20,'LIB-0040','2024-05-15','AVAILABLE');

-- 15 accounts: 3 staff and 12 members.
-- All hashes are password_hash('Library@123', PASSWORD_DEFAULT) bcrypt hashes.
INSERT INTO users
(user_id, username, email, password, role, account_status, full_name, phone, address) VALUES
(1,'admin_linh','linh.staff@library-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','STAFF','ACTIVE','Nguyễn Hoàng Linh','0900000101','Đà Nẵng'),
(2,'staff_minh','minh.staff@library-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','STAFF','ACTIVE','Trần Quốc Minh','0900000102','Đà Nẵng'),
(3,'staff_thao','thao.staff@library-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','STAFF','ACTIVE','Lê Thu Thảo','0900000103','Quảng Nam'),
(4,'an.nguyen','an.nguyen@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Nguyễn Minh An','0900000201','Đà Nẵng'),
(5,'binh.tran','binh.tran@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Trần Gia Bình','0900000202','Huế'),
(6,'chi.le','chi.le@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Lê Ngọc Chi','0900000203','Đà Nẵng'),
(7,'dung.pham','dung.pham@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Phạm Quốc Dũng','0900000204','Quảng Ngãi'),
(8,'ha.vo','ha.vo@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Võ Thu Hà','0900000205','Đà Nẵng'),
(9,'khanh.do','khanh.do@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Đỗ Minh Khánh','0900000206','Tam Kỳ'),
(10,'lan.bui','lan.bui@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Bùi Ngọc Lan','0900000207','Đà Nẵng'),
(11,'nam.hoang','nam.hoang@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Hoàng Tuấn Nam','0900000208','Huế'),
(12,'phuong.ngo','phuong.ngo@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','LOCKED','Ngô Mai Phương','0900000209','Đà Nẵng'),
(13,'quan.dinh','quan.dinh@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Đinh Anh Quân','0900000210','Quảng Trị'),
(14,'trang.huynh','trang.huynh@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Huỳnh Khánh Trang','0900000211','Đà Nẵng'),
(15,'viet.dang','viet.dang@member-demo.local','$2y$12$EiAC3siAT6BbwxwVrIXrhuFNyo10Owcpr4qL39DAxQlEhEF/cPFfC','MEMBER','ACTIVE','Đặng Quốc Việt','0900000212','Quảng Nam');

-- 15 loan slips: 6 completed, 4 approved/current, 3 pending, 2 rejected.
INSERT INTO borrows
(borrow_id, member_id, request_date, borrow_date, due_date, borrow_status) VALUES
(1,4,'2026-09-01 08:30:00','2026-09-02','2026-09-16','COMPLETED'),
(2,5,'2026-09-05 09:15:00','2026-09-06','2026-09-20','COMPLETED'),
(3,6,'2026-09-10 10:00:00','2026-09-11','2026-09-25','COMPLETED'),
(4,7,'2026-10-01 08:45:00','2026-10-02','2026-10-16','COMPLETED'),
(5,8,'2026-10-08 13:20:00','2026-10-09','2026-10-23','COMPLETED'),
(6,9,'2026-10-15 14:10:00','2026-10-16','2026-10-30','COMPLETED'),
(7,10,'2026-12-01 08:00:00','2026-12-02','2026-12-16','APPROVED'),
(8,11,'2026-12-03 09:30:00','2026-12-04','2026-12-18','APPROVED'),
(9,13,'2026-12-05 10:15:00','2026-12-06','2026-12-20','APPROVED'),
(10,14,'2026-12-08 11:00:00','2026-12-09','2026-12-23','APPROVED'),
(11,4,'2026-12-27 08:20:00',NULL,NULL,'PENDING'),
(12,5,'2026-12-27 09:05:00',NULL,NULL,'PENDING'),
(13,6,'2026-12-28 07:50:00',NULL,NULL,'PENDING'),
(14,7,'2026-11-20 13:00:00',NULL,NULL,'REJECTED'),
(15,8,'2026-11-25 15:30:00',NULL,NULL,'REJECTED');

-- 25 details: 18 returned from completed slips, 7 currently borrowed.
INSERT INTO borrow_details
(detail_id, borrow_id, copy_id, return_date, detail_status) VALUES
(1,1,1,'2026-09-12','RETURNED'),
(2,1,2,'2026-09-14','RETURNED'),
(3,1,3,'2026-09-15','RETURNED'),
(4,2,4,'2026-09-18','RETURNED'),
(5,2,5,'2026-09-19','RETURNED'),
(6,2,6,'2026-09-19','RETURNED'),
(7,3,7,'2026-09-22','RETURNED'),
(8,3,8,'2026-09-23','RETURNED'),
(9,3,9,'2026-09-24','RETURNED'),
(10,4,10,'2026-10-12','RETURNED'),
(11,4,11,'2026-10-14','RETURNED'),
(12,4,12,'2026-10-15','RETURNED'),
(13,5,13,'2026-10-18','RETURNED'),
(14,5,14,'2026-10-20','RETURNED'),
(15,5,15,'2026-10-21','RETURNED'),
(16,6,16,'2026-10-25','RETURNED'),
(17,6,17,'2026-10-27','RETURNED'),
(18,6,18,'2026-10-28','RETURNED'),
(19,7,19,NULL,'BORROWED'),
(20,7,20,NULL,'BORROWED'),
(21,8,21,NULL,'BORROWED'),
(22,8,22,NULL,'BORROWED'),
(23,9,23,NULL,'BORROWED'),
(24,9,24,NULL,'BORROWED'),
(25,10,25,NULL,'BORROWED');

COMMIT;

-- ============================================================
-- VERIFICATION QUERIES
-- ============================================================

-- Expected row counts: authors 10, books 20, copies 40,
-- users 15, borrows 15, borrow_details 25.
SELECT 'authors' AS table_name, COUNT(*) AS total_rows FROM authors
UNION ALL SELECT 'books', COUNT(*) FROM books
UNION ALL SELECT 'book_copies', COUNT(*) FROM book_copies
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'borrows', COUNT(*) FROM borrows
UNION ALL SELECT 'borrow_details', COUNT(*) FROM borrow_details;

-- Inventory by copy status.
SELECT copy_status, COUNT(*) AS total_copies
FROM book_copies
GROUP BY copy_status
ORDER BY copy_status;

-- Borrow slips with member information.
SELECT b.borrow_id, u.username, u.full_name, b.request_date,
       b.borrow_date, b.due_date, b.borrow_status
FROM borrows AS b
JOIN users AS u ON u.user_id = b.member_id
ORDER BY b.borrow_id;

-- Borrowed copy details with book titles.
SELECT bd.detail_id, b.borrow_id, bc.copy_code, bk.title,
       bd.detail_status, bd.return_date
FROM borrow_details AS bd
JOIN borrows AS b ON b.borrow_id = bd.borrow_id
JOIN book_copies AS bc ON bc.copy_id = bd.copy_id
JOIN books AS bk ON bk.book_id = bc.book_id
ORDER BY b.borrow_id, bd.detail_id;

-- This query should return zero rows: no copy is linked to
-- more than one currently active BORROWED detail.
SELECT bd.copy_id, COUNT(*) AS active_loans
FROM borrow_details AS bd
JOIN borrows AS b ON b.borrow_id = bd.borrow_id
WHERE bd.detail_status = 'BORROWED'
  AND b.borrow_status = 'APPROVED'
GROUP BY bd.copy_id
HAVING COUNT(*) > 1;

-- This query should return zero rows: copy status agrees with
-- whether a current BORROWED detail exists.
SELECT bc.copy_id, bc.copy_code, bc.copy_status,
       COALESCE(active_detail.active_count, 0) AS active_detail_count
FROM book_copies AS bc
LEFT JOIN (
    SELECT bd.copy_id, COUNT(*) AS active_count
    FROM borrow_details AS bd
    JOIN borrows AS b ON b.borrow_id = bd.borrow_id
    WHERE bd.detail_status = 'BORROWED'
      AND b.borrow_status = 'APPROVED'
    GROUP BY bd.copy_id
) AS active_detail ON active_detail.copy_id = bc.copy_id
WHERE (bc.copy_status = 'BORROWED' AND COALESCE(active_detail.active_count, 0) <> 1)
   OR (bc.copy_status <> 'BORROWED' AND COALESCE(active_detail.active_count, 0) <> 0);
