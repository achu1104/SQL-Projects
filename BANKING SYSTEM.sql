CREATE DATABASE IF NOT EXISTS bank_db;
USE bank_db;

CREATE TABLE Branches (
  branch_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100), city VARCHAR(50)
);

CREATE TABLE Customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100), email VARCHAR(100) UNIQUE
);

CREATE TABLE Accounts (
  account_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT, branch_id INT, balance DECIMAL(14,2) DEFAULT 0,
  account_type ENUM('Saving','Current') DEFAULT 'Saving',
  FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
  FOREIGN KEY (branch_id) REFERENCES Branches(branch_id)
);

CREATE TABLE Transactions (
  txn_id INT AUTO_INCREMENT PRIMARY KEY,
  account_id INT, txn_date DATETIME DEFAULT CURRENT_TIMESTAMP,
  amount DECIMAL(14,2), txn_type ENUM('Credit','Debit'),
  description VARCHAR(200),
  FOREIGN KEY (account_id) REFERENCES Accounts(account_id)
);
sql
Copy code
INSERT INTO Branches (name,city) VALUES ('MG Road Branch','Bengaluru'),('Park Street','Kolkata');
INSERT INTO Customers (name,email) VALUES ('Suresh Rao','suresh@example.com'),('Maya Singh','maya@example.com');
INSERT INTO Accounts (customer_id,branch_id,balance,account_type) VALUES (1,1,50000.00,'Saving'),(2,2,150000.00,'Current');
INSERT INTO Transactions (account_id,amount,txn_type,description) VALUES (1,10000.00,'Credit','Salary'),(1,2000.00,'Debit','ATM Withdrawal');
Sample queries:

sql
Copy code
-- Current balance
SELECT a.account_id, c.name, a.balance FROM Accounts a JOIN Customers c ON a.customer_id=c.customer_id WHERE a.account_id=1;

-- High-value transactions in last month
SELECT * FROM Transactions WHERE txn_date >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH) AND amount>50000;

-- Transfer example (wrap in transaction)
START TRANSACTION;
UPDATE Accounts SET balance=balance-5000 WHERE account_id=1 AND balance>=5000;
UPDATE Accounts SET balance=balance+5000 WHERE account_id=2;
INSERT INTO Transactions (account_id,amount,txn_type,description) VALUES (1,5000,'Debit','Transfer to acc2'),(2,5000,'Credit','Transfer from acc1');
COMMIT;

-- Customer summary
SELECT c.name, COUNT(a.account_id) num_accounts, SUM(a.balance) total_balance
FROM Customers c JOIN Accounts a ON c.customer_id=a.customer_id
GROUP BY c.customer_id;