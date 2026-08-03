-- Creating Books Table
DROP TABLE IF EXISTS Books;
GO
CREATE TABLE Books (
		isbn VARCHAR(20) PRIMARY KEY,  --PK of fk_Books
		book_title VARCHAR(75),
		category VARCHAR(30),
		rental_price DECIMAL(18,4),
		status VARCHAR(15),
		author VARCHAR(35),
		publisher VARCHAR(35)
);
GO

-- Creating Branch Table
DROP TABLE IF EXISTS Branch;
GO
CREATE TABLE Branch (
		branch_id VARCHAR(10) PRIMARY KEY, -- PK of fk_Branch
		manager_id VARCHAR(10),
		branch_address VARCHAR(100),
		contact_no VARCHAR(15)
);
GO

-- Creating Employees Table
DROP TABLE IF EXISTS Employees;
GO
CREATE TABLE Employees (
		emp_id VARCHAR(10) PRIMARY KEY, -- PK of fk_Employees
		emp_name VARCHAR(30),
		position VARCHAR(30),
		salary DECIMAL(18,4),
		branch_id VARCHAR(10) --FK
);
GO

-- Creating Issued_Status Table
DROP TABLE IF EXISTS Issued_Status;
GO
CREATE TABLE Issued_Status (
		issued_id VARCHAR(20) PRIMARY KEY, -- fk_Issued_Status
		issued_member_id VARCHAR(20), -- FK
		issued_book_name VARCHAR(75),
		issued_date DATE,
		issued_book_isbn VARCHAR(20), --FK
		issued_emp_id VARCHAR(10) --FK
);
GO

-- Creating Members Table
DROP TABLE IF EXISTS Members;
GO
CREATE TABLE Members (
		member_id VARCHAR(20) PRIMARY KEY, -- PK of fk_issued_member_id
		member_name VARCHAR(35),
		member_address VARCHAR(75),
		reg_date DATE
);
GO

-- Creating Return_Status Table
DROP TABLE IF EXISTS Return_Status;
GO
CREATE TABLE Return_Status (
		return_id VARCHAR(20) PRIMARY KEY,
		issued_id VARCHAR(20), -- FK
		return_book_name VARCHAR(75),
		return_date DATE,
		return_book_isbn VARCHAR(20)
);
GO

ALTER TABLE return_status
ADD book_quality VARCHAR(15) DEFAULT('Good');

-- FOREIGN KEY
ALTER TABLE [dbo].[Issued_Status]
ADD CONSTRAINT fk_Members
FOREIGN KEY (issued_member_id)
REFERENCES [dbo].[Members](member_id);

ALTER TABLE [dbo].[Issued_Status]
ADD CONSTRAINT fk_Books
FOREIGN KEY (issued_book_isbn)
REFERENCES [dbo].[Books](isbn);

ALTER TABLE [dbo].[Issued_Status]
ADD CONSTRAINT fk_Employees
FOREIGN KEY (issued_emp_id)
REFERENCES [dbo].[Employees](emp_id);

ALTER TABLE [dbo].[Employees]
ADD CONSTRAINT fk_Branch
FOREIGN KEY (branch_id)
REFERENCES [dbo].[Branch](branch_id);

ALTER TABLE [dbo].[Return_Status]
ADD CONSTRAINT fk_Issued_Status
FOREIGN KEY (issued_id)
REFERENCES [dbo].[Issued_Status](issued_id);