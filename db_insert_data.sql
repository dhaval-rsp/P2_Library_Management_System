SET DATEFORMAT dmy; -- setting date format because csv file contains DD-MM-YY format [ms sql server compatability]

BULK INSERT [dbo].[Books]
FROM 'F:\SQL_Projects\P2_Library_Management_System\csv\books.csv'
WITH (
FORMAT = 'CSV',
FIRSTROW = 2,
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
TABLOCK
);

BULK INSERT [dbo].[Branch]
FROM 'F:\SQL_Projects\P2_Library_Management_System\csv\branch.csv'
WITH (
FORMAT = 'CSV',
FIRSTROW = 2,
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
TABLOCK
);

BULK INSERT [dbo].[Employees]
FROM 'F:\SQL_Projects\P2_Library_Management_System\csv\employees.csv'
WITH (
FORMAT = 'CSV',
FIRSTROW = 2,
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
TABLOCK
);

BULK INSERT [dbo].[Issued_Status]
FROM 'F:\SQL_Projects\P2_Library_Management_System\csv\issued_status.csv'
WITH (
FORMAT = 'CSV',
FIRSTROW = 2,
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
TABLOCK
);

BULK INSERT [dbo].[Members]
FROM 'F:\SQL_Projects\P2_Library_Management_System\csv\members.csv'
WITH (
FORMAT = 'CSV',
FIRSTROW = 2,
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
TABLOCK
);

BULK INSERT [dbo].[Return_Status]
FROM 'F:\SQL_Projects\P2_Library_Management_System\csv\return_status.csv'
WITH (
FORMAT = 'CSV',
FIRSTROW = 2,
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
TABLOCK
);