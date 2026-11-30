-- ============================================================
-- Problem 2 : Library database (DDL) - Lab 4 tables + Lab 5 review table
-- Run: mysql -u root -p < problem2_DDL.sql
-- ============================================================
DROP DATABASE IF EXISTS library;
CREATE DATABASE library CHARACTER SET utf8mb4;
USE library;

CREATE TABLE author (
    author_id INT          AUTO_INCREMENT PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    country   VARCHAR(50)
);

CREATE TABLE publisher (
    publisher_id INT          AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    country      VARCHAR(50)
);

CREATE TABLE category (
    category_id INT          AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL
);

CREATE TABLE book (
    book_id      INT           AUTO_INCREMENT PRIMARY KEY,
    title        VARCHAR(150)  NOT NULL,
    price        DECIMAL(8,2)  NOT NULL,
    publish_year INT,
    author_id    INT           NOT NULL,
    publisher_id INT           NOT NULL,
    category_id  INT           NOT NULL,
    -- deleting an author deletes all of his/her books (as in Lab 3)
    FOREIGN KEY (author_id)    REFERENCES author(author_id)       ON DELETE CASCADE,
    FOREIGN KEY (publisher_id) REFERENCES publisher(publisher_id),
    FOREIGN KEY (category_id)  REFERENCES category(category_id)
);

CREATE TABLE `member` (
    member_id INT          AUTO_INCREMENT PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    email     VARCHAR(100) UNIQUE,
    join_date DATE
);

CREATE TABLE loan (
    loan_id     INT  AUTO_INCREMENT PRIMARY KEY,
    book_id     INT  NOT NULL,
    member_id   INT  NOT NULL,
    loan_date   DATE NOT NULL,
    return_date DATE NULL,                -- NULL = still borrowed
    -- deleting a book deletes its loans
    FOREIGN KEY (book_id)   REFERENCES book(book_id)       ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES `member`(member_id)
);

-- Lab 5: a member gives a book a rating from 1 to 5
CREATE TABLE review (
    review_id   INT     AUTO_INCREMENT PRIMARY KEY,
    book_id     INT     NOT NULL,
    member_id   INT     NOT NULL,
    rating      TINYINT NOT NULL,
    review_date DATE    NOT NULL,
    CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1 AND 5),
    -- a member can review a book only once
    CONSTRAINT uq_review_book_member UNIQUE (book_id, member_id),
    -- deleting a book deletes its reviews
    FOREIGN KEY (book_id)   REFERENCES book(book_id)       ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES `member`(member_id)
);

-- Bonus: the join of the catalogue page saved as a view (used by F2.1 and F2.3)
CREATE VIEW book_details AS
SELECT b.book_id, b.title, b.price, b.publish_year,
       a.author_id,    a.name AS author,    a.country AS author_country,
       p.publisher_id, p.name AS publisher, p.country AS publisher_country,
       c.category_id,  c.name AS category
FROM book b
JOIN author    a ON b.author_id    = a.author_id
JOIN publisher p ON b.publisher_id = p.publisher_id
JOIN category  c ON b.category_id  = c.category_id;
