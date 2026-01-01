/* 
    Demo: Choosing the "best" address per customer.
    SQL Server
*/

IF OBJECT_ID('dbo.CustomerAddress', 'U') IS NOT NULL
    DROP TABLE dbo.CustomerAddress;
GO

CREATE TABLE dbo.CustomerAddress
(
    AddressId        INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId       INT NOT NULL,
    Street           NVARCHAR(200) NULL,
    City             NVARCHAR(100) NULL,
    Country          NVARCHAR(50)  NULL,
    IsVerified       BIT NOT NULL,
    IsValid          BIT NOT NULL,
    UpdatedAtUtc     DATETIME2(0) NOT NULL
);
GO

INSERT INTO dbo.CustomerAddress
(
    CustomerId, Street, City, Country, IsVerified, IsValid, UpdatedAtUtc
)
VALUES
-- Customer 1: multiple candidates
(1, N'Main St 10', N'Berlin', N'DE', 0, 1, '2024-11-01'),
(1, N'Main St 10', N'Berlin', N'DE', 1, 1, '2024-10-01'),
(1, NULL,          N'Berlin', N'DE', 1, 1, '2024-12-01'), -- verified + newest, but incomplete

-- Customer 2: newest is invalid, so should be ignored
(2, N'King Rd 5',   N'London', N'UK', 0, 1, '2024-09-01'),
(2, N'King Rd 5',   N'London', N'UK', 1, 0, '2024-12-01'), -- invalid

-- Customer 3: single record
(3, N'Rue 1',       N'Paris',  N'FR', 1, 1, '2024-08-01');
GO

SELECT *
FROM dbo.CustomerAddress
ORDER BY CustomerId, UpdatedAtUtc DESC, AddressId DESC;
GO
