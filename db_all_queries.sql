--=====================--
-- Basic Data Check
--=====================--
select * from books; -- 35
select * from branch; -- 5
select * from Employees; -- 11
select * from Issued_Status; --35
select * from Members; -- 12
select * from Return_Status; -- 18

--=====================--
-- CRUD Operation
--=====================--

-------------------------------------
-- Task 1. Create a New Book Record 
-------------------------------------
/*
"978-1-60129-456-2', 
'To Kill a Mockingbird', 
'Classic', 6.00, 
'yes', 'Harper Lee', 
'J.B. Lippincott & Co.')"
*/


INSERT INTO Books VALUES (
		'978-1-60129-456-2', 
		'To Kill a Mockingbird', 
		'Classic', 
		6.00, 
		'yes', 
		'Harper Lee',
		'J.B. Lippincott & Co.'
);

select * from books; -- 36

-----------------------------------------------
-- Task 2: Update an Existing Member's Address
-----------------------------------------------

select * from Members WHERE member_id = 'C103' -- 789 Oak St

UPDATE members
SET member_address = '125 Oak St'
WHERE member_id = 'C103'; -- (1 row affected)

select * from Members WHERE member_id = 'C103' -- 125 Oak St

---------------------------------------------------------
-- Task 3: Delete a Record from the Issued Status Table 
---------------------------------------------------------

-- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.

DELETE FROM issued_status
WHERE   issued_id =   'IS107';
-- Msg 547, Level 16, State 0, Line 3 The DELETE statement conflicted with the REFERENCE constraint "fk_Issued_Status". The conflict occurred in database "P2_Library_Management", table "dbo.Return_Status", column 'issued_id'.

DELETE FROM Return_Status
WHERE   issued_id =   'IS107';

DELETE FROM issued_status
WHERE   issued_id =   'IS107';

-------------------------------------------------------------
-- Task 4: Retrieve All Books Issued by a Specific Employee 
-------------------------------------------------------------
-- Objective: Select all books issued by the employee with emp_id = 'E101'.

SELECT * 
FROM Issued_Status
WHERE issued_emp_id = 'E101'; -- 2

-------------------------------------------------------------
-- Task 5: List Members Who Have Issued More Than One Book
-------------------------------------------------------------
-- Objective: Use GROUP BY to find members who have issued more than one book.

SELECT 
	issued_member_id,
	COUNT(issued_member_id) AS 'total_book_issued'
FROM Issued_Status
GROUP BY issued_member_id
HAVING COUNT(issued_member_id) > 1
ORDER BY 2 DESC, 1

--===============================--
-- CTAS (Create Table As Select)
--===============================--

------------------------------------
-- Task 6: Create Summary Tables: 
------------------------------------
/*
Use CTAS to generate new tables based on query results 
each book and total book_issued_cnt**
*/

SELECT
	b.isbn,
	b.book_title,
	COUNT(ist.issued_id) AS no_issued
INTO book_cnt -- CTAS like facility in MSSQL
FROM Books b
JOIN Issued_Status ist
ON ist.issued_book_isbn = b.isbn
GROUP by b.isbn,book_title
ORDER BY 3 DESC;

--**********************************--
-- Basic Data Analysis & Findings
--**********************************--

-----------------------------------------------------
-- Task 7. Retrieve All Books in a Specific Category:
-----------------------------------------------------

SELECT * 
FROM Books
WHERE category = 'Classic';

-----------------------------------------------------
-- Task 8: Find Total Rental Income by Category:
-----------------------------------------------------

WITH CTE AS(
	SELECT
		b.category,
		COUNT(ist.issued_id) AS 'no_issued',
		SUM(b.rental_price) AS 'book_rent'
	FROM Books b
	JOIN Issued_Status ist
	ON ist.issued_book_isbn = b.isbn
	GROUP by 
		b.category
)
SELECT
	*,
	no_issued * book_rent AS 'total_rent'
FROM CTE
ORDER BY 2 DESC;

-------------------------------------------------------------
-- Task 9: List Members Who Registered in the Last 180 Days:
-------------------------------------------------------------

SELECT *
FROM Members
WHERE reg_date >= DATEADD(DAY, -180, GETDATE());

-- Task 10: List Employees with Their Branch Manager's Name and their branch details:

SELECT 
	e.emp_id,
	e.emp_name,
	e.position,
	e.branch_id AS e_branch,
	b.manager_id,
	m.emp_name
FROM Employees e
LEFT JOIN Branch b
	ON e.branch_id = b.branch_id
LEFT JOIN Employees m
	ON b.manager_id = m.emp_id;

--------------------------------------------------------------------------------
--Task 11. Create a Table of Books with Rental Price Above a Certain Threshold:
--------------------------------------------------------------------------------
SELECT *
INTO books_price_greater_than_seven
FROM Books
WHERE rental_price > 7;

-------------------------------------------------------
--Task 12: Retrieve the List of Books Not Yet Returned
-------------------------------------------------------
SELECT 
	ist.issued_id,
	ist.issued_member_id,
	ist.issued_book_name,
	ist.issued_date,
	rst.return_date
FROM Issued_Status ist
LEFT JOIN Return_Status rst
	ON ist.issued_id = rst.issued_id
WHERE rst.issued_id IS NULL;

------------------------------------------------
-- Task 13: Identify Members with Overdue Books
------------------------------------------------
/*
Write a query to identify members who have overdue books
assume a 30-day return period.
Display the member's_id, member's name, book title, issue date, and days overdue.
*/

SELECT 
	ist.issued_id AS 'issued no',
	ist.issued_member_id AS 'member id',
	mbr.member_name 'member name',
	ist.issued_book_name AS 'book name',
	ist.issued_date AS 'issue date',
	rst.return_date AS 'return date',
	CASE 
        WHEN rst.return_date IS NULL 
            THEN DATEDIFF(DAY, ist.issued_date, GETDATE()) - 30
        ELSE DATEDIFF(DAY, ist.issued_date, rst.return_date) - 30
    END AS [days overdue]
FROM Issued_Status ist
LEFT JOIN Members mbr
	ON mbr.member_id = ist.issued_member_id
LEFT JOIN Return_Status rst
	ON ist.issued_id = rst.issued_id
WHERE 
	(rst.return_date IS NULL AND DATEDIFF(DAY, ist.issued_date, GETDATE()) > 30)
	OR 
	(rst.return_date IS NOT NULL AND rst.return_date > DATEADD(DAY, +30, ist.issued_date))
ORDER BY 2;

------------------------------------------
-- Task 14: Update Book Status on Return
------------------------------------------
/* 
Write a query to update the status of books in the books table to "Yes"
when they are returned (based on entries in the return_status table). 
*/

CREATE PROCEDURE add_return_records
    @p_return_id VARCHAR(20),
    @p_issued_id VARCHAR(20),
    @p_book_quality VARCHAR(16)
AS
BEGIN
    SET NOCOUNT ON; -- prevents "x rows affected" messages

    DECLARE @v_isbn VARCHAR(20);
    DECLARE @v_book_name VARCHAR(75);

    -- Insert into return_status
    INSERT INTO Return_Status (return_id, issued_id, return_date, book_quality)
    VALUES (@p_return_id, @p_issued_id, GETDATE(), @p_book_quality);

    -- Fetch isbn and book name into local variables
    SELECT 
        @v_isbn = issued_book_isbn,
        @v_book_name = issued_book_name
    FROM Issued_Status
    WHERE issued_id = @p_issued_id;

    -- Update books table
    UPDATE Books
    SET status = 'yes'
    WHERE isbn = @v_isbn;

    -- Print message (SQL Server uses PRINT, postgre uses RAISE NOTICE)
    PRINT 'Thank you for returning the book: ' + @v_book_name;
END;
GO

-- Testing SP

SELECT * FROM books
WHERE isbn = '978-0-307-58837-1'; -- status = no

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-307-58837-1'; -- issued_id = IS135

SELECT * FROM return_status
WHERE issued_id = 'IS135'; -- no return status

SELECT * FROM return_status
WHERE issued_id = 'IS140'; -- no return status

-- calling SP
EXEC add_return_records 
    @p_return_id = 'RS138', 
    @p_issued_id = 'IS135', 
    @p_book_quality = 'Good'; 
--Thank you for returning the book: Sapiens: A Brief History of Humankind

SELECT * FROM return_status
WHERE issued_id = 'IS135'; -- return status visible

-- calling SP
EXEC add_return_records
    @p_return_id = 'RS148', 
    @p_issued_id = 'IS140', 
    @p_book_quality = 'Bad';
--Thank you for returning the book: Animal Farm

SELECT * FROM return_status
WHERE issued_id = 'IS140'; -- return status visible

-------------------------------------
--Task 15: Branch Performance Report
-------------------------------------
/*
Create a query that generates a performance report for each branch, 
showing the 
	number of books issued, 
	the number of books returned, 
	the total revenue generated from book rentals.
*/

SELECT 
	e.branch_id,
	br.manager_id,
	COUNT(ist.issued_id) AS 'Issued Book',
	COUNT(CASE WHEN rst.return_date IS NOT NULL THEN rst.issued_id END) AS 'Returned Book',
	SUM(bs.rental_price) AS 'total rent'
FROM Issued_Status ist
LEFT JOIN Employees e
	ON ist.issued_emp_id = e.emp_id
LEFT JOIN Return_Status rst
	ON rst.issued_id = ist.issued_id
LEFT JOIN Branch br
	ON br.branch_id = e.branch_id
LEFT JOIN Books bs
	ON bs.isbn = ist.issued_book_isbn
GROUP BY
	e.branch_id,
	br.manager_id
ORDER BY
	'Issued Book' DESC,
	'Returned Book' DESC
	
---------------------------------------------------
-- Task 16: CTAS: Create a Table of Active Members
---------------------------------------------------
/*
Use the CREATE TABLE AS (CTAS) statement to create a new table active_members 
containing members who have issued at least one book in date >= 2024-04-09.
*/

SELECT
	member_id,
	member_name
INTO active_members_after_april
FROM Members
WHERE member_id IN (
SELECT DISTINCT 
	issued_member_id
FROM Issued_Status
WHERE issued_date >= '2024-04-09')

---------------------------------------------------------------
-- Task 17: Find Employees with the Most Book Issues Processed
---------------------------------------------------------------
/*
Write a query to find the top 3 employees who have processed the most book issues. 
Display the 
	employee name,
	number of books processed,
	and their branch.
*/

SELECT TOP 3
	ist.issued_emp_id,
	e.emp_name,
	e.branch_id,
	COUNT(ist.issued_emp_id) AS 'TOTAL books processed'
FROM Issued_Status ist
LEFT JOIN Employees e
	ON e.emp_id = ist.issued_emp_id
GROUP BY 
	ist.issued_emp_id,
	e.emp_name,
	e.branch_id
ORDER BY 3 DESC

---------------------------------------------------------------
--Task 18: Create a stored procedure to manage the status of books in a library system. 
---------------------------------------------------------------
/*
Description: Write a stored procedure that updates the status of a book in the library based on its issuance. 
The procedure should function as follows: 
	The stored procedure should take the book_id as an input parameter. 
	The procedure should first check if the book is available (status = 'yes'). 
	If the book is available, it should be issued, and the status in the books table should be updated to 'no'. 
	If the book is not available (status = 'no'), 
	the procedure should return an error message indicating that the book is currently not available.
*/

CREATE PROCEDURE add_return_records
    @p_return_id VARCHAR(20),
    @p_issued_id VARCHAR(20),
    @p_book_quality VARCHAR(16)
AS
BEGIN
    SET NOCOUNT ON; -- prevents "x rows affected" messages

    DECLARE @v_isbn VARCHAR(20);
    DECLARE @v_book_name VARCHAR(75);

    -- Insert into return_status
    INSERT INTO Return_Status (return_id, issued_id, return_date, book_quality)
    VALUES (@p_return_id, @p_issued_id, GETDATE(), @p_book_quality);

    -- Fetch isbn and book name into local variables
    SELECT 
        @v_isbn = issued_book_isbn,
        @v_book_name = issued_book_name
    FROM Issued_Status
    WHERE issued_id = @p_issued_id;

    -- Update books table
    UPDATE Books
    SET status = 'yes'
    WHERE isbn = @v_isbn;

    -- Print message (SQL Server uses PRINT, postgre uses RAISE NOTICE)
    PRINT 'Thank you for returning the book: ' + @v_book_name;
END;
GO