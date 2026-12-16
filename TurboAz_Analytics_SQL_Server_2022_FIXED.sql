/*
===============================================================================
TURBO.AZ - AUTOMOTIVE MARKET ANALYTICS
SQL Server Management Studio 2022 / T-SQL
Single-file setup: database + 10 tables + relationships + sample data
+ 1,000 listings + 40 analytical queries + validation checks.

IMPORTANT:
- This script is designed to be run as one file in SSMS.
- It intentionally contains NO GO statements.
- If the tables already exist, they are dropped and recreated.
  This resets the project tables and their data.
- The 1,000 listings are GENERATED SAMPLE DATA for learning/portfolio use.
  They are NOT claimed to be live or official Turbo.az listings.
===============================================================================
*/

SET NOCOUNT ON;

-------------------------------------------------------------------------------
-- 1. CREATE DATABASE
-------------------------------------------------------------------------------
IF DB_ID(N'TurboAzAnalytics') IS NULL
BEGIN
    EXEC(N'CREATE DATABASE TurboAzAnalytics');
END;

USE TurboAzAnalytics;

-------------------------------------------------------------------------------
-- 2. DROP OLD TABLES (dependency order) SO THE SCRIPT CAN BE RUN AGAIN
-------------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.Listings', N'U') IS NOT NULL DROP TABLE dbo.Listings;
IF OBJECT_ID(N'dbo.Cars', N'U') IS NOT NULL DROP TABLE dbo.Cars;
IF OBJECT_ID(N'dbo.Colors', N'U') IS NOT NULL DROP TABLE dbo.Colors;
IF OBJECT_ID(N'dbo.BodyTypes', N'U') IS NOT NULL DROP TABLE dbo.BodyTypes;
IF OBJECT_ID(N'dbo.TransmissionTypes', N'U') IS NOT NULL DROP TABLE dbo.TransmissionTypes;
IF OBJECT_ID(N'dbo.FuelTypes', N'U') IS NOT NULL DROP TABLE dbo.FuelTypes;
IF OBJECT_ID(N'dbo.Cities', N'U') IS NOT NULL DROP TABLE dbo.Cities;
IF OBJECT_ID(N'dbo.Sellers', N'U') IS NOT NULL DROP TABLE dbo.Sellers;
IF OBJECT_ID(N'dbo.Models', N'U') IS NOT NULL DROP TABLE dbo.Models;
IF OBJECT_ID(N'dbo.Brands', N'U') IS NOT NULL DROP TABLE dbo.Brands;

-------------------------------------------------------------------------------
-- 3. CREATE 10 TABLES
-------------------------------------------------------------------------------

-- 1) Brands: car manufacturers
CREATE TABLE dbo.Brands
(
    BrandID INT IDENTITY(1,1) CONSTRAINT PK_Brands PRIMARY KEY,
    BrandName NVARCHAR(60) NOT NULL CONSTRAINT UQ_Brands_BrandName UNIQUE,
    Country NVARCHAR(60) NOT NULL
);

-- 2) Models: models belong to one brand
CREATE TABLE dbo.Models
(
    ModelID INT IDENTITY(1,1) CONSTRAINT PK_Models PRIMARY KEY,
    BrandID INT NOT NULL,
    ModelName NVARCHAR(80) NOT NULL,
    CONSTRAINT FK_Models_Brands FOREIGN KEY (BrandID)
        REFERENCES dbo.Brands(BrandID),
    CONSTRAINT UQ_Models_Brand_Model UNIQUE (BrandID, ModelName)
);

-- 3) Sellers: private and dealer accounts
CREATE TABLE dbo.Sellers
(
    SellerID INT IDENTITY(1,1) CONSTRAINT PK_Sellers PRIMARY KEY,
    SellerName NVARCHAR(100) NOT NULL,
    SellerType NVARCHAR(20) NOT NULL,
    Phone NVARCHAR(25) NULL,
    RegistrationDate DATE NOT NULL,
    CONSTRAINT CK_Sellers_Type CHECK (SellerType IN (N'Private', N'Dealer'))
);

-- 4) Cities
CREATE TABLE dbo.Cities
(
    CityID INT IDENTITY(1,1) CONSTRAINT PK_Cities PRIMARY KEY,
    CityName NVARCHAR(60) NOT NULL CONSTRAINT UQ_Cities_CityName UNIQUE,
    RegionName NVARCHAR(60) NOT NULL
);

-- 5) Fuel types
CREATE TABLE dbo.FuelTypes
(
    FuelTypeID INT IDENTITY(1,1) CONSTRAINT PK_FuelTypes PRIMARY KEY,
    FuelTypeName NVARCHAR(30) NOT NULL CONSTRAINT UQ_FuelTypes_Name UNIQUE
);

-- 6) Transmission types

CREATE TABLE dbo.TransmissionTypes
(
    TransmissionTypeID INT IDENTITY(1,1) NOT NULL,
    TransmissionName NVARCHAR(30) NOT NULL,

    CONSTRAINT PK_TransmissionTypes
        PRIMARY KEY (TransmissionTypeID),

    CONSTRAINT UQ_TransmissionTypes_Name
        UNIQUE (TransmissionName)
);


-- 7) Body types
CREATE TABLE dbo.BodyTypes
(
    BodyTypeID INT IDENTITY(1,1) CONSTRAINT PK_BodyTypes PRIMARY KEY,
    BodyTypeName NVARCHAR(40) NOT NULL CONSTRAINT UQ_BodyTypes_Name UNIQUE
);

-- 8) Colors
CREATE TABLE dbo.Colors
(
    ColorID INT IDENTITY(1,1) CONSTRAINT PK_Colors PRIMARY KEY,
    ColorName NVARCHAR(40) NOT NULL CONSTRAINT UQ_Colors_Name UNIQUE
);

-- 9) Cars: technical characteristics of each vehicle
CREATE TABLE dbo.Cars
(
    CarID INT IDENTITY(1,1) CONSTRAINT PK_Cars PRIMARY KEY,
    ModelID INT NOT NULL,
    ProductionYear SMALLINT NOT NULL,
    MileageKM INT NOT NULL,
    EngineVolume DECIMAL(3,1) NOT NULL,
    FuelTypeID INT NOT NULL,
    TransmissionTypeID INT NOT NULL,
    BodyTypeID INT NOT NULL,
    ColorID INT NOT NULL,
    IsNew BIT NOT NULL CONSTRAINT DF_Cars_IsNew DEFAULT (0),
    CONSTRAINT FK_Cars_Models FOREIGN KEY (ModelID) REFERENCES dbo.Models(ModelID),
    CONSTRAINT FK_Cars_FuelTypes FOREIGN KEY (FuelTypeID) REFERENCES dbo.FuelTypes(FuelTypeID),
    CONSTRAINT FK_Cars_TransmissionTypes FOREIGN KEY (TransmissionTypeID) REFERENCES dbo.TransmissionTypes(TransmissionTypeID),
    CONSTRAINT FK_Cars_BodyTypes FOREIGN KEY (BodyTypeID) REFERENCES dbo.BodyTypes(BodyTypeID),
    CONSTRAINT FK_Cars_Colors FOREIGN KEY (ColorID) REFERENCES dbo.Colors(ColorID),
    CONSTRAINT CK_Cars_Year CHECK (ProductionYear BETWEEN 1990 AND 2026),
    CONSTRAINT CK_Cars_Mileage CHECK (MileageKM >= 0),
    CONSTRAINT CK_Cars_Engine CHECK (EngineVolume BETWEEN 0.5 AND 8.0)
);

-- 10) Listings: price, location, seller and sale status for each ad
CREATE TABLE dbo.Listings
(
    ListingID INT IDENTITY(1,1) CONSTRAINT PK_Listings PRIMARY KEY,
    CarID INT NOT NULL,
    SellerID INT NOT NULL,
    CityID INT NOT NULL,
    ListingDate DATE NOT NULL,
    AskingPriceAZN DECIMAL(12,2) NOT NULL,
    ListingStatus NVARCHAR(20) NOT NULL,
    SoldDate DATE NULL,
    ViewCount INT NOT NULL CONSTRAINT DF_Listings_ViewCount DEFAULT (0),
    CONSTRAINT FK_Listings_Cars FOREIGN KEY (CarID) REFERENCES dbo.Cars(CarID),
    CONSTRAINT FK_Listings_Sellers FOREIGN KEY (SellerID) REFERENCES dbo.Sellers(SellerID),
    CONSTRAINT FK_Listings_Cities FOREIGN KEY (CityID) REFERENCES dbo.Cities(CityID),
    CONSTRAINT UQ_Listings_Car UNIQUE (CarID),
    CONSTRAINT CK_Listings_Price CHECK (AskingPriceAZN > 0),
    CONSTRAINT CK_Listings_Status CHECK (ListingStatus IN (N'Active', N'Sold', N'Inactive')),
    CONSTRAINT CK_Listings_Views CHECK (ViewCount >= 0),
    CONSTRAINT CK_Listings_SoldDate CHECK
        ((ListingStatus = N'Sold' AND SoldDate IS NOT NULL)
         OR (ListingStatus <> N'Sold' AND SoldDate IS NULL))
);

-------------------------------------------------------------------------------
-- 4. INSERT LOOKUP / REFERENCE DATA
-------------------------------------------------------------------------------

INSERT INTO dbo.Brands (BrandName, Country) VALUES
(N'Toyota',N'Yaponiya'),(N'Mercedes-Benz',N'Almaniya'),(N'BMW',N'Almaniya'),
(N'Hyundai',N'Cənubi Koreya'),(N'Kia',N'Cənubi Koreya'),(N'Nissan',N'Yaponiya'),
(N'Mazda',N'Yaponiya'),(N'Chevrolet',N'ABŞ'),(N'Lexus',N'Yaponiya'),
(N'Volkswagen',N'Almaniya'),(N'Audi',N'Almaniya'),(N'Ford',N'ABŞ'),
(N'Honda',N'Yaponiya'),(N'Mitsubishi',N'Yaponiya'),(N'Land Rover',N'Böyük Britaniya'),
(N'Porsche',N'Almaniya'),(N'Skoda',N'Çexiya'),(N'Volvo',N'İsveç'),
(N'Renault',N'Fransa'),(N'Peugeot',N'Fransa'),(N'Subaru',N'Yaponiya'),
(N'Suzuki',N'Yaponiya'),(N'Chery',N'Çin'),(N'Geely',N'Çin'),
(N'Tesla',N'ABŞ'),(N'Dodge',N'ABŞ');

INSERT INTO dbo.Models (BrandID, ModelName)
SELECT b.BrandID, v.ModelName
FROM (VALUES
(N'Toyota',N'Camry'),(N'Toyota',N'Corolla'),(N'Toyota',N'Prius'),(N'Toyota',N'RAV4'),(N'Toyota',N'Land Cruiser'),
(N'Mercedes-Benz',N'C-Class'),(N'Mercedes-Benz',N'E-Class'),(N'Mercedes-Benz',N'S-Class'),(N'Mercedes-Benz',N'GLC'),(N'Mercedes-Benz',N'GLE'),
(N'BMW',N'3 Series'),(N'BMW',N'5 Series'),(N'BMW',N'7 Series'),(N'BMW',N'X3'),(N'BMW',N'X5'),
(N'Hyundai',N'Elantra'),(N'Hyundai',N'Sonata'),(N'Hyundai',N'Tucson'),(N'Hyundai',N'Santa Fe'),
(N'Kia',N'Rio'),(N'Kia',N'Optima'),(N'Kia',N'Sportage'),(N'Kia',N'Sorento'),
(N'Nissan',N'Altima'),(N'Nissan',N'Qashqai'),(N'Nissan',N'X-Trail'),(N'Nissan',N'Patrol'),
(N'Mazda',N'Mazda 3'),(N'Mazda',N'Mazda 6'),(N'Mazda',N'CX-5'),
(N'Chevrolet',N'Cobalt'),(N'Chevrolet',N'Cruze'),(N'Chevrolet',N'Malibu'),
(N'Lexus',N'ES'),(N'Lexus',N'RX'),(N'Lexus',N'NX'),(N'Volkswagen',N'Passat'),(N'Volkswagen',N'Tiguan'),
(N'Audi',N'A4'),(N'Audi',N'A6'),(N'Audi',N'Q5'),(N'Ford',N'Fusion'),(N'Ford',N'Focus'),
(N'Honda',N'Civic'),(N'Honda',N'Accord'),(N'Mitsubishi',N'Outlander'),(N'Mitsubishi',N'Lancer'),
(N'Land Rover',N'Range Rover'),(N'Porsche',N'Cayenne'),(N'Skoda',N'Octavia'),
(N'Volvo',N'XC60'),(N'Renault',N'Megane'),(N'Peugeot',N'508'),(N'Subaru',N'Forester'),
(N'Suzuki',N'Vitara'),(N'Chery',N'Tiggo 7'),(N'Geely',N'Coolray'),(N'Tesla',N'Model 3'),(N'Dodge',N'Charger')
) v(BrandName, ModelName)
INNER JOIN dbo.Brands b ON b.BrandName = v.BrandName;

INSERT INTO dbo.Cities (CityName, RegionName) VALUES
(N'Bakı',N'Abşeron'),(N'Sumqayıt',N'Abşeron-Xızı'),(N'Gəncə',N'Gəncə-Daşkəsən'),
(N'Mingəçevir',N'Mərkəzi Aran'),(N'Şəki',N'Şəki-Zaqatala'),(N'Lənkəran',N'Lənkəran-Astara'),
(N'Quba',N'Quba-Xaçmaz'),(N'Qusar',N'Quba-Xaçmaz'),(N'Şamaxı',N'Dağlıq Şirvan'),
(N'Göyçay',N'Mərkəzi Aran'),(N'Yevlax',N'Mərkəzi Aran'),(N'Şirvan',N'Shirvan-Salyan'),
(N'Bərdə',N'Mərkəzi Aran'),(N'Zaqatala',N'Səki-Zaqatala'),(N'Qəbələ',N'Səki-Zaqatala'),
(N'İmişli',N'Mil-Muğan'),(N'Naftalan',N'Gəncə-Daşkəsən'),(N'Xaçmaz',N'Quba-Xaçmaz'),
(N'Ağdaş',N'Mərkəzi Aran'),(N'Astara',N'Lənkəran-Astara');

INSERT INTO dbo.FuelTypes (FuelTypeName) VALUES
(N'Benzin'),(N'Dizel'),(N'Hibrid'),(N'Elektrik'),(N'LPG');

INSERT INTO dbo.TransmissionTypes (TransmissionName) VALUES
(N'Avtomat'),(N'Mexaniki'),(N'Robot');

INSERT INTO dbo.BodyTypes (BodyTypeName) VALUES
(N'Sedan'),(N'SUV'),(N'Hatchback'),(N'Universal'),(N'Coupe'),
(N'Cabriolet'),(N'Minivan'),(N'Pickup'),(N'Liftback'),(N'Van');

INSERT INTO dbo.Colors (ColorName) VALUES
(N'Ağ'),(N'Qara'),(N'Boz'),(N'Gümüşü'),(N'Mavi'),(N'Qırmızı'),
(N'Yaşıl'),(N'Qəhvəyi'),(N'Bej'),(N'Sarı'),(N'Narıncı'),(N'Bənövşəyi');

-- Create 120 sample sellers (fictional sample records)
;WITH N AS
(
    SELECT TOP (120) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.Sellers (SellerName, SellerType, Phone, RegistrationDate)
SELECT
    CONCAT(N'Satıcı ', n),
    CASE WHEN n % 5 = 0 OR n % 7 = 0 THEN N'Dealer' ELSE N'Private' END,
    CONCAT(N'+994', RIGHT(CONCAT(N'000000000', n), 9)),
    DATEADD(DAY, -(n * 11), CONVERT(date, '2025-12-01'))
FROM N;

-------------------------------------------------------------------------------
-- 5. GENERATE 1,000 SAMPLE CARS AND 1,000 LISTINGS
-------------------------------------------------------------------------------

;WITH Numbers AS
(
    SELECT TOP (1000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
),
ModelList AS
(
    SELECT ModelID, ROW_NUMBER() OVER (ORDER BY ModelID) AS rn,
           COUNT(*) OVER () AS total_models
    FROM dbo.Models
)
INSERT INTO dbo.Cars
    (ModelID, ProductionYear, MileageKM, EngineVolume, FuelTypeID,
     TransmissionTypeID, BodyTypeID, ColorID, IsNew)
SELECT
    m.ModelID,
    2000 + (n.n % 27),
    CASE WHEN n.n % 35 = 0 THEN 0 ELSE 5000 + ((n.n * 1379) % 245000) END,
    CAST(1.0 + ((n.n % 35) * 0.1) AS DECIMAL(3,1)),
    1 + (n.n % 5),
    1 + (n.n % 3),
    1 + (n.n % 10),
    1 + (n.n % 12),
    CASE WHEN n.n % 35 = 0 THEN 1 ELSE 0 END
FROM Numbers n
INNER JOIN ModelList m ON m.rn = ((n.n - 1) % (SELECT COUNT(*) FROM dbo.Models)) + 1;

;WITH Numbers AS
(
    SELECT TOP (1000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.Listings
    (CarID, SellerID, CityID, ListingDate, AskingPriceAZN,
     ListingStatus, SoldDate, ViewCount)
SELECT
    n.n,
    1 + ((n.n * 7) % (SELECT COUNT(*) FROM dbo.Sellers)),
    1 + ((n.n * 3) % (SELECT COUNT(*) FROM dbo.Cities)),
    DATEADD(DAY, -((n.n * 3) % 700), CONVERT(date, '2025-12-01')),
    CAST(
        CASE
            WHEN n.n % 17 = 0 THEN 8500 + (n.n % 5000)
            ELSE 9000 + ((n.n * 1873) % 115000)
        END AS DECIMAL(12,2)
    ),
    CASE WHEN n.n % 10 IN (0,1,2) THEN N'Sold'
         WHEN n.n % 10 = 3 THEN N'Inactive'
         ELSE N'Active' END,
    CASE WHEN n.n % 10 IN (0,1,2)
         THEN DATEADD(DAY, 1 + (n.n % 45),
              DATEADD(DAY, -((n.n * 3) % 700), CONVERT(date, '2025-12-01')))
         ELSE NULL END,
    50 + ((n.n * 29) % 12000)
FROM Numbers n;

-------------------------------------------------------------------------------
-- 6. INDEXES FOR COMMON FILTERS AND JOINS
-------------------------------------------------------------------------------
CREATE INDEX IX_Models_BrandID ON dbo.Models(BrandID);
CREATE INDEX IX_Cars_ModelID ON dbo.Cars(ModelID);
CREATE INDEX IX_Cars_FuelTypeID ON dbo.Cars(FuelTypeID);
CREATE INDEX IX_Listings_CityID ON dbo.Listings(CityID);
CREATE INDEX IX_Listings_SellerID ON dbo.Listings(SellerID);
CREATE INDEX IX_Listings_ListingDate ON dbo.Listings(ListingDate);
CREATE INDEX IX_Listings_Status_Price ON dbo.Listings(ListingStatus, AskingPriceAZN);

-------------------------------------------------------------------------------
-- 7. VALIDATION CHECKS
-------------------------------------------------------------------------------
PRINT N'================ DATABASE VALIDATION ================';

SELECT N'Brands' AS TableName, COUNT(*) AS TotalRows FROM dbo.Brands
UNION ALL SELECT N'Models', COUNT(*) FROM dbo.Models
UNION ALL SELECT N'Sellers', COUNT(*) FROM dbo.Sellers
UNION ALL SELECT N'Cities', COUNT(*) FROM dbo.Cities
UNION ALL SELECT N'FuelTypes', COUNT(*) FROM dbo.FuelTypes
UNION ALL SELECT N'TransmissionTypes', COUNT(*) FROM dbo.TransmissionTypes
UNION ALL SELECT N'BodyTypes', COUNT(*) FROM dbo.BodyTypes
UNION ALL SELECT N'Colors', COUNT(*) FROM dbo.Colors
UNION ALL SELECT N'Cars', COUNT(*) FROM dbo.Cars
UNION ALL SELECT N'Listings', COUNT(*) FROM dbo.Listings
ORDER BY TableName;

-- Expected: 1,000 cars and 1,000 listings
SELECT
    (SELECT COUNT(*) FROM dbo.Cars) AS TotalCars,
    (SELECT COUNT(*) FROM dbo.Listings) AS TotalListings,
    (SELECT COUNT(*) FROM dbo.Listings WHERE ListingStatus = N'Sold') AS SoldListings,
    (SELECT COUNT(*) FROM dbo.Listings WHERE ListingStatus = N'Active') AS ActiveListings,
    (SELECT COUNT(*) FROM dbo.Listings WHERE ListingStatus = N'Inactive') AS InactiveListings;

-- Check for orphan records (all values should be zero)
SELECT
    (SELECT COUNT(*) FROM dbo.Cars c LEFT JOIN dbo.Models m ON c.ModelID=m.ModelID WHERE m.ModelID IS NULL) AS CarsWithoutModel,
    (SELECT COUNT(*) FROM dbo.Listings l LEFT JOIN dbo.Cars c ON l.CarID=c.CarID WHERE c.CarID IS NULL) AS ListingsWithoutCar,
    (SELECT COUNT(*) FROM dbo.Listings l LEFT JOIN dbo.Sellers s ON l.SellerID=s.SellerID WHERE s.SellerID IS NULL) AS ListingsWithoutSeller,
    (SELECT COUNT(*) FROM dbo.Listings l LEFT JOIN dbo.Cities ci ON l.CityID=ci.CityID WHERE ci.CityID IS NULL) AS ListingsWithoutCity;

-------------------------------------------------------------------------------
-- 8. 40 ANALYTICAL QUERIES
-------------------------------------------------------------------------------

-- Q01. Total number of listings
SELECT COUNT(*) AS TotalListings FROM dbo.Listings;

-- Q02. Total number of cars
SELECT COUNT(*) AS TotalCars FROM dbo.Cars;

-- Q03. Overall market price KPIs
SELECT
    AVG(AskingPriceAZN) AS AveragePriceAZN,
    MIN(AskingPriceAZN) AS MinimumPriceAZN,
    MAX(AskingPriceAZN) AS MaximumPriceAZN,
    SUM(AskingPriceAZN) AS TotalAskingValueAZN
FROM dbo.Listings;

-- Q04. Number of listings by status
SELECT ListingStatus, COUNT(*) AS ListingCount
FROM dbo.Listings
GROUP BY ListingStatus
ORDER BY ListingCount DESC;

-- Q05. Sale rate percentage
SELECT
    COUNT(*) AS TotalListings,
    SUM(CASE WHEN ListingStatus=N'Sold' THEN 1 ELSE 0 END) AS SoldListings,
    CAST(100.0 * SUM(CASE WHEN ListingStatus=N'Sold' THEN 1 ELSE 0 END)
         / NULLIF(COUNT(*),0) AS DECIMAL(6,2)) AS SaleRatePercent
FROM dbo.Listings;

-- Q06. Listings by brand
SELECT b.BrandName, COUNT(*) AS ListingCount
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
GROUP BY b.BrandName
ORDER BY ListingCount DESC;

-- Q07. Average asking price by brand
SELECT b.BrandName, AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
GROUP BY b.BrandName
ORDER BY AveragePriceAZN DESC;

-- Q08. Listing count by model (top 15)
SELECT TOP (15) b.BrandName, m.ModelName, COUNT(*) AS ListingCount
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
GROUP BY b.BrandName, m.ModelName
ORDER BY ListingCount DESC, b.BrandName;

-- Q09. Average price by city
SELECT ci.CityName, COUNT(*) AS ListingCount,
       AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cities ci ON l.CityID=ci.CityID
GROUP BY ci.CityName
ORDER BY AveragePriceAZN DESC;

-- Q10. City share of all listings
SELECT ci.CityName, COUNT(*) AS ListingCount,
       CAST(100.0*COUNT(*)/(SELECT COUNT(*) FROM dbo.Listings) AS DECIMAL(6,2)) AS MarketSharePercent
FROM dbo.Listings l
JOIN dbo.Cities ci ON l.CityID=ci.CityID
GROUP BY ci.CityName
ORDER BY ListingCount DESC;

-- Q11. Average price by fuel type
SELECT f.FuelTypeName, COUNT(*) AS ListingCount,
       AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.FuelTypes f ON c.FuelTypeID=f.FuelTypeID
GROUP BY f.FuelTypeName
ORDER BY AveragePriceAZN DESC;

-- Q12. Average price by transmission
SELECT t.TransmissionName, COUNT(*) AS ListingCount,
       AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.TransmissionTypes t ON c.TransmissionTypeID=t.TransmissionTypeID
GROUP BY t.TransmissionName
ORDER BY AveragePriceAZN DESC;

-- Q13. Average price by body type
SELECT bt.BodyTypeName, COUNT(*) AS ListingCount,
       AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.BodyTypes bt ON c.BodyTypeID=bt.BodyTypeID
GROUP BY bt.BodyTypeName
ORDER BY ListingCount DESC;

-- Q14. Average price by production year
SELECT c.ProductionYear, COUNT(*) AS ListingCount,
       AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
GROUP BY c.ProductionYear
ORDER BY c.ProductionYear;

-- Q15. Price bands
SELECT
    CASE WHEN AskingPriceAZN < 10000 THEN N'0-10,000'
         WHEN AskingPriceAZN < 25000 THEN N'10,000-25,000'
         WHEN AskingPriceAZN < 50000 THEN N'25,000-50,000'
         WHEN AskingPriceAZN < 100000 THEN N'50,000-100,000'
         ELSE N'100,000+' END AS PriceBand,
    COUNT(*) AS ListingCount
FROM dbo.Listings
GROUP BY CASE WHEN AskingPriceAZN < 10000 THEN N'0-10,000'
         WHEN AskingPriceAZN < 25000 THEN N'10,000-25,000'
         WHEN AskingPriceAZN < 50000 THEN N'25,000-50,000'
         WHEN AskingPriceAZN < 100000 THEN N'50,000-100,000'
         ELSE N'100,000+' END
ORDER BY MIN(AskingPriceAZN);

-- Q16. Top 10 most expensive listings
SELECT TOP (10) l.ListingID, b.BrandName, m.ModelName, c.ProductionYear, l.AskingPriceAZN, ci.CityName
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
JOIN dbo.Cities ci ON l.CityID=ci.CityID
ORDER BY l.AskingPriceAZN DESC;

-- Q17. Top 10 least expensive listings
SELECT TOP (10) l.ListingID, b.BrandName, m.ModelName, l.AskingPriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
ORDER BY l.AskingPriceAZN ASC;

-- Q18. Cars with mileage below 30,000 km
SELECT TOP (50) b.BrandName, m.ModelName, c.ProductionYear, c.MileageKM, l.AskingPriceAZN
FROM dbo.Cars c
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
JOIN dbo.Listings l ON l.CarID=c.CarID
WHERE c.MileageKM < 30000
ORDER BY c.MileageKM;

-- Q19. Average mileage by brand
SELECT b.BrandName, AVG(CAST(c.MileageKM AS DECIMAL(12,2))) AS AverageMileageKM
FROM dbo.Cars c
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
GROUP BY b.BrandName
ORDER BY AverageMileageKM;

-- Q20. Average price by seller type
SELECT s.SellerType, COUNT(*) AS ListingCount,
       AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Sellers s ON l.SellerID=s.SellerID
GROUP BY s.SellerType;

-- Q21. Top 10 sellers by number of listings
SELECT TOP (10) s.SellerID, s.SellerName, s.SellerType, COUNT(*) AS ListingCount
FROM dbo.Listings l
JOIN dbo.Sellers s ON l.SellerID=s.SellerID
GROUP BY s.SellerID, s.SellerName, s.SellerType
ORDER BY ListingCount DESC;

-- Q22. Sold listings by city
SELECT ci.CityName, COUNT(*) AS SoldCount
FROM dbo.Listings l
JOIN dbo.Cities ci ON l.CityID=ci.CityID
WHERE l.ListingStatus=N'Sold'
GROUP BY ci.CityName
ORDER BY SoldCount DESC;

-- Q23. Sale rate by city
SELECT ci.CityName, COUNT(*) AS TotalListings,
       SUM(CASE WHEN l.ListingStatus=N'Sold' THEN 1 ELSE 0 END) AS SoldCount,
       CAST(100.0*SUM(CASE WHEN l.ListingStatus=N'Sold' THEN 1 ELSE 0 END)
            / NULLIF(COUNT(*),0) AS DECIMAL(6,2)) AS SaleRatePercent
FROM dbo.Listings l
JOIN dbo.Cities ci ON l.CityID=ci.CityID
GROUP BY ci.CityName
ORDER BY SaleRatePercent DESC;

-- Q24. Monthly listing trend
SELECT YEAR(ListingDate) AS ListingYear, MONTH(ListingDate) AS ListingMonth,
       COUNT(*) AS ListingCount
FROM dbo.Listings
GROUP BY YEAR(ListingDate), MONTH(ListingDate)
ORDER BY ListingYear, ListingMonth;

-- Q25. Monthly sold listing trend
SELECT YEAR(SoldDate) AS SoldYear, MONTH(SoldDate) AS SoldMonth,
       COUNT(*) AS SoldCount
FROM dbo.Listings
WHERE ListingStatus=N'Sold'
GROUP BY YEAR(SoldDate), MONTH(SoldDate)
ORDER BY SoldYear, SoldMonth;

-- Q26. Average days to sell
SELECT AVG(CAST(DATEDIFF(DAY, ListingDate, SoldDate) AS DECIMAL(10,2))) AS AverageDaysToSell
FROM dbo.Listings
WHERE ListingStatus=N'Sold';

-- Q27. Listings that have been active for more than 90 days
SELECT l.ListingID, b.BrandName, m.ModelName, l.ListingDate,
       DATEDIFF(DAY,l.ListingDate,CONVERT(date,GETDATE())) AS DaysOnMarket,
       l.AskingPriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
WHERE l.ListingStatus=N'Active'
  AND DATEDIFF(DAY,l.ListingDate,CONVERT(date,GETDATE())) > 90
ORDER BY DaysOnMarket DESC;

-- Q28. Listings above the overall average price
SELECT l.ListingID, b.BrandName, m.ModelName, l.AskingPriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
WHERE l.AskingPriceAZN > (SELECT AVG(AskingPriceAZN) FROM dbo.Listings)
ORDER BY l.AskingPriceAZN DESC;

-- Q29. Brands with more than 25 listings
SELECT b.BrandName, COUNT(*) AS ListingCount
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
GROUP BY b.BrandName
HAVING COUNT(*) > 25
ORDER BY ListingCount DESC;

-- Q30. Brand and fuel type combination
SELECT b.BrandName, f.FuelTypeName, COUNT(*) AS ListingCount,
       AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
JOIN dbo.FuelTypes f ON c.FuelTypeID=f.FuelTypeID
GROUP BY b.BrandName, f.FuelTypeName
ORDER BY b.BrandName, ListingCount DESC;

-- Q31. Cars with engine volume 2.0 or greater
SELECT TOP (100) b.BrandName, m.ModelName, c.EngineVolume, l.AskingPriceAZN
FROM dbo.Cars c
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
JOIN dbo.Listings l ON l.CarID=c.CarID
WHERE c.EngineVolume >= 2.0
ORDER BY c.EngineVolume DESC, l.AskingPriceAZN DESC;

-- Q32. Color popularity
SELECT co.ColorName, COUNT(*) AS ListingCount
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Colors co ON c.ColorID=co.ColorID
GROUP BY co.ColorName
ORDER BY ListingCount DESC;

-- Q33. New versus used cars
SELECT CASE WHEN c.IsNew=1 THEN N'Yeni' ELSE N'İşlənmiş' END AS CarCondition,
       COUNT(*) AS ListingCount, AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
GROUP BY c.IsNew;

-- Q34. Active listings with more than 5,000 views
SELECT l.ListingID, b.BrandName, m.ModelName, l.ViewCount, l.AskingPriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
WHERE l.ListingStatus=N'Active' AND l.ViewCount > 5000
ORDER BY l.ViewCount DESC;

-- Q35. Average asking price by region
SELECT ci.RegionName, COUNT(*) AS ListingCount,
       AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cities ci ON l.CityID=ci.CityID
GROUP BY ci.RegionName
ORDER BY AveragePriceAZN DESC;

-- Q36. Cars priced between 15,000 and 40,000 AZN
SELECT l.ListingID, b.BrandName, m.ModelName, l.AskingPriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
WHERE l.AskingPriceAZN BETWEEN 15000 AND 40000
ORDER BY l.AskingPriceAZN;

-- Q37. Listings for selected brands (IN)
SELECT b.BrandName, m.ModelName, l.AskingPriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
WHERE b.BrandName IN (N'Toyota',N'BMW',N'Mercedes-Benz',N'Hyundai',N'Kia')
ORDER BY b.BrandName, l.AskingPriceAZN DESC;

-- Q38. Search model names containing 'X'
SELECT b.BrandName, m.ModelName, COUNT(*) AS ListingCount
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
WHERE m.ModelName LIKE N'%X%'
GROUP BY b.BrandName, m.ModelName
ORDER BY ListingCount DESC;

-- Q39. Listing detail report (multi-table JOIN)
SELECT l.ListingID, b.BrandName, m.ModelName, c.ProductionYear,
       c.MileageKM, f.FuelTypeName, t.TransmissionName, bt.BodyTypeName,
       co.ColorName, ci.CityName, s.SellerType, l.AskingPriceAZN,
       l.ListingStatus, l.ListingDate, l.SoldDate
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
JOIN dbo.FuelTypes f ON c.FuelTypeID=f.FuelTypeID
JOIN dbo.TransmissionTypes t ON c.TransmissionTypeID=t.TransmissionTypeID
JOIN dbo.BodyTypes bt ON c.BodyTypeID=bt.BodyTypeID
JOIN dbo.Colors co ON c.ColorID=co.ColorID
JOIN dbo.Cities ci ON l.CityID=ci.CityID
JOIN dbo.Sellers s ON l.SellerID=s.SellerID
ORDER BY l.ListingID;

-- Q40. Summary by brand with conditional sale counts
SELECT b.BrandName,
       COUNT(*) AS TotalListings,
       SUM(CASE WHEN l.ListingStatus=N'Sold' THEN 1 ELSE 0 END) AS SoldListings,
       SUM(CASE WHEN l.ListingStatus=N'Active' THEN 1 ELSE 0 END) AS ActiveListings,
       AVG(l.AskingPriceAZN) AS AveragePriceAZN
FROM dbo.Listings l
JOIN dbo.Cars c ON l.CarID=c.CarID
JOIN dbo.Models m ON c.ModelID=m.ModelID
JOIN dbo.Brands b ON m.BrandID=b.BrandID
GROUP BY b.BrandName
ORDER BY TotalListings DESC;

PRINT N'TURBO.AZ ANALYTICS SCRIPT COMPLETED.';
