CREATE DATABASE IF NOT EXISTS library_system;
USE library_system;

CREATE TABLE Books (
  book_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(200),
  author VARCHAR(100),
  isbn VARCHAR(20),
  copies INT DEFAULT 1
);

CREATE TABLE Members (
  member_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100), email VARCHAR(100) UNIQUE, joined DATE
);

CREATE TABLE BorrowRecords (
  borrow_id INT AUTO_INCREMENT PRIMARY KEY,
  member_id INT,
  book_id INT,
  borrow_date DATE,
  due_date DATE,
  return_date DATE,
  FOREIGN KEY (member_id) REFERENCES Members(member_id),
  FOREIGN KEY (book_id) REFERENCES Books(book_id)
);
sql
Copy code
INSERT INTO Books (title,author,isbn,copies) VALUES
('Clean Code','Robert C. Martin','9780132350884',3),
('Head First SQL','Lynn Beighley','9780596526849',2);

INSERT INTO Members (name,email,joined) VALUES
('Sana Patel','sana@example.com','2024-09-05'),('Vikram Rao','vikram@example.com','2025-01-12');

INSERT INTO BorrowRecords (member_id,book_id,borrow_date,due_date) VALUES
(1,1,'2025-10-10','2025-10-24'),(2,2,'2025-11-01','2025-11-15');
Sample queries:

sql
Copy code
-- Currently borrowed books
SELECT m.name,b.title,br.borrow_date,br.due_date
FROM BorrowRecords br JOIN Members m ON br.member_id=m.member_id
JOIN Books b ON br.book_id=b.book_id
WHERE br.return_date IS NULL;

-- Overdue list
SELECT m.name,b.title,DATEDIFF(CURDATE(),br.due_date) days_overdue
FROM BorrowRecords br JOIN Members m ON br.member_id=m.member_id
JOIN Books b ON br.book_id=b.book_id
WHERE br.return_date IS NULL AND br.due_date < CURDATE();

-- Available copies
SELECT title, copies - COALESCE(borrowed.count,0) available
FROM Books
LEFT JOIN (SELECT book_id,COUNT(*) count FROM BorrowRecords WHERE return_date IS NULL GROUP BY book_id) borrowed
ON Books.book_id=borrowed.book_id;

-- Popular books
SELECT b.title, COUNT(*) times_borrowed
FROM BorrowRecords br JOIN Books b ON br.book_id=b.book_id
GROUP BY b.book_id ORDER BY times_borrowed DESC LIMIT 10;

-- Add trigger to decrement copies on borrow (example)
DELIMITER //
CREATE TRIGGER tr_before_borrow BEFORE INSERT ON BorrowRecords
FOR EACH ROW
BEGIN
  UPDATE Books SET copies = copies - 1 WHERE book_id = NEW.book_id;
END;
//
DELIMITER ;