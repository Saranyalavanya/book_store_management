-- ============================================================
--  BOOKSTORE MANAGEMENT SYSTEM - FULL DATABASE SCHEMA v3
--  Compatible with XAMPP / MySQL 5.7+
-- ============================================================

CREATE DATABASE IF NOT EXISTS bookstore_db;
USE bookstore_db;

CREATE TABLE IF NOT EXISTS users (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    username   VARCHAR(100) NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,
    role       ENUM('admin','user') DEFAULT 'user',
    name       VARCHAR(150),
    email      VARCHAR(150) UNIQUE,
    phone      VARCHAR(20),
    address    TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categories (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS authors (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(150) NOT NULL,
    bio        TEXT,
    email      VARCHAR(150),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS books (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    title          VARCHAR(255) NOT NULL,
    isbn           VARCHAR(20) UNIQUE,
    author_id      INT,
    category_id    INT,
    price          DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    stock          INT NOT NULL DEFAULT 0,
    publisher      VARCHAR(150),
    published_year YEAR,
    description    TEXT,
    cover_color    VARCHAR(20) DEFAULT '#c8822a',
    cover_image    VARCHAR(500) DEFAULT NULL,
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id)   REFERENCES authors(id)    ON DELETE SET NULL,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS cart (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    book_id    INT NOT NULL,
    quantity   INT NOT NULL DEFAULT 1,
    added_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_cart (user_id, book_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS wishlist (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    book_id    INT NOT NULL,
    added_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_wish (user_id, book_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS orders (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    user_id        INT,
    total_amount   DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    status         ENUM('pending','confirmed','shipped','delivered','cancelled') DEFAULT 'pending',
    payment_method ENUM('cod','upi','card','netbanking') DEFAULT 'cod',
    payment_status ENUM('unpaid','paid') DEFAULT 'unpaid',
    address        TEXT,
    order_date     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS order_items (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    order_id   INT NOT NULL,
    book_id    INT NOT NULL,
    quantity   INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id)  ON DELETE CASCADE,
    FOREIGN KEY (book_id)  REFERENCES books(id)   ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS notifications (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT,
    title      VARCHAR(200) NOT NULL,
    message    TEXT NOT NULL,
    is_read    TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────
--  SAMPLE DATA
-- ─────────────────────────────────────────

INSERT INTO users (username, password, role, name, email, phone) VALUES
('admin',  'admin123', 'admin', 'Administrator',  'admin@bookshelf.com',  '9000000001'),
('arjun',  'user123',  'user',  'Arjun Krishnan', 'arjun@email.com',      '9876543210'),
('priya',  'user123',  'user',  'Priya Suresh',   'priya@email.com',      '9876543211'),
('rahul',  'user123',  'user',  'Rahul Mehta',    'rahul@email.com',      '9876543212');

INSERT INTO categories (name, description) VALUES
('Fiction',      'Novels and short story collections'),
('Non-Fiction',  'Biographies, self-help, and reference'),
('Science',      'Physics, biology, chemistry, and more'),
('Technology',   'Programming, AI, and computer science'),
('History',      'World and regional historical accounts'),
('Children',     'Books for young readers'),
('Mystery',      'Thrillers, crime, and detective fiction'),
('Self-Help',    'Personal development and motivation');

INSERT INTO authors (name, bio, email) VALUES
('George Orwell',      'English novelist and critic known for dystopian fiction.',         'orwell@example.com'),
('J.K. Rowling',       'Author of the iconic Harry Potter fantasy series.',                'jkr@example.com'),
('Stephen Hawking',    'Theoretical physicist and cosmologist.',                           'hawking@example.com'),
('Yuval Noah Harari',  'Israeli public intellectual and bestselling author.',              'harari@example.com'),
('Robert C. Martin',   'Software engineer known as Uncle Bob.',                            'unclebob@example.com'),
('Chetan Bhagat',      'Indian author and columnist.',                                     'chetan@example.com'),
('Agatha Christie',    'Queen of Crime, most published mystery novelist in history.',      'agatha@example.com'),
('Paulo Coelho',       'Brazilian lyricist and novelist.',                                 'paulo@example.com'),
('Ruskin Bond',        'Beloved Indian author known for nature and hill station stories.', 'ruskin@example.com'),
('Dan Brown',          'American author of thriller novels.',                              'dan@example.com'),
('Malcolm Gladwell',   'Canadian journalist and bestselling author.',                      'malcolm@example.com'),
('James Clear',        'Author of Atomic Habits and productivity expert.',                 'james@example.com'),
('Roald Dahl',         'British author of childrens books and adult short stories.',       'roald@example.com'),
('Arthur C. Clarke',   'Science fiction writer and futurist.',                             'clarke@example.com'),
('R.K. Narayan',       'Indian author known for Malgudi Days.',                            'rkn@example.com');

INSERT INTO books (title, isbn, author_id, category_id, price, stock, publisher, published_year, description, cover_color, cover_image) VALUES
-- FICTION
('1984',                          '9780451524935', 1,  1, 299, 50, 'Secker & Warburg',  1949, 'A dystopian social science fiction novel set in a totalitarian society.',         '#8B4513', 'https://covers.openlibrary.org/b/isbn/9780451524935-L.jpg'),
('Animal Farm',                   '9780451526342', 1,  1, 199, 40, 'Secker & Warburg',  1945, 'An allegorical novella reflecting events leading up to the Russian Revolution.',  '#2E4A6B', 'https://covers.openlibrary.org/b/isbn/9780451526342-L.jpg'),
('Harry Potter & Sorcerer Stone', '9780590353427', 2,  1, 399, 60, 'Bloomsbury',        1997, 'The first book in the Harry Potter series — a magical adventure begins.',         '#7B2D8B', 'https://covers.openlibrary.org/b/isbn/9780590353427-L.jpg'),
('Harry Potter & Chamber Secrets','9780439064873', 2,  1, 399, 55, 'Bloomsbury',        1998, 'Harry returns for his second year at Hogwarts and uncovers a dark mystery.',      '#1B5E20', 'https://covers.openlibrary.org/b/isbn/9780439064873-L.jpg'),
('The Alchemist',                 '9780062315007', 8,  1, 299, 42, 'HarperOne',         1988, 'A philosophical novel about following your personal legend and destiny.',         '#D4AC0D', 'https://covers.openlibrary.org/b/isbn/9780062315007-L.jpg'),
('2 States',                      '9788129115300', 6,  1, 250, 55, 'Rupa Publications', 2009, 'A love story about cultural differences in India.',                               '#C0392B', 'https://covers.openlibrary.org/b/isbn/9788129115300-L.jpg'),
('Five Point Someone',            '9788129104595', 6,  1, 225, 48, 'Rupa Publications', 2004, 'A story of three friends struggling through IIT and what not to do at IIT.',    '#2980B9', 'https://covers.openlibrary.org/b/isbn/9788129104595-L.jpg'),
-- NON-FICTION
('Sapiens',                       '9780062316097', 4,  2, 450, 45, 'Harper Collins',    2011, 'A brief history of humankind from Stone Age to the modern era.',                 '#6E2C00', 'https://covers.openlibrary.org/b/isbn/9780062316097-L.jpg'),
('Homo Deus',                     '9780062464316', 4,  2, 420, 30, 'Harper Collins',    2015, 'A brief history of tomorrow — what lies ahead for humanity?',                   '#1B4F72', 'https://covers.openlibrary.org/b/isbn/9780062464316-L.jpg'),
('Tipping Point',                 '9780316346627', 11, 2, 350, 38, 'Little Brown',      2000, 'How little things can make a big difference — the science of social epidemics.', '#145A32', 'https://covers.openlibrary.org/b/isbn/9780316346627-L.jpg'),
('Outliers',                      '9780316017923', 11, 2, 380, 33, 'Little Brown',      2008, 'The story of success and what makes high-achievers different.',                  '#4A235A', 'https://covers.openlibrary.org/b/isbn/9780316017923-L.jpg'),
-- SCIENCE
('A Brief History of Time',       '9780553380163', 3,  3, 349, 35, 'Bantam Books',      1988, 'A landmark volume in science writing about cosmology and the universe.',         '#1A5276', 'https://covers.openlibrary.org/b/isbn/9780553380163-L.jpg'),
('The Universe in a Nutshell',    '9780553802023', 3,  3, 399, 28, 'Bantam Books',      2001, 'Stephen Hawking explores the cutting edge of theoretical physics.',               '#154360', 'https://covers.openlibrary.org/b/isbn/9780553802023-L.jpg'),
('Childhood End',                 '9780345444059', 14, 3, 275, 22, 'Del Rey',           1953, 'Arthur C. Clarke imagines the ultimate destiny of the human race.',              '#1C2833', 'https://covers.openlibrary.org/b/isbn/9780345444059-L.jpg'),
-- TECHNOLOGY
('Clean Code',                    '9780132350884', 5,  4, 599, 25, 'Prentice Hall',     2008, 'A handbook of agile software craftsmanship by Uncle Bob.',                       '#212121', 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg'),
('The Pragmatic Programmer',      '9780135957059', 5,  4, 649, 20, 'Addison-Wesley',    2019, 'Your journey to mastery — classic and updated for modern development.',           '#17202A', 'https://covers.openlibrary.org/b/isbn/9780135957059-L.jpg'),
('Design Patterns',               '9780201633610', 5,  4, 749, 18, 'Addison-Wesley',    1994, 'The Gang of Four book on reusable object-oriented design patterns.',             '#2C3E50', 'https://covers.openlibrary.org/b/isbn/9780201633610-L.jpg'),
-- HISTORY
('Malgudi Days',                  '9780140120660', 15, 5, 199, 60, 'Penguin Books',     1943, 'A collection of short stories set in the fictional South Indian town of Malgudi.','#784212', 'https://covers.openlibrary.org/b/isbn/9780140120660-L.jpg'),
('Discovery of India',            '9780195623598', 4,  5, 299, 40, 'Oxford Press',      1946, 'Jawaharlal Nehru traces the history of India from ancient times.',               '#6D4C41', 'https://covers.openlibrary.org/b/isbn/9780195623598-L.jpg'),
-- MYSTERY
('Murder on Orient Express',      '9780062693662', 7,  7, 249, 50, 'HarperCollins',     1934, 'Hercule Poirot investigates a murder on a snowbound Orient Express train.',      '#922B21', 'https://covers.openlibrary.org/b/isbn/9780062693662-L.jpg'),
('And Then There Were None',      '9780312330873', 7,  7, 229, 45, 'St. Martins Press', 1939, 'Ten strangers are lured to an island, and one by one they are murdered.',        '#7D3C98', 'https://covers.openlibrary.org/b/isbn/9780312330873-L.jpg'),
('The Da Vinci Code',             '9780307474278', 10, 7, 349, 55, 'Doubleday',         2003, 'Robert Langdon follows a trail of clues hidden in the works of Leonardo da Vinci.','#6E2C00', 'https://covers.openlibrary.org/b/isbn/9780307474278-L.jpg'),
('Angels and Demons',             '9781416525295', 10, 7, 329, 40, 'Pocket Books',      2000, 'Langdon uncovers a brotherhood plot to destroy the Vatican.',                    '#1A252F', 'https://covers.openlibrary.org/b/isbn/9781416525295-L.jpg'),
-- SELF-HELP
('Atomic Habits',                 '9780735211292', 12, 8, 499, 65, 'Avery Publishing',  2018, 'An easy and proven way to build good habits and break bad ones.',                '#E74C3C', 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg'),
('The Power of Habit',            '9781400069286', 11, 8, 399, 50, 'Random House',      2012, 'Why we do what we do in life and business.',                                     '#F39C12', 'https://covers.openlibrary.org/b/isbn/9781400069286-L.jpg'),
-- CHILDREN
('Charlie & Chocolate Factory',  '9780142410318', 13, 6, 279, 70, 'Puffin Books',      1964, 'Charlie wins a golden ticket to tour the mysterious chocolate factory.',          '#F1C40F', 'https://covers.openlibrary.org/b/isbn/9780142410318-L.jpg'),
('James and the Giant Peach',     '9780142410363', 13, 6, 249, 65, 'Puffin Books',      1961, 'James discovers a giant peach and embarks on a fantastic adventure.',            '#E67E22', 'https://covers.openlibrary.org/b/isbn/9780142410363-L.jpg'),
('The Blue Umbrella',             '9780143330295', 9,  6, 179, 80, 'Penguin India',     1974, 'Binya trades her family necklace for a beautiful blue umbrella in the hills.',   '#2980B9', 'https://covers.openlibrary.org/b/isbn/9780143330295-L.jpg');

INSERT INTO notifications (user_id, title, message) VALUES
(2, 'Welcome to BookShelf!',   'Hello Arjun! Browse thousands of books and enjoy seamless shopping.'),
(2, 'New Arrivals This Week',  'Check out our latest additions — Atomic Habits, Da Vinci Code and more!'),
(3, 'Welcome to BookShelf!',   'Hello Priya! Your account is ready. Start exploring our collection.'),
(4, 'Flash Sale — 20% Off',    'Use code BOOK20 on selected titles this weekend only!');
