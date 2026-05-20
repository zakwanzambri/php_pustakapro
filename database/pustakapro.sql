-- =============================================================
-- PustakaPro Library Management System
-- Kolej Breyer Gombak
-- Database Schema
-- =============================================================

DROP DATABASE IF EXISTS pustakapro;
CREATE DATABASE pustakapro CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE pustakapro;

-- =============================================================
-- Users Table (Admin, Librarian, Student)
-- =============================================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    username VARCHAR(80) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'librarian', 'student') NOT NULL DEFAULT 'student',
    matric_no VARCHAR(50) UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    avatar VARCHAR(255) DEFAULT 'default.png',
    status ENUM('active', 'inactive', 'banned') DEFAULT 'active',
    email_verified TINYINT(1) DEFAULT 0,
    verification_token VARCHAR(255),
    reset_token VARCHAR(255),
    reset_expires DATETIME,
    last_login DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =============================================================
-- Categories Table
-- =============================================================
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(120) UNIQUE NOT NULL,
    description TEXT,
    icon VARCHAR(80) DEFAULT 'bi-book',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =============================================================
-- Books Table
-- =============================================================
CREATE TABLE books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(20) UNIQUE,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(150) NOT NULL,
    publisher VARCHAR(150),
    publication_year YEAR,
    category_id INT,
    cover VARCHAR(255) DEFAULT 'default-book.png',
    description TEXT,
    total_copies INT DEFAULT 1,
    available_copies INT DEFAULT 1,
    shelf_location VARCHAR(50),
    language VARCHAR(50) DEFAULT 'English',
    pages INT,
    rating DECIMAL(2,1) DEFAULT 0.0,
    status ENUM('available', 'unavailable', 'archived') DEFAULT 'available',
    added_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
    FOREIGN KEY (added_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =============================================================
-- Borrowings Table
-- =============================================================
CREATE TABLE borrowings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    book_id INT NOT NULL,
    issued_by INT,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    status ENUM('borrowed', 'returned', 'overdue', 'lost') DEFAULT 'borrowed',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    FOREIGN KEY (issued_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =============================================================
-- Reservations Table
-- =============================================================
CREATE TABLE reservations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    expected_date DATE,
    status ENUM('pending', 'fulfilled', 'cancelled', 'expired') DEFAULT 'pending',
    notes TEXT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =============================================================
-- Fines Table
-- =============================================================
CREATE TABLE fines (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    borrowing_id INT,
    amount DECIMAL(10,2) NOT NULL,
    reason VARCHAR(255),
    status ENUM('unpaid', 'paid', 'waived') DEFAULT 'unpaid',
    issued_date DATE DEFAULT (CURRENT_DATE),
    paid_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (borrowing_id) REFERENCES borrowings(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =============================================================
-- Payments Table
-- =============================================================
CREATE TABLE payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    fine_id INT,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('cash', 'card', 'online', 'transfer') DEFAULT 'cash',
    reference_no VARCHAR(100),
    status ENUM('pending', 'completed', 'failed', 'refunded') DEFAULT 'completed',
    paid_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (fine_id) REFERENCES fines(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =============================================================
-- Notifications Table
-- =============================================================
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    type ENUM('info', 'success', 'warning', 'danger') DEFAULT 'info',
    icon VARCHAR(80) DEFAULT 'bi-bell',
    is_read TINYINT(1) DEFAULT 0,
    link VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =============================================================
-- Activity Logs Table
-- =============================================================
CREATE TABLE activity_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100) NOT NULL,
    description TEXT,
    ip_address VARCHAR(45),
    user_agent VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =============================================================
-- Reports Table
-- =============================================================
CREATE TABLE reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    type ENUM('borrowing', 'inventory', 'financial', 'user', 'custom') DEFAULT 'custom',
    data LONGTEXT,
    generated_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (generated_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =============================================================
-- Settings Table
-- =============================================================
CREATE TABLE settings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =============================================================
-- Default Data
-- =============================================================

-- Default Admin (password: admin123)
INSERT INTO users (full_name, email, username, password, role, status, email_verified) VALUES
('System Administrator', 'admin@pustakapro.edu.my', 'admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 'active', 1),
('Sarah Librarian', 'librarian@pustakapro.edu.my', 'librarian', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'librarian', 'active', 1),
('Ahmad Faiz', 'student@pustakapro.edu.my', 'student', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', 'active', 1);

UPDATE users SET matric_no='KBG2024001' WHERE username='student';

-- Default Categories
INSERT INTO categories (name, slug, description, icon) VALUES
('Computer Science', 'computer-science', 'Programming, algorithms, software engineering', 'bi-code-slash'),
('Mathematics', 'mathematics', 'Pure & applied mathematics', 'bi-calculator'),
('Engineering', 'engineering', 'All engineering disciplines', 'bi-gear'),
('Business', 'business', 'Management, finance, marketing', 'bi-briefcase'),
('Literature', 'literature', 'Fiction, novels, poetry', 'bi-book'),
('Science', 'science', 'Physics, chemistry, biology', 'bi-flask'),
('History', 'history', 'World history & culture', 'bi-clock-history'),
('Islamic Studies', 'islamic-studies', 'Religion & spirituality', 'bi-moon-stars');

-- Default Books
INSERT INTO books (isbn, title, author, publisher, publication_year, category_id, description, total_copies, available_copies, shelf_location, pages, rating) VALUES
('9780132350884', 'Clean Code', 'Robert C. Martin', 'Prentice Hall', 2008, 1, 'A Handbook of Agile Software Craftsmanship', 5, 4, 'A1-001', 464, 4.7),
('9780201633610', 'Design Patterns', 'Erich Gamma', 'Addison-Wesley', 1994, 1, 'Elements of Reusable Object-Oriented Software', 3, 2, 'A1-002', 395, 4.5),
('9780262033848', 'Introduction to Algorithms', 'Thomas H. Cormen', 'MIT Press', 2009, 1, 'Comprehensive textbook on algorithms', 4, 3, 'A1-003', 1312, 4.6),
('9780131103627', 'The C Programming Language', 'Brian Kernighan', 'Prentice Hall', 1988, 1, 'Classic C programming book', 6, 5, 'A1-004', 272, 4.5),
('9780134685991', 'Effective Java', 'Joshua Bloch', 'Addison-Wesley', 2017, 1, 'Best practices for Java platform', 3, 3, 'A1-005', 412, 4.7),
('9780321125217', 'Domain-Driven Design', 'Eric Evans', 'Addison-Wesley', 2003, 1, 'Tackling complexity in software', 2, 2, 'A1-006', 560, 4.4),
('9780471433347', 'Calculus', 'James Stewart', 'Cengage', 2015, 2, 'Early Transcendentals 8th Edition', 8, 6, 'B1-001', 1368, 4.5),
('9780321831170', 'Linear Algebra', 'David C. Lay', 'Pearson', 2015, 2, 'Linear Algebra and Its Applications', 5, 4, 'B1-002', 576, 4.3),
('9780470458365', 'Engineering Mechanics', 'J.L. Meriam', 'Wiley', 2012, 3, 'Statics and Dynamics', 6, 5, 'C1-001', 736, 4.4),
('9780132555050', 'Fluid Mechanics', 'Frank White', 'McGraw-Hill', 2011, 3, 'Fundamentals of fluid mechanics', 4, 3, 'C1-002', 864, 4.2),
('9780133507645', 'Principles of Marketing', 'Philip Kotler', 'Pearson', 2015, 4, 'Marketing essentials', 7, 6, 'D1-001', 720, 4.3),
('9780134741062', 'Financial Accounting', 'Walter T. Harrison', 'Pearson', 2017, 4, 'Financial accounting principles', 5, 4, 'D1-002', 768, 4.1),
('9780061120084', 'To Kill a Mockingbird', 'Harper Lee', 'HarperCollins', 1960, 5, 'Classic American novel', 10, 8, 'E1-001', 281, 4.8),
('9780743273565', 'The Great Gatsby', 'F. Scott Fitzgerald', 'Scribner', 1925, 5, 'American classic', 8, 7, 'E1-002', 180, 4.6),
('9780131103627', 'University Physics', 'Hugh D. Young', 'Pearson', 2015, 6, 'University Physics with Modern Physics', 5, 4, 'F1-001', 1632, 4.5);

-- Default Settings
INSERT INTO settings (setting_key, setting_value) VALUES
('site_name', 'PustakaPro Library System'),
('college_name', 'Kolej Breyer Gombak'),
('site_email', 'admin@pustakapro.edu.my'),
('site_phone', '+603-1234 5678'),
('site_address', 'Jalan Gombak, 53100 Gombak, Selangor'),
('borrow_duration_days', '14'),
('max_books_per_user', '5'),
('fine_per_day', '1.00'),
('currency', 'RM'),
('reservation_validity_days', '3');

-- Sample Notifications
INSERT INTO notifications (user_id, title, message, type, icon) VALUES
(3, 'Welcome to PustakaPro', 'Hi Ahmad, welcome to PustakaPro Library!', 'success', 'bi-stars'),
(3, 'New Books Available', '15 new books just arrived. Check them out!', 'info', 'bi-book'),
(2, 'Daily Report Ready', 'Your daily report is ready to view.', 'info', 'bi-graph-up'),
(1, 'System Update', 'PustakaPro has been updated to v1.0.0', 'success', 'bi-check-circle');

-- Sample Activity Logs
INSERT INTO activity_logs (user_id, action, description, ip_address) VALUES
(1, 'LOGIN', 'Admin logged in', '127.0.0.1'),
(2, 'BOOK_ADDED', 'Added new book: Clean Code', '127.0.0.1'),
(3, 'BORROW', 'Borrowed: Clean Code', '127.0.0.1');

-- Sample Borrowing
INSERT INTO borrowings (user_id, book_id, issued_by, borrow_date, due_date, status) VALUES
(3, 1, 2, CURRENT_DATE - INTERVAL 5 DAY, CURRENT_DATE + INTERVAL 9 DAY, 'borrowed'),
(3, 7, 2, CURRENT_DATE - INTERVAL 20 DAY, CURRENT_DATE - INTERVAL 6 DAY, 'overdue');

-- Sample Fine
INSERT INTO fines (user_id, borrowing_id, amount, reason, status) VALUES
(3, 2, 6.00, 'Late return - 6 days overdue', 'unpaid');
