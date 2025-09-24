/* CREATING A DATABASE*/

CREATE DATABASE library_management;
USE library_management;

/* 
Table: members it 
 Stores library members
 */

CREATE TABLE members (
  `member_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `first_name` VARCHAR(100) NOT NULL,
  `last_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `phone` VARCHAR(30) DEFAULT NULL,
  `joined_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`member_id`),
  UNIQUE KEY `uq_members_email` (`email`)
) ;

/*
 Table: library_cards
 One-to-one relationship with members: each member has at most one card
*/

CREATE TABLE library_cards (
  `card_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `member_id` INT UNSIGNED NOT NULL,
  `card_number` VARCHAR(30) NOT NULL,
  `issued_at` DATE NOT NULL DEFAULT (CURRENT_DATE),
  `expires_at` DATE DEFAULT NULL,
  PRIMARY KEY (`card_id`),
  UNIQUE KEY `uq_card_number` (`card_number`),
  UNIQUE KEY `uq_library_cards_member_id` (`member_id`),
  CONSTRAINT `fk_library_cards_member` FOREIGN KEY (`member_id`) REFERENCES `members`(`member_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ;

/*
 Table: authors
*/

CREATE TABLE authors (
  `author_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `first_name` VARCHAR(100) NOT NULL,
  `last_name` VARCHAR(100) NOT NULL,
  `bio` TEXT,
  PRIMARY KEY (`author_id`)
) ;

/*
 Table: categories
 Book categories/genres
*/

CREATE TABLE categories (
  `category_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `description` TEXT,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uq_categories_name` (`name`)
) ;

/*
 Table: books
 Logical book record (one entry per title edition)
*/

CREATE TABLE books (
  `book_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(255) NOT NULL,
  `isbn` VARCHAR(20) DEFAULT NULL,
  `publisher` VARCHAR(255) DEFAULT NULL,
  `published_year` YEAR DEFAULT NULL,
  `summary` TEXT,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`book_id`),
  UNIQUE KEY `uq_books_isbn` (`isbn`)
) ;

/*
 Table: book_authors 
 many-to-many between books and authors
*/

CREATE TABLE book_authors (
  `book_id` INT UNSIGNED NOT NULL,
  `author_id` INT UNSIGNED NOT NULL,
  `author_order` SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (`book_id`,`author_id`),
  CONSTRAINT `fk_book_authors_book` FOREIGN KEY (`book_id`) REFERENCES `books`(`book_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_book_authors_author` FOREIGN KEY (`author_id`) REFERENCES `authors`(`author_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ;

/*
 Table: book_categories (many-to-many: books <-> categories)
*/

CREATE TABLE book_categories (
  `book_id` INT UNSIGNED NOT NULL,
  `category_id` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`book_id`,`category_id`),
  CONSTRAINT `fk_book_categories_book` FOREIGN KEY (`book_id`) REFERENCES `books`(`book_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_book_categories_category` FOREIGN KEY (`category_id`) REFERENCES `categories`(`category_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ;

/*
 Table: book_copies
 Physical copies of a book (one-to-many: books -> copies)
 Each physical copy can be loaned individually
 */
 
CREATE TABLE book_copies (
  `copy_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `book_id` INT UNSIGNED NOT NULL,
  `barcode` VARCHAR(50) NOT NULL,
  `acquired_at` DATE DEFAULT NULL,
  `condition` VARCHAR(50) DEFAULT 'Good',
  `location` VARCHAR(100) DEFAULT NULL,
  `is_available` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`copy_id`),
  UNIQUE KEY `uq_book_copies_barcode` (`barcode`),
  KEY `idx_book_copies_book_id` (`book_id`),
  CONSTRAINT `fk_book_copies_book` FOREIGN KEY (`book_id`) REFERENCES `books`(`book_id`) ON DELETE CASCADE ON UPDATE CASCADE
);

/*
 Table: loans
 Tracks when a member borrows a specific book copy
 One-to-many: members -> loans; book_copies -> loans
*/

CREATE TABLE loans (
  `loan_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `copy_id` INT UNSIGNED NOT NULL,
  `member_id` INT UNSIGNED NOT NULL,
  `loaned_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `due_at` DATETIME NOT NULL,
  `returned_at` DATETIME DEFAULT NULL,
  `status` ENUM('on_loan','returned','lost','overdue') NOT NULL DEFAULT 'on_loan',
  PRIMARY KEY (`loan_id`),
  KEY `idx_loans_copy_id` (`copy_id`),
  KEY `idx_loans_member_id` (`member_id`),
  CONSTRAINT `fk_loans_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies`(`copy_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_loans_member` FOREIGN KEY (`member_id`) REFERENCES `members`(`member_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ;

/*
 Table: fines
 tracks fines issued to members for late returns or lost books
 */
 
CREATE TABLE  fines (
  `fine_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `member_id` INT UNSIGNED NOT NULL,
  `loan_id` INT UNSIGNED DEFAULT NULL,
  `amount` DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  `issued_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `paid` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`fine_id`),
  KEY `idx_fines_member_id` (`member_id`),
  CONSTRAINT `fk_fines_member` FOREIGN KEY (`member_id`) REFERENCES `members`(`member_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_fines_loan` FOREIGN KEY (`loan_id`) REFERENCES `loans`(`loan_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ;

/*
 staff table it manages library staff)
*/

CREATE TABLE staff (
  `staff_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `first_name` VARCHAR(100) NOT NULL,
  `last_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `role` VARCHAR(100) DEFAULT 'librarian',
  `hired_at` DATE DEFAULT NULL,
  PRIMARY KEY (`staff_id`),
  UNIQUE KEY `uq_staff_email` (`email`)
) ;

/*
Indexes, views or stored procedures can be added as needed
 Example view: currently loaned copies
*/

CREATE OR REPLACE VIEW `view_current_loans` AS
SELECT l.loan_id, l.copy_id, b.book_id, bk.title, l.member_id, m.first_name, m.last_name, l.loaned_at, l.due_at
FROM loans l
JOIN book_copies b ON l.copy_id = b.copy_id
JOIN books bk ON b.book_id = bk.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.returned_at IS NULL AND l.status = 'on_loan';


