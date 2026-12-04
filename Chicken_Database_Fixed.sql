
CREATE TABLE Roles
(
    RoleID INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE,
    Description NVARCHAR(250)
);
GO

-- Adds the default user roles
INSERT INTO Roles (RoleName, Description)
VALUES
('Administrator', 'Full access to the system'),
('Staff', 'Manages customers and orders'),
('Cashier', 'Handles payment verification and refunds'),
('Inventory Staff', 'Manages products, inventory and receiving'),
('Delivery Staff', 'Handles delivery assignments and updates');
GO

-- Stores user accounts and login information
CREATE TABLE Users
(
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    Username NVARCHAR(80) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    FullName NVARCHAR(150) NOT NULL,
    Email NVARCHAR(150),
    PhoneNumber NVARCHAR(25),
    IsActive BIT NOT NULL DEFAULT 1,
    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    LastLogin DATETIME2 NULL
);
GO

-- Connects users to their assigned roles
CREATE TABLE UserRoles
(
    UserID INT NOT NULL,
    RoleID INT NOT NULL,
    AssignedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT PK_UserRoles
        PRIMARY KEY (UserID, RoleID),

    CONSTRAINT FK_UserRoles_Users
        FOREIGN KEY (UserID) REFERENCES Users(UserID),

    CONSTRAINT FK_UserRoles_Roles
        FOREIGN KEY (RoleID) REFERENCES Roles(RoleID)
);
GO

-- Stores customer information, including customers with or without login accounts
CREATE TABLE Customers
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NULL UNIQUE,
    FullName NVARCHAR(150) NOT NULL,
    ContactNumber NVARCHAR(25) NOT NULL,
    Email NVARCHAR(150),
    DateRegistered DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Notes NVARCHAR(500),
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Customers_Users
        FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- Stores customer delivery and billing addresses
CREATE TABLE CustomerAddresses
(
    AddressID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    RecipientName NVARCHAR(150) NOT NULL,
    ContactNumber NVARCHAR(25) NOT NULL,
    HouseNumber NVARCHAR(100),
    Street NVARCHAR(150),
    Barangay NVARCHAR(100) NOT NULL,
    Municipality NVARCHAR(100) NOT NULL,
    Province NVARCHAR(100) NOT NULL,
    PostalCode NVARCHAR(15),
    AddressNotes NVARCHAR(300),
    IsDefault BIT NOT NULL DEFAULT 0,

    CONSTRAINT FK_CustomerAddresses_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
GO

-- Stores supplier and business partner contact information
CREATE TABLE Suppliers
(
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierCode NVARCHAR(30) NOT NULL UNIQUE,
    SupplierName NVARCHAR(150) NOT NULL,
    ContactPerson NVARCHAR(150),
    PhoneNumber NVARCHAR(25),
    Email NVARCHAR(150),
    Address NVARCHAR(400),
    IsActive BIT NOT NULL DEFAULT 1,
    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- Defines the types of suppliers supported by the application
CREATE TABLE SupplierCategories
(
    SupplierCategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(80) NOT NULL UNIQUE,
    Description NVARCHAR(300)
);
GO

-- Adds common supplier categories
INSERT INTO SupplierCategories (CategoryName, Description)
VALUES
('Poultry Farm', 'Live chickens, broilers and layers'),
('Hatchery', 'Day-old chicks and hatching eggs'),
('Egg Supplier', 'Eggs in different sizes and packaging'),
('Breeder', 'Breeding chickens and fertile eggs'),
('Feed Supplier', 'Starter, grower, layer and broiler feeds'),
('Veterinary Supplier', 'Vaccines, vitamins and veterinary supplies'),
('Equipment Supplier', 'Feeders, drinkers, cages and incubators'),
('Packaging Supplier', 'Egg trays, cartons, boxes and labels'),
('Processing Service', 'Slaughtering and dressing services');
GO

-- Allows one supplier to belong to multiple supplier categories
CREATE TABLE SupplierCategoryMap
(
    SupplierID INT NOT NULL,
    SupplierCategoryID INT NOT NULL,

    CONSTRAINT PK_SupplierCategoryMap
        PRIMARY KEY (SupplierID, SupplierCategoryID),

    CONSTRAINT FK_SupplierCategoryMap_Suppliers
        FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),

    CONSTRAINT FK_SupplierCategoryMap_Categories
        FOREIGN KEY (SupplierCategoryID)
        REFERENCES SupplierCategories(SupplierCategoryID)
);
GO

-- Defines the main product categories available in the marketplace
CREATE TABLE ProductCategories
(
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(80) NOT NULL UNIQUE,

    ProductType NVARCHAR(20) NOT NULL
        CHECK (ProductType IN
        ('Eggs', 'Chicken', 'Feed', 'Medicine',
         'Equipment', 'Packaging', 'Other')),

    Description NVARCHAR(300),
    IsActive BIT NOT NULL DEFAULT 1
);
GO

-- Adds the initial marketplace product categories
INSERT INTO ProductCategories
(CategoryName, ProductType, Description)
VALUES
('Eggs', 'Eggs', 'Fresh eggs sold by size and packaging'),
('Layer', 'Chicken', 'Egg-laying chickens'),
('Chick', 'Chicken', 'Young chickens and day-old chicks'),
('Rooster', 'Chicken', 'Male chickens'),
('Meat Chicken', 'Chicken', 'Broilers and meat chickens'),
('Show Chicken', 'Chicken', 'Show and ornamental chickens'),
('Hatching Egg', 'Eggs', 'Fertile eggs intended for hatching'),
('Feed', 'Feed', 'Poultry feeds and nutritional products'),
('Veterinary Supplies', 'Medicine', 'Vaccines, vitamins and poultry care products'),
('Poultry Equipment', 'Equipment', 'Feeders, drinkers and poultry equipment'),
('Packaging', 'Packaging', 'Egg trays, cartons and packaging materials'),
('Herbs and Poultry Care', 'Other', 'Herbs and supplementary poultry care products');
GO

-- Defines the measurement units used for products and inventory
CREATE TABLE ProductUnits
(
    UnitID INT IDENTITY(1,1) PRIMARY KEY,
    UnitName NVARCHAR(50) NOT NULL UNIQUE,
    UnitAbbreviation NVARCHAR(15) NOT NULL UNIQUE
);
GO

-- Adds standard measurement units for marketplace products
INSERT INTO ProductUnits (UnitName, UnitAbbreviation)
VALUES
('Piece', 'pc'),
('Tray', 'tray'),
('Crate', 'crate'),
('Kilogram', 'kg'),
('Pack', 'pack'),
('Dozen', 'dozen'),
('Bag', 'bag'),
('Bottle', 'btl'),
('Gram', 'g'),
('Liter', 'L');
GO

-- Breed Management
-- Stores the different types of chicken breeds
CREATE TABLE BreedTypes
(
    BreedTypeID INT IDENTITY(1,1) PRIMARY KEY,
    BreedTypeName NVARCHAR(80) NOT NULL UNIQUE,
    Description NVARCHAR(300)
);
GO

-- Adds the main breed types
INSERT INTO BreedTypes (BreedTypeName, Description)
VALUES
('Standardized Heritage', 'Recognized traditional chicken breeds with established standards'),
('True Native/Landrace', 'Traditional native or locally developed chicken populations'),
('Modern Hybrid & Autosexing', 'Modern crosses and breeds with useful sex-identification traits');
GO

-- Stores chicken breeds and their origin, purpose and characteristics
CREATE TABLE Breeds
(
    BreedID INT IDENTITY(1,1) PRIMARY KEY,
    BreedName NVARCHAR(100) NOT NULL UNIQUE,
    BreedTypeID INT NOT NULL,
    OriginCountry NVARCHAR(100),
    PrimaryPurpose NVARCHAR(150),
    TypicalEggColor NVARCHAR(80),
    Description NVARCHAR(700),
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Breeds_BreedTypes
        FOREIGN KEY (BreedTypeID)
        REFERENCES BreedTypes(BreedTypeID)
);
GO

-- Stores climate adaptability and environmental requirements for each chicken breed
ALTER TABLE Breeds
ADD
    ClimatePreference NVARCHAR(100) NULL,
    HeatTolerance NVARCHAR(30) NULL,
    ColdTolerance NVARCHAR(30) NULL,
    ClimateDescription NVARCHAR(1000) NULL,
    ClimateCareNotes NVARCHAR(1000) NULL;
GO

-- Adds chicken breeds and their general characteristics
INSERT INTO Breeds
(BreedName, BreedTypeID, OriginCountry, PrimaryPurpose, TypicalEggColor, Description)
SELECT
    B.BreedName,
    T.BreedTypeID,
    B.OriginCountry,
    B.PrimaryPurpose,
    B.TypicalEggColor,
    B.Description
FROM
(
    VALUES
    ('Rhode Island Red', 'Standardized Heritage', 'United States', 'Egg and meat', 'Brown', 'Hardy dual-purpose breed'),
    ('Leghorn', 'Standardized Heritage', 'Italy', 'Egg production', 'White', 'Popular laying breed'),
    ('Plymouth Rock', 'Standardized Heritage', 'United States', 'Egg and meat', 'Brown', 'Dual-purpose breed'),
    ('Australorp', 'Standardized Heritage', 'Australia', 'Egg and meat', 'Brown', 'Known for laying ability'),
    ('Sussex', 'Standardized Heritage', 'England', 'Egg and meat', 'Cream to light brown', 'Calm dual-purpose breed'),
    ('Orpington', 'Standardized Heritage', 'England', 'Egg and meat', 'Light brown', 'Large, gentle breed'),
    ('Wyandotte', 'Standardized Heritage', 'United States', 'Egg and meat', 'Brown', 'Recognized for feather patterns'),
    ('Brahma', 'Standardized Heritage', 'United States', 'Meat and show', 'Brown', 'Large ornamental breed'),
    ('Cochin', 'Standardized Heritage', 'China', 'Show and ornamental', 'Brown', 'Heavy feathered ornamental breed'),
    ('Silkie', 'Standardized Heritage', 'China', 'Show and ornamental', 'Cream', 'Distinctive fluffy ornamental breed'),
    ('Cornish', 'Standardized Heritage', 'England', 'Meat production', 'Brown', 'Important meat-breed lineage'),
    ('New Hampshire Red', 'Standardized Heritage', 'United States', 'Egg and meat', 'Brown', 'Fast-growing dual-purpose breed'),
    ('Jersey Giant', 'Standardized Heritage', 'United States', 'Meat and show', 'Brown', 'Very large chicken breed'),
    ('Delaware', 'Standardized Heritage', 'United States', 'Meat and eggs', 'Brown', 'Dual-purpose breed'),
    ('Dominique', 'Standardized Heritage', 'United States', 'Egg and meat', 'Brown', 'Historic American breed'),
    ('Hamburg', 'Standardized Heritage', 'Netherlands and Germany', 'Egg and show', 'White', 'Active laying breed'),
    ('Minorca', 'Standardized Heritage', 'Spain', 'Egg production', 'White', 'Known for large white eggs'),
    ('Ancona', 'Standardized Heritage', 'Italy', 'Egg production', 'White', 'Active Mediterranean layer'),
    ('Marans', 'Standardized Heritage', 'France', 'Egg and meat', 'Dark brown', 'Known for dark brown eggs'),
    ('Welsummer', 'Standardized Heritage', 'Netherlands', 'Egg and meat', 'Dark brown', 'Known for speckled eggs'),
    ('Barnevelder', 'Standardized Heritage', 'Netherlands', 'Egg and meat', 'Brown', 'Dual-purpose breed'),
    ('Dorking', 'Standardized Heritage', 'England', 'Meat and eggs', 'White to tinted', 'Historic table bird'),
    ('Faverolles', 'Standardized Heritage', 'France', 'Egg and meat', 'Tinted', 'Distinctive feathering'),
    ('Pekin Bantam', 'Standardized Heritage', 'China', 'Show and ornamental', 'Cream to tinted', 'Small ornamental bantam'),
    ('Japanese Bantam', 'Standardized Heritage', 'Japan', 'Show and ornamental', 'Cream to tinted', 'Small ornamental breed'),
    ('Sebright', 'Standardized Heritage', 'England', 'Show and ornamental', 'White to tinted', 'Small ornamental breed'),
    ('Polish', 'Standardized Heritage', 'Netherlands and Poland', 'Show and ornamental', 'White', 'Prominent crest'),
    ('Appenzeller Spitzhauben', 'Standardized Heritage', 'Switzerland', 'Egg and show', 'White', 'Active crested breed'),
    ('Araucana', 'True Native/Landrace', 'Chile', 'Egg and show', 'Blue', 'Blue egg-laying breed'),
    ('Ameraucana', 'Standardized Heritage', 'United States', 'Egg and show', 'Blue', 'Blue egg-laying breed'),
    ('Easter Egger', 'Modern Hybrid & Autosexing', 'United States', 'Egg production', 'Various', 'Mixed ancestry colored-egg layer'),
    ('Cream Legbar', 'Modern Hybrid & Autosexing', 'England', 'Egg production', 'Blue', 'Autosexing blue-egg layer'),
    ('Olive Egger', 'Modern Hybrid & Autosexing', 'Various', 'Egg production', 'Olive green', 'Crossbred olive-egg layer'),
    ('Bielefelder', 'Modern Hybrid & Autosexing', 'Germany', 'Egg and meat', 'Brown', 'Large autosexing dual-purpose breed'),
    ('German Langshan', 'Modern Hybrid & Autosexing', 'Germany', 'Egg and meat', 'Brown', 'Tall dual-purpose breed'),
    ('Croad Langshan', 'Standardized Heritage', 'China', 'Egg and meat', 'Brown', 'Traditional large breed'),
    ('Malay', 'True Native/Landrace', 'Malaysia', 'Show and ornamental', 'Tinted', 'Tall game-type breed'),
    ('Shamo', 'True Native/Landrace', 'Japan', 'Show and ornamental', 'Tinted', 'Tall Japanese game-type breed'),
    ('Aseel', 'True Native/Landrace', 'India and Pakistan', 'Show and ornamental', 'Tinted', 'Traditional muscular breed'),
    ('Old English Game', 'Standardized Heritage', 'England', 'Show and ornamental', 'White to tinted', 'Traditional ornamental breed'),
    ('Modern Game', 'Standardized Heritage', 'England', 'Show and ornamental', 'White to tinted', 'Upright ornamental breed'),
    ('Serama', 'True Native/Landrace', 'Malaysia', 'Show and ornamental', 'Cream to brown', 'Very small ornamental breed'),
    ('Naked Neck', 'True Native/Landrace', 'Transylvania', 'Egg and meat', 'Brown', 'Recognized by featherless neck'),
    ('Icelandic Chicken', 'True Native/Landrace', 'Iceland', 'Egg and meat', 'Cream to brown', 'Traditional landrace'),
    ('Swedish Flower Hen', 'True Native/Landrace', 'Sweden', 'Egg and meat', 'Cream to light brown', 'Traditional Swedish breed'),
    ('Norwegian Jaerhon', 'True Native/Landrace', 'Norway', 'Egg production', 'White', 'Small active layer'),
    ('Penedesenca', 'True Native/Landrace', 'Spain', 'Egg and meat', 'Dark brown', 'Known for dark eggs'),
    ('Catalana', 'True Native/Landrace', 'Spain', 'Egg and meat', 'Tinted', 'Mediterranean dual-purpose breed'),
    ('Buckeye', 'Standardized Heritage', 'United States', 'Egg and meat', 'Brown', 'Hardy dual-purpose breed'),
    ('Chantecler', 'Standardized Heritage', 'Canada', 'Egg and meat', 'Brown', 'Cold-hardy dual-purpose breed')
) AS B
(
    BreedName,
    BreedTypeName,
    OriginCountry,
    PrimaryPurpose,
    TypicalEggColor,
    Description
)
INNER JOIN BreedTypes T
    ON T.BreedTypeName = B.BreedTypeName;
GO

-- Adds breed-specific climate adaptability, heat tolerance, cold tolerance and care recommendations
UPDATE B
SET
    B.ClimatePreference = C.ClimatePreference,
    B.HeatTolerance = C.HeatTolerance,
    B.ColdTolerance = C.ColdTolerance,
    B.ClimateDescription = C.ClimateDescription,
    B.ClimateCareNotes = C.ClimateCareNotes
FROM Breeds B
INNER JOIN
(
    VALUES
    ('Rhode Island Red', 'Warm to temperate', 'High', 'High',
     'A hardy dual-purpose breed that adapts to a wide range of climates, including warm and moderately cold environments.',
     'Provide shade, good ventilation and clean drinking water during hot weather. Keep housing dry during rainy periods.'),

    ('Leghorn', 'Warm and temperate', 'Very High', 'Moderate',
     'A Mediterranean breed that generally performs well in warm climates. Its relatively light body and active nature help it tolerate heat.',
     'Provide adequate shade and ventilation. Protect birds from extreme cold, strong winds and sudden weather changes.'),

    ('Plymouth Rock', 'Temperate', 'Moderate', 'High',
     'A versatile breed that generally adapts well to temperate conditions and can tolerate cooler weather.',
     'Provide shade and airflow during hot weather. Keep bedding dry and provide sheltered housing during cold and wet seasons.'),

    ('Australorp', 'Warm to temperate', 'High', 'High',
     'Developed in Australia, this breed is generally adaptable and performs well in warm and temperate environments.',
     'Maintain good ventilation, shade and constant access to water. Protect birds from prolonged exposure to extreme weather.'),

    ('Sussex', 'Temperate to cool', 'Moderate', 'High',
     'A hardy traditional breed that generally performs well in temperate and cooler climates.',
     'Provide shade and ventilation during hot weather. Maintain dry bedding and sheltered areas during cold and rainy periods.'),

    ('Orpington', 'Cool to temperate', 'Low to Moderate', 'High',
     'Its heavy body and dense feathering make it relatively comfortable in cooler conditions, but it may struggle in intense heat.',
     'Provide generous shade, excellent airflow and cool drinking water. Avoid overcrowding and monitor birds during hot weather.'),

    ('Wyandotte', 'Temperate to cold', 'Moderate', 'High',
     'A hardy breed that generally handles cooler weather well and can adapt to different temperate environments.',
     'Provide ventilation during hot weather and dry, sheltered housing during cold or rainy conditions.'),

    ('Brahma', 'Cool to temperate', 'Low to Moderate', 'Very High',
     'Its large body and dense feathering make it particularly suited to cooler environments. High heat and humidity can be challenging.',
     'Provide deep shade, excellent airflow and plenty of drinking water. Keep its feathered feet clean and dry.'),

    ('Cochin', 'Cool to temperate', 'Low', 'High',
     'A heavily feathered ornamental breed that generally handles cooler weather better than prolonged heat.',
     'Provide shade and ventilation during hot weather. Keep feathered legs and feet clean and dry, especially during rainy seasons.'),

    ('Silkie', 'Mild to temperate', 'Moderate', 'Low to Moderate',
     'Its unusual fluffy feathering provides limited protection from wet weather. It generally does better in mild conditions than in prolonged cold or rain.',
     'Provide dry, covered housing and protection from heavy rain. Maintain shade and ventilation during hot weather.'),

    ('Cornish', 'Warm to temperate', 'Moderate', 'Moderate',
     'A muscular, heavy-bodied breed that generally requires careful climate management, especially during hot weather.',
     'Provide good ventilation, shade and unrestricted access to water. Avoid overcrowding and monitor birds during heat stress.'),

    ('New Hampshire Red', 'Warm to temperate', 'High', 'High',
     'A hardy dual-purpose breed that generally adapts well to different environments, including warm and cooler conditions.',
     'Provide shade and ventilation during hot periods. Maintain dry bedding and protection from strong winds.'),

    ('Jersey Giant', 'Temperate to cool', 'Low to Moderate', 'High',
     'Its very large body makes it more vulnerable to heat stress, although it generally tolerates cooler conditions well.',
     'Provide ample shade, excellent airflow and cool water. Avoid overcrowding and provide spacious housing.'),

    ('Delaware', 'Warm to temperate', 'High', 'High',
     'A dual-purpose breed that generally adapts well to a range of climates when provided with suitable housing.',
     'Provide shade and ventilation during hot weather and dry shelter during cold or rainy periods.'),

    ('Dominique', 'Temperate to cool', 'Moderate', 'High',
     'A traditional American breed known for hardiness and generally good adaptation to cooler environments.',
     'Provide shade and fresh water during hot periods. Maintain dry housing and protection from strong winds.'),

    ('Hamburg', 'Warm to temperate', 'High', 'Moderate',
     'An active and relatively lightweight breed that generally handles warm conditions better than extreme cold.',
     'Provide shaded outdoor space and fresh water. Offer secure shelter during cold weather and strong winds.'),

    ('Minorca', 'Warm and dry', 'Very High', 'Low to Moderate',
     'A Mediterranean breed that generally performs well in warm environments but is less suited to prolonged severe cold.',
     'Provide shade and ventilation during hot weather. Protect its large comb from frost and extreme cold.'),

    ('Ancona', 'Warm and temperate', 'Very High', 'Moderate',
     'An active Mediterranean breed that generally adapts well to warm climates and outdoor environments.',
     'Provide shade and water during hot weather. Supply sheltered housing during cold, wet and windy conditions.'),

    ('Marans', 'Temperate', 'Moderate', 'High',
     'A traditional French breed that generally adapts well to temperate conditions and can tolerate cooler weather.',
     'Provide shade and airflow during hot weather. Keep the coop dry and well ventilated during rainy seasons.'),

    ('Welsummer', 'Temperate', 'Moderate', 'High',
     'A hardy breed that generally performs well in temperate climates and can adapt to cooler conditions.',
     'Provide shaded areas and fresh water during hot weather. Maintain dry bedding and sheltered nesting areas.'),

    ('Barnevelder', 'Temperate to cool', 'Moderate', 'High',
     'A traditional Dutch breed that generally adapts well to temperate and cooler climates.',
     'Provide shade and ventilation during warm periods. Keep housing dry and protect birds from prolonged dampness.'),

    ('Dorking', 'Mild to temperate', 'Moderate', 'Moderate',
     'A traditional English breed that generally prefers moderate conditions and requires protection from prolonged environmental extremes.',
     'Provide shaded housing during hot weather and dry, sheltered accommodation during cold and wet conditions.'),

    ('Faverolles', 'Cool to temperate', 'Low to Moderate', 'High',
     'Its dense feathering and feathered legs make it relatively suited to cooler conditions, but it may struggle in high heat.',
     'Provide shade and good ventilation. Keep feathered legs dry and clean, particularly during wet weather.'),

    ('Pekin Bantam', 'Mild to temperate', 'Low to Moderate', 'Moderate',
     'A heavily feathered bantam that generally prefers mild conditions and requires extra attention in hot or wet environments.',
     'Provide shade and airflow. Keep feathered feet clean and dry and provide covered housing during heavy rain.'),

    ('Japanese Bantam', 'Warm to temperate', 'Moderate', 'Moderate',
     'A small ornamental breed that generally does well in mild to warm conditions but needs protection from severe weather.',
     'Provide shade, fresh water and secure shelter. Protect birds from prolonged rain, strong winds and extreme cold.'),

    ('Sebright', 'Mild to temperate', 'Moderate', 'Moderate',
     'A small ornamental breed that generally does best in moderate conditions and benefits from protected housing.',
     'Provide shade and ventilation during hot weather. Keep housing dry and protect birds from severe cold and wet conditions.'),

    ('Polish', 'Mild to temperate', 'Low to Moderate', 'Moderate',
     'Its prominent crest can obstruct vision and become wet, making careful housing and weather protection important.',
     'Keep the crest clean and dry. Provide covered shelter during rain, good airflow during heat and protection from cold winds.'),

    ('Appenzeller Spitzhauben', 'Cool to temperate', 'High', 'High',
     'An active mountain-origin breed that generally adapts well to cooler conditions and outdoor environments.',
     'Provide secure outdoor space, shade and fresh water. Maintain sheltered housing during severe weather.'),

    ('Araucana', 'Temperate to cool', 'Moderate', 'High',
     'A Chilean breed that generally adapts to temperate and cooler conditions, although individual lines may differ.',
     'Provide shade and ventilation during hot weather. Maintain dry shelter and protection from extreme environmental conditions.'),

    ('Ameraucana', 'Temperate', 'Moderate', 'High',
     'A hardy breed that generally adapts to temperate conditions and can tolerate cooler weather.',
     'Provide shade, clean water and ventilation during hot periods. Keep housing dry during rainy and cold seasons.'),

    ('Easter Egger', 'Variable and adaptable', 'Moderate to High', 'Moderate to High',
     'Because it is a mixed-ancestry chicken, climate adaptability varies depending on its parent breeds and individual genetics.',
     'Evaluate the bird''s physical characteristics and parentage when possible. Provide shade, ventilation, dry shelter and clean water.'),

    ('Cream Legbar', 'Temperate', 'Moderate', 'Moderate to High',
     'A British breed that generally performs well in moderate climates and can adapt to cooler conditions.',
     'Provide shade and ventilation during hot weather. Maintain dry, sheltered housing during cold and wet periods.'),

    ('Olive Egger', 'Variable and adaptable', 'Moderate', 'Moderate',
     'A crossbred chicken whose climate adaptability depends on the breeds used in its parentage.',
     'Check parent-breed characteristics when available. Provide shade, ventilation, clean water and protection from extreme weather.'),

    ('Bielefelder', 'Temperate to cool', 'Moderate', 'High',
     'A large German breed that generally adapts well to temperate and cooler climates.',
     'Provide adequate ventilation and shade during warm weather. Maintain dry housing and sufficient space.'),

    ('German Langshan', 'Temperate to cool', 'Moderate', 'High',
     'A large traditional breed that generally adapts to temperate conditions and can tolerate cooler environments.',
     'Provide shade and fresh water during hot weather. Keep housing dry and well ventilated.'),

    ('Croad Langshan', 'Temperate', 'Moderate', 'High',
     'A traditional large breed that generally adapts to temperate conditions and cooler weather.',
     'Provide shaded areas and good airflow during hot periods. Maintain clean, dry housing.'),

    ('Malay', 'Warm and tropical', 'High', 'Low to Moderate',
     'A tall game-type breed originating from South Asia that generally suits warm climates better than severe cold.',
     'Provide shade, good ventilation and constant access to water. Protect birds from cold winds and prolonged wet conditions.'),

    ('Shamo', 'Warm to temperate', 'High', 'Moderate',
     'A large Japanese game-type breed that generally adapts to warm and temperate conditions but needs careful heat management.',
     'Provide shade, airflow and clean water. Monitor birds during very hot weather and provide dry shelter during cold periods.'),

    ('Aseel', 'Warm and tropical', 'Very High', 'Moderate',
     'A traditional South Asian breed generally associated with warm climates and capable of adapting to tropical environments.',
     'Provide shaded resting areas, good ventilation and clean drinking water. Avoid excessive heat exposure and overcrowding.'),

    ('Old English Game', 'Temperate to warm', 'High', 'Moderate',
     'An active traditional breed that generally adapts to warm and temperate environments.',
     'Provide shade and water during hot weather. Supply secure, dry housing during cold and rainy periods.'),

    ('Modern Game', 'Mild to warm', 'Moderate', 'Low to Moderate',
     'A slender ornamental breed that generally prefers mild to warm conditions and requires protection from severe cold.',
     'Provide sheltered housing, dry bedding and protection from cold winds. Maintain shade and ventilation during hot weather.'),

    ('Serama', 'Warm and tropical', 'High', 'Low to Moderate',
     'A very small Malaysian breed that generally suits warm environments but is vulnerable to cold and sudden weather changes.',
     'Provide dry, sheltered housing and protection from strong winds and heavy rain. Maintain comfortable temperatures for young birds.'),

    ('Naked Neck', 'Warm and tropical', 'Very High', 'Moderate',
     'Its reduced neck feathering helps it dissipate heat, making it generally well suited to warm and tropical environments.',
     'Provide shade and clean water. Protect exposed skin from excessive direct sunlight and provide shelter during cold weather.'),

    ('Icelandic Chicken', 'Cold and temperate', 'Moderate', 'Very High',
     'A traditional Icelandic landrace known for its adaptation to cold and challenging weather conditions.',
     'Provide shade and ventilation during hot weather. Keep housing dry and provide adequate shelter during cold periods.'),

    ('Swedish Flower Hen', 'Temperate to cool', 'Moderate', 'High',
     'A traditional Swedish landrace that generally adapts well to temperate and cooler environments.',
     'Provide shaded areas and water during hot weather. Maintain dry bedding and sheltered housing.'),

    ('Norwegian Jaerhon', 'Cool to temperate', 'Moderate', 'High',
     'A Norwegian breed that generally handles cooler conditions and is suited to temperate environments.',
     'Provide shade and good airflow during hot periods. Keep the coop dry and protect birds from strong winds.'),

    ('Penedesenca', 'Warm and Mediterranean', 'High', 'Moderate',
     'A Spanish Mediterranean breed that generally adapts well to warm conditions and outdoor environments.',
     'Provide shade and clean water during hot weather. Maintain dry shelter during cold and rainy periods.'),

    ('Catalana', 'Warm and Mediterranean', 'High', 'Moderate',
     'A Mediterranean dual-purpose breed that generally performs well in warm and dry environments.',
     'Provide shaded areas, good ventilation and fresh water. Protect birds from prolonged cold and wet conditions.'),

    ('Buckeye', 'Temperate to cold', 'Moderate', 'High',
     'A hardy American breed that generally adapts to temperate and cooler environments.',
     'Provide shade and water during hot weather. Maintain dry, sheltered housing during cold and rainy seasons.'),

    ('Chantecler', 'Cold and temperate', 'Moderate', 'Very High',
     'Developed in Canada, this breed is especially known for its adaptation to cold climates and winter conditions.',
     'Provide ventilation without exposing birds to strong drafts. During hot weather, provide shade, airflow and plenty of clean water.')

) AS C
(
    BreedName,
    ClimatePreference,
    HeatTolerance,
    ColdTolerance,
    ClimateDescription,
    ClimateCareNotes
)
ON B.BreedName = C.BreedName;
GO
-- Stores the different marketplace classifications for chicken breeds
CREATE TABLE BreedCategories
(
    BreedCategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(50) NOT NULL UNIQUE,
    Description NVARCHAR(250)
);
GO

-- Adds breed classifications used for browsing and filtering
INSERT INTO BreedCategories (CategoryName, Description)
VALUES
('Egg', 'Breeds associated with egg production'),
('Layer', 'Breeds commonly raised for laying eggs'),
('Chick', 'Breeds available as young chicks'),
('Rooster', 'Breeds available as male chickens'),
('Meat', 'Breeds suitable for meat production'),
('Show', 'Breeds commonly raised for exhibition'),
('Hatching', 'Breeds whose fertile eggs may be offered for hatching');
GO

-- Connects breeds to their appropriate marketplace classifications
CREATE TABLE BreedCategoryMap
(
    BreedID INT NOT NULL,
    BreedCategoryID INT NOT NULL,

    CONSTRAINT PK_BreedCategoryMap
        PRIMARY KEY (BreedID, BreedCategoryID),

    CONSTRAINT FK_BreedCategoryMap_Breeds
        FOREIGN KEY (BreedID) REFERENCES Breeds(BreedID),

    CONSTRAINT FK_BreedCategoryMap_BreedCategories
        FOREIGN KEY (BreedCategoryID)
        REFERENCES BreedCategories(BreedCategoryID)
);
GO

-- Assigns relevant classifications to breeds without forcing every breed into every category
INSERT INTO BreedCategoryMap (BreedID, BreedCategoryID)
SELECT B.BreedID, C.BreedCategoryID
FROM
(
    VALUES
    ('Rhode Island Red', 'Egg'),
    ('Rhode Island Red', 'Layer'),
    ('Rhode Island Red', 'Meat'),
    ('Leghorn', 'Egg'),
    ('Leghorn', 'Layer'),
    ('Plymouth Rock', 'Egg'),
    ('Plymouth Rock', 'Layer'),
    ('Plymouth Rock', 'Meat'),
    ('Australorp', 'Egg'),
    ('Australorp', 'Layer'),
    ('Australorp', 'Meat'),
    ('Sussex', 'Egg'),
    ('Sussex', 'Layer'),
    ('Sussex', 'Meat'),
    ('Orpington', 'Egg'),
    ('Orpington', 'Layer'),
    ('Orpington', 'Show'),
    ('Wyandotte', 'Egg'),
    ('Wyandotte', 'Layer'),
    ('Wyandotte', 'Show'),
    ('Brahma', 'Meat'),
    ('Brahma', 'Show'),
    ('Cochin', 'Show'),
    ('Silkie', 'Show'),
    ('Cornish', 'Meat'),
    ('New Hampshire Red', 'Egg'),
    ('New Hampshire Red', 'Layer'),
    ('New Hampshire Red', 'Meat'),
    ('Jersey Giant', 'Meat'),
    ('Jersey Giant', 'Show'),
    ('Delaware', 'Egg'),
    ('Delaware', 'Meat'),
    ('Dominique', 'Egg'),
    ('Dominique', 'Layer'),
    ('Hamburg', 'Egg'),
    ('Hamburg', 'Show'),
    ('Minorca', 'Egg'),
    ('Minorca', 'Layer'),
    ('Ancona', 'Egg'),
    ('Ancona', 'Layer'),
    ('Marans', 'Egg'),
    ('Marans', 'Layer'),
    ('Welsummer', 'Egg'),
    ('Welsummer', 'Layer'),
    ('Barnevelder', 'Egg'),
    ('Barnevelder', 'Layer'),
    ('Dorking', 'Meat'),
    ('Faverolles', 'Egg'),
    ('Faverolles', 'Meat'),
    ('Pekin Bantam', 'Show'),
    ('Japanese Bantam', 'Show'),
    ('Sebright', 'Show'),
    ('Polish', 'Show'),
    ('Appenzeller Spitzhauben', 'Egg'),
    ('Appenzeller Spitzhauben', 'Show'),
    ('Araucana', 'Egg'),
    ('Araucana', 'Layer'),
    ('Ameraucana', 'Egg'),
    ('Ameraucana', 'Layer'),
    ('Easter Egger', 'Egg'),
    ('Easter Egger', 'Layer'),
    ('Cream Legbar', 'Egg'),
    ('Cream Legbar', 'Layer'),
    ('Olive Egger', 'Egg'),
    ('Olive Egger', 'Layer'),
    ('Bielefelder', 'Egg'),
    ('Bielefelder', 'Meat'),
    ('Croad Langshan', 'Egg'),
    ('Croad Langshan', 'Meat'),
    ('Malay', 'Show'),
    ('Shamo', 'Show'),
    ('Aseel', 'Show'),
    ('Old English Game', 'Show'),
    ('Modern Game', 'Show'),
    ('Serama', 'Show'),
    ('Naked Neck', 'Egg'),
    ('Naked Neck', 'Meat'),
    ('Icelandic Chicken', 'Egg'),
    ('Icelandic Chicken', 'Layer'),
    ('Swedish Flower Hen', 'Egg'),
    ('Swedish Flower Hen', 'Layer'),
    ('Norwegian Jaerhon', 'Egg'),
    ('Norwegian Jaerhon', 'Layer'),
    ('Penedesenca', 'Egg'),
    ('Penedesenca', 'Layer'),
    ('Catalana', 'Egg'),
    ('Catalana', 'Meat'),
    ('Buckeye', 'Egg'),
    ('Buckeye', 'Meat'),
    ('Chantecler', 'Egg'),
    ('Chantecler', 'Meat')
) AS M(BreedName, CategoryName)
INNER JOIN Breeds B
    ON B.BreedName = M.BreedName
INNER JOIN BreedCategories C
    ON C.CategoryName = M.CategoryName;
GO

-- Stores standard chicken age ranges for product listings and inventory
CREATE TABLE AgeBrackets
(
    AgeBracketID INT IDENTITY(1,1) PRIMARY KEY,
    BracketName NVARCHAR(80) NOT NULL UNIQUE,
    MinimumAgeDays INT NOT NULL,
    MaximumAgeDays INT NULL,

    CONSTRAINT CK_AgeBrackets_Age
        CHECK
        (
            MinimumAgeDays >= 0
            AND
            (
                MaximumAgeDays IS NULL
                OR MaximumAgeDays >= MinimumAgeDays
            )
        )
);
GO

-- Adds standard age brackets for chicks and mature chickens
INSERT INTO AgeBrackets
(BracketName, MinimumAgeDays, MaximumAgeDays)
VALUES
('Day-old', 0, 1),
('Chick', 2, 42),
('Grower', 43, 112),
('Pullet/Cockerel', 113, 168),
('Mature', 169, NULL);
GO

-- Product Catalogue Foundation
-- Stores groups of related products for organized marketplace listings
CREATE TABLE ProductGroups
(
    ProductGroupID INT IDENTITY(1,1) PRIMARY KEY,
    GroupCode NVARCHAR(30) NOT NULL UNIQUE,
    GroupName NVARCHAR(150) NOT NULL UNIQUE,

    GroupType NVARCHAR(30) NOT NULL
        CHECK (GroupType IN
        (
            'Eggs',
            'LiveChicken',
            'DressedChicken',
            'Feed',
            'Medicine',
            'Equipment',
            'Packaging',
            'HerbsAndCare',
            'Other'
        )),

    Description NVARCHAR(700),
    IsActive BIT NOT NULL DEFAULT 1,
    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- Connects product groups to the marketplace categories where customers can browse them
CREATE TABLE ProductGroupClassifications
(
    ProductGroupID INT NOT NULL,
    CategoryID INT NOT NULL,

    CONSTRAINT PK_ProductGroupClassifications
        PRIMARY KEY (ProductGroupID, CategoryID),

    CONSTRAINT FK_ProductGroupClassifications_ProductGroups
        FOREIGN KEY (ProductGroupID)
        REFERENCES ProductGroups(ProductGroupID),

    CONSTRAINT FK_ProductGroupClassifications_ProductCategories
        FOREIGN KEY (CategoryID)
        REFERENCES ProductCategories(CategoryID)
);
GO

-- Stores individual sellable products and their basic pricing information
CREATE TABLE Products
(
    ProductID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ProductCode NVARCHAR(40) NOT NULL UNIQUE,

    ProductGroupID INT NOT NULL,
    CategoryID INT NOT NULL,

    ProductName NVARCHAR(180) NOT NULL,
    ProductDescription NVARCHAR(1500),

    InventoryUnitID INT NOT NULL,
    SalesUnitID INT NOT NULL,

    CostPrice DECIMAL(12,2) NULL,
    SellingPrice DECIMAL(12,2) NOT NULL,

    MinimumOrderQuantity DECIMAL(12,3) NOT NULL DEFAULT 1,

    IsActive BIT NOT NULL DEFAULT 1,
    IsPublished BIT NOT NULL DEFAULT 0,
    IsArchived BIT NOT NULL DEFAULT 0,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_Products_ProductGroups
        FOREIGN KEY (ProductGroupID)
        REFERENCES ProductGroups(ProductGroupID),

    CONSTRAINT FK_Products_ProductCategories
        FOREIGN KEY (CategoryID)
        REFERENCES ProductCategories(CategoryID),

    CONSTRAINT FK_Products_InventoryUnits
        FOREIGN KEY (InventoryUnitID)
        REFERENCES ProductUnits(UnitID),

    CONSTRAINT FK_Products_SalesUnits
        FOREIGN KEY (SalesUnitID)
        REFERENCES ProductUnits(UnitID),

    CONSTRAINT CK_Products_CostPrice
        CHECK (CostPrice IS NULL OR CostPrice >= 0),

    CONSTRAINT CK_Products_SellingPrice
        CHECK (SellingPrice >= 0),

    CONSTRAINT CK_Products_MinimumOrderQuantity
        CHECK (MinimumOrderQuantity > 0)
);
GO

-- Creates indexes to improve product catalog searches and filtering
CREATE INDEX IX_Products_ProductGroupID
ON Products(ProductGroupID);
GO

CREATE INDEX IX_Products_CategoryID
ON Products(CategoryID);
GO

CREATE INDEX IX_Products_Catalog
ON Products(IsActive, IsPublished, IsArchived);
GO

-- Product Specific Details
-- Stores egg-specific information such as breed, egg size, shell color, and packaging
CREATE TABLE EggProductDetails
(
    ProductID BIGINT PRIMARY KEY,

    BreedID INT NULL,

    EggSize NVARCHAR(20) NOT NULL
        CHECK (EggSize IN
        (
            'Small',
            'Medium',
            'Large',
            'Extra Large',
            'Mixed',
            'Unspecified'
        )),

    ShellColor NVARCHAR(50) NOT NULL,
    AverageWeightGrams DECIMAL(8,2) NULL,

    PiecesPerPackage INT NOT NULL DEFAULT 30,

    IsFertile BIT NOT NULL DEFAULT 0,

    StorageRecommendation NVARCHAR(500) NULL,
    EggDescription NVARCHAR(700) NULL,

    CONSTRAINT FK_EggProductDetails_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_EggProductDetails_Breeds
        FOREIGN KEY (BreedID)
        REFERENCES Breeds(BreedID),

    CONSTRAINT CK_EggProductDetails_Weight
        CHECK (AverageWeightGrams IS NULL OR AverageWeightGrams > 0),

    CONSTRAINT CK_EggProductDetails_Package
        CHECK (PiecesPerPackage > 0)
);
GO

-- Stores information about live chickens offered for sale
CREATE TABLE LiveChickenProductDetails
(
    ProductID BIGINT PRIMARY KEY,

    BreedID INT NULL,
    AgeBracketID INT NULL,

    Sex NVARCHAR(20) NOT NULL DEFAULT 'Unsexed'
        CHECK (Sex IN
        (
            'Male',
            'Female',
            'Unsexed'
        )),

    AverageWeightKg DECIMAL(8,3) NULL,

    IsBreedingStock BIT NOT NULL DEFAULT 0,
    IsForEggProduction BIT NOT NULL DEFAULT 0,
    IsForMeatProduction BIT NOT NULL DEFAULT 0,
    IsForShow BIT NOT NULL DEFAULT 0,

    Description NVARCHAR(1000) NULL,

    CONSTRAINT FK_LiveChickenProductDetails_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_LiveChickenProductDetails_Breeds
        FOREIGN KEY (BreedID)
        REFERENCES Breeds(BreedID),

    CONSTRAINT FK_LiveChickenProductDetails_AgeBrackets
        FOREIGN KEY (AgeBracketID)
        REFERENCES AgeBrackets(AgeBracketID),

    CONSTRAINT CK_LiveChickenProductDetails_Weight
        CHECK (AverageWeightKg IS NULL OR AverageWeightKg > 0)
);
GO

-- Stores information about dressed chicken products and their available cuts
CREATE TABLE DressedChickenProductDetails
(
    ProductID BIGINT PRIMARY KEY,

    SourceBreedID INT NULL,

    CutType NVARCHAR(50) NOT NULL
        CHECK (CutType IN
        (
            'Whole Chicken',
            'Breast',
            'Legs',
            'Thighs',
            'Drumsticks',
            'Wings',
            'Neck',
            'Back',
            'Liver',
            'Gizzard',
            'Feet',
            'Other Cuts'
        )),

    IsSkinless BIT NOT NULL DEFAULT 0,
    IsBoneless BIT NOT NULL DEFAULT 0,

    AveragePackageWeightKg DECIMAL(8,3) NULL,

    ProcessingDate DATE NULL,
    PackagingType NVARCHAR(100) NULL,

    StorageType NVARCHAR(30) NULL
        CHECK (StorageType IS NULL OR StorageType IN
        (
            'Fresh',
            'Chilled',
            'Frozen'
        )),

    ProductDescription NVARCHAR(1000) NULL,

    CONSTRAINT FK_DressedChickenProductDetails_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_DressedChickenProductDetails_Breeds
        FOREIGN KEY (SourceBreedID)
        REFERENCES Breeds(BreedID),

    CONSTRAINT CK_DressedChickenProductDetails_Weight
        CHECK (AveragePackageWeightKg IS NULL OR AveragePackageWeightKg > 0)
);
GO

-- Stores product information and usage guidance for herbs and poultry-care supplies
CREATE TABLE PoultryCareProductDetails
(
    ProductID BIGINT PRIMARY KEY,

    CareCategory NVARCHAR(50) NOT NULL
        CHECK (CareCategory IN
        (
            'Herbs',
            'Natural Supplements',
            'Poultry Hygiene',
            'Cleaning Supplies',
            'Poultry Equipment',
            'Feed Additives',
            'Veterinary Supplies',
            'Other'
        )),

    TargetPurpose NVARCHAR(300) NULL,

    Ingredients NVARCHAR(1000) NULL,
    UsageInstructions NVARCHAR(1000) NULL,
    SafetyPrecautions NVARCHAR(1000) NULL,

    Manufacturer NVARCHAR(150) NULL,
    ExpirationDate DATE NULL,

    ProductDescription NVARCHAR(1000) NULL,

    CONSTRAINT FK_PoultryCareProductDetails_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
);
GO

-- Product Unit Conversion System
-- Stores conversion rules between a product's inventory unit and its selling units
CREATE TABLE ProductUnitConversions
(
    ConversionID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,
    FromUnitID INT NOT NULL,
    ToUnitID INT NOT NULL,

    ConversionFactor DECIMAL(18,6) NOT NULL,

    IsDefault BIT NOT NULL DEFAULT 0,
    IsActive BIT NOT NULL DEFAULT 1,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductUnitConversions_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductUnitConversions_FromUnit
        FOREIGN KEY (FromUnitID)
        REFERENCES ProductUnits(UnitID),

    CONSTRAINT FK_ProductUnitConversions_ToUnit
        FOREIGN KEY (ToUnitID)
        REFERENCES ProductUnits(UnitID),

    CONSTRAINT CK_ProductUnitConversions_Factor
        CHECK (ConversionFactor > 0),

    CONSTRAINT CK_ProductUnitConversions_DifferentUnits
        CHECK (FromUnitID <> ToUnitID),

    CONSTRAINT UQ_ProductUnitConversions_ProductUnits
        UNIQUE (ProductID, FromUnitID, ToUnitID)
);
GO

-- Prevents more than one active default conversion for the same product
CREATE UNIQUE INDEX UX_ProductUnitConversions_Default
ON ProductUnitConversions(ProductID)
WHERE IsDefault = 1 AND IsActive = 1;
GO

-- Creates a view showing product unit conversions with readable unit names
CREATE VIEW vw_ProductUnitConversions
AS
SELECT
    PUC.ConversionID,
    PUC.ProductID,
    P.ProductCode,
    P.ProductName,

    FU.UnitName AS FromUnit,
    TU.UnitName AS ToUnit,

    PUC.ConversionFactor,
    PUC.IsDefault,
    PUC.IsActive

FROM ProductUnitConversions PUC
INNER JOIN Products P
    ON P.ProductID = PUC.ProductID
INNER JOIN ProductUnits FU
    ON FU.UnitID = PUC.FromUnitID
INNER JOIN ProductUnits TU
    ON TU.UnitID = PUC.ToUnitID;
GO

-- Inventory Management System
-- Stores the current inventory balance and stock threshold for each product
CREATE TABLE ProductInventory
(
    InventoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL UNIQUE,

    QuantityOnHand DECIMAL(18,3) NOT NULL DEFAULT 0,
    QuantityReserved DECIMAL(18,3) NOT NULL DEFAULT 0,

    MinimumStockLevel DECIMAL(18,3) NOT NULL DEFAULT 0,
    ReorderQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,

    LastRestockedDate DATETIME2 NULL,
    LastStockUpdated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductInventory_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT CK_ProductInventory_OnHand
        CHECK (QuantityOnHand >= 0),

    CONSTRAINT CK_ProductInventory_Reserved
        CHECK
        (
            QuantityReserved >= 0
            AND QuantityReserved <= QuantityOnHand
        ),

    CONSTRAINT CK_ProductInventory_Minimum
        CHECK (MinimumStockLevel >= 0),

    CONSTRAINT CK_ProductInventory_Reorder
        CHECK (ReorderQuantity >= 0)
);
GO

-- Creates an inventory record automatically whenever a new product is registered
CREATE TRIGGER TR_Products_CreateInventory
ON Products
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO ProductInventory
    (
        ProductID,
        QuantityOnHand,
        QuantityReserved,
        MinimumStockLevel,
        ReorderQuantity
    )
    SELECT
        ProductID,
        0,
        0,
        0,
        0
    FROM inserted;
END;
GO

-- Records every inventory increase, decrease, reservation, release, and adjustment
CREATE TABLE InventoryTransactions
(
    InventoryTransactionID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,

    TransactionType NVARCHAR(30) NOT NULL
        CHECK (TransactionType IN
        (
            'InitialStock',
            'StockReceived',
            'StockAdjustment',
            'StockReserved',
            'StockReleased',
            'StockFulfilled',
            'StockDamaged',
            'StockReturned',
            'StockExpired'
        )),

    QuantityChange DECIMAL(18,3) NOT NULL,

    QuantityBefore DECIMAL(18,3) NOT NULL,
    QuantityAfter DECIMAL(18,3) NOT NULL,

    ReferenceType NVARCHAR(50) NULL,
    ReferenceID BIGINT NULL,

    Remarks NVARCHAR(500) NULL,

    PerformedBy INT NULL,
    TransactionDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_InventoryTransactions_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_InventoryTransactions_Users
        FOREIGN KEY (PerformedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_InventoryTransactions_Quantity
        CHECK (QuantityChange <> 0),

    CONSTRAINT CK_InventoryTransactions_Before
        CHECK (QuantityBefore >= 0),

    CONSTRAINT CK_InventoryTransactions_After
        CHECK (QuantityAfter >= 0)
);
GO

-- Creates an index for viewing a product's inventory transaction history
CREATE INDEX IX_InventoryTransactions_ProductDate
ON InventoryTransactions(ProductID, TransactionDate DESC);
GO

-- Stores stock adjustments made by administrators for auditing purposes
CREATE TABLE InventoryAdjustments
(
    AdjustmentID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,

    AdjustmentType NVARCHAR(30) NOT NULL
        CHECK (AdjustmentType IN
        (
            'Increase',
            'Decrease',
            'Correction',
            'Damaged',
            'Expired',
            'Returned'
        )),

    Quantity DECIMAL(18,3) NOT NULL,

    Reason NVARCHAR(500) NOT NULL,

    ApprovedBy INT NULL,
    AdjustedBy INT NOT NULL,

    AdjustmentDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_InventoryAdjustments_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_InventoryAdjustments_ApprovedBy
        FOREIGN KEY (ApprovedBy)
        REFERENCES Users(UserID),

    CONSTRAINT FK_InventoryAdjustments_AdjustedBy
        FOREIGN KEY (AdjustedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_InventoryAdjustments_Quantity
        CHECK (Quantity > 0)
);
GO

-- Displays stock availability and identifies products that need restocking
CREATE VIEW vw_ProductStockStatus
AS
SELECT
    P.ProductID,
    P.ProductCode,
    P.ProductName,
    P.CategoryID,

    PI.QuantityOnHand,
    PI.QuantityReserved,

    PI.QuantityOnHand - PI.QuantityReserved
        AS AvailableStock,

    PI.MinimumStockLevel,
    PI.ReorderQuantity,

    CASE
        WHEN PI.QuantityOnHand - PI.QuantityReserved <= 0
            THEN 'Out of Stock'

        WHEN PI.QuantityOnHand - PI.QuantityReserved <= PI.MinimumStockLevel
            THEN 'Limited Stock'

        ELSE 'In Stock'
    END AS StockStatus,

    CASE
        WHEN PI.QuantityOnHand - PI.QuantityReserved <= 0
            THEN 'Restock Required'

        WHEN PI.QuantityOnHand - PI.QuantityReserved <= PI.MinimumStockLevel
            THEN 'Below Stock Threshold'

        ELSE 'Stock Sufficient'
    END AS RestockStatus

FROM Products P
INNER JOIN ProductInventory PI
    ON PI.ProductID = P.ProductID
WHERE P.IsArchived = 0;
GO

-- Supplier Purchasing and Restocking System
-- Connects products to their suppliers and stores supplier-specific purchasing information
CREATE TABLE ProductSuppliers
(
    ProductSupplierID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,
    SupplierID INT NOT NULL,

    SupplierProductCode NVARCHAR(60) NULL,
    SupplierProductName NVARCHAR(180) NULL,

    LastPurchasePrice DECIMAL(12,2) NULL,
    PreferredSupplier BIT NOT NULL DEFAULT 0,

    LeadTimeDays INT NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductSuppliers_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductSuppliers_Suppliers
        FOREIGN KEY (SupplierID)
        REFERENCES Suppliers(SupplierID),

    CONSTRAINT UQ_ProductSuppliers_ProductSupplier
        UNIQUE (ProductID, SupplierID),

    CONSTRAINT CK_ProductSuppliers_PurchasePrice
        CHECK (LastPurchasePrice IS NULL OR LastPurchasePrice >= 0),

    CONSTRAINT CK_ProductSuppliers_LeadTime
        CHECK (LeadTimeDays IS NULL OR LeadTimeDays >= 0)
);
GO

-- Stores supplier purchase orders created by administrators
CREATE TABLE PurchaseOrders
(
    PurchaseOrderID BIGINT IDENTITY(1,1) PRIMARY KEY,

    PurchaseOrderNumber NVARCHAR(40) NOT NULL UNIQUE,

    SupplierID INT NOT NULL,

    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    ExpectedDeliveryDate DATE NULL,
    SupplierConfirmedDate DATE NULL,

    PurchaseOrderStatus NVARCHAR(30) NOT NULL DEFAULT 'Draft'
        CHECK (PurchaseOrderStatus IN
        (
            'Draft',
            'Submitted',
            'PartiallyReceived',
            'Received',
            'Cancelled'
        )),

    Subtotal DECIMAL(14,2) NOT NULL DEFAULT 0,
    OtherCharges DECIMAL(12,2) NOT NULL DEFAULT 0,
    TotalAmount DECIMAL(14,2) NOT NULL DEFAULT 0,

    Notes NVARCHAR(1000) NULL,

    CreatedBy INT NOT NULL,
    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_PurchaseOrders_Suppliers
        FOREIGN KEY (SupplierID)
        REFERENCES Suppliers(SupplierID),

    CONSTRAINT FK_PurchaseOrders_CreatedBy
        FOREIGN KEY (CreatedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_PurchaseOrders_Subtotal
        CHECK (Subtotal >= 0),

    CONSTRAINT CK_PurchaseOrders_OtherCharges
        CHECK (OtherCharges >= 0),

    CONSTRAINT CK_PurchaseOrders_Total
        CHECK (TotalAmount >= 0)
);
GO

-- Stores the individual products and quantities included in each supplier purchase order
CREATE TABLE PurchaseOrderItems
(
    PurchaseOrderItemID BIGINT IDENTITY(1,1) PRIMARY KEY,

    PurchaseOrderID BIGINT NOT NULL,
    ProductID BIGINT NOT NULL,

    QuantityOrdered DECIMAL(18,3) NOT NULL,
    QuantityReceived DECIMAL(18,3) NOT NULL DEFAULT 0,

    UnitID INT NOT NULL,

    UnitCost DECIMAL(12,2) NOT NULL,
    LineTotal AS (QuantityOrdered * UnitCost) PERSISTED,

    Remarks NVARCHAR(500) NULL,

    CONSTRAINT FK_PurchaseOrderItems_PurchaseOrders
        FOREIGN KEY (PurchaseOrderID)
        REFERENCES PurchaseOrders(PurchaseOrderID),

    CONSTRAINT FK_PurchaseOrderItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_PurchaseOrderItems_Units
        FOREIGN KEY (UnitID)
        REFERENCES ProductUnits(UnitID),

    CONSTRAINT UQ_PurchaseOrderItems_OrderProduct
        UNIQUE (PurchaseOrderID, ProductID),

    CONSTRAINT CK_PurchaseOrderItems_Quantity
        CHECK
        (
            QuantityOrdered > 0
            AND QuantityReceived >= 0
            AND QuantityReceived <= QuantityOrdered
        ),

    CONSTRAINT CK_PurchaseOrderItems_UnitCost
        CHECK (UnitCost >= 0)
);
GO

-- Records each delivery received from a supplier against a purchase order
CREATE TABLE GoodsReceipts
(
    GoodsReceiptID BIGINT IDENTITY(1,1) PRIMARY KEY,

    GoodsReceiptNumber NVARCHAR(40) NOT NULL UNIQUE,

    PurchaseOrderID BIGINT NOT NULL,

    DeliveryDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    SupplierDeliveryReference NVARCHAR(100) NULL,

    ReceiptStatus NVARCHAR(20) NOT NULL DEFAULT 'Completed'
        CHECK (ReceiptStatus IN
        (
            'Draft',
            'Completed',
            'Cancelled'
        )),

    ReceivedBy INT NOT NULL,

    Remarks NVARCHAR(1000) NULL,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_GoodsReceipts_PurchaseOrders
        FOREIGN KEY (PurchaseOrderID)
        REFERENCES PurchaseOrders(PurchaseOrderID),

    CONSTRAINT FK_GoodsReceipts_ReceivedBy
        FOREIGN KEY (ReceivedBy)
        REFERENCES Users(UserID)
);
GO

-- Stores the products and actual quantities included in each supplier delivery
CREATE TABLE GoodsReceiptItems
(
    GoodsReceiptItemID BIGINT IDENTITY(1,1) PRIMARY KEY,

    GoodsReceiptID BIGINT NOT NULL,
    PurchaseOrderItemID BIGINT NOT NULL,

    QuantityReceived DECIMAL(18,3) NOT NULL,

    Remarks NVARCHAR(500) NULL,

    CONSTRAINT FK_GoodsReceiptItems_GoodsReceipts
        FOREIGN KEY (GoodsReceiptID)
        REFERENCES GoodsReceipts(GoodsReceiptID),

    CONSTRAINT FK_GoodsReceiptItems_PurchaseOrderItems
        FOREIGN KEY (PurchaseOrderItemID)
        REFERENCES PurchaseOrderItems(PurchaseOrderItemID),

    CONSTRAINT CK_GoodsReceiptItems_Quantity
        CHECK (QuantityReceived > 0),

    CONSTRAINT UQ_GoodsReceiptItems_ReceiptOrderItem
        UNIQUE (GoodsReceiptID, PurchaseOrderItemID)
);
GO

-- Creates an index for finding purchase orders by supplier and order date
CREATE INDEX IX_PurchaseOrders_SupplierDate
ON PurchaseOrders(SupplierID, OrderDate DESC);
GO

-- Creates an index for tracking products included in supplier purchase orders
CREATE INDEX IX_PurchaseOrderItems_ProductID
ON PurchaseOrderItems(ProductID);
GO

-- Displays outstanding quantities from submitted and partially received supplier orders
CREATE VIEW vw_ExpectedIncomingStock
AS
SELECT
    PO.PurchaseOrderID,
    PO.PurchaseOrderNumber,

    S.SupplierID,
    S.SupplierName,

    PO.PurchaseOrderStatus,
    PO.ExpectedDeliveryDate,
    PO.SupplierConfirmedDate,

    POI.PurchaseOrderItemID,
    P.ProductID,
    P.ProductCode,
    P.ProductName,

    POI.QuantityOrdered,
    POI.QuantityReceived,

    POI.QuantityOrdered - POI.QuantityReceived
        AS OutstandingQuantity,

    PU.UnitName AS PurchaseUnit

FROM PurchaseOrders PO
INNER JOIN Suppliers S
    ON S.SupplierID = PO.SupplierID
INNER JOIN PurchaseOrderItems POI
    ON POI.PurchaseOrderID = PO.PurchaseOrderID
INNER JOIN Products P
    ON P.ProductID = POI.ProductID
INNER JOIN ProductUnits PU
    ON PU.UnitID = POI.UnitID

WHERE PO.PurchaseOrderStatus IN
(
    'Submitted',
    'PartiallyReceived'
)
AND POI.QuantityOrdered > POI.QuantityReceived;
GO

-- Restock Estimates and Customer Restock Information System
-- Stores administrator-managed restock estimates for individual products
CREATE TABLE ProductRestockEstimates
(
    RestockEstimateID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,

    EstimatedRestockDate DATE NOT NULL,
    SupplierConfirmedDate DATE NULL,

    EstimatedDays INT NOT NULL DEFAULT 15,

    EstimateSource NVARCHAR(30) NOT NULL DEFAULT 'AdminEstimate'
        CHECK (EstimateSource IN
        (
            'AdminEstimate',
            'SupplierConfirmed',
            'PurchaseOrder',
            'Other'
        )),

    IsPublished BIT NOT NULL DEFAULT 0,
    IsActive BIT NOT NULL DEFAULT 1,

    CustomerMessage NVARCHAR(500) NULL,
    InternalNotes NVARCHAR(1000) NULL,

    CreatedBy INT NOT NULL,
    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    PublishedBy INT NULL,
    PublishedDate DATETIME2 NULL,

    LastUpdated DATETIME2 NULL,

    CONSTRAINT FK_ProductRestockEstimates_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductRestockEstimates_CreatedBy
        FOREIGN KEY (CreatedBy)
        REFERENCES Users(UserID),

    CONSTRAINT FK_ProductRestockEstimates_PublishedBy
        FOREIGN KEY (PublishedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_ProductRestockEstimates_Days
        CHECK (EstimatedDays >= 0),

    CONSTRAINT CK_ProductRestockEstimates_Publication
        CHECK
        (
            IsPublished = 0
            OR
            (
                PublishedBy IS NOT NULL
                AND PublishedDate IS NOT NULL
            )
        )
);
GO

-- Creates an index for retrieving active restock estimates for a product
CREATE INDEX IX_ProductRestockEstimates_ProductActive
ON ProductRestockEstimates(ProductID, IsActive, IsPublished);
GO

-- Displays only published restock estimates to the customer-facing application
CREATE VIEW vw_CustomerRestockInformation
AS
SELECT
    P.ProductID,
    P.ProductCode,
    P.ProductName,

    PI.QuantityOnHand,
    PI.QuantityReserved,

    PI.QuantityOnHand - PI.QuantityReserved
        AS AvailableStock,

    S.StockStatus,

    RE.RestockEstimateID,

    CASE
        WHEN RE.SupplierConfirmedDate IS NOT NULL
            THEN RE.SupplierConfirmedDate
        ELSE RE.EstimatedRestockDate
    END AS ExpectedRestockDate,

    CASE
        WHEN RE.SupplierConfirmedDate IS NOT NULL
            THEN 'Supplier Confirmed'
        ELSE 'Estimated Restock'
    END AS RestockDateType,

    RE.CustomerMessage,
    RE.PublishedDate

FROM Products P
INNER JOIN ProductInventory PI
    ON PI.ProductID = P.ProductID
INNER JOIN vw_ProductStockStatus S
    ON S.ProductID = P.ProductID
INNER JOIN ProductRestockEstimates RE
    ON RE.ProductID = P.ProductID

WHERE
    P.IsActive = 1
    AND P.IsPublished = 1
    AND P.IsArchived = 0
    AND RE.IsActive = 1
    AND RE.IsPublished = 1;
GO

-- Notification and Alert System
-- Stores notification types used throughout the application
CREATE TABLE NotificationTypes
(
    NotificationTypeID INT IDENTITY(1,1) PRIMARY KEY,

    TypeCode NVARCHAR(50) NOT NULL UNIQUE,
    TypeName NVARCHAR(100) NOT NULL,

    Description NVARCHAR(500) NULL,

    IsActive BIT NOT NULL DEFAULT 1
);
GO

-- Adds the standard notification types used by customers and administrators
INSERT INTO NotificationTypes
(
    TypeCode,
    TypeName,
    Description
)
VALUES
('ORDER_CREATED', 'Order Created', 'A customer order has been successfully created'),
('ORDER_CONFIRMED', 'Order Confirmed', 'An order has been confirmed'),
('ORDER_STATUS', 'Order Status Updated', 'An order status has changed'),
('PAYMENT_RECEIVED', 'Payment Received', 'A customer payment has been recorded'),
('PAYMENT_VERIFIED', 'Payment Verified', 'A customer payment has been verified'),
('PAYMENT_REJECTED', 'Payment Rejected', 'A submitted payment requires correction'),
('REFUND_PROCESSED', 'Refund Processed', 'A customer refund has been processed'),
('PREORDER_UPDATE', 'Pre-Order Update', 'A pre-order has been updated'),
('RESTOCK_AVAILABLE', 'Product Restocked', 'A previously unavailable product is available again'),
('RESTOCK_ESTIMATE', 'Restock Estimate Updated', 'A product restock estimate has changed'),
('LOW_STOCK', 'Low Stock Alert', 'A product has reached its minimum stock threshold'),
('OUT_OF_STOCK', 'Out of Stock Alert', 'A product has no available stock'),
('PURCHASE_ORDER', 'Purchase Order Update', 'A supplier purchase order has been updated'),
('SUPPLIER_DELIVERY', 'Supplier Delivery Update', 'A supplier delivery has been received'),
('INVENTORY_ADJUSTMENT', 'Inventory Adjustment', 'An inventory adjustment has been recorded'),
('SYSTEM_ALERT', 'System Alert', 'An important system event requires attention');
GO

-- Stores individual notifications delivered to customers and administrators
CREATE TABLE Notifications
(
    NotificationID BIGINT IDENTITY(1,1) PRIMARY KEY,

    UserID INT NOT NULL,
    NotificationTypeID INT NOT NULL,

    Title NVARCHAR(180) NOT NULL,
    Message NVARCHAR(1000) NOT NULL,

    ReferenceType NVARCHAR(50) NULL,
    ReferenceID BIGINT NULL,

    Priority NVARCHAR(20) NOT NULL DEFAULT 'Normal'
        CHECK (Priority IN
        (
            'Low',
            'Normal',
            'High',
            'Urgent'
        )),

    IsRead BIT NOT NULL DEFAULT 0,
    ReadDate DATETIME2 NULL,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Notifications_Users
        FOREIGN KEY (UserID)
        REFERENCES Users(UserID),

    CONSTRAINT FK_Notifications_NotificationTypes
        FOREIGN KEY (NotificationTypeID)
        REFERENCES NotificationTypes(NotificationTypeID),

    CONSTRAINT CK_Notifications_ReadDate
        CHECK
        (
            (IsRead = 0 AND ReadDate IS NULL)
            OR
            (IsRead = 1 AND ReadDate IS NOT NULL)
        )
);
GO

-- Tracks delivery attempts through external notification channels
CREATE TABLE NotificationDeliveries
(
    NotificationDeliveryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    NotificationID BIGINT NOT NULL,

    DeliveryChannel NVARCHAR(20) NOT NULL
        CHECK (DeliveryChannel IN
        (
            'InApp',
            'Email',
            'SMS',
            'Push'
        )),

    DeliveryStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (DeliveryStatus IN
        (
            'Pending',
            'Processing',
            'Sent',
            'Failed',
            'Cancelled'
        )),

    RecipientAddress NVARCHAR(255) NULL,

    AttemptCount INT NOT NULL DEFAULT 0,

    LastAttemptDate DATETIME2 NULL,
    SentDate DATETIME2 NULL,

    FailureReason NVARCHAR(1000) NULL,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_NotificationDeliveries_Notifications
        FOREIGN KEY (NotificationID)
        REFERENCES Notifications(NotificationID),

    CONSTRAINT CK_NotificationDeliveries_Attempts
        CHECK (AttemptCount >= 0)
);
GO

-- Creates an index for retrieving a user's newest notifications
CREATE INDEX IX_Notifications_UserDate
ON Notifications(UserID, DateCreated DESC);
GO

-- Creates an index for retrieving unread notifications efficiently
CREATE INDEX IX_Notifications_Unread
ON Notifications(UserID, IsRead, DateCreated DESC);
GO

-- Creates an index for processing pending email, SMS, and push deliveries
CREATE INDEX IX_NotificationDeliveries_Pending
ON NotificationDeliveries(DeliveryStatus, DeliveryChannel, DateCreated);
GO

-- Displays unread notification counts for each user
CREATE VIEW vw_UserUnreadNotificationCount
AS
SELECT
    U.UserID,
    U.Username,

    COUNT(N.NotificationID) AS UnreadNotificationCount

FROM Users U
LEFT JOIN Notifications N
    ON N.UserID = U.UserID
    AND N.IsRead = 0

GROUP BY
    U.UserID,
    U.Username;
GO

-- Customer Wishlist, Restock Subscriptions, and Notification Preferences
-- Stores customer wishlists
CREATE TABLE Wishlists
(
    WishlistID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CustomerID INT NOT NULL UNIQUE,

    WishlistName NVARCHAR(100) NOT NULL DEFAULT 'My Wishlist',

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_Wishlists_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID)
);
GO

-- Stores the products saved by customers in their wishlists
CREATE TABLE WishlistItems
(
    WishlistItemID BIGINT IDENTITY(1,1) PRIMARY KEY,

    WishlistID BIGINT NOT NULL,
    ProductID BIGINT NOT NULL,

    DateAdded DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_WishlistItems_Wishlists
        FOREIGN KEY (WishlistID)
        REFERENCES Wishlists(WishlistID),

    CONSTRAINT FK_WishlistItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT UQ_WishlistItems_WishlistProduct
        UNIQUE (WishlistID, ProductID)
);
GO

-- Allows customers to subscribe to restock updates for specific products
CREATE TABLE ProductRestockSubscriptions
(
    SubscriptionID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CustomerID INT NOT NULL,
    ProductID BIGINT NOT NULL,

    IsActive BIT NOT NULL DEFAULT 1,

    DateSubscribed DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    DateUnsubscribed DATETIME2 NULL,

    CONSTRAINT FK_ProductRestockSubscriptions_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT FK_ProductRestockSubscriptions_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT UQ_ProductRestockSubscriptions_CustomerProduct
        UNIQUE (CustomerID, ProductID),

    CONSTRAINT CK_ProductRestockSubscriptions_Dates
        CHECK
        (
            (IsActive = 1 AND DateUnsubscribed IS NULL)
            OR
            (IsActive = 0 AND DateUnsubscribed IS NOT NULL)
        )
);
GO

-- Stores each customer's notification preferences by notification type
CREATE TABLE UserNotificationPreferences
(
    PreferenceID BIGINT IDENTITY(1,1) PRIMARY KEY,

    UserID INT NOT NULL,
    NotificationTypeID INT NOT NULL,

    AllowInApp BIT NOT NULL DEFAULT 1,
    AllowEmail BIT NOT NULL DEFAULT 0,
    AllowSMS BIT NOT NULL DEFAULT 0,
    AllowPush BIT NOT NULL DEFAULT 0,

    DateUpdated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_UserNotificationPreferences_Users
        FOREIGN KEY (UserID)
        REFERENCES Users(UserID),

    CONSTRAINT FK_UserNotificationPreferences_NotificationTypes
        FOREIGN KEY (NotificationTypeID)
        REFERENCES NotificationTypes(NotificationTypeID),

    CONSTRAINT UQ_UserNotificationPreferences_UserType
        UNIQUE (UserID, NotificationTypeID)
);
GO

-- Creates an index for retrieving a customer's saved products
CREATE INDEX IX_WishlistItems_WishlistID
ON WishlistItems(WishlistID, DateAdded DESC);
GO

-- Creates an index for finding customers following a product
CREATE INDEX IX_ProductRestockSubscriptions_ProductActive
ON ProductRestockSubscriptions(ProductID, IsActive);
GO

-- Displays customer wishlist products with their current stock information
CREATE VIEW vw_CustomerWishlist
AS
SELECT
    W.CustomerID,
    W.WishlistID,

    WI.WishlistItemID,
    WI.DateAdded,

    P.ProductID,
    P.ProductCode,
    P.ProductName,
    P.ProductDescription,
    P.SellingPrice,

    PI.QuantityOnHand,
    PI.QuantityReserved,
    PI.QuantityOnHand - PI.QuantityReserved
        AS AvailableStock,

    S.StockStatus

FROM Wishlists W
INNER JOIN WishlistItems WI
    ON WI.WishlistID = W.WishlistID
INNER JOIN Products P
    ON P.ProductID = WI.ProductID
INNER JOIN ProductInventory PI
    ON PI.ProductID = P.ProductID
INNER JOIN vw_ProductStockStatus S
    ON S.ProductID = P.ProductID

WHERE
    P.IsActive = 1
    AND P.IsArchived = 0;
GO

-- Flock Management and Product Traceability System
-- Stores the poultry flocks maintained by the business or its suppliers
CREATE TABLE Flocks
(
    FlockID BIGINT IDENTITY(1,1) PRIMARY KEY,

    FlockCode NVARCHAR(40) NOT NULL UNIQUE,
    FlockName NVARCHAR(150) NOT NULL,

    BreedID INT NULL,

    FlockPurpose NVARCHAR(30) NOT NULL
        CHECK (FlockPurpose IN
        (
            'EggProduction',
            'MeatProduction',
            'Breeding',
            'Show',
            'Mixed',
            'Other'
        )),

    SourceSupplierID INT NULL,

    InitialBirdCount INT NOT NULL DEFAULT 0,
    CurrentBirdCount INT NOT NULL DEFAULT 0,

    AcquisitionDate DATE NULL,
    StartDate DATE NULL,
    EndDate DATE NULL,

    HousingLocation NVARCHAR(200) NULL,
    ManagementNotes NVARCHAR(1000) NULL,

    FlockStatus NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (FlockStatus IN
        (
            'Active',
            'Inactive',
            'Sold',
            'Closed'
        )),

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Flocks_Breeds
        FOREIGN KEY (BreedID)
        REFERENCES Breeds(BreedID),

    CONSTRAINT FK_Flocks_Suppliers
        FOREIGN KEY (SourceSupplierID)
        REFERENCES Suppliers(SupplierID),

    CONSTRAINT CK_Flocks_BirdCounts
        CHECK
        (
            InitialBirdCount >= 0
            AND CurrentBirdCount >= 0
        ),

    CONSTRAINT CK_Flocks_Dates
        CHECK
        (
            EndDate IS NULL
            OR StartDate IS NULL
            OR EndDate >= StartDate
        )
);
GO

-- Records changes in flock population, including additions, losses, and removals
CREATE TABLE FlockMovements
(
    FlockMovementID BIGINT IDENTITY(1,1) PRIMARY KEY,

    FlockID BIGINT NOT NULL,

    MovementType NVARCHAR(30) NOT NULL
        CHECK (MovementType IN
        (
            'Addition',
            'Death',
            'Sale',
            'TransferIn',
            'TransferOut',
            'Correction'
        )),

    BirdQuantity INT NOT NULL,

    MovementDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    Reason NVARCHAR(500) NULL,

    RecordedBy INT NOT NULL,

    CONSTRAINT FK_FlockMovements_Flocks
        FOREIGN KEY (FlockID)
        REFERENCES Flocks(FlockID),

    CONSTRAINT FK_FlockMovements_Users
        FOREIGN KEY (RecordedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_FlockMovements_Quantity
        CHECK (BirdQuantity > 0)
);
GO

-- Stores production and collection batches for traceable products
CREATE TABLE ProductBatches
(
    ProductBatchID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductBatchCode NVARCHAR(50) NOT NULL UNIQUE,

    ProductID BIGINT NOT NULL,
    FlockID BIGINT NULL,

    BatchType NVARCHAR(30) NOT NULL
        CHECK (BatchType IN
        (
            'EggCollection',
            'ChickenProcessing',
            'OtherProduction'
        )),

    CollectionDate DATE NULL,
    ProcessingDate DATE NULL,
    ProductionDate DATE NULL,
    ExpirationDate DATE NULL,

    InitialQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,
    RemainingQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,

    UnitID INT NOT NULL,

    BatchStatus NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (BatchStatus IN
        (
            'Active',
            'Depleted',
            'Expired',
            'Quarantined',
            'Archived'
        )),

    QualityNotes NVARCHAR(1000) NULL,
    InternalNotes NVARCHAR(1000) NULL,

    CreatedBy INT NOT NULL,
    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductBatches_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductBatches_Flocks
        FOREIGN KEY (FlockID)
        REFERENCES Flocks(FlockID),

    CONSTRAINT FK_ProductBatches_Units
        FOREIGN KEY (UnitID)
        REFERENCES ProductUnits(UnitID),

    CONSTRAINT FK_ProductBatches_Users
        FOREIGN KEY (CreatedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_ProductBatches_Quantities
        CHECK
        (
            InitialQuantity >= 0
            AND RemainingQuantity >= 0
            AND RemainingQuantity <= InitialQuantity
        ),

    CONSTRAINT CK_ProductBatches_Expiration
        CHECK
        (
            ExpirationDate IS NULL
            OR ProductionDate IS NULL
            OR ExpirationDate >= ProductionDate
        )
);
GO

-- Stores additional egg collection information for each egg collection batch
CREATE TABLE EggCollectionBatches
(
    ProductBatchID BIGINT PRIMARY KEY,

    EggsCollected INT NOT NULL DEFAULT 0,
    EggsAccepted INT NOT NULL DEFAULT 0,
    EggsRejected INT NOT NULL DEFAULT 0,

    CollectionStartTime DATETIME2 NULL,
    CollectionEndTime DATETIME2 NULL,

    CollectedBy INT NOT NULL,

    CollectionNotes NVARCHAR(1000) NULL,

    CONSTRAINT FK_EggCollectionBatches_ProductBatches
        FOREIGN KEY (ProductBatchID)
        REFERENCES ProductBatches(ProductBatchID),

    CONSTRAINT FK_EggCollectionBatches_Users
        FOREIGN KEY (CollectedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_EggCollectionBatches_Counts
        CHECK
        (
            EggsCollected >= 0
            AND EggsAccepted >= 0
            AND EggsRejected >= 0
            AND EggsAccepted + EggsRejected <= EggsCollected
        ),

    CONSTRAINT CK_EggCollectionBatches_Times
        CHECK
        (
            CollectionEndTime IS NULL
            OR CollectionStartTime IS NULL
            OR CollectionEndTime >= CollectionStartTime
        )
);
GO

-- Stores additional processing information for dressed chicken batches
CREATE TABLE ChickenProcessingBatches
(
    ProductBatchID BIGINT PRIMARY KEY,

    BirdsProcessed INT NOT NULL DEFAULT 0,

    TotalLiveWeightKg DECIMAL(12,3) NULL,
    TotalDressedWeightKg DECIMAL(12,3) NULL,

    ProcessingMethod NVARCHAR(150) NULL,
    ProcessingLocation NVARCHAR(200) NULL,

    ProcessedBy INT NOT NULL,

    InspectionStatus NVARCHAR(30) NOT NULL DEFAULT 'Pending'
        CHECK (InspectionStatus IN
        (
            'Pending',
            'Passed',
            'Failed',
            'NotRequired'
        )),

    ProcessingNotes NVARCHAR(1000) NULL,

    CONSTRAINT FK_ChickenProcessingBatches_ProductBatches
        FOREIGN KEY (ProductBatchID)
        REFERENCES ProductBatches(ProductBatchID),

    CONSTRAINT FK_ChickenProcessingBatches_Users
        FOREIGN KEY (ProcessedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_ChickenProcessingBatches_Birds
        CHECK (BirdsProcessed >= 0),

    CONSTRAINT CK_ChickenProcessingBatches_Weights
        CHECK
        (
            (TotalLiveWeightKg IS NULL OR TotalLiveWeightKg >= 0)
            AND
            (TotalDressedWeightKg IS NULL OR TotalDressedWeightKg >= 0)
        )
);
GO

-- Creates an index for finding batches belonging to a specific product
CREATE INDEX IX_ProductBatches_ProductDate
ON ProductBatches(ProductID, DateCreated DESC);
GO

-- Creates an index for tracing batches back to their source flock
CREATE INDEX IX_ProductBatches_FlockID
ON ProductBatches(FlockID);
GO

-- Displays product batch details together with their source flock and breed
CREATE VIEW vw_ProductBatchTraceability
AS
SELECT
    PB.ProductBatchID,
    PB.ProductBatchCode,
    PB.BatchType,

    P.ProductID,
    P.ProductCode,
    P.ProductName,

    PB.FlockID,
    F.FlockCode,
    F.FlockName,

    B.BreedName,

    PB.CollectionDate,
    PB.ProcessingDate,
    PB.ProductionDate,
    PB.ExpirationDate,

    PB.InitialQuantity,
    PB.RemainingQuantity,

    PU.UnitName,

    PB.BatchStatus,
    PB.QualityNotes

FROM ProductBatches PB
INNER JOIN Products P
    ON P.ProductID = PB.ProductID
LEFT JOIN Flocks F
    ON F.FlockID = PB.FlockID
LEFT JOIN Breeds B
    ON B.BreedID = F.BreedID
INNER JOIN ProductUnits PU
    ON PU.UnitID = PB.UnitID;
GO

-- Poultry Health and Vaccination Management System
-- Stores the vaccines and poultry health products recognized by the business
CREATE TABLE PoultryVaccines
(
    VaccineID INT IDENTITY(1,1) PRIMARY KEY,

    VaccineCode NVARCHAR(40) NOT NULL UNIQUE,
    VaccineName NVARCHAR(150) NOT NULL,

    DiseaseTarget NVARCHAR(300) NULL,
    Manufacturer NVARCHAR(150) NULL,

    RecommendedAgeDescription NVARCHAR(200) NULL,
    StorageInstructions NVARCHAR(500) NULL,

    IsActive BIT NOT NULL DEFAULT 1,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- Stores vaccination and preventive treatment records for poultry flocks
CREATE TABLE FlockVaccinationRecords
(
    VaccinationRecordID BIGINT IDENTITY(1,1) PRIMARY KEY,

    FlockID BIGINT NOT NULL,
    VaccineID INT NOT NULL,

    VaccinationDate DATE NOT NULL,
    BirdsVaccinated INT NOT NULL,

    DosageDescription NVARCHAR(300) NULL,
    AdministrationMethod NVARCHAR(100) NULL,

    NextDueDate DATE NULL,

    AdministeredBy INT NOT NULL,

    VaccineBatchNumber NVARCHAR(100) NULL,
    Remarks NVARCHAR(1000) NULL,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_FlockVaccinationRecords_Flocks
        FOREIGN KEY (FlockID)
        REFERENCES Flocks(FlockID),

    CONSTRAINT FK_FlockVaccinationRecords_Vaccines
        FOREIGN KEY (VaccineID)
        REFERENCES PoultryVaccines(VaccineID),

    CONSTRAINT FK_FlockVaccinationRecords_Users
        FOREIGN KEY (AdministeredBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_FlockVaccinationRecords_Birds
        CHECK (BirdsVaccinated > 0),

    CONSTRAINT CK_FlockVaccinationRecords_NextDue
        CHECK
        (
            NextDueDate IS NULL
            OR NextDueDate >= VaccinationDate
        )
);
GO

-- Stores general health observations, illnesses, and veterinary treatments for flocks
CREATE TABLE FlockHealthRecords
(
    HealthRecordID BIGINT IDENTITY(1,1) PRIMARY KEY,

    FlockID BIGINT NOT NULL,

    RecordType NVARCHAR(30) NOT NULL
        CHECK (RecordType IN
        (
            'Observation',
            'Illness',
            'Injury',
            'Treatment',
            'Recovery',
            'Mortality',
            'VeterinaryCheck'
        )),

    RecordDate DATE NOT NULL,

    AffectedBirdCount INT NOT NULL DEFAULT 0,

    Symptoms NVARCHAR(1000) NULL,
    Diagnosis NVARCHAR(1000) NULL,
    TreatmentDescription NVARCHAR(1500) NULL,

    VeterinaryProfessional NVARCHAR(150) NULL,
    FollowUpDate DATE NULL,

    RecordStatus NVARCHAR(20) NOT NULL DEFAULT 'Open'
        CHECK (RecordStatus IN
        (
            'Open',
            'Monitoring',
            'Resolved',
            'Closed'
        )),

    RecordedBy INT NOT NULL,

    Remarks NVARCHAR(1000) NULL,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_FlockHealthRecords_Flocks
        FOREIGN KEY (FlockID)
        REFERENCES Flocks(FlockID),

    CONSTRAINT FK_FlockHealthRecords_Users
        FOREIGN KEY (RecordedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_FlockHealthRecords_AffectedBirds
        CHECK (AffectedBirdCount >= 0),

    CONSTRAINT CK_FlockHealthRecords_FollowUp
        CHECK
        (
            FollowUpDate IS NULL
            OR FollowUpDate >= RecordDate
        )
);
GO

-- Creates an index for viewing vaccination history by flock and date
CREATE INDEX IX_FlockVaccinationRecords_FlockDate
ON FlockVaccinationRecords(FlockID, VaccinationDate DESC);
GO

-- Creates an index for finding upcoming vaccination schedules
CREATE INDEX IX_FlockVaccinationRecords_NextDue
ON FlockVaccinationRecords(NextDueDate)
WHERE NextDueDate IS NOT NULL;
GO

-- Creates an index for viewing health records by flock and date
CREATE INDEX IX_FlockHealthRecords_FlockDate
ON FlockHealthRecords(FlockID, RecordDate DESC);
GO

-- Displays vaccination history together with the corresponding flock and vaccine
CREATE VIEW vw_FlockVaccinationHistory
AS
SELECT
    FVR.VaccinationRecordID,

    F.FlockID,
    F.FlockCode,
    F.FlockName,

    V.VaccineID,
    V.VaccineCode,
    V.VaccineName,
    V.DiseaseTarget,

    FVR.VaccinationDate,
    FVR.BirdsVaccinated,
    FVR.DosageDescription,
    FVR.AdministrationMethod,
    FVR.NextDueDate,

    U.Username AS RecordedBy,

    FVR.VaccineBatchNumber,
    FVR.Remarks

FROM FlockVaccinationRecords FVR
INNER JOIN Flocks F
    ON F.FlockID = FVR.FlockID
INNER JOIN PoultryVaccines V
    ON V.VaccineID = FVR.VaccineID
INNER JOIN Users U
    ON U.UserID = FVR.AdministeredBy;
GO

-- Displays upcoming and overdue flock vaccination schedules
CREATE VIEW vw_UpcomingFlockVaccinations
AS
SELECT
    F.FlockID,
    F.FlockCode,
    F.FlockName,

    V.VaccineName,
    V.DiseaseTarget,

    FVR.VaccinationDate,
    FVR.NextDueDate,

    CASE
        WHEN FVR.NextDueDate < CAST(GETDATE() AS DATE)
            THEN 'Overdue'

        WHEN FVR.NextDueDate = CAST(GETDATE() AS DATE)
            THEN 'Due Today'

        ELSE 'Upcoming'
    END AS ScheduleStatus

FROM FlockVaccinationRecords FVR
INNER JOIN Flocks F
    ON F.FlockID = FVR.FlockID
INNER JOIN PoultryVaccines V
    ON V.VaccineID = FVR.VaccineID

WHERE
    F.FlockStatus = 'Active'
    AND FVR.NextDueDate IS NOT NULL;
GO

-- Displays the health history of each poultry flock
CREATE VIEW vw_FlockHealthHistory
AS
SELECT
    FHR.HealthRecordID,

    F.FlockID,
    F.FlockCode,
    F.FlockName,

    FHR.RecordType,
    FHR.RecordDate,
    FHR.AffectedBirdCount,

    FHR.Symptoms,
    FHR.Diagnosis,
    FHR.TreatmentDescription,

    FHR.VeterinaryProfessional,
    FHR.FollowUpDate,
    FHR.RecordStatus,

    U.Username AS RecordedBy,

    FHR.Remarks

FROM FlockHealthRecords FHR
INNER JOIN Flocks F
    ON F.FlockID = FHR.FlockID
INNER JOIN Users U
    ON U.UserID = FHR.RecordedBy;
GO

-- Chicken Breed Information and Care Guide System
-- Stores additional breed characteristics and production information
CREATE TABLE BreedCareProfiles
(
    BreedID INT PRIMARY KEY,

    AverageEggsPerYear INT NULL,

    AverageEggWeightGrams DECIMAL(8,2) NULL,

    AverageAdultMaleWeightKg DECIMAL(8,3) NULL,
    AverageAdultFemaleWeightKg DECIMAL(8,3) NULL,

    Temperament NVARCHAR(200) NULL,
    ForagingAbility NVARCHAR(200) NULL,

    HousingRequirements NVARCHAR(1000) NULL,
    FeedingRecommendations NVARCHAR(1000) NULL,

    BreedingInformation NVARCHAR(1000) NULL,
    SpecialCareRequirements NVARCHAR(1000) NULL,

    IsPublished BIT NOT NULL DEFAULT 0,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_BreedCareProfiles_Breeds
        FOREIGN KEY (BreedID)
        REFERENCES Breeds(BreedID),

    CONSTRAINT CK_BreedCareProfiles_Eggs
        CHECK (AverageEggsPerYear IS NULL OR AverageEggsPerYear >= 0),

    CONSTRAINT CK_BreedCareProfiles_EggWeight
        CHECK (AverageEggWeightGrams IS NULL OR AverageEggWeightGrams > 0),

    CONSTRAINT CK_BreedCareProfiles_MaleWeight
        CHECK (AverageAdultMaleWeightKg IS NULL OR AverageAdultMaleWeightKg > 0),

    CONSTRAINT CK_BreedCareProfiles_FemaleWeight
        CHECK (AverageAdultFemaleWeightKg IS NULL OR AverageAdultFemaleWeightKg > 0)
);
GO

-- Stores poultry care articles and educational guides published by administrators
CREATE TABLE PoultryCareArticles
(
    ArticleID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ArticleTitle NVARCHAR(200) NOT NULL,
    ArticleSlug NVARCHAR(220) NOT NULL UNIQUE,

    ArticleCategory NVARCHAR(50) NOT NULL
        CHECK (ArticleCategory IN
        (
            'BreedGuide',
            'Feeding',
            'Housing',
            'EggProduction',
            'PoultryHealth',
            'Vaccination',
            'Biosecurity',
            'Breeding',
            'HerbsAndNaturalCare',
            'GeneralCare'
        )),

    ShortDescription NVARCHAR(500) NULL,
    ArticleContent NVARCHAR(MAX) NOT NULL,

    CoverImagePath NVARCHAR(500) NULL,

    AuthorID INT NOT NULL,

    IsPublished BIT NOT NULL DEFAULT 0,
    PublishedDate DATETIME2 NULL,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_PoultryCareArticles_Users
        FOREIGN KEY (AuthorID)
        REFERENCES Users(UserID),

    CONSTRAINT CK_PoultryCareArticles_Publication
        CHECK
        (
            IsPublished = 0
            OR PublishedDate IS NOT NULL
        )
);
GO

-- Connects care articles to the chicken breeds they discuss
CREATE TABLE PoultryCareArticleBreeds
(
    ArticleID BIGINT NOT NULL,
    BreedID INT NOT NULL,

    CONSTRAINT PK_PoultryCareArticleBreeds
        PRIMARY KEY (ArticleID, BreedID),

    CONSTRAINT FK_PoultryCareArticleBreeds_Articles
        FOREIGN KEY (ArticleID)
        REFERENCES PoultryCareArticles(ArticleID),

    CONSTRAINT FK_PoultryCareArticleBreeds_Breeds
        FOREIGN KEY (BreedID)
        REFERENCES Breeds(BreedID)
);
GO

-- Stores customer bookmarks for useful poultry care articles
CREATE TABLE CustomerSavedArticles
(
    SavedArticleID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CustomerID INT NOT NULL,
    ArticleID BIGINT NOT NULL,

    DateSaved DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_CustomerSavedArticles_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT FK_CustomerSavedArticles_Articles
        FOREIGN KEY (ArticleID)
        REFERENCES PoultryCareArticles(ArticleID),

    CONSTRAINT UQ_CustomerSavedArticles_CustomerArticle
        UNIQUE (CustomerID, ArticleID)
);
GO

-- Creates an index for retrieving published poultry care articles
CREATE INDEX IX_PoultryCareArticles_Published
ON PoultryCareArticles(IsPublished, PublishedDate DESC);
GO

-- Displays published breed information and care profiles
CREATE VIEW vw_PublishedBreedGuides
AS
SELECT
    B.BreedID,
    B.BreedName,

    BT.BreedTypeName,

    B.OriginCountry,
    B.PrimaryPurpose,
    B.TypicalEggColor,

    B.ClimatePreference,
    B.HeatTolerance,
    B.ColdTolerance,
    B.ClimateDescription,
    B.ClimateCareNotes,

    CP.AverageEggsPerYear,
    CP.AverageEggWeightGrams,
    CP.AverageAdultMaleWeightKg,
    CP.AverageAdultFemaleWeightKg,

    CP.Temperament,
    CP.ForagingAbility,
    CP.HousingRequirements,
    CP.FeedingRecommendations,
    CP.BreedingInformation,
    CP.SpecialCareRequirements

FROM Breeds B
INNER JOIN BreedTypes BT
    ON BT.BreedTypeID = B.BreedTypeID
INNER JOIN BreedCareProfiles CP
    ON CP.BreedID = B.BreedID

WHERE
    B.IsActive = 1
    AND CP.IsPublished = 1;
GO

-- Displays published poultry care articles with their authors
CREATE VIEW vw_PublishedPoultryCareArticles
AS
SELECT
    A.ArticleID,
    A.ArticleTitle,
    A.ArticleSlug,
    A.ArticleCategory,
    A.ShortDescription,
    A.ArticleContent,
    A.CoverImagePath,

    U.Username AS AuthorUsername,

    A.PublishedDate

FROM PoultryCareArticles A
INNER JOIN Users U
    ON U.UserID = A.AuthorID

WHERE A.IsPublished = 1;
GO

-- Customer Review and Rating System
-- Stores customer product reviews and ratings
CREATE TABLE ProductReviews (
    ReviewID BIGINT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    ProductID BIGINT NOT NULL,

    Rating TINYINT NOT NULL,
    ReviewTitle NVARCHAR(150) NULL,
    ReviewContent NVARCHAR(2000) NULL,

    ReviewStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_ProductReviews_Status DEFAULT 'Pending',

    IsVerifiedPurchase BIT NOT NULL
        CONSTRAINT DF_ProductReviews_Verified DEFAULT 0,

    IsVisible BIT NOT NULL
        CONSTRAINT DF_ProductReviews_Visible DEFAULT 0,

    ModeratedBy INT NULL,
    ModerationDate DATETIME2 NULL,
    ModerationRemarks NVARCHAR(500) NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_ProductReviews_Created DEFAULT SYSDATETIME(),

    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_ProductReviews_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT FK_ProductReviews_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductReviews_ModeratedBy
        FOREIGN KEY (ModeratedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_ProductReviews_Rating
        CHECK (Rating BETWEEN 1 AND 5),

    CONSTRAINT CK_ProductReviews_Status
        CHECK (ReviewStatus IN ('Pending', 'Published', 'Hidden', 'Rejected')),

    CONSTRAINT UQ_ProductReviews_CustomerProduct
        UNIQUE (CustomerID, ProductID)
);
GO

-- Stores images attached to customer product reviews
CREATE TABLE ProductReviewImages (
    ReviewImageID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ReviewID BIGINT NOT NULL,
    ImagePath NVARCHAR(500) NOT NULL,
    DisplayOrder INT NOT NULL
        CONSTRAINT DF_ProductReviewImages_Order DEFAULT 1,
    DateUploaded DATETIME2 NOT NULL
        CONSTRAINT DF_ProductReviewImages_Uploaded DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductReviewImages_Reviews
        FOREIGN KEY (ReviewID) REFERENCES ProductReviews(ReviewID),

    CONSTRAINT CK_ProductReviewImages_Order
        CHECK (DisplayOrder > 0)
);
GO

-- Stores customer questions about products
CREATE TABLE ProductQuestions (
    QuestionID BIGINT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    ProductID BIGINT NOT NULL,

    QuestionText NVARCHAR(1500) NOT NULL,

    QuestionStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_ProductQuestions_Status DEFAULT 'Pending',

    IsVisible BIT NOT NULL
        CONSTRAINT DF_ProductQuestions_Visible DEFAULT 0,

    DateAsked DATETIME2 NOT NULL
        CONSTRAINT DF_ProductQuestions_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductQuestions_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT FK_ProductQuestions_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT CK_ProductQuestions_Status
        CHECK (QuestionStatus IN ('Pending', 'Published', 'Hidden', 'Rejected'))
);
GO

-- Stores admin or seller answers to customer product questions
CREATE TABLE ProductQuestionAnswers (
    AnswerID BIGINT IDENTITY(1,1) PRIMARY KEY,
    QuestionID BIGINT NOT NULL,
    AnsweredBy INT NOT NULL,

    AnswerText NVARCHAR(2000) NOT NULL,

    IsVisible BIT NOT NULL
        CONSTRAINT DF_ProductQuestionAnswers_Visible DEFAULT 0,

    DateAnswered DATETIME2 NOT NULL
        CONSTRAINT DF_ProductQuestionAnswers_Date DEFAULT SYSDATETIME(),

    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_ProductQuestionAnswers_Questions
        FOREIGN KEY (QuestionID) REFERENCES ProductQuestions(QuestionID),

    CONSTRAINT FK_ProductQuestionAnswers_Users
        FOREIGN KEY (AnsweredBy) REFERENCES Users(UserID)
);
GO

-- Helps admins find reviews waiting for moderation
CREATE INDEX IX_ProductReviews_Moderation
ON ProductReviews(ReviewStatus, DateCreated);
GO

-- Helps retrieve customer reviews for a product
CREATE INDEX IX_ProductReviews_Product
ON ProductReviews(ProductID, ReviewStatus, IsVisible);
GO

-- Helps retrieve product questions waiting for answers
CREATE INDEX IX_ProductQuestions_Product
ON ProductQuestions(ProductID, QuestionStatus, DateAsked);
GO

-- Displays published product reviews and customer ratings
CREATE VIEW vw_PublishedProductReviews
AS
SELECT
    R.ReviewID,
    R.ProductID,
    P.ProductName,
    R.CustomerID,
    C.CustomerID AS ReviewerCustomerID,
    R.Rating,
    R.ReviewTitle,
    R.ReviewContent,
    R.IsVerifiedPurchase,
    R.DateCreated
FROM ProductReviews R
INNER JOIN Products P
    ON R.ProductID = P.ProductID
INNER JOIN Customers C
    ON R.CustomerID = C.CustomerID
WHERE
    R.ReviewStatus = 'Published'
    AND R.IsVisible = 1
    AND P.IsActive = 1
    AND P.IsArchived = 0;
GO

-- Summarizes published ratings for each product
CREATE VIEW vw_ProductRatingSummary
AS
SELECT
    ProductID,
    COUNT(*) AS TotalReviews,
    CAST(AVG(CAST(Rating AS DECIMAL(5,2))) AS DECIMAL(4,2))
        AS AverageRating,
    SUM(CASE WHEN Rating = 5 THEN 1 ELSE 0 END) AS FiveStarCount,
    SUM(CASE WHEN Rating = 4 THEN 1 ELSE 0 END) AS FourStarCount,
    SUM(CASE WHEN Rating = 3 THEN 1 ELSE 0 END) AS ThreeStarCount,
    SUM(CASE WHEN Rating = 2 THEN 1 ELSE 0 END) AS TwoStarCount,
    SUM(CASE WHEN Rating = 1 THEN 1 ELSE 0 END) AS OneStarCount
FROM ProductReviews
WHERE
    ReviewStatus = 'Published'
    AND IsVisible = 1
GROUP BY ProductID;
GO

-- Displays published product questions and their visible answers
CREATE VIEW vw_PublishedProductQuestions
AS
SELECT
    Q.QuestionID,
    Q.ProductID,
    P.ProductName,
    Q.CustomerID,
    Q.QuestionText,
    Q.DateAsked,
    A.AnswerID,
    A.AnswerText,
    A.AnsweredBy,
    A.DateAnswered
FROM ProductQuestions Q
INNER JOIN Products P
    ON Q.ProductID = P.ProductID
LEFT JOIN ProductQuestionAnswers A
    ON Q.QuestionID = A.QuestionID
    AND A.IsVisible = 1
WHERE
    Q.QuestionStatus = 'Published'
    AND Q.IsVisible = 1
    AND P.IsActive = 1
    AND P.IsArchived = 0;
GO

-- Admin Audit Log System
-- Stores a history of important actions performed in the application
CREATE TABLE AdminAuditLogs (
    AuditLogID BIGINT IDENTITY(1,1) PRIMARY KEY,

    UserID INT NULL,

    ActionType NVARCHAR(50) NOT NULL,
    ModuleName NVARCHAR(100) NOT NULL,

    RecordType NVARCHAR(100) NULL,
    RecordID BIGINT NULL,

    ActionDescription NVARCHAR(1000) NOT NULL,

    OldValues NVARCHAR(MAX) NULL,
    NewValues NVARCHAR(MAX) NULL,

    IPAddress NVARCHAR(45) NULL,
    DeviceInformation NVARCHAR(300) NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_AdminAuditLogs_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_AdminAuditLogs_Users
        FOREIGN KEY (UserID) REFERENCES Users(UserID),

    CONSTRAINT CK_AdminAuditLogs_ActionType
        CHECK (ActionType IN (
            'Create',
            'Update',
            'Delete',
            'Archive',
            'Restore',
            'Approve',
            'Reject',
            'Login',
            'Logout',
            'Payment',
            'Refund',
            'StockAdjustment',
            'StatusChange',
            'Other'
        ))
);
GO

-- Stores security-related events such as failed login attempts
CREATE TABLE SecurityActivityLogs (
    SecurityLogID BIGINT IDENTITY(1,1) PRIMARY KEY,

    UserID INT NULL,

    EventType NVARCHAR(50) NOT NULL,
    EventDescription NVARCHAR(1000) NULL,

    IPAddress NVARCHAR(45) NULL,
    DeviceInformation NVARCHAR(300) NULL,

    IsSuccessful BIT NOT NULL
        CONSTRAINT DF_SecurityActivityLogs_Success DEFAULT 1,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_SecurityActivityLogs_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_SecurityActivityLogs_Users
        FOREIGN KEY (UserID) REFERENCES Users(UserID),

    CONSTRAINT CK_SecurityActivityLogs_EventType
        CHECK (EventType IN (
            'Login',
            'Logout',
            'FailedLogin',
            'PasswordChange',
            'PasswordReset',
            'AccountLocked',
            'AccountUnlocked',
            'PermissionChange',
            'Other'
        ))
);
GO

-- Helps administrators review recent actions by user
CREATE INDEX IX_AdminAuditLogs_UserDate
ON AdminAuditLogs(UserID, DateCreated DESC);
GO

-- Helps administrators review actions by application module
CREATE INDEX IX_AdminAuditLogs_ModuleDate
ON AdminAuditLogs(ModuleName, DateCreated DESC);
GO

-- Helps administrators investigate security events
CREATE INDEX IX_SecurityActivityLogs_UserDate
ON SecurityActivityLogs(UserID, DateCreated DESC);
GO

-- Displays audit history with the associated user account
CREATE VIEW vw_AdminAuditHistory
AS
SELECT
    A.AuditLogID,
    A.UserID,
    U.Username,
    A.ActionType,
    A.ModuleName,
    A.RecordType,
    A.RecordID,
    A.ActionDescription,
    A.OldValues,
    A.NewValues,
    A.IPAddress,
    A.DeviceInformation,
    A.DateCreated
FROM AdminAuditLogs A
LEFT JOIN Users U
    ON A.UserID = U.UserID;
GO

-- Displays security activity with the associated user account
CREATE VIEW vw_SecurityActivityHistory
AS
SELECT
    S.SecurityLogID,
    S.UserID,
    U.Username,
    S.EventType,
    S.EventDescription,
    S.IPAddress,
    S.DeviceInformation,
    S.IsSuccessful,
    S.DateCreated
FROM SecurityActivityLogs S
LEFT JOIN Users U
    ON S.UserID = U.UserID;
GO

-- Displays products that need inventory attention
CREATE VIEW vw_AdminInventoryAlerts
AS
SELECT
    P.ProductID,
    P.ProductCode,
    P.ProductName,
    I.QuantityOnHand,
    I.QuantityReserved,
    I.QuantityOnHand - I.QuantityReserved AS AvailableStock,
    I.MinimumStockLevel,
    I.ReorderQuantity,
    CASE
        WHEN I.QuantityOnHand - I.QuantityReserved <= 0
            THEN 'Out of Stock'
        WHEN I.QuantityOnHand - I.QuantityReserved <= I.MinimumStockLevel
            THEN 'Low Stock'
        ELSE 'Stock Sufficient'
    END AS InventoryAlert
FROM Products P
INNER JOIN ProductInventory I
    ON P.ProductID = I.ProductID
WHERE
    P.IsActive = 1
    AND P.IsArchived = 0
    AND I.QuantityOnHand - I.QuantityReserved <= I.MinimumStockLevel;
GO

-- Summarizes outstanding quantities in supplier purchase orders
CREATE VIEW vw_AdminPurchasingSummary
AS
SELECT
    COUNT(DISTINCT PO.PurchaseOrderID) AS TotalOpenPurchaseOrders,
    SUM(POI.QuantityOrdered - POI.QuantityReceived) AS TotalOutstandingQuantity
FROM PurchaseOrders PO
INNER JOIN PurchaseOrderItems POI
    ON PO.PurchaseOrderID = POI.PurchaseOrderID
WHERE
    PO.PurchaseOrderStatus IN ('Submitted', 'PartiallyReceived')
    AND POI.QuantityOrdered > POI.QuantityReceived;
GO

-- Counts active customers registered in the application
CREATE VIEW vw_AdminCustomerSummary
AS
SELECT
    COUNT(*) AS TotalActiveCustomers
FROM Customers
WHERE IsActive = 1;
GO

-- Counts products by their current publication and archive status
CREATE VIEW vw_AdminProductSummary
AS
SELECT
    COUNT(*) AS TotalProducts,
    SUM(CASE WHEN IsPublished = 1 THEN 1 ELSE 0 END) AS PublishedProducts,
    SUM(CASE WHEN IsArchived = 1 THEN 1 ELSE 0 END) AS ArchivedProducts
FROM Products;
GO

-- Displays the latest inventory transactions for admin monitoring
CREATE VIEW vw_AdminRecentInventoryTransactions
AS
SELECT
    T.InventoryTransactionID,
    T.ProductID,
    P.ProductName,
    T.TransactionType,
    T.QuantityChange,
    T.QuantityBefore,
    T.QuantityAfter,
    T.ReferenceType,
    T.ReferenceID,
    T.Remarks,
    T.TransactionDate,
    T.PerformedBy,
    U.Username
FROM InventoryTransactions T
INNER JOIN Products P
    ON T.ProductID = P.ProductID
LEFT JOIN Users U
    ON T.PerformedBy = U.UserID;
GO

-- Customer Shopping Cart System
-- Stores customer shopping carts
CREATE TABLE ShoppingCarts (
    CartID BIGINT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,

    CartStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_ShoppingCarts_Status DEFAULT 'Active',

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_ShoppingCarts_Created DEFAULT SYSDATETIME(),

    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_ShoppingCarts_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT CK_ShoppingCarts_Status
        CHECK (CartStatus IN ('Active', 'Converted', 'Abandoned'))
);
GO

-- Allows only one active cart per customer
CREATE UNIQUE INDEX UX_ShoppingCarts_ActiveCustomer
ON ShoppingCarts(CustomerID)
WHERE CartStatus = 'Active';
GO

-- Stores products and quantities added to customer carts
CREATE TABLE ShoppingCartItems (
    CartItemID BIGINT IDENTITY(1,1) PRIMARY KEY,
    CartID BIGINT NOT NULL,
    ProductID BIGINT NOT NULL,

    Quantity DECIMAL(12,3) NOT NULL,

    SelectedUnitID INT NOT NULL,

    DateAdded DATETIME2 NOT NULL
        CONSTRAINT DF_ShoppingCartItems_Added DEFAULT SYSDATETIME(),

    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_ShoppingCartItems_Carts
        FOREIGN KEY (CartID) REFERENCES ShoppingCarts(CartID),

    CONSTRAINT FK_ShoppingCartItems_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT FK_ShoppingCartItems_Units
        FOREIGN KEY (SelectedUnitID) REFERENCES ProductUnits(UnitID),

    CONSTRAINT CK_ShoppingCartItems_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT UQ_ShoppingCartItems_CartProductUnit
        UNIQUE (CartID, ProductID, SelectedUnitID)
);
GO

-- Helps retrieve cart items efficiently
CREATE INDEX IX_ShoppingCartItems_Cart
ON ShoppingCartItems(CartID);
GO

-- Displays customer cart items with product and unit information
CREATE VIEW vw_CustomerShoppingCart
AS
SELECT
    C.CartID,
    C.CustomerID,
    C.CartStatus,
    CI.CartItemID,
    CI.ProductID,
    P.ProductName,
    P.ProductDescription,
    P.SellingPrice,
    CI.Quantity,
    CI.SelectedUnitID,
    U.UnitName,
    CI.DateAdded,
    CI.DateUpdated,
    I.QuantityOnHand,
    I.QuantityReserved,
    I.QuantityOnHand - I.QuantityReserved AS AvailableStock
FROM ShoppingCarts C
INNER JOIN ShoppingCartItems CI
    ON C.CartID = CI.CartID
INNER JOIN Products P
    ON CI.ProductID = P.ProductID
INNER JOIN ProductUnits U
    ON CI.SelectedUnitID = U.UnitID
LEFT JOIN ProductInventory I
    ON P.ProductID = I.ProductID
WHERE
    C.CartStatus = 'Active'
    AND P.IsActive = 1
    AND P.IsPublished = 1
    AND P.IsArchived = 0;
GO

/*-- Promotions, Discounts, and Coupon System
-- Stores discount campaigns created by administrators
CREATE TABLE PromotionCampaigns (
    PromotionID INT IDENTITY(1,1) PRIMARY KEY,

    PromotionName NVARCHAR(150) NOT NULL,
    PromotionDescription NVARCHAR(1000) NULL,

    DiscountType NVARCHAR(20) NOT NULL,
    DiscountValue DECIMAL(12,2) NOT NULL,

    MinimumPurchaseAmount DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_PromotionCampaigns_Minimum DEFAULT 0,

    MaximumDiscountAmount DECIMAL(12,2) NULL,

    StartDate DATETIME2 NOT NULL,
    EndDate DATETIME2 NOT NULL,

    UsageLimit INT NULL,
    UsageCount INT NOT NULL
        CONSTRAINT DF_PromotionCampaigns_Usage DEFAULT 0,

    IsActive BIT NOT NULL
        CONSTRAINT DF_PromotionCampaigns_Active DEFAULT 1,

    CreatedBy INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_PromotionCampaigns_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_PromotionCampaigns_Users
        FOREIGN KEY (CreatedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_PromotionCampaigns_DiscountType
        CHECK (DiscountType IN ('Percentage', 'FixedAmount', 'FreeDelivery')),

    CONSTRAINT CK_PromotionCampaigns_DiscountValue
        CHECK (DiscountValue >= 0),

    CONSTRAINT CK_PromotionCampaigns_MinimumPurchase
        CHECK (MinimumPurchaseAmount >= 0),

    CONSTRAINT CK_PromotionCampaigns_MaximumDiscount
        CHECK (MaximumDiscountAmount IS NULL OR MaximumDiscountAmount > 0),

    CONSTRAINT CK_PromotionCampaigns_Dates
        CHECK (EndDate > StartDate),

    CONSTRAINT CK_PromotionCampaigns_Usage
        CHECK (
            (UsageLimit IS NULL OR UsageLimit > 0)
            AND UsageCount >= 0
            AND (UsageLimit IS NULL OR UsageCount <= UsageLimit)
        )
);
GO

-- Stores coupon codes that customers can use for promotions
CREATE TABLE PromotionCoupons (
    CouponID INT IDENTITY(1,1) PRIMARY KEY,
    PromotionID INT NOT NULL,

    CouponCode NVARCHAR(50) NOT NULL,

    UsageLimitPerCustomer INT NULL,

    IsActive BIT NOT NULL
        CONSTRAINT DF_PromotionCoupons_Active DEFAULT 1,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_PromotionCoupons_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_PromotionCoupons_Promotions
        FOREIGN KEY (PromotionID) REFERENCES PromotionCampaigns(PromotionID),

    CONSTRAINT UQ_PromotionCoupons_Code
        UNIQUE (CouponCode),

    CONSTRAINT CK_PromotionCoupons_CustomerLimit
        CHECK (UsageLimitPerCustomer IS NULL OR UsageLimitPerCustomer > 0)
);
GO

-- Connects promotions to the specific products included in a campaign
CREATE TABLE PromotionProducts (
    PromotionID INT NOT NULL,
    ProductID BIGINT NOT NULL,

    DateAdded DATETIME2 NOT NULL
        CONSTRAINT DF_PromotionProducts_Date DEFAULT SYSDATETIME(),

    CONSTRAINT PK_PromotionProducts
        PRIMARY KEY (PromotionID, ProductID),

    CONSTRAINT FK_PromotionProducts_Promotions
        FOREIGN KEY (PromotionID) REFERENCES PromotionCampaigns(PromotionID),

    CONSTRAINT FK_PromotionProducts_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- Records coupon claims made by customers
CREATE TABLE CustomerCouponClaims (
    ClaimID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CustomerID INT NOT NULL,
    CouponID INT NOT NULL,

    ClaimStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_CustomerCouponClaims_Status DEFAULT 'Claimed',

    DateClaimed DATETIME2 NOT NULL
        CONSTRAINT DF_CustomerCouponClaims_Date DEFAULT SYSDATETIME(),

    DateUsed DATETIME2 NULL,

    CONSTRAINT FK_CustomerCouponClaims_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT FK_CustomerCouponClaims_Coupons
        FOREIGN KEY (CouponID) REFERENCES PromotionCoupons(CouponID),

    CONSTRAINT CK_CustomerCouponClaims_Status
        CHECK (ClaimStatus IN ('Claimed', 'Used', 'Expired', 'Cancelled'))
);
GO

-- Helps retrieve active promotions during customer browsing and checkout
CREATE INDEX IX_PromotionCampaigns_ActiveDates
ON PromotionCampaigns(IsActive, StartDate, EndDate);
GO

-- Helps validate coupon codes
CREATE INDEX IX_PromotionCoupons_CodeActive
ON PromotionCoupons(CouponCode, IsActive);
GO

-- Helps retrieve a customer's claimed coupons
CREATE INDEX IX_CustomerCouponClaims_Customer
ON CustomerCouponClaims(CustomerID, ClaimStatus);
GO

-- Displays currently active promotion campaigns
CREATE VIEW vw_ActivePromotions
AS
SELECT
    P.PromotionID,
    P.PromotionName,
    P.PromotionDescription,
    P.DiscountType,
    P.DiscountValue,
    P.MinimumPurchaseAmount,
    P.MaximumDiscountAmount,
    P.StartDate,
    P.EndDate,
    P.UsageLimit,
    P.UsageCount
FROM PromotionCampaigns P
WHERE
    P.IsActive = 1
    AND P.StartDate <= SYSDATETIME()
    AND P.EndDate > SYSDATETIME()
    AND (P.UsageLimit IS NULL OR P.UsageCount < P.UsageLimit);
GO

-- Displays active products included in promotion campaigns
CREATE VIEW vw_PromotionProducts
AS
SELECT
    PP.PromotionID,
    PC.PromotionName,
    PP.ProductID,
    P.ProductName,
    P.SellingPrice,
    PC.DiscountType,
    PC.DiscountValue,
    PC.StartDate,
    PC.EndDate
FROM PromotionProducts PP
INNER JOIN PromotionCampaigns PC
    ON PP.PromotionID = PC.PromotionID
INNER JOIN Products P
    ON PP.ProductID = P.ProductID
WHERE
    PC.IsActive = 1
    AND PC.StartDate <= SYSDATETIME()
    AND PC.EndDate > SYSDATETIME()
    AND P.IsActive = 1
    AND P.IsPublished = 1
    AND P.IsArchived = 0;
GO
*/
-- Delivery and Order Fulfillment System
-- Stores delivery and pickup service options
CREATE TABLE FulfillmentMethods (
    FulfillmentMethodID INT IDENTITY(1,1) PRIMARY KEY,
    MethodName NVARCHAR(50) NOT NULL,
    MethodDescription NVARCHAR(500) NULL,

    RequiresAddress BIT NOT NULL
        CONSTRAINT DF_FulfillmentMethods_Address DEFAULT 1,

    IsActive BIT NOT NULL
        CONSTRAINT DF_FulfillmentMethods_Active DEFAULT 1,

    CONSTRAINT UQ_FulfillmentMethods_Name UNIQUE (MethodName)
);
GO

-- Stores delivery fee rules configured by administrators
CREATE TABLE DeliveryFeeRules (
    DeliveryFeeRuleID INT IDENTITY(1,1) PRIMARY KEY,

    RuleName NVARCHAR(100) NOT NULL,
    MinimumOrderAmount DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_DeliveryFeeRules_Minimum DEFAULT 0,

    MaximumOrderAmount DECIMAL(12,2) NULL,
    DeliveryFee DECIMAL(12,2) NOT NULL,

    IsActive BIT NOT NULL
        CONSTRAINT DF_DeliveryFeeRules_Active DEFAULT 1,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_DeliveryFeeRules_Created DEFAULT SYSDATETIME(),

    CONSTRAINT CK_DeliveryFeeRules_Minimum
        CHECK (MinimumOrderAmount >= 0),

    CONSTRAINT CK_DeliveryFeeRules_Maximum
        CHECK (
            MaximumOrderAmount IS NULL
            OR MaximumOrderAmount > MinimumOrderAmount
        ),

    CONSTRAINT CK_DeliveryFeeRules_Fee
        CHECK (DeliveryFee >= 0)
);
GO

-- Stores delivery assignments and fulfillment information
CREATE TABLE OrderFulfillments (
    FulfillmentID BIGINT IDENTITY(1,1) PRIMARY KEY,

    OrderType NVARCHAR(20) NOT NULL,
    OrderID BIGINT NOT NULL,

    FulfillmentMethodID INT NOT NULL,

    DeliveryAddressID INT NULL,

    AssignedDriverID INT NULL,

    FulfillmentStatus NVARCHAR(30) NOT NULL
        CONSTRAINT DF_OrderFulfillments_Status DEFAULT 'Pending',

    ScheduledDate DATETIME2 NULL,
    DispatchedDate DATETIME2 NULL,
    DeliveredDate DATETIME2 NULL,

    DeliveryFee DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_OrderFulfillments_Fee DEFAULT 0,

    TrackingNumber NVARCHAR(100) NULL,

    DeliveryInstructions NVARCHAR(1000) NULL,
    InternalRemarks NVARCHAR(1000) NULL,

    CreatedBy INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_OrderFulfillments_Created DEFAULT SYSDATETIME(),

    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_OrderFulfillments_Methods
        FOREIGN KEY (FulfillmentMethodID)
        REFERENCES FulfillmentMethods(FulfillmentMethodID),

    CONSTRAINT FK_OrderFulfillments_Address
        FOREIGN KEY (DeliveryAddressID)
        REFERENCES CustomerAddresses(AddressID),

    CONSTRAINT FK_OrderFulfillments_Driver
        FOREIGN KEY (AssignedDriverID)
        REFERENCES Users(UserID),

    CONSTRAINT FK_OrderFulfillments_CreatedBy
        FOREIGN KEY (CreatedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_OrderFulfillments_OrderType
        CHECK (OrderType IN ('Regular', 'PreOrder')),

    CONSTRAINT CK_OrderFulfillments_Status
        CHECK (FulfillmentStatus IN (
            'Pending',
            'Preparing',
            'ReadyForPickup',
            'Assigned',
            'Dispatched',
            'Delivered',
            'Failed',
            'Cancelled',
            'Returned'
        )),

    CONSTRAINT CK_OrderFulfillments_Fee
        CHECK (DeliveryFee >= 0)
);
GO

-- Stores delivery status updates for customer tracking
CREATE TABLE FulfillmentTrackingHistory (
    TrackingHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    FulfillmentID BIGINT NOT NULL,

    PreviousStatus NVARCHAR(30) NULL,
    NewStatus NVARCHAR(30) NOT NULL,

    StatusRemarks NVARCHAR(1000) NULL,

    UpdatedBy INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_FulfillmentTrackingHistory_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_FulfillmentTrackingHistory_Fulfillment
        FOREIGN KEY (FulfillmentID)
        REFERENCES OrderFulfillments(FulfillmentID),

    CONSTRAINT FK_FulfillmentTrackingHistory_User
        FOREIGN KEY (UpdatedBy)
        REFERENCES Users(UserID)
);
GO

-- Stores delivery proof such as customer signatures and delivery photos
CREATE TABLE FulfillmentProofs (
    ProofID BIGINT IDENTITY(1,1) PRIMARY KEY,

    FulfillmentID BIGINT NOT NULL,

    ProofType NVARCHAR(30) NOT NULL,
    FilePath NVARCHAR(500) NOT NULL,

    UploadedBy INT NULL,

    DateUploaded DATETIME2 NOT NULL
        CONSTRAINT DF_FulfillmentProofs_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_FulfillmentProofs_Fulfillment
        FOREIGN KEY (FulfillmentID)
        REFERENCES OrderFulfillments(FulfillmentID),

    CONSTRAINT FK_FulfillmentProofs_User
        FOREIGN KEY (UploadedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_FulfillmentProofs_Type
        CHECK (ProofType IN (
            'DeliveryPhoto',
            'CustomerSignature',
            'Receipt',
            'Other'
        ))
);
GO

-- Helps administrators monitor fulfillment assignments and statuses
CREATE INDEX IX_OrderFulfillments_StatusDate
ON OrderFulfillments(FulfillmentStatus, ScheduledDate);
GO

-- Helps retrieve fulfillment records for an order
CREATE INDEX IX_OrderFulfillments_Order
ON OrderFulfillments(OrderType, OrderID);
GO

-- Helps retrieve delivery tracking history
CREATE INDEX IX_FulfillmentTrackingHistory_Fulfillment
ON FulfillmentTrackingHistory(FulfillmentID, DateCreated DESC);
GO

-- Displays fulfillment details with delivery method and assigned driver
CREATE VIEW vw_OrderFulfillmentDetails
AS
SELECT
    F.FulfillmentID,
    F.OrderType,
    F.OrderID,
    FM.MethodName,
    F.DeliveryAddressID,
    F.AssignedDriverID,
    U.Username AS DriverUsername,
    F.FulfillmentStatus,
    F.ScheduledDate,
    F.DispatchedDate,
    F.DeliveredDate,
    F.DeliveryFee,
    F.TrackingNumber,
    F.DeliveryInstructions,
    F.InternalRemarks,
    F.DateCreated
FROM OrderFulfillments F
INNER JOIN FulfillmentMethods FM
    ON F.FulfillmentMethodID = FM.FulfillmentMethodID
LEFT JOIN Users U
    ON F.AssignedDriverID = U.UserID;
GO

-- Customer Support and Complaint Management System
-- Stores customer support tickets and complaints
CREATE TABLE CustomerSupportTickets (
    TicketID BIGINT IDENTITY(1,1) PRIMARY KEY,

    TicketNumber NVARCHAR(30) NOT NULL,

    CustomerID INT NOT NULL,

    TicketCategory NVARCHAR(40) NOT NULL,
    Subject NVARCHAR(200) NOT NULL,
    Description NVARCHAR(3000) NOT NULL,

    RelatedOrderType NVARCHAR(20) NULL,
    RelatedOrderID BIGINT NULL,
    RelatedProductID BIGINT NULL,

    TicketPriority NVARCHAR(20) NOT NULL
        CONSTRAINT DF_CustomerSupportTickets_Priority DEFAULT 'Normal',

    TicketStatus NVARCHAR(25) NOT NULL
        CONSTRAINT DF_CustomerSupportTickets_Status DEFAULT 'Open',

    AssignedTo INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_CustomerSupportTickets_Created DEFAULT SYSDATETIME(),

    DateUpdated DATETIME2 NULL,
    DateResolved DATETIME2 NULL,
    DateClosed DATETIME2 NULL,

    CONSTRAINT UQ_CustomerSupportTickets_Number
        UNIQUE (TicketNumber),

    CONSTRAINT FK_CustomerSupportTickets_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT FK_CustomerSupportTickets_Products
        FOREIGN KEY (RelatedProductID) REFERENCES Products(ProductID),

    CONSTRAINT FK_CustomerSupportTickets_AssignedTo
        FOREIGN KEY (AssignedTo) REFERENCES Users(UserID),

    CONSTRAINT CK_CustomerSupportTickets_Category
        CHECK (TicketCategory IN (
            'GeneralInquiry',
            'ProductConcern',
            'OrderConcern',
            'PaymentConcern',
            'DeliveryConcern',
            'RefundRequest',
            'ReturnRequest',
            'Complaint',
            'Suggestion',
            'Other'
        )),

    CONSTRAINT CK_CustomerSupportTickets_OrderType
        CHECK (
            RelatedOrderType IS NULL
            OR RelatedOrderType IN ('Regular', 'PreOrder')
        ),

    CONSTRAINT CK_CustomerSupportTickets_Priority
        CHECK (TicketPriority IN ('Low', 'Normal', 'High', 'Urgent')),

    CONSTRAINT CK_CustomerSupportTickets_Status
        CHECK (TicketStatus IN (
            'Open',
            'InProgress',
            'WaitingForCustomer',
            'Resolved',
            'Closed',
            'Cancelled'
        ))
);
GO

-- Stores messages exchanged between customers and support staff
CREATE TABLE SupportTicketMessages (
    MessageID BIGINT IDENTITY(1,1) PRIMARY KEY,

    TicketID BIGINT NOT NULL,

    SenderUserID INT NULL,
    SenderCustomerID INT NULL,

    MessageContent NVARCHAR(3000) NOT NULL,

    IsInternalNote BIT NOT NULL
        CONSTRAINT DF_SupportTicketMessages_Internal DEFAULT 0,

    DateSent DATETIME2 NOT NULL
        CONSTRAINT DF_SupportTicketMessages_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_SupportTicketMessages_Tickets
        FOREIGN KEY (TicketID)
        REFERENCES CustomerSupportTickets(TicketID),

    CONSTRAINT FK_SupportTicketMessages_Users
        FOREIGN KEY (SenderUserID)
        REFERENCES Users(UserID),

    CONSTRAINT FK_SupportTicketMessages_Customers
        FOREIGN KEY (SenderCustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT CK_SupportTicketMessages_Sender
        CHECK (
            (SenderUserID IS NOT NULL AND SenderCustomerID IS NULL)
            OR
            (SenderUserID IS NULL AND SenderCustomerID IS NOT NULL)
        )
);
GO

-- Stores files and images attached to support tickets or messages
CREATE TABLE SupportTicketAttachments (
    AttachmentID BIGINT IDENTITY(1,1) PRIMARY KEY,

    TicketID BIGINT NOT NULL,
    MessageID BIGINT NULL,

    FileName NVARCHAR(255) NOT NULL,
    FilePath NVARCHAR(500) NOT NULL,
    FileType NVARCHAR(50) NULL,
    FileSizeBytes BIGINT NULL,

    UploadedByUserID INT NULL,
    UploadedByCustomerID INT NULL,

    DateUploaded DATETIME2 NOT NULL
        CONSTRAINT DF_SupportTicketAttachments_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_SupportTicketAttachments_Tickets
        FOREIGN KEY (TicketID)
        REFERENCES CustomerSupportTickets(TicketID),

    CONSTRAINT FK_SupportTicketAttachments_Messages
        FOREIGN KEY (MessageID)
        REFERENCES SupportTicketMessages(MessageID),

    CONSTRAINT FK_SupportTicketAttachments_Users
        FOREIGN KEY (UploadedByUserID)
        REFERENCES Users(UserID),

    CONSTRAINT FK_SupportTicketAttachments_Customers
        FOREIGN KEY (UploadedByCustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT CK_SupportTicketAttachments_Uploader
        CHECK (
            (UploadedByUserID IS NOT NULL AND UploadedByCustomerID IS NULL)
            OR
            (UploadedByUserID IS NULL AND UploadedByCustomerID IS NOT NULL)
        ),

    CONSTRAINT CK_SupportTicketAttachments_FileSize
        CHECK (FileSizeBytes IS NULL OR FileSizeBytes >= 0)
);
GO

-- Stores changes to support ticket statuses and assignments
CREATE TABLE SupportTicketHistory (
    HistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    TicketID BIGINT NOT NULL,

    PreviousStatus NVARCHAR(25) NULL,
    NewStatus NVARCHAR(25) NULL,

    PreviousAssigneeID INT NULL,
    NewAssigneeID INT NULL,

    ChangeRemarks NVARCHAR(1000) NULL,

    ChangedBy INT NULL,

    DateChanged DATETIME2 NOT NULL
        CONSTRAINT DF_SupportTicketHistory_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_SupportTicketHistory_Tickets
        FOREIGN KEY (TicketID)
        REFERENCES CustomerSupportTickets(TicketID),

    CONSTRAINT FK_SupportTicketHistory_Users
        FOREIGN KEY (ChangedBy)
        REFERENCES Users(UserID)
);
GO

-- Helps administrators find tickets by status and priority
CREATE INDEX IX_CustomerSupportTickets_StatusPriority
ON CustomerSupportTickets(TicketStatus, TicketPriority, DateCreated DESC);
GO

-- Helps retrieve support tickets belonging to a customer
CREATE INDEX IX_CustomerSupportTickets_Customer
ON CustomerSupportTickets(CustomerID, DateCreated DESC);
GO

-- Helps retrieve messages belonging to a support ticket
CREATE INDEX IX_SupportTicketMessages_Ticket
ON SupportTicketMessages(TicketID, DateSent);
GO

-- Displays support tickets with customer and assigned staff information
CREATE VIEW vw_AdminSupportTickets
AS
SELECT
    T.TicketID,
    T.TicketNumber,
    T.CustomerID,
    T.TicketCategory,
    T.Subject,
    T.TicketPriority,
    T.TicketStatus,
    T.RelatedOrderType,
    T.RelatedOrderID,
    T.RelatedProductID,
    T.AssignedTo,
    U.Username AS AssignedStaffUsername,
    T.DateCreated,
    T.DateUpdated,
    T.DateResolved,
    T.DateClosed
FROM CustomerSupportTickets T
LEFT JOIN Users U
    ON T.AssignedTo = U.UserID;
GO

-- Displays support conversation messages without internal notes
CREATE VIEW vw_CustomerSupportConversation
AS
SELECT
    M.MessageID,
    M.TicketID,
    M.SenderUserID,
    M.SenderCustomerID,
    M.MessageContent,
    M.DateSent
FROM SupportTicketMessages M
INNER JOIN CustomerSupportTickets T
    ON M.TicketID = T.TicketID
WHERE
    M.IsInternalNote = 0;
GO

-- Product Comparison and Recently Viewed Products System
-- Stores products recently viewed by customers
CREATE TABLE CustomerRecentlyViewedProducts (
    RecentlyViewedID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CustomerID INT NOT NULL,
    ProductID BIGINT NOT NULL,

    ViewCount INT NOT NULL
        CONSTRAINT DF_RecentlyViewed_ViewCount DEFAULT 1,

    FirstViewedAt DATETIME2 NOT NULL
        CONSTRAINT DF_RecentlyViewed_FirstViewed DEFAULT SYSDATETIME(),

    LastViewedAt DATETIME2 NOT NULL
        CONSTRAINT DF_RecentlyViewed_LastViewed DEFAULT SYSDATETIME(),

    CONSTRAINT FK_RecentlyViewed_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT FK_RecentlyViewed_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT UQ_RecentlyViewed_CustomerProduct
        UNIQUE (CustomerID, ProductID),

    CONSTRAINT CK_RecentlyViewed_ViewCount
        CHECK (ViewCount > 0)
);
GO

-- Stores customer product comparison lists
CREATE TABLE CustomerProductComparisons (
    ComparisonID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CustomerID INT NOT NULL,

    ComparisonName NVARCHAR(100) NOT NULL
        CONSTRAINT DF_ProductComparisons_Name DEFAULT 'My Comparison',

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_ProductComparisons_Created DEFAULT SYSDATETIME(),

    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_ProductComparisons_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
GO

-- Stores products selected for comparison
CREATE TABLE CustomerProductComparisonItems (
    ComparisonItemID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ComparisonID BIGINT NOT NULL,
    ProductID BIGINT NOT NULL,

    DateAdded DATETIME2 NOT NULL
        CONSTRAINT DF_ComparisonItems_Added DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ComparisonItems_Comparisons
        FOREIGN KEY (ComparisonID)
        REFERENCES CustomerProductComparisons(ComparisonID),

    CONSTRAINT FK_ComparisonItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT UQ_ComparisonItems_ComparisonProduct
        UNIQUE (ComparisonID, ProductID)
);
GO

-- Helps retrieve recently viewed products for a customer
CREATE INDEX IX_RecentlyViewed_CustomerDate
ON CustomerRecentlyViewedProducts(CustomerID, LastViewedAt DESC);
GO

-- Helps retrieve products in a comparison list
CREATE INDEX IX_ComparisonItems_Comparison
ON CustomerProductComparisonItems(ComparisonID);
GO

-- Displays recently viewed products that are still available in the catalog
CREATE VIEW vw_CustomerRecentlyViewedProducts
AS
SELECT
    R.CustomerID,
    R.ProductID,
    P.ProductName,
    P.ProductDescription,
    P.SellingPrice,
    R.ViewCount,
    R.FirstViewedAt,
    R.LastViewedAt,
    I.QuantityOnHand,
    I.QuantityReserved,
    I.QuantityOnHand - I.QuantityReserved AS AvailableStock
FROM CustomerRecentlyViewedProducts R
INNER JOIN Products P
    ON R.ProductID = P.ProductID
LEFT JOIN ProductInventory I
    ON P.ProductID = I.ProductID
WHERE
    P.IsActive = 1
    AND P.IsPublished = 1
    AND P.IsArchived = 0;
GO

-- Displays products selected by customers for comparison
CREATE VIEW vw_CustomerProductComparison
AS
SELECT
    C.ComparisonID,
    C.CustomerID,
    C.ComparisonName,
    CI.ComparisonItemID,
    P.ProductID,
    P.ProductName,
    P.ProductDescription,
    P.SellingPrice,
    P.CategoryID,
    PC.CategoryName,
    P.InventoryUnitID,
    IU.UnitName AS InventoryUnit,
    P.SalesUnitID,
    SU.UnitName AS SalesUnit,
    I.QuantityOnHand,
    I.QuantityReserved,
    I.QuantityOnHand - I.QuantityReserved AS AvailableStock
FROM CustomerProductComparisons C
INNER JOIN CustomerProductComparisonItems CI
    ON C.ComparisonID = CI.ComparisonID
INNER JOIN Products P
    ON CI.ProductID = P.ProductID
INNER JOIN ProductCategories PC
    ON P.CategoryID = PC.CategoryID
INNER JOIN ProductUnits IU
    ON P.InventoryUnitID = IU.UnitID
INNER JOIN ProductUnits SU
    ON P.SalesUnitID = SU.UnitID
LEFT JOIN ProductInventory I
    ON P.ProductID = I.ProductID
WHERE
    P.IsActive = 1
    AND P.IsPublished = 1
    AND P.IsArchived = 0;
GO

-- Product Variants and Customization System
-- Stores configurable product options such as size, weight, and packaging
CREATE TABLE ProductAttributes (
    AttributeID INT IDENTITY(1,1) PRIMARY KEY,

    AttributeName NVARCHAR(100) NOT NULL,
    AttributeDescription NVARCHAR(500) NULL,

    AttributeType NVARCHAR(20) NOT NULL
        CONSTRAINT DF_ProductAttributes_Type DEFAULT 'Selection',

    IsRequired BIT NOT NULL
        CONSTRAINT DF_ProductAttributes_Required DEFAULT 0,

    IsActive BIT NOT NULL
        CONSTRAINT DF_ProductAttributes_Active DEFAULT 1,

    CONSTRAINT UQ_ProductAttributes_Name UNIQUE (AttributeName),

    CONSTRAINT CK_ProductAttributes_Type
        CHECK (AttributeType IN ('Selection', 'Text', 'Number', 'Boolean'))
);
GO

-- Stores the available values for each product attribute
CREATE TABLE ProductAttributeValues (
    AttributeValueID INT IDENTITY(1,1) PRIMARY KEY,

    AttributeID INT NOT NULL,

    ValueName NVARCHAR(150) NOT NULL,
    ValueDescription NVARCHAR(500) NULL,

    DisplayOrder INT NOT NULL
        CONSTRAINT DF_ProductAttributeValues_Order DEFAULT 1,

    IsActive BIT NOT NULL
        CONSTRAINT DF_ProductAttributeValues_Active DEFAULT 1,

    CONSTRAINT FK_ProductAttributeValues_Attributes
        FOREIGN KEY (AttributeID)
        REFERENCES ProductAttributes(AttributeID),

    CONSTRAINT UQ_ProductAttributeValues_Name
        UNIQUE (AttributeID, ValueName),

    CONSTRAINT CK_ProductAttributeValues_Order
        CHECK (DisplayOrder > 0)
);
GO

-- Connects product groups to the attributes they support
CREATE TABLE ProductGroupAttributes (
    ProductGroupAttributeID INT IDENTITY(1,1) PRIMARY KEY,

    ProductGroupID INT NOT NULL,
    AttributeID INT NOT NULL,

    IsRequired BIT NOT NULL
        CONSTRAINT DF_ProductGroupAttributes_Required DEFAULT 0,

    DisplayOrder INT NOT NULL
        CONSTRAINT DF_ProductGroupAttributes_Order DEFAULT 1,

    CONSTRAINT FK_ProductGroupAttributes_Groups
        FOREIGN KEY (ProductGroupID)
        REFERENCES ProductGroups(ProductGroupID),

    CONSTRAINT FK_ProductGroupAttributes_Attributes
        FOREIGN KEY (AttributeID)
        REFERENCES ProductAttributes(AttributeID),

    CONSTRAINT UQ_ProductGroupAttributes_GroupAttribute
        UNIQUE (ProductGroupID, AttributeID),

    CONSTRAINT CK_ProductGroupAttributes_Order
        CHECK (DisplayOrder > 0)
);
GO

-- Stores selected attribute values for individual sellable products
CREATE TABLE ProductAttributeSelections (
    ProductAttributeSelectionID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,
    AttributeID INT NOT NULL,
    AttributeValueID INT NULL,

    CustomValue NVARCHAR(500) NULL,

    CONSTRAINT FK_ProductAttributeSelections_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductAttributeSelections_Attributes
        FOREIGN KEY (AttributeID)
        REFERENCES ProductAttributes(AttributeID),

    CONSTRAINT FK_ProductAttributeSelections_Values
        FOREIGN KEY (AttributeValueID)
        REFERENCES ProductAttributeValues(AttributeValueID),

    CONSTRAINT UQ_ProductAttributeSelections_ProductAttribute
        UNIQUE (ProductID, AttributeID),

    CONSTRAINT CK_ProductAttributeSelections_Value
        CHECK (
            AttributeValueID IS NOT NULL
            OR CustomValue IS NOT NULL
        )
);
GO

-- Stores customization choices selected by customers in their shopping carts
CREATE TABLE ShoppingCartItemCustomizations (
    CustomizationID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CartItemID BIGINT NOT NULL,
    AttributeID INT NOT NULL,
    AttributeValueID INT NULL,

    CustomValue NVARCHAR(500) NULL,

    DateSelected DATETIME2 NOT NULL
        CONSTRAINT DF_CartCustomizations_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_CartCustomizations_CartItems
        FOREIGN KEY (CartItemID)
        REFERENCES ShoppingCartItems(CartItemID),

    CONSTRAINT FK_CartCustomizations_Attributes
        FOREIGN KEY (AttributeID)
        REFERENCES ProductAttributes(AttributeID),

    CONSTRAINT FK_CartCustomizations_Values
        FOREIGN KEY (AttributeValueID)
        REFERENCES ProductAttributeValues(AttributeValueID),

    CONSTRAINT UQ_CartCustomizations_ItemAttribute
        UNIQUE (CartItemID, AttributeID),

    CONSTRAINT CK_CartCustomizations_Value
        CHECK (
            AttributeValueID IS NOT NULL
            OR CustomValue IS NOT NULL
        )
);
GO

-- Helps retrieve available attributes for a product group
CREATE INDEX IX_ProductGroupAttributes_Group
ON ProductGroupAttributes(ProductGroupID, DisplayOrder);
GO

-- Helps retrieve selected attributes for a product
CREATE INDEX IX_ProductAttributeSelections_Product
ON ProductAttributeSelections(ProductID);
GO

-- Displays product attributes and their selected values
CREATE VIEW vw_ProductAttributeDetails
AS
SELECT
    P.ProductID,
    P.ProductName,
    A.AttributeID,
    A.AttributeName,
    V.AttributeValueID,
    V.ValueName,
    S.CustomValue
FROM ProductAttributeSelections S
INNER JOIN Products P
    ON S.ProductID = P.ProductID
INNER JOIN ProductAttributes A
    ON S.AttributeID = A.AttributeID
LEFT JOIN ProductAttributeValues V
    ON S.AttributeValueID = V.AttributeValueID;
GO

-- Product Favorites, Recently Restocked, and Popular Products System
-- Stores product popularity statistics
CREATE TABLE ProductPopularityStatistics (
    ProductID BIGINT PRIMARY KEY,

    TotalViews BIGINT NOT NULL
        CONSTRAINT DF_ProductPopularity_Views DEFAULT 0,

    TotalWishlistAdds BIGINT NOT NULL
        CONSTRAINT DF_ProductPopularity_Wishlist DEFAULT 0,

    TotalCartAdds BIGINT NOT NULL
        CONSTRAINT DF_ProductPopularity_Cart DEFAULT 0,

    TotalCompletedSales BIGINT NOT NULL
        CONSTRAINT DF_ProductPopularity_Sales DEFAULT 0,

    LastViewedAt DATETIME2 NULL,
    LastPurchasedAt DATETIME2 NULL,

    DateUpdated DATETIME2 NOT NULL
        CONSTRAINT DF_ProductPopularity_Updated DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductPopularity_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT CK_ProductPopularity_Counters
        CHECK (
            TotalViews >= 0
            AND TotalWishlistAdds >= 0
            AND TotalCartAdds >= 0
            AND TotalCompletedSales >= 0
        )
);
GO

-- Stores product restocking history
CREATE TABLE ProductRestockHistory (
    RestockHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,

    PreviousQuantity DECIMAL(12,3) NOT NULL,
    RestockedQuantity DECIMAL(12,3) NOT NULL,
    NewQuantity DECIMAL(12,3) NOT NULL,

    RestockSource NVARCHAR(30) NOT NULL,

    ReferenceType NVARCHAR(50) NULL,
    ReferenceID BIGINT NULL,

    RestockedBy INT NULL,

    RestockRemarks NVARCHAR(1000) NULL,

    RestockDate DATETIME2 NOT NULL
        CONSTRAINT DF_ProductRestockHistory_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductRestockHistory_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductRestockHistory_Users
        FOREIGN KEY (RestockedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_ProductRestockHistory_Quantities
        CHECK (
            PreviousQuantity >= 0
            AND RestockedQuantity > 0
            AND NewQuantity >= 0
        ),

    CONSTRAINT CK_ProductRestockHistory_Source
        CHECK (RestockSource IN (
            'PurchaseOrder',
            'ManualRestock',
            'Production',
            'Return',
            'Other'
        ))
);
GO

-- Stores customer interest in product notifications
CREATE TABLE ProductInterestSubscriptions (
    SubscriptionID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CustomerID INT NOT NULL,
    ProductID BIGINT NOT NULL,

    InterestType NVARCHAR(30) NOT NULL,

    IsActive BIT NOT NULL
        CONSTRAINT DF_ProductInterest_Active DEFAULT 1,

    DateSubscribed DATETIME2 NOT NULL
        CONSTRAINT DF_ProductInterest_Date DEFAULT SYSDATETIME(),

    DateUnsubscribed DATETIME2 NULL,

    CONSTRAINT FK_ProductInterest_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT FK_ProductInterest_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT CK_ProductInterest_Type
        CHECK (InterestType IN (
            'Restock',
            'PriceChange',
            'NewVariant',
            'Availability'
        )),

    CONSTRAINT CK_ProductInterest_Dates
        CHECK (
            (IsActive = 1 AND DateUnsubscribed IS NULL)
            OR
            (IsActive = 0 AND DateUnsubscribed IS NOT NULL)
        )
);
GO

-- Allows only one active subscription of each type per customer and product
CREATE UNIQUE INDEX UX_ProductInterest_Active
ON ProductInterestSubscriptions(CustomerID, ProductID, InterestType)
WHERE IsActive = 1;
GO

-- Helps administrators view the most popular products
CREATE INDEX IX_ProductPopularity_Sales
ON ProductPopularityStatistics(TotalCompletedSales DESC);
GO

-- Helps administrators review product restocking activity
CREATE INDEX IX_ProductRestockHistory_ProductDate
ON ProductRestockHistory(ProductID, RestockDate DESC);
GO

-- Displays popular published products using customer activity statistics
CREATE VIEW vw_PopularProducts
AS
SELECT
    P.ProductID,
    P.ProductName,
    P.ProductDescription,
    P.SellingPrice,
    S.TotalViews,
    S.TotalWishlistAdds,
    S.TotalCartAdds,
    S.TotalCompletedSales,
    S.LastPurchasedAt
FROM Products P
INNER JOIN ProductPopularityStatistics S
    ON P.ProductID = S.ProductID
WHERE
    P.IsActive = 1
    AND P.IsPublished = 1
    AND P.IsArchived = 0;
GO

-- Displays the latest product restocking activity
CREATE VIEW vw_RecentProductRestocks
AS
SELECT
    H.RestockHistoryID,
    H.ProductID,
    P.ProductName,
    H.PreviousQuantity,
    H.RestockedQuantity,
    H.NewQuantity,
    H.RestockSource,
    H.RestockRemarks,
    H.RestockDate,
    U.Username AS RestockedByUsername
FROM ProductRestockHistory H
INNER JOIN Products P
    ON H.ProductID = P.ProductID
LEFT JOIN Users U
    ON H.RestockedBy = U.UserID;
GO

-- Displays products customers have subscribed to receive updates about
CREATE VIEW vw_CustomerProductInterests
AS
SELECT
    S.SubscriptionID,
    S.CustomerID,
    S.ProductID,
    P.ProductName,
    S.InterestType,
    S.DateSubscribed
FROM ProductInterestSubscriptions S
INNER JOIN Products P
    ON S.ProductID = P.ProductID
WHERE
    S.IsActive = 1
    AND P.IsActive = 1
    AND P.IsArchived = 0;
GO

-- Product Price History and Pricing Management System
-- Stores the history of selling price and cost price changes
CREATE TABLE ProductPriceHistory (
    PriceHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,

    PriceType NVARCHAR(20) NOT NULL,

    PreviousPrice DECIMAL(12,2) NULL,
    NewPrice DECIMAL(12,2) NOT NULL,

    ChangeReason NVARCHAR(500) NULL,

    EffectiveDate DATETIME2 NOT NULL
        CONSTRAINT DF_ProductPriceHistory_Effective DEFAULT SYSDATETIME(),

    ChangedBy INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_ProductPriceHistory_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductPriceHistory_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductPriceHistory_Users
        FOREIGN KEY (ChangedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_ProductPriceHistory_Type
        CHECK (PriceType IN ('SellingPrice', 'CostPrice')),

    CONSTRAINT CK_ProductPriceHistory_PreviousPrice
        CHECK (PreviousPrice IS NULL OR PreviousPrice >= 0),

    CONSTRAINT CK_ProductPriceHistory_NewPrice
        CHECK (NewPrice >= 0)
);
GO

-- Stores scheduled future selling prices for products
CREATE TABLE ScheduledProductPrices (
    ScheduledPriceID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,

    NewSellingPrice DECIMAL(12,2) NOT NULL,

    EffectiveDate DATETIME2 NOT NULL,

    ScheduleStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_ScheduledProductPrices_Status DEFAULT 'Pending',

    ChangeReason NVARCHAR(500) NULL,

    CreatedBy INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_ScheduledProductPrices_Created DEFAULT SYSDATETIME(),

    AppliedDate DATETIME2 NULL,

    CONSTRAINT FK_ScheduledProductPrices_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT FK_ScheduledProductPrices_Users
        FOREIGN KEY (CreatedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_ScheduledProductPrices_Price
        CHECK (NewSellingPrice >= 0),

    CONSTRAINT CK_ScheduledProductPrices_Status
        CHECK (ScheduleStatus IN ('Pending', 'Applied', 'Cancelled', 'Failed'))
);
GO

-- Helps retrieve a product's previous prices
CREATE INDEX IX_ProductPriceHistory_ProductDate
ON ProductPriceHistory(ProductID, EffectiveDate DESC);
GO

-- Helps administrators find pending scheduled price changes
CREATE INDEX IX_ScheduledProductPrices_StatusDate
ON ScheduledProductPrices(ScheduleStatus, EffectiveDate);
GO

-- Displays the price history of products
CREATE VIEW vw_ProductPriceHistory
AS
SELECT
    H.PriceHistoryID,
    H.ProductID,
    P.ProductName,
    H.PriceType,
    H.PreviousPrice,
    H.NewPrice,
    H.ChangeReason,
    H.EffectiveDate,
    H.ChangedBy,
    U.Username AS ChangedByUsername
FROM ProductPriceHistory H
INNER JOIN Products P
    ON H.ProductID = P.ProductID
LEFT JOIN Users U
    ON H.ChangedBy = U.UserID;
GO

-- Displays scheduled price changes that have not yet been processed
CREATE VIEW vw_PendingProductPriceChanges
AS
SELECT
    S.ScheduledPriceID,
    S.ProductID,
    P.ProductName,
    P.SellingPrice AS CurrentSellingPrice,
    S.NewSellingPrice,
    S.EffectiveDate,
    S.ChangeReason,
    S.CreatedBy,
    U.Username AS CreatedByUsername
FROM ScheduledProductPrices S
INNER JOIN Products P
    ON S.ProductID = P.ProductID
LEFT JOIN Users U
    ON S.CreatedBy = U.UserID
WHERE
    S.ScheduleStatus = 'Pending'
    AND P.IsActive = 1
    AND P.IsArchived = 0;
GO

-- Supplier Performance and Evaluation System
-- Stores supplier performance evaluations
CREATE TABLE SupplierEvaluations (
    EvaluationID BIGINT IDENTITY(1,1) PRIMARY KEY,

    SupplierID INT NOT NULL,

    PurchaseOrderID BIGINT NULL,

    OverallRating DECIMAL(3,2) NOT NULL,

    DeliveryRating TINYINT NULL,
    ProductQualityRating TINYINT NULL,
    CommunicationRating TINYINT NULL,
    PriceRating TINYINT NULL,

    EvaluationRemarks NVARCHAR(1500) NULL,

    EvaluatedBy INT NULL,

    EvaluationDate DATETIME2 NOT NULL
        CONSTRAINT DF_SupplierEvaluations_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_SupplierEvaluations_Suppliers
        FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),

    CONSTRAINT FK_SupplierEvaluations_PurchaseOrders
        FOREIGN KEY (PurchaseOrderID) REFERENCES PurchaseOrders(PurchaseOrderID),

    CONSTRAINT FK_SupplierEvaluations_Users
        FOREIGN KEY (EvaluatedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_SupplierEvaluations_OverallRating
        CHECK (OverallRating BETWEEN 1 AND 5),

    CONSTRAINT CK_SupplierEvaluations_DeliveryRating
        CHECK (DeliveryRating IS NULL OR DeliveryRating BETWEEN 1 AND 5),

    CONSTRAINT CK_SupplierEvaluations_QualityRating
        CHECK (ProductQualityRating IS NULL OR ProductQualityRating BETWEEN 1 AND 5),

    CONSTRAINT CK_SupplierEvaluations_CommunicationRating
        CHECK (CommunicationRating IS NULL OR CommunicationRating BETWEEN 1 AND 5),

    CONSTRAINT CK_SupplierEvaluations_PriceRating
        CHECK (PriceRating IS NULL OR PriceRating BETWEEN 1 AND 5)
);
GO

-- Stores supplier delivery performance records
CREATE TABLE SupplierDeliveryPerformance (
    DeliveryPerformanceID BIGINT IDENTITY(1,1) PRIMARY KEY,

    SupplierID INT NOT NULL,
    PurchaseOrderID BIGINT NOT NULL,

    ExpectedDeliveryDate DATE NULL,
    ActualDeliveryDate DATE NOT NULL,

    DeliveryStatus NVARCHAR(20) NOT NULL,

    DaysEarlyOrLate AS
        DATEDIFF(DAY, ExpectedDeliveryDate, ActualDeliveryDate),

    DeliveryRemarks NVARCHAR(1000) NULL,

    RecordedBy INT NULL,

    DateRecorded DATETIME2 NOT NULL
        CONSTRAINT DF_SupplierDeliveryPerformance_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_SupplierDeliveryPerformance_Suppliers
        FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),

    CONSTRAINT FK_SupplierDeliveryPerformance_PurchaseOrders
        FOREIGN KEY (PurchaseOrderID) REFERENCES PurchaseOrders(PurchaseOrderID),

    CONSTRAINT FK_SupplierDeliveryPerformance_Users
        FOREIGN KEY (RecordedBy) REFERENCES Users(UserID),

    CONSTRAINT UQ_SupplierDeliveryPerformance_Order
        UNIQUE (PurchaseOrderID),

    CONSTRAINT CK_SupplierDeliveryPerformance_Status
        CHECK (DeliveryStatus IN ('Early', 'OnTime', 'Late', 'Partial'))
);
GO

-- Stores supplier product quality inspection results
CREATE TABLE SupplierQualityInspections (
    InspectionID BIGINT IDENTITY(1,1) PRIMARY KEY,

    SupplierID INT NOT NULL,
    PurchaseOrderID BIGINT NULL,
    GoodsReceiptID BIGINT NULL,

    InspectionType NVARCHAR(30) NOT NULL,

    ItemsInspected INT NOT NULL,
    ItemsAccepted INT NOT NULL,
    ItemsRejected INT NOT NULL,

    InspectionResult NVARCHAR(20) NOT NULL,

    InspectionRemarks NVARCHAR(1500) NULL,

    InspectedBy INT NULL,

    InspectionDate DATETIME2 NOT NULL
        CONSTRAINT DF_SupplierQualityInspections_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_SupplierQualityInspections_Suppliers
        FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),

    CONSTRAINT FK_SupplierQualityInspections_PurchaseOrders
        FOREIGN KEY (PurchaseOrderID) REFERENCES PurchaseOrders(PurchaseOrderID),

    CONSTRAINT FK_SupplierQualityInspections_GoodsReceipts
        FOREIGN KEY (GoodsReceiptID) REFERENCES GoodsReceipts(GoodsReceiptID),

    CONSTRAINT FK_SupplierQualityInspections_Users
        FOREIGN KEY (InspectedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_SupplierQualityInspections_Type
        CHECK (InspectionType IN (
            'Eggs',
            'LiveChickens',
            'DressedChicken',
            'Feed',
            'Medicine',
            'Equipment',
            'Other'
        )),

    CONSTRAINT CK_SupplierQualityInspections_Quantities
        CHECK (
            ItemsInspected > 0
            AND ItemsAccepted >= 0
            AND ItemsRejected >= 0
            AND ItemsAccepted + ItemsRejected = ItemsInspected
        ),

    CONSTRAINT CK_SupplierQualityInspections_Result
        CHECK (InspectionResult IN ('Passed', 'Failed', 'Conditional'))
);
GO

-- Helps administrators retrieve supplier evaluations
CREATE INDEX IX_SupplierEvaluations_SupplierDate
ON SupplierEvaluations(SupplierID, EvaluationDate DESC);
GO

-- Helps administrators review supplier delivery performance
CREATE INDEX IX_SupplierDeliveryPerformance_Supplier
ON SupplierDeliveryPerformance(SupplierID, ActualDeliveryDate DESC);
GO

-- Helps administrators retrieve supplier quality inspections
CREATE INDEX IX_SupplierQualityInspections_Supplier
ON SupplierQualityInspections(SupplierID, InspectionDate DESC);
GO

-- Summarizes supplier ratings and evaluation counts
CREATE VIEW vw_SupplierPerformanceSummary
AS
SELECT
    S.SupplierID,
    S.SupplierName,
    COUNT(E.EvaluationID) AS TotalEvaluations,
    CAST(AVG(E.OverallRating) AS DECIMAL(4,2)) AS AverageRating,
    CAST(AVG(CAST(E.DeliveryRating AS DECIMAL(5,2))) AS DECIMAL(4,2))
        AS AverageDeliveryRating,
    CAST(AVG(CAST(E.ProductQualityRating AS DECIMAL(5,2))) AS DECIMAL(4,2))
        AS AverageQualityRating,
    CAST(AVG(CAST(E.CommunicationRating AS DECIMAL(5,2))) AS DECIMAL(4,2))
        AS AverageCommunicationRating,
    CAST(AVG(CAST(E.PriceRating AS DECIMAL(5,2))) AS DECIMAL(4,2))
        AS AveragePriceRating
FROM Suppliers S
LEFT JOIN SupplierEvaluations E
    ON S.SupplierID = E.SupplierID
GROUP BY
    S.SupplierID,
    S.SupplierName;
GO

-- Summarizes supplier delivery reliability
CREATE VIEW vw_SupplierDeliverySummary
AS
SELECT
    S.SupplierID,
    S.SupplierName,
    COUNT(D.DeliveryPerformanceID) AS TotalDeliveries,
    SUM(CASE WHEN D.DeliveryStatus = 'OnTime' THEN 1 ELSE 0 END)
        AS OnTimeDeliveries,
    SUM(CASE WHEN D.DeliveryStatus = 'Late' THEN 1 ELSE 0 END)
        AS LateDeliveries,
    SUM(CASE WHEN D.DeliveryStatus = 'Early' THEN 1 ELSE 0 END)
        AS EarlyDeliveries,
    SUM(CASE WHEN D.DeliveryStatus = 'Partial' THEN 1 ELSE 0 END)
        AS PartialDeliveries
FROM Suppliers S
LEFT JOIN SupplierDeliveryPerformance D
    ON S.SupplierID = D.SupplierID
GROUP BY
    S.SupplierID,
    S.SupplierName;
GO

-- Product Expiration, Shelf-Life, and Quality Control System
-- Stores shelf-life and expiration rules for products
CREATE TABLE ProductShelfLifeSettings (
    ShelfLifeSettingID INT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,

    ShelfLifeDays INT NULL,

    RequiresExpirationDate BIT NOT NULL
        CONSTRAINT DF_ProductShelfLife_RequiresExpiration DEFAULT 0,

    RequiresQualityInspection BIT NOT NULL
        CONSTRAINT DF_ProductShelfLife_RequiresInspection DEFAULT 0,

    StorageInstructions NVARCHAR(1000) NULL,

    IsActive BIT NOT NULL
        CONSTRAINT DF_ProductShelfLife_Active DEFAULT 1,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_ProductShelfLife_Created DEFAULT SYSDATETIME(),

    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_ProductShelfLife_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT UQ_ProductShelfLife_Product
        UNIQUE (ProductID),

    CONSTRAINT CK_ProductShelfLife_Days
        CHECK (ShelfLifeDays IS NULL OR ShelfLifeDays > 0)
);
GO

-- Stores quality inspection records for individual product batches
CREATE TABLE ProductBatchQualityInspections (
    QualityInspectionID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductBatchID BIGINT NOT NULL,

    InspectionType NVARCHAR(30) NOT NULL,

    InspectionResult NVARCHAR(20) NOT NULL,

    InspectionNotes NVARCHAR(1500) NULL,

    InspectedBy INT NULL,

    InspectionDate DATETIME2 NOT NULL
        CONSTRAINT DF_ProductBatchQualityInspections_Date DEFAULT SYSDATETIME(),

    NextInspectionDate DATETIME2 NULL,

    CONSTRAINT FK_ProductBatchQualityInspections_Batches
        FOREIGN KEY (ProductBatchID)
        REFERENCES ProductBatches(ProductBatchID),

    CONSTRAINT FK_ProductBatchQualityInspections_Users
        FOREIGN KEY (InspectedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_ProductBatchQualityInspections_Type
        CHECK (InspectionType IN (
            'Visual',
            'Weight',
            'Temperature',
            'Packaging',
            'Freshness',
            'General',
            'Other'
        )),

    CONSTRAINT CK_ProductBatchQualityInspections_Result
        CHECK (InspectionResult IN (
            'Passed',
            'Failed',
            'Conditional'
        ))
);
GO

-- Stores product batch quarantine and release records
CREATE TABLE ProductBatchQuarantineHistory (
    QuarantineHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductBatchID BIGINT NOT NULL,

    ActionType NVARCHAR(20) NOT NULL,

    QuantityAffected DECIMAL(12,3) NOT NULL,

    Reason NVARCHAR(1000) NOT NULL,

    ActionDate DATETIME2 NOT NULL
        CONSTRAINT DF_ProductBatchQuarantineHistory_Date DEFAULT SYSDATETIME(),

    PerformedBy INT NULL,

    CONSTRAINT FK_ProductBatchQuarantineHistory_Batches
        FOREIGN KEY (ProductBatchID)
        REFERENCES ProductBatches(ProductBatchID),

    CONSTRAINT FK_ProductBatchQuarantineHistory_Users
        FOREIGN KEY (PerformedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_ProductBatchQuarantineHistory_Action
        CHECK (ActionType IN (
            'Quarantine',
            'Release',
            'Dispose'
        )),

    CONSTRAINT CK_ProductBatchQuarantineHistory_Quantity
        CHECK (QuantityAffected > 0)
);
GO

-- Helps administrators monitor upcoming product expirations
CREATE INDEX IX_ProductBatches_Expiration
ON ProductBatches(ExpirationDate, BatchStatus);
GO

-- Helps administrators retrieve batch quality inspections
CREATE INDEX IX_ProductBatchQualityInspections_BatchDate
ON ProductBatchQualityInspections(ProductBatchID, InspectionDate DESC);
GO

-- Displays active batches that are approaching expiration
CREATE VIEW vw_ExpiringProductBatches
AS
SELECT
    B.ProductBatchID,
    B.ProductBatchCode,
    B.ProductID,
    P.ProductName,
    B.InitialQuantity,
    B.RemainingQuantity,
    U.UnitName,
    B.ExpirationDate,
    DATEDIFF(DAY, CAST(SYSDATETIME() AS DATE), B.ExpirationDate)
        AS DaysUntilExpiration,
    CASE
        WHEN B.ExpirationDate < CAST(SYSDATETIME() AS DATE)
            THEN 'Expired'
        WHEN B.ExpirationDate <= DATEADD(DAY, 3, CAST(SYSDATETIME() AS DATE))
            THEN 'Expires Within 3 Days'
        WHEN B.ExpirationDate <= DATEADD(DAY, 7, CAST(SYSDATETIME() AS DATE))
            THEN 'Expires Within 7 Days'
        WHEN B.ExpirationDate <= DATEADD(DAY, 30, CAST(SYSDATETIME() AS DATE))
            THEN 'Expires Within 30 Days'
        ELSE 'Not Near Expiration'
    END AS ExpirationStatus
FROM ProductBatches B
INNER JOIN Products P
    ON B.ProductID = P.ProductID
INNER JOIN ProductUnits U
    ON B.UnitID = U.UnitID
WHERE
    B.BatchStatus IN ('Active', 'Expired')
    AND B.ExpirationDate IS NOT NULL
    AND B.RemainingQuantity > 0;
GO

-- Displays the latest quality inspection for each product batch
CREATE VIEW vw_LatestBatchQualityInspection
AS
SELECT
    B.ProductBatchID,
    B.ProductBatchCode,
    P.ProductName,
    Q.InspectionType,
    Q.InspectionResult,
    Q.InspectionNotes,
    Q.InspectionDate,
    Q.NextInspectionDate,
    U.Username AS InspectedByUsername
FROM ProductBatches B
INNER JOIN Products P
    ON B.ProductID = P.ProductID
OUTER APPLY (
    SELECT TOP 1
        I.InspectionType,
        I.InspectionResult,
        I.InspectionNotes,
        I.InspectionDate,
        I.NextInspectionDate,
        I.InspectedBy
    FROM ProductBatchQualityInspections I
    WHERE I.ProductBatchID = B.ProductBatchID
    ORDER BY I.InspectionDate DESC, I.QualityInspectionID DESC
) Q
LEFT JOIN Users U
    ON Q.InspectedBy = U.UserID;
GO

-- Store Schedule and Order Availability System
-- Stores the business operating schedule for each day of the week
/*CREATE TABLE StoreOperatingHours (
    OperatingHourID INT IDENTITY(1,1) PRIMARY KEY,

    DayOfWeek TINYINT NOT NULL,

    OpeningTime TIME NULL,
    ClosingTime TIME NULL,

    IsOpen BIT NOT NULL
        CONSTRAINT DF_StoreOperatingHours_IsOpen DEFAULT 1,

    AcceptsOrders BIT NOT NULL
        CONSTRAINT DF_StoreOperatingHours_AcceptsOrders DEFAULT 1,

    AcceptsPickup BIT NOT NULL
        CONSTRAINT DF_StoreOperatingHours_AcceptsPickup DEFAULT 1,

    AcceptsDelivery BIT NOT NULL
        CONSTRAINT DF_StoreOperatingHours_AcceptsDelivery DEFAULT 1,

    DateUpdated DATETIME2 NOT NULL
        CONSTRAINT DF_StoreOperatingHours_Updated DEFAULT SYSDATETIME(),

    CONSTRAINT UQ_StoreOperatingHours_Day
        UNIQUE (DayOfWeek),

    CONSTRAINT CK_StoreOperatingHours_Day
        CHECK (DayOfWeek BETWEEN 1 AND 7),

    CONSTRAINT CK_StoreOperatingHours_Times
        CHECK (
            (IsOpen = 0 AND OpeningTime IS NULL AND ClosingTime IS NULL)
            OR
            (IsOpen = 1 AND OpeningTime IS NOT NULL AND ClosingTime IS NOT NULL
                AND OpeningTime < ClosingTime)
        )
);
GO*/

-- Stores special business closures and adjusted operating schedules
/*CREATE TABLE StoreScheduleExceptions (
    ScheduleExceptionID INT IDENTITY(1,1) PRIMARY KEY,

    ExceptionDate DATE NOT NULL,

    ExceptionName NVARCHAR(150) NOT NULL,
    ExceptionDescription NVARCHAR(500) NULL,

    IsClosed BIT NOT NULL
        CONSTRAINT DF_StoreScheduleExceptions_Closed DEFAULT 1,

    OpeningTime TIME NULL,
    ClosingTime TIME NULL,

    AcceptsOrders BIT NOT NULL
        CONSTRAINT DF_StoreScheduleExceptions_Orders DEFAULT 0,

    AcceptsPickup BIT NOT NULL
        CONSTRAINT DF_StoreScheduleExceptions_Pickup DEFAULT 0,

    AcceptsDelivery BIT NOT NULL
        CONSTRAINT DF_StoreScheduleExceptions_Delivery DEFAULT 0,

    CreatedBy INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_StoreScheduleExceptions_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_StoreScheduleExceptions_Users
        FOREIGN KEY (CreatedBy) REFERENCES Users(UserID),

    CONSTRAINT UQ_StoreScheduleExceptions_Date
        UNIQUE (ExceptionDate),

    CONSTRAINT CK_StoreScheduleExceptions_Times
        CHECK (
            (IsClosed = 1 AND OpeningTime IS NULL AND ClosingTime IS NULL)
            OR
            (IsClosed = 0 AND OpeningTime IS NOT NULL AND ClosingTime IS NOT NULL
                AND OpeningTime < ClosingTime)
        )
);
GO*/

-- Stores product-specific order preparation and lead-time settings
CREATE TABLE ProductOrderAvailability (
    ProductOrderAvailabilityID INT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,

    RequiresAdvanceOrder BIT NOT NULL
        CONSTRAINT DF_ProductOrderAvailability_Advance DEFAULT 0,

    MinimumPreparationDays INT NOT NULL
        CONSTRAINT DF_ProductOrderAvailability_Preparation DEFAULT 0,

    MaximumAdvanceOrderDays INT NULL,

    AllowsRegularOrders BIT NOT NULL
        CONSTRAINT DF_ProductOrderAvailability_Regular DEFAULT 1,

    AllowsPreOrders BIT NOT NULL
        CONSTRAINT DF_ProductOrderAvailability_PreOrder DEFAULT 1,

    IsAvailableForPickup BIT NOT NULL
        CONSTRAINT DF_ProductOrderAvailability_Pickup DEFAULT 1,

    IsAvailableForDelivery BIT NOT NULL
        CONSTRAINT DF_ProductOrderAvailability_Delivery DEFAULT 1,

    DateUpdated DATETIME2 NOT NULL
        CONSTRAINT DF_ProductOrderAvailability_Updated DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductOrderAvailability_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT UQ_ProductOrderAvailability_Product
        UNIQUE (ProductID),

    CONSTRAINT CK_ProductOrderAvailability_Days
        CHECK (
            MinimumPreparationDays >= 0
            AND (
                MaximumAdvanceOrderDays IS NULL
                OR MaximumAdvanceOrderDays >= MinimumPreparationDays
            )
        ),

    CONSTRAINT CK_ProductOrderAvailability_OrderTypes
        CHECK (
            AllowsRegularOrders = 1
            OR AllowsPreOrders = 1
        )
);
GO

-- Helps administrators retrieve upcoming schedule exceptions
/*CREATE INDEX IX_StoreScheduleExceptions_Date
ON StoreScheduleExceptions(ExceptionDate);
GO

-- Displays the business operating schedule
CREATE VIEW vw_StoreOperatingSchedule
AS
SELECT
    DayOfWeek,
    CASE DayOfWeek
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
        WHEN 7 THEN 'Sunday'
    END AS DayName,
    IsOpen,
    OpeningTime,
    ClosingTime,
    AcceptsOrders,
    AcceptsPickup,
    AcceptsDelivery
FROM StoreOperatingHours;
GO

-- Displays upcoming special closures and adjusted schedules
CREATE VIEW vw_UpcomingStoreScheduleExceptions
AS
SELECT
    ScheduleExceptionID,
    ExceptionDate,
    ExceptionName,
    ExceptionDescription,
    IsClosed,
    OpeningTime,
    ClosingTime,
    AcceptsOrders,
    AcceptsPickup,
    AcceptsDelivery
FROM StoreScheduleExceptions
WHERE ExceptionDate >= CAST(SYSDATETIME() AS DATE);
GO*/

-- Displays product-specific order preparation and availability settings
CREATE VIEW vw_ProductOrderAvailability
AS
SELECT
    A.ProductID,
    P.ProductName,
    A.RequiresAdvanceOrder,
    A.MinimumPreparationDays,
    A.MaximumAdvanceOrderDays,
    A.AllowsRegularOrders,
    A.AllowsPreOrders,
    A.IsAvailableForPickup,
    A.IsAvailableForDelivery
FROM ProductOrderAvailability A
INNER JOIN Products P
    ON A.ProductID = P.ProductID
WHERE
    P.IsActive = 1
    AND P.IsPublished = 1
    AND P.IsArchived = 0;
GO

-- Delivery Coverage and Service Area System
-- Stores municipalities and areas covered by the business
CREATE TABLE DeliveryCoverageAreas (
    DeliveryAreaID INT IDENTITY(1,1) PRIMARY KEY,

    AreaName NVARCHAR(150) NOT NULL,
    Municipality NVARCHAR(100) NOT NULL,
    Province NVARCHAR(100) NOT NULL,

    EstimatedDeliveryDays INT NOT NULL
        CONSTRAINT DF_DeliveryCoverageAreas_DeliveryDays DEFAULT 1,

    IsActive BIT NOT NULL
        CONSTRAINT DF_DeliveryCoverageAreas_Active DEFAULT 1,

    AreaNotes NVARCHAR(500) NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_DeliveryCoverageAreas_Created DEFAULT SYSDATETIME(),

    DateUpdated DATETIME2 NULL,

    CONSTRAINT UQ_DeliveryCoverageAreas
        UNIQUE (AreaName, Municipality, Province),

    CONSTRAINT CK_DeliveryCoverageAreas_DeliveryDays
        CHECK (EstimatedDeliveryDays >= 0)
);
GO

-- Stores the barangays included in each delivery coverage area
CREATE TABLE DeliveryCoverageBarangays (
    DeliveryCoverageBarangayID INT IDENTITY(1,1) PRIMARY KEY,

    DeliveryAreaID INT NOT NULL,

    BarangayName NVARCHAR(150) NOT NULL,

    IsActive BIT NOT NULL
        CONSTRAINT DF_DeliveryCoverageBarangays_Active DEFAULT 1,

    AdditionalDeliveryNotes NVARCHAR(500) NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_DeliveryCoverageBarangays_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_DeliveryCoverageBarangays_Areas
        FOREIGN KEY (DeliveryAreaID)
        REFERENCES DeliveryCoverageAreas(DeliveryAreaID),

    CONSTRAINT UQ_DeliveryCoverageBarangays
        UNIQUE (DeliveryAreaID, BarangayName)
);
GO

-- Stores delivery restrictions for specific products and coverage areas
CREATE TABLE ProductDeliveryAreaRestrictions (
    ProductDeliveryAreaRestrictionID INT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL,

    DeliveryAreaID INT NOT NULL,

    IsAllowed BIT NOT NULL
        CONSTRAINT DF_ProductDeliveryRestrictions_Allowed DEFAULT 1,

    RestrictionReason NVARCHAR(500) NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_ProductDeliveryRestrictions_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductDeliveryRestrictions_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductDeliveryRestrictions_Areas
        FOREIGN KEY (DeliveryAreaID)
        REFERENCES DeliveryCoverageAreas(DeliveryAreaID),

    CONSTRAINT UQ_ProductDeliveryRestrictions
        UNIQUE (ProductID, DeliveryAreaID)
);
GO

-- Helps retrieve active delivery areas by municipality and province
CREATE INDEX IX_DeliveryCoverageAreas_Location
ON DeliveryCoverageAreas(Province, Municipality, IsActive);
GO

-- Helps retrieve active barangays within a delivery area
CREATE INDEX IX_DeliveryCoverageBarangays_Area
ON DeliveryCoverageBarangays(DeliveryAreaID, IsActive);
GO

-- Displays all active delivery areas and their covered barangays
CREATE VIEW vw_DeliveryCoverageDirectory
AS
SELECT
    A.DeliveryAreaID,
    A.AreaName,
    A.Municipality,
    A.Province,
    A.EstimatedDeliveryDays,
    B.DeliveryCoverageBarangayID,
    B.BarangayName,
    B.AdditionalDeliveryNotes
FROM DeliveryCoverageAreas A
INNER JOIN DeliveryCoverageBarangays B
    ON A.DeliveryAreaID = B.DeliveryAreaID
WHERE
    A.IsActive = 1
    AND B.IsActive = 1;
GO

-- Displays product delivery restrictions for administrators
CREATE VIEW vw_ProductDeliveryAreaRestrictions
AS
SELECT
    R.ProductDeliveryAreaRestrictionID,
    R.ProductID,
    P.ProductName,
    R.DeliveryAreaID,
    A.AreaName,
    A.Municipality,
    A.Province,
    R.IsAllowed,
    R.RestrictionReason
FROM ProductDeliveryAreaRestrictions R
INNER JOIN Products P
    ON R.ProductID = P.ProductID
INNER JOIN DeliveryCoverageAreas A
    ON R.DeliveryAreaID = A.DeliveryAreaID;
GO

-- Product Feedback and Customer Report System
-- Stores customer reports about products and marketplace listings
CREATE TABLE ProductCustomerReports (
    ProductReportID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CustomerID INT NOT NULL,
    ProductID BIGINT NOT NULL,

    ReportCategory NVARCHAR(40) NOT NULL,

    ReportTitle NVARCHAR(200) NOT NULL,
    ReportDescription NVARCHAR(2000) NOT NULL,

    ReportStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_ProductCustomerReports_Status DEFAULT 'Pending',

    AdminResponse NVARCHAR(2000) NULL,

    ReviewedBy INT NULL,
    ReviewedDate DATETIME2 NULL,

    DateReported DATETIME2 NOT NULL
        CONSTRAINT DF_ProductCustomerReports_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductCustomerReports_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT FK_ProductCustomerReports_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductCustomerReports_Users
        FOREIGN KEY (ReviewedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_ProductCustomerReports_Category
        CHECK (ReportCategory IN (
            'IncorrectInformation',
            'IncorrectPrice',
            'UnavailableProduct',
            'DamagedPackaging',
            'QualityConcern',
            'ExpiredProduct',
            'MisleadingImage',
            'Other'
        )),

    CONSTRAINT CK_ProductCustomerReports_Status
        CHECK (ReportStatus IN (
            'Pending',
            'UnderReview',
            'Resolved',
            'Rejected'
        ))
);
GO

-- Stores image evidence attached to customer product reports
CREATE TABLE ProductCustomerReportAttachments (
    ReportAttachmentID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductReportID BIGINT NOT NULL,

    FilePath NVARCHAR(500) NOT NULL,
    OriginalFileName NVARCHAR(255) NULL,
    FileType NVARCHAR(100) NULL,
    FileSizeBytes BIGINT NULL,

    DateUploaded DATETIME2 NOT NULL
        CONSTRAINT DF_ProductCustomerReportAttachments_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductCustomerReportAttachments_Reports
        FOREIGN KEY (ProductReportID)
        REFERENCES ProductCustomerReports(ProductReportID),

    CONSTRAINT CK_ProductCustomerReportAttachments_FileSize
        CHECK (FileSizeBytes IS NULL OR FileSizeBytes >= 0)
);
GO

-- Stores the history of administrator actions on product reports
CREATE TABLE ProductCustomerReportHistory (
    ReportHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductReportID BIGINT NOT NULL,

    PreviousStatus NVARCHAR(20) NULL,
    NewStatus NVARCHAR(20) NOT NULL,

    ActionRemarks NVARCHAR(1000) NULL,

    ChangedBy INT NULL,

    DateChanged DATETIME2 NOT NULL
        CONSTRAINT DF_ProductCustomerReportHistory_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductCustomerReportHistory_Reports
        FOREIGN KEY (ProductReportID)
        REFERENCES ProductCustomerReports(ProductReportID),

    CONSTRAINT FK_ProductCustomerReportHistory_Users
        FOREIGN KEY (ChangedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_ProductCustomerReportHistory_Status
        CHECK (NewStatus IN (
            'Pending',
            'UnderReview',
            'Resolved',
            'Rejected'
        ))
);
GO

-- Helps administrators retrieve pending and recently submitted reports
CREATE INDEX IX_ProductCustomerReports_StatusDate
ON ProductCustomerReports(ReportStatus, DateReported DESC);
GO

-- Helps retrieve reports submitted for a particular product
CREATE INDEX IX_ProductCustomerReports_Product
ON ProductCustomerReports(ProductID, DateReported DESC);
GO

-- Displays customer product reports with product and reviewer information
CREATE VIEW vw_AdminProductCustomerReports
AS
SELECT
    R.ProductReportID,
    R.CustomerID,
    R.ProductID,
    P.ProductName,
    R.ReportCategory,
    R.ReportTitle,
    R.ReportDescription,
    R.ReportStatus,
    R.AdminResponse,
    R.DateReported,
    R.ReviewedDate,
    U.Username AS ReviewedByUsername
FROM ProductCustomerReports R
INNER JOIN Products P
    ON R.ProductID = P.ProductID
LEFT JOIN Users U
    ON R.ReviewedBy = U.UserID;
GO

-- Displays customer reports and their uploaded evidence
CREATE VIEW vw_ProductCustomerReportAttachments
AS
SELECT
    A.ReportAttachmentID,
    A.ProductReportID,
    R.ProductID,
    P.ProductName,
    A.FilePath,
    A.OriginalFileName,
    A.FileType,
    A.FileSizeBytes,
    A.DateUploaded
FROM ProductCustomerReportAttachments A
INNER JOIN ProductCustomerReports R
    ON A.ProductReportID = R.ProductReportID
INNER JOIN Products P
    ON R.ProductID = P.ProductID;
GO

-- Product Recall and Safety Alert System
-- Stores product and batch recall cases
CREATE TABLE ProductRecallCases (
    RecallID BIGINT IDENTITY(1,1) PRIMARY KEY,

    RecallNumber NVARCHAR(40) NOT NULL,

    RecallTitle NVARCHAR(200) NOT NULL,
    RecallReason NVARCHAR(2000) NOT NULL,

    RecallSeverity NVARCHAR(20) NOT NULL,

    RecallStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_ProductRecallCases_Status DEFAULT 'Draft',

    RecallStartDate DATETIME2 NULL,
    RecallEndDate DATETIME2 NULL,

    IsCustomerVisible BIT NOT NULL
        CONSTRAINT DF_ProductRecallCases_Visible DEFAULT 0,

    CustomerSafetyInstructions NVARCHAR(2000) NULL,
    InternalNotes NVARCHAR(2000) NULL,

    CreatedBy INT NULL,
    ApprovedBy INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_ProductRecallCases_Created DEFAULT SYSDATETIME(),

    DateApproved DATETIME2 NULL,

    CONSTRAINT UQ_ProductRecallCases_Number
        UNIQUE (RecallNumber),

    CONSTRAINT FK_ProductRecallCases_CreatedBy
        FOREIGN KEY (CreatedBy) REFERENCES Users(UserID),

    CONSTRAINT FK_ProductRecallCases_ApprovedBy
        FOREIGN KEY (ApprovedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_ProductRecallCases_Severity
        CHECK (RecallSeverity IN (
            'Low',
            'Moderate',
            'High',
            'Critical'
        )),

    CONSTRAINT CK_ProductRecallCases_Status
        CHECK (RecallStatus IN (
            'Draft',
            'UnderReview',
            'Approved',
            'Active',
            'Completed',
            'Cancelled'
        )),

    CONSTRAINT CK_ProductRecallCases_Dates
        CHECK (
            RecallEndDate IS NULL
            OR RecallStartDate IS NULL
            OR RecallEndDate >= RecallStartDate
        )
);
GO

-- Connects recalled product batches to their recall cases
CREATE TABLE ProductRecallBatches (
    RecallBatchID BIGINT IDENTITY(1,1) PRIMARY KEY,

    RecallID BIGINT NOT NULL,
    ProductBatchID BIGINT NOT NULL,

    AffectedQuantity DECIMAL(12,3) NOT NULL,

    BatchRecallStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_ProductRecallBatches_Status DEFAULT 'Pending',

    ResolutionNotes NVARCHAR(1000) NULL,

    ResolvedBy INT NULL,
    ResolvedDate DATETIME2 NULL,

    CONSTRAINT FK_ProductRecallBatches_Recalls
        FOREIGN KEY (RecallID) REFERENCES ProductRecallCases(RecallID),

    CONSTRAINT FK_ProductRecallBatches_Batches
        FOREIGN KEY (ProductBatchID)
        REFERENCES ProductBatches(ProductBatchID),

    CONSTRAINT FK_ProductRecallBatches_Users
        FOREIGN KEY (ResolvedBy) REFERENCES Users(UserID),

    CONSTRAINT UQ_ProductRecallBatches
        UNIQUE (RecallID, ProductBatchID),

    CONSTRAINT CK_ProductRecallBatches_Quantity
        CHECK (AffectedQuantity > 0),

    CONSTRAINT CK_ProductRecallBatches_Status
        CHECK (BatchRecallStatus IN (
            'Pending',
            'Quarantined',
            'Returned',
            'Disposed',
            'Cleared'
        ))
);
GO

-- Records customers who were notified about a product recall
CREATE TABLE ProductRecallCustomerNotifications (
    RecallCustomerNotificationID BIGINT IDENTITY(1,1) PRIMARY KEY,

    RecallID BIGINT NOT NULL,
    CustomerID INT NOT NULL,

    NotificationID BIGINT NULL,

    NotificationStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_ProductRecallCustomerNotifications_Status DEFAULT 'Pending',

    DateNotified DATETIME2 NULL,

    CONSTRAINT FK_ProductRecallCustomerNotifications_Recalls
        FOREIGN KEY (RecallID) REFERENCES ProductRecallCases(RecallID),

    CONSTRAINT FK_ProductRecallCustomerNotifications_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT FK_ProductRecallCustomerNotifications_Notifications
        FOREIGN KEY (NotificationID) REFERENCES Notifications(NotificationID),

    CONSTRAINT UQ_ProductRecallCustomerNotifications
        UNIQUE (RecallID, CustomerID),

    CONSTRAINT CK_ProductRecallCustomerNotifications_Status
        CHECK (NotificationStatus IN (
            'Pending',
            'Sent',
            'Failed',
            'Acknowledged'
        ))
);
GO

-- Records customer acknowledgments and responses to recalls
CREATE TABLE ProductRecallCustomerResponses (
    RecallResponseID BIGINT IDENTITY(1,1) PRIMARY KEY,

    RecallID BIGINT NOT NULL,
    CustomerID INT NOT NULL,

    ResponseType NVARCHAR(30) NOT NULL,

    ResponseRemarks NVARCHAR(1000) NULL,

    ResponseDate DATETIME2 NOT NULL
        CONSTRAINT DF_ProductRecallCustomerResponses_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ProductRecallCustomerResponses_Recalls
        FOREIGN KEY (RecallID) REFERENCES ProductRecallCases(RecallID),

    CONSTRAINT FK_ProductRecallCustomerResponses_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

    CONSTRAINT CK_ProductRecallCustomerResponses_Type
        CHECK (ResponseType IN (
            'Acknowledged',
            'ReturnedProduct',
            'RequestedRefund',
            'UnableToLocateProduct',
            'Other'
        ))
);
GO

-- Helps administrators retrieve active and serious recall cases
CREATE INDEX IX_ProductRecallCases_StatusSeverity
ON ProductRecallCases(RecallStatus, RecallSeverity, DateCreated DESC);
GO

-- Helps retrieve recall cases involving a particular batch
CREATE INDEX IX_ProductRecallBatches_Batch
ON ProductRecallBatches(ProductBatchID, BatchRecallStatus);
GO

-- Displays recall cases and their affected products and batches
CREATE VIEW vw_ProductRecallDetails
AS
SELECT
    R.RecallID,
    R.RecallNumber,
    R.RecallTitle,
    R.RecallReason,
    R.RecallSeverity,
    R.RecallStatus,
    R.RecallStartDate,
    R.IsCustomerVisible,
    R.CustomerSafetyInstructions,

    RB.RecallBatchID,
    RB.ProductBatchID,
    B.ProductBatchCode,

    B.ProductID,
    P.ProductName,

    RB.AffectedQuantity,
    U.UnitName,

    RB.BatchRecallStatus,
    RB.ResolutionNotes
FROM ProductRecallCases R
INNER JOIN ProductRecallBatches RB
    ON R.RecallID = RB.RecallID
INNER JOIN ProductBatches B
    ON RB.ProductBatchID = B.ProductBatchID
INNER JOIN Products P
    ON B.ProductID = P.ProductID
INNER JOIN ProductUnits U
    ON B.UnitID = U.UnitID;
GO

-- Displays customer-visible active product recalls
CREATE VIEW vw_CustomerActiveProductRecalls
AS
SELECT
    R.RecallID,
    R.RecallNumber,
    R.RecallTitle,
    R.RecallReason,
    R.RecallSeverity,
    R.RecallStartDate,
    R.CustomerSafetyInstructions,

    B.ProductBatchCode,
    P.ProductName
FROM ProductRecallCases R
INNER JOIN ProductRecallBatches RB
    ON R.RecallID = RB.RecallID
INNER JOIN ProductBatches B
    ON RB.ProductBatchID = B.ProductBatchID
INNER JOIN Products P
    ON B.ProductID = P.ProductID
WHERE
    R.RecallStatus = 'Active'
    AND R.IsCustomerVisible = 1
    AND RB.BatchRecallStatus <> 'Cleared';
GO

-- System Configuration and Business Rules Management System
-- Stores configurable business settings and application rules
CREATE TABLE SystemSettings (
    SettingID INT IDENTITY(1,1) PRIMARY KEY,

    SettingKey NVARCHAR(100) NOT NULL,
    SettingValue NVARCHAR(500) NOT NULL,

    SettingDataType NVARCHAR(20) NOT NULL,

    SettingDescription NVARCHAR(1000) NULL,

    SettingGroup NVARCHAR(100) NOT NULL,

    IsEditable BIT NOT NULL
        CONSTRAINT DF_SystemSettings_Editable DEFAULT 1,

    DateUpdated DATETIME2 NOT NULL
        CONSTRAINT DF_SystemSettings_Updated DEFAULT SYSDATETIME(),

    UpdatedBy INT NULL,

    CONSTRAINT UQ_SystemSettings_Key
        UNIQUE (SettingKey),

    CONSTRAINT FK_SystemSettings_Users
        FOREIGN KEY (UpdatedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_SystemSettings_DataType
        CHECK (SettingDataType IN (
            'Text',
            'Integer',
            'Decimal',
            'Boolean',
            'Date'
        ))
);
GO

-- Stores the history of changes made to business settings
CREATE TABLE SystemSettingHistory (
    SettingHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    SettingID INT NOT NULL,

    PreviousValue NVARCHAR(500) NULL,
    NewValue NVARCHAR(500) NOT NULL,

    ChangeReason NVARCHAR(1000) NULL,

    ChangedBy INT NULL,

    DateChanged DATETIME2 NOT NULL
        CONSTRAINT DF_SystemSettingHistory_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_SystemSettingHistory_Settings
        FOREIGN KEY (SettingID) REFERENCES SystemSettings(SettingID),

    CONSTRAINT FK_SystemSettingHistory_Users
        FOREIGN KEY (ChangedBy) REFERENCES Users(UserID)
);
GO

-- Inserts initial configurable business settings
INSERT INTO SystemSettings (
    SettingKey,
    SettingValue,
    SettingDataType,
    SettingDescription,
    SettingGroup
)
VALUES
(
    'DEFAULT_EGG_TRAY_CAPACITY',
    '30',
    'Integer',
    'Default number of eggs per tray. Individual products may use different package capacities.',
    'Product'
),
(
    'DEFAULT_RESTOCK_ESTIMATE_DAYS',
    '15',
    'Integer',
    'Default estimated number of days before a product may be restocked.',
    'Inventory'
),
(
    'BULK_ORDER_DOWNPAYMENT_PERCENTAGE',
    '50',
    'Decimal',
    'Downpayment percentage for qualifying bulk orders only.',
    'Payment'
),
(
    'BULK_ORDER_MINIMUM_AMOUNT',
    '0',
    'Decimal',
    'Minimum order amount required to qualify for bulk-order downpayment rules. Zero means not yet configured.',
    'Payment'
),
(
    'BULK_ORDER_MINIMUM_QUANTITY',
    '0',
    'Decimal',
    'Minimum qualifying bulk-order quantity. Zero means not yet configured.',
    'Payment'
),
(
    'ALLOW_REGULAR_ORDERS',
    '1',
    'Boolean',
    'Controls whether customers can place regular orders.',
    'Orders'
),
(
    'ALLOW_PREORDERS',
    '1',
    'Boolean',
    'Controls whether customers can place pre-orders.',
    'Orders'
),
(
    'ALLOW_CUSTOMER_REVIEWS',
    '1',
    'Boolean',
    'Controls whether customers can submit product reviews.',
    'Marketplace'
),
(
    'ALLOW_CUSTOMER_QUESTIONS',
    '1',
    'Boolean',
    'Controls whether customers can ask product-related questions.',
    'Marketplace'
);
GO

-- Helps retrieve configuration settings by group
CREATE INDEX IX_SystemSettings_Group
ON SystemSettings(SettingGroup, SettingKey);
GO

-- Displays business settings and the administrator who last updated them
CREATE VIEW vw_SystemSettings
AS
SELECT
    S.SettingID,
    S.SettingKey,
    S.SettingValue,
    S.SettingDataType,
    S.SettingDescription,
    S.SettingGroup,
    S.IsEditable,
    S.DateUpdated,
    U.Username AS UpdatedByUsername
FROM SystemSettings S
LEFT JOIN Users U
    ON S.UpdatedBy = U.UserID;
GO

-- Displays the history of business setting changes
CREATE VIEW vw_SystemSettingHistory
AS
SELECT
    H.SettingHistoryID,
    S.SettingKey,
    H.PreviousValue,
    H.NewValue,
    H.ChangeReason,
    U.Username AS ChangedByUsername,
    H.DateChanged
FROM SystemSettingHistory H
INNER JOIN SystemSettings S
    ON H.SettingID = S.SettingID
LEFT JOIN Users U
    ON H.ChangedBy = U.UserID;
GO

-- Application Security and Login Session Management System
-- Stores active and historical application login sessions
CREATE TABLE UserLoginSessions (
    SessionID BIGINT IDENTITY(1,1) PRIMARY KEY,

    UserID INT NOT NULL,

    SessionTokenHash NVARCHAR(500) NOT NULL,

    DeviceName NVARCHAR(200) NULL,
    DeviceType NVARCHAR(50) NULL,
    BrowserName NVARCHAR(100) NULL,
    OperatingSystem NVARCHAR(100) NULL,

    IPAddress NVARCHAR(45) NULL,

    LoginDate DATETIME2 NOT NULL
        CONSTRAINT DF_UserLoginSessions_LoginDate DEFAULT SYSDATETIME(),

    LastActivityDate DATETIME2 NOT NULL
        CONSTRAINT DF_UserLoginSessions_Activity DEFAULT SYSDATETIME(),

    ExpirationDate DATETIME2 NOT NULL,

    LogoutDate DATETIME2 NULL,

    SessionStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_UserLoginSessions_Status DEFAULT 'Active',

    CONSTRAINT FK_UserLoginSessions_Users
        FOREIGN KEY (UserID) REFERENCES Users(UserID),

    CONSTRAINT UQ_UserLoginSessions_TokenHash
        UNIQUE (SessionTokenHash),

    CONSTRAINT CK_UserLoginSessions_Status
        CHECK (SessionStatus IN (
            'Active',
            'Expired',
            'LoggedOut',
            'Revoked'
        )),

    CONSTRAINT CK_UserLoginSessions_Dates
        CHECK (
            ExpirationDate > LoginDate
            AND LastActivityDate >= LoginDate
            AND (
                LogoutDate IS NULL
                OR LogoutDate >= LoginDate
            )
        )
);
GO

-- Records failed and successful authentication attempts
CREATE TABLE UserLoginAttempts (
    LoginAttemptID BIGINT IDENTITY(1,1) PRIMARY KEY,

    UserID INT NULL,

    LoginIdentifier NVARCHAR(255) NOT NULL,

    AttemptStatus NVARCHAR(20) NOT NULL,

    FailureReason NVARCHAR(500) NULL,

    IPAddress NVARCHAR(45) NULL,
    DeviceInformation NVARCHAR(500) NULL,

    AttemptDate DATETIME2 NOT NULL
        CONSTRAINT DF_UserLoginAttempts_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_UserLoginAttempts_Users
        FOREIGN KEY (UserID) REFERENCES Users(UserID),

    CONSTRAINT CK_UserLoginAttempts_Status
        CHECK (AttemptStatus IN (
            'Successful',
            'Failed',
            'Blocked'
        ))
);
GO

-- Stores account lockout information after repeated failed login attempts
CREATE TABLE UserAccountSecurity (
    UserID INT PRIMARY KEY,

    FailedLoginCount INT NOT NULL
        CONSTRAINT DF_UserAccountSecurity_FailedCount DEFAULT 0,

    LastFailedLoginDate DATETIME2 NULL,

    LockedUntil DATETIME2 NULL,

    IsManuallyLocked BIT NOT NULL
        CONSTRAINT DF_UserAccountSecurity_ManualLock DEFAULT 0,

    LastSuccessfulLoginDate DATETIME2 NULL,

    DateUpdated DATETIME2 NOT NULL
        CONSTRAINT DF_UserAccountSecurity_Updated DEFAULT SYSDATETIME(),

    CONSTRAINT FK_UserAccountSecurity_Users
        FOREIGN KEY (UserID) REFERENCES Users(UserID),

    CONSTRAINT CK_UserAccountSecurity_FailedCount
        CHECK (FailedLoginCount >= 0)
);
GO

-- Helps administrators review recent login activity
CREATE INDEX IX_UserLoginAttempts_IdentifierDate
ON UserLoginAttempts(LoginIdentifier, AttemptDate DESC);
GO

-- Helps retrieve active sessions for a particular user
CREATE INDEX IX_UserLoginSessions_UserStatus
ON UserLoginSessions(UserID, SessionStatus, ExpirationDate);
GO

-- Displays recent account login attempts
CREATE VIEW vw_UserLoginActivity
AS
SELECT
    A.LoginAttemptID,
    A.UserID,
    U.Username,
    A.LoginIdentifier,
    A.AttemptStatus,
    A.FailureReason,
    A.IPAddress,
    A.DeviceInformation,
    A.AttemptDate
FROM UserLoginAttempts A
LEFT JOIN Users U
    ON A.UserID = U.UserID;
GO

-- Displays active and potentially expired user sessions
CREATE VIEW vw_UserActiveSessions
AS
SELECT
    S.SessionID,
    S.UserID,
    U.Username,
    S.DeviceName,
    S.DeviceType,
    S.BrowserName,
    S.OperatingSystem,
    S.IPAddress,
    S.LoginDate,
    S.LastActivityDate,
    S.ExpirationDate,
    S.SessionStatus
FROM UserLoginSessions S
INNER JOIN Users U
    ON S.UserID = U.UserID
WHERE S.SessionStatus = 'Active';
GO

-- Displays account lockout and security information
CREATE VIEW vw_UserAccountSecurity
AS
SELECT
    S.UserID,
    U.Username,
    S.FailedLoginCount,
    S.LastFailedLoginDate,
    S.LockedUntil,
    S.IsManuallyLocked,
    S.LastSuccessfulLoginDate,
    CASE
        WHEN S.IsManuallyLocked = 1 THEN 'Manually Locked'
        WHEN S.LockedUntil > SYSDATETIME() THEN 'Temporarily Locked'
        ELSE 'Not Locked'
    END AS AccountSecurityStatus
FROM UserAccountSecurity S
INNER JOIN Users U
    ON S.UserID = U.UserID;
GO

-- Data Import and Export Management System
-- Stores records of administrator data import and export operations
CREATE TABLE DataTransferJobs (
    DataTransferJobID BIGINT IDENTITY(1,1) PRIMARY KEY,

    JobType NVARCHAR(20) NOT NULL,

    ModuleName NVARCHAR(100) NOT NULL,

    FileName NVARCHAR(255) NULL,
    FileFormat NVARCHAR(20) NULL,
    FilePath NVARCHAR(500) NULL,

    JobStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_DataTransferJobs_Status DEFAULT 'Pending',

    TotalRecords INT NOT NULL
        CONSTRAINT DF_DataTransferJobs_Total DEFAULT 0,

    SuccessfulRecords INT NOT NULL
        CONSTRAINT DF_DataTransferJobs_Success DEFAULT 0,

    FailedRecords INT NOT NULL
        CONSTRAINT DF_DataTransferJobs_Failed DEFAULT 0,

    ErrorSummary NVARCHAR(2000) NULL,

    StartedAt DATETIME2 NULL,
    CompletedAt DATETIME2 NULL,

    RequestedBy INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_DataTransferJobs_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_DataTransferJobs_Users
        FOREIGN KEY (RequestedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_DataTransferJobs_Type
        CHECK (JobType IN ('Import', 'Export')),

    CONSTRAINT CK_DataTransferJobs_Format
        CHECK (
            FileFormat IS NULL
            OR FileFormat IN ('CSV', 'XLSX', 'XLS', 'JSON', 'PDF', 'TXT')
        ),

    CONSTRAINT CK_DataTransferJobs_Status
        CHECK (JobStatus IN (
            'Pending',
            'Processing',
            'Completed',
            'CompletedWithErrors',
            'Failed',
            'Cancelled'
        )),

    CONSTRAINT CK_DataTransferJobs_RecordCounts
        CHECK (
            TotalRecords >= 0
            AND SuccessfulRecords >= 0
            AND FailedRecords >= 0
            AND SuccessfulRecords + FailedRecords <= TotalRecords
        ),

    CONSTRAINT CK_DataTransferJobs_Dates
        CHECK (
            CompletedAt IS NULL
            OR StartedAt IS NULL
            OR CompletedAt >= StartedAt
        )
);
GO

-- Stores individual errors encountered during data imports
CREATE TABLE DataTransferErrors (
    DataTransferErrorID BIGINT IDENTITY(1,1) PRIMARY KEY,

    DataTransferJobID BIGINT NOT NULL,

    RowNumber INT NULL,

    FieldName NVARCHAR(150) NULL,

    InvalidValue NVARCHAR(1000) NULL,

    ErrorMessage NVARCHAR(2000) NOT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_DataTransferErrors_Date DEFAULT SYSDATETIME(),

    CONSTRAINT FK_DataTransferErrors_Jobs
        FOREIGN KEY (DataTransferJobID)
        REFERENCES DataTransferJobs(DataTransferJobID),

    CONSTRAINT CK_DataTransferErrors_Row
        CHECK (RowNumber IS NULL OR RowNumber > 0)
);
GO

-- Stores reusable import and export templates
CREATE TABLE DataTransferTemplates (
    DataTransferTemplateID INT IDENTITY(1,1) PRIMARY KEY,

    TemplateName NVARCHAR(150) NOT NULL,

    ModuleName NVARCHAR(100) NOT NULL,

    TemplateType NVARCHAR(20) NOT NULL,

    FileFormat NVARCHAR(20) NOT NULL,

    TemplateDescription NVARCHAR(1000) NULL,

    ColumnConfiguration NVARCHAR(MAX) NULL,

    IsActive BIT NOT NULL
        CONSTRAINT DF_DataTransferTemplates_Active DEFAULT 1,

    CreatedBy INT NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_DataTransferTemplates_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_DataTransferTemplates_Users
        FOREIGN KEY (CreatedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_DataTransferTemplates_Type
        CHECK (TemplateType IN ('Import', 'Export')),

    CONSTRAINT CK_DataTransferTemplates_Format
        CHECK (FileFormat IN ('CSV', 'XLSX', 'JSON')),

    CONSTRAINT UQ_DataTransferTemplates_Name
        UNIQUE (TemplateName, ModuleName, TemplateType)
);
GO

-- Helps administrators retrieve recent import and export jobs
CREATE INDEX IX_DataTransferJobs_TypeStatusDate
ON DataTransferJobs(JobType, JobStatus, DateCreated DESC);
GO

-- Helps retrieve errors belonging to a specific import job
CREATE INDEX IX_DataTransferErrors_JobRow
ON DataTransferErrors(DataTransferJobID, RowNumber);
GO

-- Displays data transfer job summaries
CREATE VIEW vw_AdminDataTransferHistory
AS
SELECT
    J.DataTransferJobID,
    J.JobType,
    J.ModuleName,
    J.FileName,
    J.FileFormat,
    J.JobStatus,
    J.TotalRecords,
    J.SuccessfulRecords,
    J.FailedRecords,
    J.ErrorSummary,
    J.StartedAt,
    J.CompletedAt,
    U.Username AS RequestedByUsername,
    J.DateCreated
FROM DataTransferJobs J
LEFT JOIN Users U
    ON J.RequestedBy = U.UserID;
GO

-- Displays import errors with their corresponding job information
CREATE VIEW vw_AdminDataTransferErrors
AS
SELECT
    E.DataTransferErrorID,
    E.DataTransferJobID,
    J.ModuleName,
    J.FileName,
    E.RowNumber,
    E.FieldName,
    E.InvalidValue,
    E.ErrorMessage,
    E.DateCreated
FROM DataTransferErrors E
INNER JOIN DataTransferJobs J
    ON E.DataTransferJobID = J.DataTransferJobID;
GO

-- Displays available data import and export templates
CREATE VIEW vw_ActiveDataTransferTemplates
AS
SELECT
    DataTransferTemplateID,
    TemplateName,
    ModuleName,
    TemplateType,
    FileFormat,
    TemplateDescription,
    ColumnConfiguration
FROM DataTransferTemplates
WHERE IsActive = 1;
GO

-- Database Backup and Maintenance Monitoring System
-- Stores database backup operation history
CREATE TABLE DatabaseBackupHistory (
    BackupID BIGINT IDENTITY(1,1) PRIMARY KEY,

    BackupName NVARCHAR(200) NOT NULL,

    BackupType NVARCHAR(20) NOT NULL,

    BackupFilePath NVARCHAR(1000) NULL,

    BackupStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_DatabaseBackupHistory_Status DEFAULT 'Pending',

    BackupSizeMB DECIMAL(18,2) NULL,

    StartedAt DATETIME2 NULL,
    CompletedAt DATETIME2 NULL,

    PerformedBy INT NULL,

    BackupRemarks NVARCHAR(1000) NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_DatabaseBackupHistory_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_DatabaseBackupHistory_Users
        FOREIGN KEY (PerformedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_DatabaseBackupHistory_Type
        CHECK (BackupType IN (
            'Full',
            'Differential',
            'TransactionLog'
        )),

    CONSTRAINT CK_DatabaseBackupHistory_Status
        CHECK (BackupStatus IN (
            'Pending',
            'Running',
            'Completed',
            'Failed',
            'Cancelled'
        )),

    CONSTRAINT CK_DatabaseBackupHistory_Size
        CHECK (BackupSizeMB IS NULL OR BackupSizeMB >= 0),

    CONSTRAINT CK_DatabaseBackupHistory_Dates
        CHECK (
            CompletedAt IS NULL
            OR StartedAt IS NULL
            OR CompletedAt >= StartedAt
        )
);
GO

-- Stores database restore operation history
CREATE TABLE DatabaseRestoreHistory (
    RestoreID BIGINT IDENTITY(1,1) PRIMARY KEY,

    BackupID BIGINT NULL,

    RestoreName NVARCHAR(200) NOT NULL,

    RestoreStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_DatabaseRestoreHistory_Status DEFAULT 'Pending',

    RestoreStartedAt DATETIME2 NULL,
    RestoreCompletedAt DATETIME2 NULL,

    PerformedBy INT NULL,

    RestoreRemarks NVARCHAR(1000) NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_DatabaseRestoreHistory_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_DatabaseRestoreHistory_Backups
        FOREIGN KEY (BackupID)
        REFERENCES DatabaseBackupHistory(BackupID),

    CONSTRAINT FK_DatabaseRestoreHistory_Users
        FOREIGN KEY (PerformedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_DatabaseRestoreHistory_Status
        CHECK (RestoreStatus IN (
            'Pending',
            'Running',
            'Completed',
            'Failed',
            'Cancelled'
        )),

    CONSTRAINT CK_DatabaseRestoreHistory_Dates
        CHECK (
            RestoreCompletedAt IS NULL
            OR RestoreStartedAt IS NULL
            OR RestoreCompletedAt >= RestoreStartedAt
        )
);
GO

-- Stores database maintenance activity records
CREATE TABLE DatabaseMaintenanceLogs (
    MaintenanceID BIGINT IDENTITY(1,1) PRIMARY KEY,

    MaintenanceType NVARCHAR(50) NOT NULL,

    MaintenanceDescription NVARCHAR(1000) NULL,

    MaintenanceStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_DatabaseMaintenanceLogs_Status DEFAULT 'Pending',

    StartedAt DATETIME2 NULL,
    CompletedAt DATETIME2 NULL,

    PerformedBy INT NULL,

    MaintenanceResult NVARCHAR(2000) NULL,

    DateCreated DATETIME2 NOT NULL
        CONSTRAINT DF_DatabaseMaintenanceLogs_Created DEFAULT SYSDATETIME(),

    CONSTRAINT FK_DatabaseMaintenanceLogs_Users
        FOREIGN KEY (PerformedBy) REFERENCES Users(UserID),

    CONSTRAINT CK_DatabaseMaintenanceLogs_Status
        CHECK (MaintenanceStatus IN (
            'Pending',
            'Running',
            'Completed',
            'Failed',
            'Cancelled'
        )),

    CONSTRAINT CK_DatabaseMaintenanceLogs_Dates
        CHECK (
            CompletedAt IS NULL
            OR StartedAt IS NULL
            OR CompletedAt >= StartedAt
        )
);
GO

-- Helps administrators retrieve recent backup operations
CREATE INDEX IX_DatabaseBackupHistory_StatusDate
ON DatabaseBackupHistory(BackupStatus, DateCreated DESC);
GO

-- Helps administrators retrieve recent restore operations
CREATE INDEX IX_DatabaseRestoreHistory_StatusDate
ON DatabaseRestoreHistory(RestoreStatus, DateCreated DESC);
GO

-- Helps administrators retrieve recent maintenance operations
CREATE INDEX IX_DatabaseMaintenanceLogs_StatusDate
ON DatabaseMaintenanceLogs(MaintenanceStatus, DateCreated DESC);
GO

-- Displays database backup history
CREATE VIEW vw_AdminDatabaseBackupHistory
AS
SELECT
    B.BackupID,
    B.BackupName,
    B.BackupType,
    B.BackupFilePath,
    B.BackupStatus,
    B.BackupSizeMB,
    B.StartedAt,
    B.CompletedAt,
    U.Username AS PerformedByUsername,
    B.BackupRemarks,
    B.DateCreated
FROM DatabaseBackupHistory B
LEFT JOIN Users U
    ON B.PerformedBy = U.UserID;
GO

-- Displays database restore history
CREATE VIEW vw_AdminDatabaseRestoreHistory
AS
SELECT
    R.RestoreID,
    R.BackupID,
    B.BackupName,
    R.RestoreName,
    R.RestoreStatus,
    R.RestoreStartedAt,
    R.RestoreCompletedAt,
    U.Username AS PerformedByUsername,
    R.RestoreRemarks,
    R.DateCreated
FROM DatabaseRestoreHistory R
LEFT JOIN DatabaseBackupHistory B
    ON R.BackupID = B.BackupID
LEFT JOIN Users U
    ON R.PerformedBy = U.UserID;
GO

-- Displays database maintenance history
CREATE VIEW vw_AdminDatabaseMaintenanceHistory
AS
SELECT
    M.MaintenanceID,
    M.MaintenanceType,
    M.MaintenanceDescription,
    M.MaintenanceStatus,
    M.StartedAt,
    M.CompletedAt,
    U.Username AS PerformedByUsername,
    M.MaintenanceResult,
    M.DateCreated
FROM DatabaseMaintenanceLogs M
LEFT JOIN Users U
    ON M.PerformedBy = U.UserID;
GO

-- Regular Orders
-- Stores regular customer orders placed through the marketplace
CREATE TABLE Orders
(
    OrderID BIGINT IDENTITY(1,1) PRIMARY KEY,

    OrderNumber NVARCHAR(40) NOT NULL UNIQUE,

    CustomerID INT NOT NULL,

    OrderDate DATETIME2 NOT NULL
        CONSTRAINT DF_Orders_OrderDate DEFAULT SYSDATETIME(),

    FulfillmentMethod NVARCHAR(20) NOT NULL,

    DeliveryAddressID INT NULL,

    StockFulfillmentPreference NVARCHAR(30) NOT NULL
        CONSTRAINT DF_Orders_StockPreference DEFAULT 'PartialDelivery',

    OrderStatus NVARCHAR(30) NOT NULL
        CONSTRAINT DF_Orders_Status DEFAULT 'PendingPayment',

    Subtotal DECIMAL(18,2) NOT NULL DEFAULT 0,

    DiscountAmount DECIMAL(18,2) NOT NULL DEFAULT 0,

    DeliveryFee DECIMAL(18,2) NOT NULL DEFAULT 0,

    TotalAmount AS
    (
        Subtotal - DiscountAmount + DeliveryFee
    ) PERSISTED,

    CustomerNotes NVARCHAR(1000) NULL,

    InternalNotes NVARCHAR(1000) NULL,

    CreatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_Orders_CreatedAt DEFAULT SYSDATETIME(),

    UpdatedAt DATETIME2 NULL,

    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT FK_Orders_DeliveryAddress
        FOREIGN KEY (DeliveryAddressID)
        REFERENCES CustomerAddresses(AddressID),

    CONSTRAINT CK_Orders_FulfillmentMethod
        CHECK (FulfillmentMethod IN ('Delivery', 'Pickup')),

    CONSTRAINT CK_Orders_StockPreference
        CHECK (StockFulfillmentPreference IN
        (
            'PartialDelivery',
            'FullDeliveryLater'
        )),

    CONSTRAINT CK_Orders_Status
        CHECK (OrderStatus IN
        (
            'PendingPayment',
            'Processing',
            'AwaitingStock',
            'PartiallyFulfilled',
            'Completed',
            'CancellationRequested',
            'Cancelled',
            'OnHold'
        )),

    CONSTRAINT CK_Orders_Amounts
        CHECK
        (
            Subtotal >= 0
            AND DiscountAmount >= 0
            AND DeliveryFee >= 0
            AND DiscountAmount <= Subtotal
        ),

    CONSTRAINT CK_Orders_DeliveryAddress
        CHECK
        (
            (FulfillmentMethod = 'Delivery'
                AND DeliveryAddressID IS NOT NULL)
            OR
            (FulfillmentMethod = 'Pickup'
                AND DeliveryAddressID IS NULL)
        )
);
GO

-- Stores the individual products and quantities included in regular orders
CREATE TABLE OrderItems
(
    OrderItemID BIGINT IDENTITY(1,1) PRIMARY KEY,

    OrderID BIGINT NOT NULL,

    ProductID BIGINT NOT NULL,

    UnitID INT NOT NULL,

    ProductCodeSnapshot NVARCHAR(40) NOT NULL,

    ProductNameSnapshot NVARCHAR(180) NOT NULL,

    UnitNameSnapshot NVARCHAR(50) NOT NULL,

    Quantity DECIMAL(18,3) NOT NULL,

    UnitPrice DECIMAL(18,2) NOT NULL,

    LineTotal AS
    (
        Quantity * UnitPrice
    ) PERSISTED,

    -- Stores the inventory conversion factor used when the order was placed
    ConversionFactorSnapshot DECIMAL(18,6) NOT NULL DEFAULT 1,

    -- Converts the ordered quantity into the product's inventory unit
    InventoryQuantity AS
    (
        CONVERT(DECIMAL(18,3),
            Quantity * ConversionFactorSnapshot)
    ) PERSISTED,

    FulfilledQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,

    CancelledQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,

    PendingQuantity AS
    (
        Quantity - FulfilledQuantity - CancelledQuantity
    ) PERSISTED,

    ItemNotes NVARCHAR(500) NULL,

    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT FK_OrderItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_OrderItems_Units
        FOREIGN KEY (UnitID)
        REFERENCES ProductUnits(UnitID),

    CONSTRAINT CK_OrderItems_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT CK_OrderItems_UnitPrice
        CHECK (UnitPrice >= 0),

    CONSTRAINT CK_OrderItems_Conversion
        CHECK (ConversionFactorSnapshot > 0),

    CONSTRAINT CK_OrderItems_Fulfilled
        CHECK (FulfilledQuantity >= 0),

    CONSTRAINT CK_OrderItems_Cancelled
        CHECK (CancelledQuantity >= 0),

    CONSTRAINT CK_OrderItems_QuantityLimits
        CHECK
        (
            FulfilledQuantity + CancelledQuantity <= Quantity
        )
);
GO

-- Helps administrators retrieve customer orders by status and date
CREATE INDEX IX_Orders_CustomerStatusDate
ON Orders(CustomerID, OrderStatus, OrderDate DESC);
GO

-- Helps retrieve orders for the administrator dashboard
CREATE INDEX IX_Orders_StatusDate
ON Orders(OrderStatus, OrderDate DESC);
GO

-- Helps retrieve the products belonging to a particular order
CREATE INDEX IX_OrderItems_Order
ON OrderItems(OrderID);
GO

-- Helps retrieve order history for individual products
CREATE INDEX IX_OrderItems_Product
ON OrderItems(ProductID, OrderID);
GO

-- Displays regular orders with customer information
CREATE VIEW vw_RegularOrderDetails
AS
SELECT
    O.OrderID,
    O.OrderNumber,
    O.CustomerID,
    C.FullName AS CustomerName,
    C.ContactNumber,
    C.Email,

    O.OrderDate,
    O.FulfillmentMethod,
    O.DeliveryAddressID,
    O.StockFulfillmentPreference,
    O.OrderStatus,

    O.Subtotal,
    O.DiscountAmount,
    O.DeliveryFee,
    O.TotalAmount,

    O.CustomerNotes,
    O.CreatedAt,
    O.UpdatedAt

FROM Orders O
INNER JOIN Customers C
    ON O.CustomerID = C.CustomerID;
GO

-- Displays the individual products included in regular orders
CREATE VIEW vw_RegularOrderItems
AS
SELECT
    I.OrderItemID,
    I.OrderID,
    O.OrderNumber,

    I.ProductID,
    I.ProductCodeSnapshot,
    I.ProductNameSnapshot,

    I.Quantity,
    I.UnitID,
    I.UnitNameSnapshot,
    I.UnitPrice,
    I.LineTotal,

    I.ConversionFactorSnapshot,
    I.InventoryQuantity,

    I.FulfilledQuantity,
    I.CancelledQuantity,
    I.PendingQuantity,

    I.ItemNotes

FROM OrderItems I
INNER JOIN Orders O
    ON I.OrderID = O.OrderID;
GO

-- Pre-Orders and Pre-Order Items
-- Stores customer pre-orders for products scheduled for future fulfillment
CREATE TABLE PreOrders
(
    PreOrderID BIGINT IDENTITY(1,1) PRIMARY KEY,

    PreOrderNumber NVARCHAR(40) NOT NULL UNIQUE,

    CustomerID INT NOT NULL,

    PreOrderDate DATETIME2 NOT NULL
        CONSTRAINT DF_PreOrders_Date DEFAULT SYSDATETIME(),

    RequestedFulfillmentDate DATE NOT NULL,

    RequestedFulfillmentTime NVARCHAR(50) NULL,

    FulfillmentMethod NVARCHAR(20) NOT NULL,

    DeliveryAddressID INT NULL,

    PreOrderStatus NVARCHAR(30) NOT NULL
        CONSTRAINT DF_PreOrders_Status DEFAULT 'PendingPayment',

    Subtotal DECIMAL(18,2) NOT NULL DEFAULT 0,

    DiscountAmount DECIMAL(18,2) NOT NULL DEFAULT 0,

    DeliveryFee DECIMAL(18,2) NOT NULL DEFAULT 0,

    PreOrderTotal AS
    (
        Subtotal - DiscountAmount + DeliveryFee
    ) PERSISTED,

    CustomerNotes NVARCHAR(1000) NULL,

    InternalNotes NVARCHAR(1000) NULL,

    CreatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_PreOrders_Created DEFAULT SYSDATETIME(),

    UpdatedAt DATETIME2 NULL,

    CONSTRAINT FK_PreOrders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT FK_PreOrders_DeliveryAddress
        FOREIGN KEY (DeliveryAddressID)
        REFERENCES CustomerAddresses(AddressID),

    CONSTRAINT CK_PreOrders_FulfillmentMethod
        CHECK (FulfillmentMethod IN ('Delivery', 'Pickup')),

    CONSTRAINT CK_PreOrders_Status
        CHECK (PreOrderStatus IN
        (
            'PendingPayment',
            'Confirmed',
            'Preparing',
            'AwaitingStock',
            'ReadyForFulfillment',
            'PartiallyFulfilled',
            'Completed',
            'CancellationRequested',
            'Cancelled',
            'OnHold',
            'Expired'
        )),

    CONSTRAINT CK_PreOrders_Amounts
        CHECK
        (
            Subtotal >= 0
            AND DiscountAmount >= 0
            AND DeliveryFee >= 0
            AND DiscountAmount <= Subtotal
        ),

    CONSTRAINT CK_PreOrders_DeliveryAddress
        CHECK
        (
            (FulfillmentMethod = 'Delivery'
                AND DeliveryAddressID IS NOT NULL)
            OR
            (FulfillmentMethod = 'Pickup'
                AND DeliveryAddressID IS NULL)
        )
);
GO

-- Stores individual products and requested quantities in customer pre-orders
CREATE TABLE PreOrderItems
(
    PreOrderItemID BIGINT IDENTITY(1,1) PRIMARY KEY,

    PreOrderID BIGINT NOT NULL,

    ProductID BIGINT NOT NULL,

    UnitID INT NOT NULL,

    ProductCodeSnapshot NVARCHAR(40) NOT NULL,

    ProductNameSnapshot NVARCHAR(180) NOT NULL,

    UnitNameSnapshot NVARCHAR(50) NOT NULL,

    Quantity DECIMAL(18,3) NOT NULL,

    UnitPrice DECIMAL(18,2) NOT NULL,

    LineTotal AS
    (
        Quantity * UnitPrice
    ) PERSISTED,

    -- Preserves the unit conversion used when the pre-order was placed
    ConversionFactorSnapshot DECIMAL(18,6) NOT NULL DEFAULT 1,

    -- Converts the requested quantity into the product inventory unit
    InventoryQuantity AS
    (
        CONVERT(DECIMAL(18,3),
            Quantity * ConversionFactorSnapshot)
    ) PERSISTED,

    FulfilledQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,

    CancelledQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,

    PendingQuantity AS
    (
        Quantity - FulfilledQuantity - CancelledQuantity
    ) PERSISTED,

    ItemNotes NVARCHAR(500) NULL,

    CONSTRAINT FK_PreOrderItems_PreOrders
        FOREIGN KEY (PreOrderID)
        REFERENCES PreOrders(PreOrderID),

    CONSTRAINT FK_PreOrderItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_PreOrderItems_Units
        FOREIGN KEY (UnitID)
        REFERENCES ProductUnits(UnitID),

    CONSTRAINT CK_PreOrderItems_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT CK_PreOrderItems_UnitPrice
        CHECK (UnitPrice >= 0),

    CONSTRAINT CK_PreOrderItems_Conversion
        CHECK (ConversionFactorSnapshot > 0),

    CONSTRAINT CK_PreOrderItems_Fulfilled
        CHECK (FulfilledQuantity >= 0),

    CONSTRAINT CK_PreOrderItems_Cancelled
        CHECK (CancelledQuantity >= 0),

    CONSTRAINT CK_PreOrderItems_QuantityLimits
        CHECK
        (
            FulfilledQuantity + CancelledQuantity <= Quantity
        )
);
GO

-- Admin Dashboard and Business Reporting System
-- Summarizes total sales from completed regular orders
CREATE VIEW vw_RegularOrderSalesSummary
AS
SELECT
    COUNT(*) AS TotalCompletedOrders,
    SUM(O.TotalAmount) AS TotalSales
FROM Orders O
WHERE O.OrderStatus = 'Completed';
GO

-- Summarizes total sales from completed pre-orders
CREATE VIEW vw_PreOrderSalesSummary
AS
SELECT
    COUNT(*) AS TotalCompletedPreOrders,
    SUM(P.PreOrderTotal) AS TotalPreOrderSales
FROM PreOrders P
WHERE P.PreOrderStatus = 'Completed';
GO


-- Helps administrators retrieve customer pre-orders by status and date
CREATE INDEX IX_PreOrders_CustomerStatusDate
ON PreOrders(CustomerID, PreOrderStatus, PreOrderDate DESC);
GO

-- Helps administrators retrieve upcoming pre-orders
CREATE INDEX IX_PreOrders_FulfillmentDate
ON PreOrders(RequestedFulfillmentDate, PreOrderStatus);
GO

-- Helps retrieve all products belonging to a pre-order
CREATE INDEX IX_PreOrderItems_PreOrder
ON PreOrderItems(PreOrderID);
GO

-- Helps retrieve pre-order history for individual products
CREATE INDEX IX_PreOrderItems_Product
ON PreOrderItems(ProductID, PreOrderID);
GO

-- Displays pre-orders with customer and scheduled fulfillment information
CREATE VIEW vw_PreOrderDetails
AS
SELECT
    P.PreOrderID,
    P.PreOrderNumber,

    P.CustomerID,
    C.FullName AS CustomerName,
    C.ContactNumber,
    C.Email,

    P.PreOrderDate,
    P.RequestedFulfillmentDate,
    P.RequestedFulfillmentTime,

    P.FulfillmentMethod,
    P.DeliveryAddressID,

    P.PreOrderStatus,

    P.Subtotal,
    P.DiscountAmount,
    P.DeliveryFee,
    P.PreOrderTotal,

    P.CustomerNotes,
    P.CreatedAt,
    P.UpdatedAt

FROM PreOrders P
INNER JOIN Customers C
    ON P.CustomerID = C.CustomerID;
GO

-- Displays the individual products and quantities in customer pre-orders
CREATE VIEW vw_PreOrderItems
AS
SELECT
    I.PreOrderItemID,
    I.PreOrderID,
    P.PreOrderNumber,

    I.ProductID,
    I.ProductCodeSnapshot,
    I.ProductNameSnapshot,

    I.Quantity,
    I.UnitID,
    I.UnitNameSnapshot,
    I.UnitPrice,
    I.LineTotal,

    I.ConversionFactorSnapshot,
    I.InventoryQuantity,

    I.FulfilledQuantity,
    I.CancelledQuantity,
    I.PendingQuantity,

    I.ItemNotes

FROM PreOrderItems I
INNER JOIN PreOrders P
    ON I.PreOrderID = P.PreOrderID;
GO

-- Payment Management System
-- Stores the general downpayment rules for regular orders and pre-orders
CREATE TABLE OrderPaymentPolicies
(
    PolicyID INT IDENTITY(1,1) PRIMARY KEY,

    PolicyName NVARCHAR(100) NOT NULL,

    MinimumOrderAmountForDownpayment DECIMAL(12,2) NULL,

    DefaultDownpaymentPercentage DECIMAL(5,2) NOT NULL
        DEFAULT 50,

    TriggerRule NVARCHAR(20) NOT NULL
        DEFAULT 'Either',

    RequireDownpaymentForBulkProducts BIT NOT NULL
        DEFAULT 1,

    IsActive BIT NOT NULL DEFAULT 1,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    LastModified DATETIME2 NULL,

    CONSTRAINT CK_OrderPaymentPolicies_Minimum
        CHECK
        (
            MinimumOrderAmountForDownpayment IS NULL
            OR MinimumOrderAmountForDownpayment >= 0
        ),

    CONSTRAINT CK_OrderPaymentPolicies_Percentage
        CHECK
        (
            DefaultDownpaymentPercentage > 0
            AND DefaultDownpaymentPercentage <= 100
        ),

    CONSTRAINT CK_OrderPaymentPolicies_TriggerRule
        CHECK
        (
            TriggerRule IN
            (
                'Either',
                'Both',
                'AmountOnly',
                'QuantityOnly'
            )
        )
);
GO

-- Stores downpayment requirements for individual products
CREATE TABLE ProductOrderPolicies
(
    ProductOrderPolicyID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ProductID BIGINT NOT NULL UNIQUE,

    RequiresDownpayment BIT NOT NULL DEFAULT 0,

    MinimumBulkQuantity DECIMAL(12,3) NULL,

    DownpaymentPercentage DECIMAL(5,2) NULL,

    PolicyDescription NVARCHAR(500) NULL,

    IsActive BIT NOT NULL DEFAULT 1,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    LastModified DATETIME2 NULL,

    CONSTRAINT FK_ProductOrderPolicies_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT CK_ProductOrderPolicies_MinimumQuantity
        CHECK
        (
            MinimumBulkQuantity IS NULL
            OR MinimumBulkQuantity > 0
        ),

    CONSTRAINT CK_ProductOrderPolicies_Percentage
        CHECK
        (
            DownpaymentPercentage IS NULL
            OR
            (
                DownpaymentPercentage > 0
                AND DownpaymentPercentage <= 100
            )
        )
);
GO

-- Creates the initial general payment policy
-- The minimum order amount is intentionally NULL until configured
INSERT INTO OrderPaymentPolicies
(
    PolicyName,
    MinimumOrderAmountForDownpayment,
    DefaultDownpaymentPercentage,
    TriggerRule,
    RequireDownpaymentForBulkProducts,
    IsActive
)
VALUES
(
    'Default Business Payment Policy',
    NULL,
    50,
    'Either',
    1,
    1
);
GO

-- Stores payments submitted for regular orders and pre-orders
CREATE TABLE Payments
(
    PaymentID BIGINT IDENTITY(1,1) PRIMARY KEY,

    PaymentNumber NVARCHAR(40) NOT NULL UNIQUE,

    OrderID BIGINT NULL,

    PreOrderID BIGINT NULL,

    PaymentType NVARCHAR(20) NOT NULL,

    PaymentMethod NVARCHAR(30) NOT NULL,

    PaymentChannel NVARCHAR(30) NULL,

    Amount DECIMAL(12,2) NOT NULL,

    PaymentStatus NVARCHAR(25) NOT NULL
        DEFAULT 'Pending',

    PaymentReference NVARCHAR(150) NULL,

    ProviderTransactionID NVARCHAR(150) NULL,

    ProofOfPaymentPath NVARCHAR(500) NULL,

    PaymentDate DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    SubmittedAt DATETIME2 NULL,

    VerifiedBy INT NULL,

    VerifiedAt DATETIME2 NULL,

    RejectionReason NVARCHAR(1000) NULL,

    Notes NVARCHAR(1000) NULL,

    DateCreated DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    LastModified DATETIME2 NULL,

    CONSTRAINT FK_Payments_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT FK_Payments_PreOrders
        FOREIGN KEY (PreOrderID)
        REFERENCES PreOrders(PreOrderID),

    CONSTRAINT FK_Payments_VerifiedBy
        FOREIGN KEY (VerifiedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_Payments_OrderReference
        CHECK
        (
            (OrderID IS NOT NULL AND PreOrderID IS NULL)
            OR
            (OrderID IS NULL AND PreOrderID IS NOT NULL)
        ),

    CONSTRAINT CK_Payments_Type
        CHECK
        (
            PaymentType IN
            (
                'Downpayment',
                'Partial',
                'Final',
                'Full'
            )
        ),

    CONSTRAINT CK_Payments_Method
        CHECK
        (
            PaymentMethod IN
            (
                'GCash',
                'Maya',
                'Bank Transfer',
                'Card',
                'Cash',
                'Other'
            )
        ),

    CONSTRAINT CK_Payments_Status
        CHECK
        (
            PaymentStatus IN
            (
                'Pending',
                'Submitted',
                'Verified',
                'Rejected',
                'Cancelled',
                'Refunded',
                'Partially Refunded'
            )
        ),

    CONSTRAINT CK_Payments_Amount
        CHECK (Amount > 0),

    CONSTRAINT CK_Payments_Verification
        CHECK
        (
            (VerifiedBy IS NULL AND VerifiedAt IS NULL)
            OR
            (VerifiedBy IS NOT NULL AND VerifiedAt IS NOT NULL)
        )
);
GO

-- Records every payment status change for accountability
CREATE TABLE PaymentStatusHistory
(
    PaymentStatusHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    PaymentID BIGINT NOT NULL,

    PreviousStatus NVARCHAR(25) NULL,

    NewStatus NVARCHAR(25) NOT NULL,

    ChangedBy INT NULL,

    ChangeReason NVARCHAR(1000) NULL,

    DateChanged DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    CONSTRAINT FK_PaymentStatusHistory_Payments
        FOREIGN KEY (PaymentID)
        REFERENCES Payments(PaymentID),

    CONSTRAINT FK_PaymentStatusHistory_Users
        FOREIGN KEY (ChangedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_PaymentStatusHistory_NewStatus
        CHECK
        (
            NewStatus IN
            (
                'Pending',
                'Submitted',
                'Verified',
                'Rejected',
                'Cancelled',
                'Refunded',
                'Partially Refunded'
            )
        )
);
GO

-- Provides a complete payment summary for regular orders
CREATE VIEW vw_OrderPaymentSummary
AS
SELECT
    O.OrderID,
    O.OrderNumber,
    O.CustomerID,
    O.TotalAmount AS OrderTotal,

    ISNULL
    (
        SUM
        (
            CASE
                WHEN P.PaymentStatus = 'Verified'
                THEN P.Amount
                ELSE 0
            END
        ),
        0
    ) AS TotalVerifiedPayments,

    ISNULL
    (
        SUM
        (
            CASE
                WHEN P.PaymentStatus = 'Submitted'
                THEN P.Amount
                ELSE 0
            END
        ),
        0
    ) AS TotalPendingVerification,

    O.TotalAmount -
    ISNULL
    (
        SUM
        (
            CASE
                WHEN P.PaymentStatus = 'Verified'
                THEN P.Amount
                ELSE 0
            END
        ),
        0
    ) AS RemainingBalance,

    COUNT(P.PaymentID) AS PaymentCount

FROM Orders O

LEFT JOIN Payments P
    ON O.OrderID = P.OrderID

GROUP BY
    O.OrderID,
    O.OrderNumber,
    O.CustomerID,
    O.TotalAmount;
GO

-- Provides a complete payment summary for pre-orders
CREATE VIEW vw_PreOrderPaymentSummary
AS
SELECT
    PO.PreOrderID,
    PO.PreOrderNumber,
    PO.CustomerID,
    PO.PreOrderTotal,

    ISNULL
    (
        SUM
        (
            CASE
                WHEN P.PaymentStatus = 'Verified'
                THEN P.Amount
                ELSE 0
            END
        ),
        0
    ) AS TotalVerifiedPayments,

    ISNULL
    (
        SUM
        (
            CASE
                WHEN P.PaymentStatus = 'Submitted'
                THEN P.Amount
                ELSE 0
            END
        ),
        0
    ) AS TotalPendingVerification,

    PO.PreOrderTotal -
    ISNULL
    (
        SUM
        (
            CASE
                WHEN P.PaymentStatus = 'Verified'
                THEN P.Amount
                ELSE 0
            END
        ),
        0
    ) AS RemainingBalance,

    COUNT(P.PaymentID) AS PaymentCount

FROM PreOrders PO

LEFT JOIN Payments P
    ON PO.PreOrderID = P.PreOrderID

GROUP BY
    PO.PreOrderID,
    PO.PreOrderNumber,
    PO.CustomerID,
    PO.PreOrderTotal;
GO

-- Refund Management System
-- Stores refund requests and processed refunds
CREATE TABLE Refunds
(
    RefundID BIGINT IDENTITY(1,1) PRIMARY KEY,

    RefundNumber NVARCHAR(40) NOT NULL UNIQUE,

    PaymentID BIGINT NOT NULL,

    RefundAmount DECIMAL(12,2) NOT NULL,

    RefundReason NVARCHAR(500) NOT NULL,

    RefundStatus NVARCHAR(25) NOT NULL
        DEFAULT 'Pending',

    RequestedBy INT NULL,

    RequestedAt DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    ApprovedBy INT NULL,

    ApprovedAt DATETIME2 NULL,

    ProcessedBy INT NULL,

    ProcessedAt DATETIME2 NULL,

    TransactionReference NVARCHAR(150) NULL,

    RejectionReason NVARCHAR(1000) NULL,

    Notes NVARCHAR(1000) NULL,

    DateCreated DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Refunds_Payments
        FOREIGN KEY (PaymentID)
        REFERENCES Payments(PaymentID),

    CONSTRAINT FK_Refunds_RequestedBy
        FOREIGN KEY (RequestedBy)
        REFERENCES Users(UserID),

    CONSTRAINT FK_Refunds_ApprovedBy
        FOREIGN KEY (ApprovedBy)
        REFERENCES Users(UserID),

    CONSTRAINT FK_Refunds_ProcessedBy
        FOREIGN KEY (ProcessedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_Refunds_Amount
        CHECK (RefundAmount > 0),

    CONSTRAINT CK_Refunds_Status
        CHECK
        (
            RefundStatus IN
            (
                'Pending',
                'Approved',
                'Rejected',
                'Processing',
                'Completed',
                'Failed',
                'Cancelled'
            )
        )
);
GO

-- Tracks every refund status change
CREATE TABLE RefundStatusHistory
(
    RefundStatusHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    RefundID BIGINT NOT NULL,

    PreviousStatus NVARCHAR(25) NULL,

    NewStatus NVARCHAR(25) NOT NULL,

    ChangedBy INT NULL,

    ChangeReason NVARCHAR(1000) NULL,

    DateChanged DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    CONSTRAINT FK_RefundStatusHistory_Refunds
        FOREIGN KEY (RefundID)
        REFERENCES Refunds(RefundID),

    CONSTRAINT FK_RefundStatusHistory_Users
        FOREIGN KEY (ChangedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_RefundStatusHistory_Status
        CHECK
        (
            NewStatus IN
            (
                'Pending',
                'Approved',
                'Rejected',
                'Processing',
                'Completed',
                'Failed',
                'Cancelled'
            )
        )
);
GO

-- Stores the breakdown of deductions used when calculating refunds
CREATE TABLE RefundAdjustments
(
    RefundAdjustmentID BIGINT IDENTITY(1,1) PRIMARY KEY,

    RefundID BIGINT NOT NULL,

    AdjustmentType NVARCHAR(30) NOT NULL,

    AdjustmentDescription NVARCHAR(500) NOT NULL,

    AdjustmentAmount DECIMAL(12,2) NOT NULL,

    DateCreated DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    CONSTRAINT FK_RefundAdjustments_Refunds
        FOREIGN KEY (RefundID)
        REFERENCES Refunds(RefundID),

    CONSTRAINT CK_RefundAdjustments_Type
        CHECK
        (
            AdjustmentType IN
            (
                'FulfilledGoods',
                'CancellationFee',
                'PreviousRefund',
                'OtherDeduction',
                'AdditionalRefund'
            )
        ),

    CONSTRAINT CK_RefundAdjustments_Amount
        CHECK (AdjustmentAmount >= 0)
);
GO

-- Shows total completed refunds for each payment
CREATE VIEW vw_PaymentRefundSummary
AS
SELECT
    P.PaymentID,
    P.PaymentNumber,
    P.OrderID,
    P.PreOrderID,
    P.Amount AS OriginalPaymentAmount,

    ISNULL
    (
        SUM
        (
            CASE
                WHEN R.RefundStatus = 'Completed'
                THEN R.RefundAmount
                ELSE 0
            END
        ),
        0
    ) AS TotalRefunded,

    P.Amount -
    ISNULL
    (
        SUM
        (
            CASE
                WHEN R.RefundStatus = 'Completed'
                THEN R.RefundAmount
                ELSE 0
            END
        ),
        0
    ) AS RemainingRefundableAmount,

    COUNT(R.RefundID) AS RefundRequestCount

FROM Payments P

LEFT JOIN Refunds R
    ON P.PaymentID = R.PaymentID

GROUP BY
    P.PaymentID,
    P.PaymentNumber,
    P.OrderID,
    P.PreOrderID,
    P.Amount;
GO

-- Shows refund requests that require administrator attention
CREATE VIEW vw_PendingRefundRequests
AS
SELECT
    R.RefundID,
    R.RefundNumber,
    R.PaymentID,
    P.PaymentNumber,
    P.OrderID,
    P.PreOrderID,
    P.PaymentMethod,
    P.PaymentReference,
    P.Amount AS OriginalPaymentAmount,
    R.RefundAmount,
    R.RefundReason,
    R.RequestedAt,
    R.RequestedBy,
    R.Notes

FROM Refunds R

INNER JOIN Payments P
    ON R.PaymentID = P.PaymentID

WHERE R.RefundStatus = 'Pending';
GO

-- Shows completed refunds for administrative reporting
CREATE VIEW vw_CompletedRefunds
AS
SELECT
    R.RefundID,
    R.RefundNumber,
    R.PaymentID,
    P.PaymentNumber,
    P.OrderID,
    P.PreOrderID,
    R.RefundAmount,
    R.RefundReason,
    R.TransactionReference,
    R.ApprovedBy,
    R.ApprovedAt,
    R.ProcessedBy,
    R.ProcessedAt

FROM Refunds R

INNER JOIN Payments P
    ON R.PaymentID = P.PaymentID

WHERE R.RefundStatus = 'Completed';
GO

-- Order Cancellation Management System
-- Stores cancellation requests for regular orders
CREATE TABLE OrderCancellations
(
    OrderCancellationID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CancellationNumber NVARCHAR(40) NOT NULL UNIQUE,

    OrderID BIGINT NOT NULL,

    RequestedBy INT NULL,

    CancellationReason NVARCHAR(1000) NOT NULL,

    CancellationType NVARCHAR(20) NOT NULL
        DEFAULT 'Full',

    CancellationStatus NVARCHAR(25) NOT NULL
        DEFAULT 'Pending',

    CancellationFee DECIMAL(12,2) NOT NULL DEFAULT 0,

    FeeReason NVARCHAR(500) NULL,

    RequestedAt DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    ReviewedBy INT NULL,

    ReviewedAt DATETIME2 NULL,

    ReviewNotes NVARCHAR(1000) NULL,

    CompletedAt DATETIME2 NULL,

    CONSTRAINT FK_OrderCancellations_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT FK_OrderCancellations_RequestedBy
        FOREIGN KEY (RequestedBy)
        REFERENCES Users(UserID),

    CONSTRAINT FK_OrderCancellations_ReviewedBy
        FOREIGN KEY (ReviewedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_OrderCancellations_Type
        CHECK
        (
            CancellationType IN ('Full', 'Partial')
        ),

    CONSTRAINT CK_OrderCancellations_Status
        CHECK
        (
            CancellationStatus IN
            (
                'Pending',
                'Approved',
                'Rejected',
                'Completed',
                'Cancelled'
            )
        ),

    CONSTRAINT CK_OrderCancellations_Fee
        CHECK (CancellationFee >= 0)
);
GO

-- Stores individual items included in regular order cancellation requests
CREATE TABLE OrderCancellationItems
(
    OrderCancellationItemID BIGINT IDENTITY(1,1) PRIMARY KEY,

    OrderCancellationID BIGINT NOT NULL,

    OrderItemID BIGINT NOT NULL,

    QuantityToCancel DECIMAL(12,3) NOT NULL,

    ItemCancellationReason NVARCHAR(500) NULL,

    CONSTRAINT FK_OrderCancellationItems_Cancellations
        FOREIGN KEY (OrderCancellationID)
        REFERENCES OrderCancellations(OrderCancellationID),

    CONSTRAINT FK_OrderCancellationItems_OrderItems
        FOREIGN KEY (OrderItemID)
        REFERENCES OrderItems(OrderItemID),

    CONSTRAINT CK_OrderCancellationItems_Quantity
        CHECK (QuantityToCancel > 0),

    CONSTRAINT UQ_OrderCancellationItems
        UNIQUE (OrderCancellationID, OrderItemID)
);
GO

-- Stores cancellation requests for pre-orders
CREATE TABLE PreOrderCancellations
(
    PreOrderCancellationID BIGINT IDENTITY(1,1) PRIMARY KEY,

    CancellationNumber NVARCHAR(40) NOT NULL UNIQUE,

    PreOrderID BIGINT NOT NULL,

    RequestedBy INT NULL,

    CancellationReason NVARCHAR(1000) NOT NULL,

    CancellationType NVARCHAR(20) NOT NULL
        DEFAULT 'Full',

    CancellationStatus NVARCHAR(25) NOT NULL
        DEFAULT 'Pending',

    CancellationFee DECIMAL(12,2) NOT NULL DEFAULT 0,

    FeeReason NVARCHAR(500) NULL,

    RequestedAt DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    ReviewedBy INT NULL,

    ReviewedAt DATETIME2 NULL,

    ReviewNotes NVARCHAR(1000) NULL,

    CompletedAt DATETIME2 NULL,

    CONSTRAINT FK_PreOrderCancellations_PreOrders
        FOREIGN KEY (PreOrderID)
        REFERENCES PreOrders(PreOrderID),

    CONSTRAINT FK_PreOrderCancellations_RequestedBy
        FOREIGN KEY (RequestedBy)
        REFERENCES Users(UserID),

    CONSTRAINT FK_PreOrderCancellations_ReviewedBy
        FOREIGN KEY (ReviewedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_PreOrderCancellations_Type
        CHECK
        (
            CancellationType IN ('Full', 'Partial')
        ),

    CONSTRAINT CK_PreOrderCancellations_Status
        CHECK
        (
            CancellationStatus IN
            (
                'Pending',
                'Approved',
                'Rejected',
                'Completed',
                'Cancelled'
            )
        ),

    CONSTRAINT CK_PreOrderCancellations_Fee
        CHECK (CancellationFee >= 0)
);
GO

-- Stores individual items included in pre-order cancellation requests
CREATE TABLE PreOrderCancellationItems
(
    PreOrderCancellationItemID BIGINT IDENTITY(1,1) PRIMARY KEY,

    PreOrderCancellationID BIGINT NOT NULL,

    PreOrderItemID BIGINT NOT NULL,

    QuantityToCancel DECIMAL(12,3) NOT NULL,

    ItemCancellationReason NVARCHAR(500) NULL,

    CONSTRAINT FK_PreOrderCancellationItems_Cancellations
        FOREIGN KEY (PreOrderCancellationID)
        REFERENCES PreOrderCancellations(PreOrderCancellationID),

    CONSTRAINT FK_PreOrderCancellationItems_PreOrderItems
        FOREIGN KEY (PreOrderItemID)
        REFERENCES PreOrderItems(PreOrderItemID),

    CONSTRAINT CK_PreOrderCancellationItems_Quantity
        CHECK (QuantityToCancel > 0),

    CONSTRAINT UQ_PreOrderCancellationItems
        UNIQUE (PreOrderCancellationID, PreOrderItemID)
);
GO

-- Connects approved cancellations to their corresponding refund records
CREATE TABLE CancellationRefundAllocations
(
    CancellationRefundAllocationID BIGINT IDENTITY(1,1) PRIMARY KEY,

    OrderCancellationID BIGINT NULL,

    PreOrderCancellationID BIGINT NULL,

    RefundID BIGINT NOT NULL,

    AllocatedAmount DECIMAL(12,2) NOT NULL,

    AllocationNotes NVARCHAR(500) NULL,

    DateCreated DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    CONSTRAINT FK_CancellationRefundAllocations_OrderCancellations
        FOREIGN KEY (OrderCancellationID)
        REFERENCES OrderCancellations(OrderCancellationID),

    CONSTRAINT FK_CancellationRefundAllocations_PreOrderCancellations
        FOREIGN KEY (PreOrderCancellationID)
        REFERENCES PreOrderCancellations(PreOrderCancellationID),

    CONSTRAINT FK_CancellationRefundAllocations_Refunds
        FOREIGN KEY (RefundID)
        REFERENCES Refunds(RefundID),

    CONSTRAINT CK_CancellationRefundAllocations_Reference
        CHECK
        (
            (OrderCancellationID IS NOT NULL
             AND PreOrderCancellationID IS NULL)
            OR
            (OrderCancellationID IS NULL
             AND PreOrderCancellationID IS NOT NULL)
        ),

    CONSTRAINT CK_CancellationRefundAllocations_Amount
        CHECK (AllocatedAmount > 0)
);
GO

-- Tracks cancellation status changes for regular orders
CREATE TABLE OrderCancellationHistory
(
    OrderCancellationHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    OrderCancellationID BIGINT NOT NULL,

    PreviousStatus NVARCHAR(25) NULL,

    NewStatus NVARCHAR(25) NOT NULL,

    ChangedBy INT NULL,

    ChangeReason NVARCHAR(1000) NULL,

    DateChanged DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    CONSTRAINT FK_OrderCancellationHistory_Cancellations
        FOREIGN KEY (OrderCancellationID)
        REFERENCES OrderCancellations(OrderCancellationID),

    CONSTRAINT FK_OrderCancellationHistory_Users
        FOREIGN KEY (ChangedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_OrderCancellationHistory_Status
        CHECK
        (
            NewStatus IN
            (
                'Pending',
                'Approved',
                'Rejected',
                'Completed',
                'Cancelled'
            )
        )
);
GO

-- Tracks cancellation status changes for pre-orders
CREATE TABLE PreOrderCancellationHistory
(
    PreOrderCancellationHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,

    PreOrderCancellationID BIGINT NOT NULL,

    PreviousStatus NVARCHAR(25) NULL,

    NewStatus NVARCHAR(25) NOT NULL,

    ChangedBy INT NULL,

    ChangeReason NVARCHAR(1000) NULL,

    DateChanged DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    CONSTRAINT FK_PreOrderCancellationHistory_Cancellations
        FOREIGN KEY (PreOrderCancellationID)
        REFERENCES PreOrderCancellations(PreOrderCancellationID),

    CONSTRAINT FK_PreOrderCancellationHistory_Users
        FOREIGN KEY (ChangedBy)
        REFERENCES Users(UserID),

    CONSTRAINT CK_PreOrderCancellationHistory_Status
        CHECK
        (
            NewStatus IN
            (
                'Pending',
                'Approved',
                'Rejected',
                'Completed',
                'Cancelled'
            )
        )
);
GO

-- Displays regular order cancellation requests for administrators
CREATE VIEW vw_OrderCancellationRequests
AS
SELECT
    OC.OrderCancellationID,
    OC.CancellationNumber,
    OC.OrderID,
    O.OrderNumber,
    O.CustomerID,
    OC.CancellationType,
    OC.CancellationReason,
    OC.CancellationStatus,
    OC.CancellationFee,
    OC.FeeReason,
    OC.RequestedAt,
    OC.ReviewedBy,
    OC.ReviewedAt

FROM OrderCancellations OC

INNER JOIN Orders O
    ON OC.OrderID = O.OrderID;
GO

-- Displays pre-order cancellation requests for administrators
CREATE VIEW vw_PreOrderCancellationRequests
AS
SELECT
    POC.PreOrderCancellationID,
    POC.CancellationNumber,
    POC.PreOrderID,
    PO.PreOrderNumber,
    PO.CustomerID,
    POC.CancellationType,
    POC.CancellationReason,
    POC.CancellationStatus,
    POC.CancellationFee,
    POC.FeeReason,
    POC.RequestedAt,
    POC.ReviewedBy,
    POC.ReviewedAt

FROM PreOrderCancellations POC

INNER JOIN PreOrders PO
    ON POC.PreOrderID = PO.PreOrderID;
GO

-- Downpayment Requirement and Payment Verification System
-- Determines the payment requirement for a regular order
CREATE PROCEDURE usp_GetOrderPaymentRequirement
    @OrderID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @OrderTotal DECIMAL(12,2),
        @MinimumAmount DECIMAL(12,2),
        @DefaultPercentage DECIMAL(5,2),
        @TriggerRule NVARCHAR(20),
        @RequiresBulkPolicy BIT,
        @HasAmountRequirement BIT = 0,
        @HasQuantityRequirement BIT = 0,
        @HasProductRequirement BIT = 0,
        @RequiresDownpayment BIT = 0,
        @Percentage DECIMAL(5,2),
        @RequiredPayment DECIMAL(12,2);

    SELECT
        @OrderTotal = TotalAmount
    FROM Orders
    WHERE OrderID = @OrderID;

    IF @OrderTotal IS NULL
    BEGIN
        RAISERROR('Regular order was not found.', 16, 1);
        RETURN;
    END;

    SELECT TOP 1
        @MinimumAmount = MinimumOrderAmountForDownpayment,
        @DefaultPercentage = DefaultDownpaymentPercentage,
        @TriggerRule = TriggerRule,
        @RequiresBulkPolicy = RequireDownpaymentForBulkProducts
    FROM OrderPaymentPolicies
    WHERE IsActive = 1
    ORDER BY PolicyID DESC;

    IF @DefaultPercentage IS NULL
        SET @DefaultPercentage = 50;

    IF @TriggerRule IS NULL
        SET @TriggerRule = 'Either';

    -- Checks whether the order reaches the configured amount threshold
    IF @MinimumAmount IS NOT NULL
       AND @OrderTotal >= @MinimumAmount
    BEGIN
        SET @HasAmountRequirement = 1;
    END;

    -- Checks product-specific bulk-order requirements
    IF @RequiresBulkPolicy = 1
       AND EXISTS
       (
           SELECT 1
           FROM OrderItems OI
           INNER JOIN ProductOrderPolicies POP
               ON OI.ProductID = POP.ProductID
           WHERE OI.OrderID = @OrderID
             AND POP.IsActive = 1
             AND POP.RequiresDownpayment = 1
             AND
             (
                 POP.MinimumBulkQuantity IS NULL
                 OR OI.Quantity >= POP.MinimumBulkQuantity
             )
       )
    BEGIN
        SET @HasProductRequirement = 1;
    END;

    -- Checks the configured bulk quantity threshold
    IF EXISTS
    (
        SELECT 1
        FROM OrderItems OI
        INNER JOIN ProductOrderPolicies POP
            ON OI.ProductID = POP.ProductID
        WHERE OI.OrderID = @OrderID
          AND POP.IsActive = 1
          AND POP.RequiresDownpayment = 1
          AND POP.MinimumBulkQuantity IS NOT NULL
          AND OI.Quantity >= POP.MinimumBulkQuantity
    )
    BEGIN
        SET @HasQuantityRequirement = 1;
    END;

    -- Applies the global policy trigger rule
    IF @TriggerRule = 'Either'
    BEGIN
        IF @HasAmountRequirement = 1
           OR @HasQuantityRequirement = 1
           OR @HasProductRequirement = 1
            SET @RequiresDownpayment = 1;
    END;

    ELSE IF @TriggerRule = 'Both'
    BEGIN
        IF @HasAmountRequirement = 1
           AND
           (
               @HasQuantityRequirement = 1
               OR @HasProductRequirement = 1
           )
            SET @RequiresDownpayment = 1;
    END;

    ELSE IF @TriggerRule = 'AmountOnly'
    BEGIN
        IF @HasAmountRequirement = 1
            SET @RequiresDownpayment = 1;
    END;

    ELSE IF @TriggerRule = 'QuantityOnly'
    BEGIN
        IF @HasQuantityRequirement = 1
           OR @HasProductRequirement = 1
            SET @RequiresDownpayment = 1;
    END;

    -- Determines the applicable downpayment percentage
    SET @Percentage = @DefaultPercentage;

    SELECT TOP 1
        @Percentage = POP.DownpaymentPercentage
    FROM OrderItems OI
    INNER JOIN ProductOrderPolicies POP
        ON OI.ProductID = POP.ProductID
    WHERE OI.OrderID = @OrderID
      AND POP.IsActive = 1
      AND POP.RequiresDownpayment = 1
      AND
      (
          POP.MinimumBulkQuantity IS NULL
          OR OI.Quantity >= POP.MinimumBulkQuantity
      )
      AND POP.DownpaymentPercentage IS NOT NULL
    ORDER BY POP.DownpaymentPercentage DESC;

    IF @RequiresDownpayment = 0
        SET @Percentage = 100;

    SET @RequiredPayment =
        ROUND(@OrderTotal * (@Percentage / 100.0), 2);

    SELECT
        @OrderID AS OrderID,
        @OrderTotal AS OrderTotal,
        @RequiresDownpayment AS RequiresDownpayment,
        @Percentage AS RequiredPercentage,
        @RequiredPayment AS RequiredPayment,
        CASE
            WHEN @RequiresDownpayment = 1
                THEN 'Downpayment Required'
            ELSE 'Full Payment Required'
        END AS PaymentRequirement;
END;
GO

-- Determines the payment requirement for a pre-order
CREATE PROCEDURE usp_GetPreOrderPaymentRequirement
    @PreOrderID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @PreOrderTotal DECIMAL(12,2),
        @MinimumAmount DECIMAL(12,2),
        @DefaultPercentage DECIMAL(5,2),
        @TriggerRule NVARCHAR(20),
        @RequiresBulkPolicy BIT,
        @HasAmountRequirement BIT = 0,
        @HasQuantityRequirement BIT = 0,
        @HasProductRequirement BIT = 0,
        @RequiresDownpayment BIT = 0,
        @Percentage DECIMAL(5,2),
        @RequiredPayment DECIMAL(12,2);

    SELECT
        @PreOrderTotal = PreOrderTotal
    FROM PreOrders
    WHERE PreOrderID = @PreOrderID;

    IF @PreOrderTotal IS NULL
    BEGIN
        RAISERROR('Pre-order was not found.', 16, 1);
        RETURN;
    END;

    SELECT TOP 1
        @MinimumAmount = MinimumOrderAmountForDownpayment,
        @DefaultPercentage = DefaultDownpaymentPercentage,
        @TriggerRule = TriggerRule,
        @RequiresBulkPolicy = RequireDownpaymentForBulkProducts
    FROM OrderPaymentPolicies
    WHERE IsActive = 1
    ORDER BY PolicyID DESC;

    IF @DefaultPercentage IS NULL
        SET @DefaultPercentage = 50;

    IF @TriggerRule IS NULL
        SET @TriggerRule = 'Either';

    -- Checks the configured amount threshold
    IF @MinimumAmount IS NOT NULL
       AND @PreOrderTotal >= @MinimumAmount
    BEGIN
        SET @HasAmountRequirement = 1;
    END;

    -- Checks product-specific bulk-order requirements
    IF @RequiresBulkPolicy = 1
       AND EXISTS
       (
           SELECT 1
           FROM PreOrderItems POI
           INNER JOIN ProductOrderPolicies POP
               ON POI.ProductID = POP.ProductID
           WHERE POI.PreOrderID = @PreOrderID
             AND POP.IsActive = 1
             AND POP.RequiresDownpayment = 1
             AND
             (
                 POP.MinimumBulkQuantity IS NULL
                 OR POI.Quantity >= POP.MinimumBulkQuantity
             )
       )
    BEGIN
        SET @HasProductRequirement = 1;
    END;

    -- Checks the configured bulk quantity threshold
    IF EXISTS
    (
        SELECT 1
        FROM PreOrderItems POI
        INNER JOIN ProductOrderPolicies POP
            ON POI.ProductID = POP.ProductID
        WHERE POI.PreOrderID = @PreOrderID
          AND POP.IsActive = 1
          AND POP.RequiresDownpayment = 1
          AND POP.MinimumBulkQuantity IS NOT NULL
          AND POI.Quantity >= POP.MinimumBulkQuantity
    )
    BEGIN
        SET @HasQuantityRequirement = 1;
    END;

    -- Applies the global policy trigger rule
    IF @TriggerRule = 'Either'
    BEGIN
        IF @HasAmountRequirement = 1
           OR @HasQuantityRequirement = 1
           OR @HasProductRequirement = 1
            SET @RequiresDownpayment = 1;
    END;

    ELSE IF @TriggerRule = 'Both'
    BEGIN
        IF @HasAmountRequirement = 1
           AND
           (
               @HasQuantityRequirement = 1
               OR @HasProductRequirement = 1
           )
            SET @RequiresDownpayment = 1;
    END;

    ELSE IF @TriggerRule = 'AmountOnly'
    BEGIN
        IF @HasAmountRequirement = 1
            SET @RequiresDownpayment = 1;
    END;

    ELSE IF @TriggerRule = 'QuantityOnly'
    BEGIN
        IF @HasQuantityRequirement = 1
           OR @HasProductRequirement = 1
            SET @RequiresDownpayment = 1;
    END;

    -- Determines the applicable downpayment percentage
    SET @Percentage = @DefaultPercentage;

    SELECT TOP 1
        @Percentage = POP.DownpaymentPercentage
    FROM PreOrderItems POI
    INNER JOIN ProductOrderPolicies POP
        ON POI.ProductID = POP.ProductID
    WHERE POI.PreOrderID = @PreOrderID
      AND POP.IsActive = 1
      AND POP.RequiresDownpayment = 1
      AND
      (
          POP.MinimumBulkQuantity IS NULL
          OR POI.Quantity >= POP.MinimumBulkQuantity
      )
      AND POP.DownpaymentPercentage IS NOT NULL
    ORDER BY POP.DownpaymentPercentage DESC;

    IF @RequiresDownpayment = 0
        SET @Percentage = 100;

    SET @RequiredPayment =
        ROUND(@PreOrderTotal * (@Percentage / 100.0), 2);

    SELECT
        @PreOrderID AS PreOrderID,
        @PreOrderTotal AS PreOrderTotal,
        @RequiresDownpayment AS RequiresDownpayment,
        @Percentage AS RequiredPercentage,
        @RequiredPayment AS RequiredPayment,
        CASE
            WHEN @RequiresDownpayment = 1
                THEN 'Downpayment Required'
            ELSE 'Full Payment Required'
        END AS PaymentRequirement;
END;
GO

-- Payment Verification and Rejection System
-- Verifies a submitted customer payment
CREATE PROCEDURE usp_VerifyPayment
    @PaymentID BIGINT,
    @VerifiedBy INT,
    @VerificationNotes NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @PaymentAmount DECIMAL(12,2),
        @PaymentStatus NVARCHAR(25),
        @OrderID BIGINT,
        @PreOrderID BIGINT,
        @OrderTotal DECIMAL(12,2),
        @VerifiedTotal DECIMAL(12,2),
        @PreviousStatus NVARCHAR(25);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @PaymentAmount = Amount,
            @PaymentStatus = PaymentStatus,
            @OrderID = OrderID,
            @PreOrderID = PreOrderID
        FROM Payments WITH (UPDLOCK, HOLDLOCK)
        WHERE PaymentID = @PaymentID;

        IF @PaymentAmount IS NULL
        BEGIN
            RAISERROR('Payment record was not found.', 16, 1);
        END;

        IF @PaymentStatus <> 'Submitted'
        BEGIN
            RAISERROR('Only submitted payments can be verified.', 16, 1);
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM Users
            WHERE UserID = @VerifiedBy
              AND IsActive = 1
        )
        BEGIN
            RAISERROR('The verifying administrator is invalid or inactive.', 16, 1);
        END;

        -- Gets the total amount of the associated order
        IF @OrderID IS NOT NULL
        BEGIN
            SELECT
                @OrderTotal = TotalAmount
            FROM Orders WITH (UPDLOCK, HOLDLOCK)
            WHERE OrderID = @OrderID;

            IF @OrderTotal IS NULL
            BEGIN
                RAISERROR('Associated regular order was not found.', 16, 1);
            END;

            SELECT
                @VerifiedTotal = ISNULL(SUM(Amount), 0)
            FROM Payments WITH (UPDLOCK, HOLDLOCK)
            WHERE OrderID = @OrderID
              AND PaymentStatus = 'Verified'
              AND PaymentID <> @PaymentID;
        END;

        -- Gets the total amount of the associated pre-order
        ELSE
        BEGIN
            SELECT
                @OrderTotal = PreOrderTotal
            FROM PreOrders WITH (UPDLOCK, HOLDLOCK)
            WHERE PreOrderID = @PreOrderID;

            IF @OrderTotal IS NULL
            BEGIN
                RAISERROR('Associated pre-order was not found.', 16, 1);
            END;

            SELECT
                @VerifiedTotal = ISNULL(SUM(Amount), 0)
            FROM Payments WITH (UPDLOCK, HOLDLOCK)
            WHERE PreOrderID = @PreOrderID
              AND PaymentStatus = 'Verified'
              AND PaymentID <> @PaymentID;
        END;

        -- Prevents verified payments from exceeding the order total
        IF @VerifiedTotal + @PaymentAmount > @OrderTotal
        BEGIN
            RAISERROR('This payment would exceed the remaining order balance.', 16, 1);
        END;

        SET @PreviousStatus = @PaymentStatus;

        UPDATE Payments
        SET
            PaymentStatus = 'Verified',
            VerifiedBy = @VerifiedBy,
            VerifiedAt = SYSDATETIME(),
            Notes =
                CASE
                    WHEN @VerificationNotes IS NULL THEN Notes
                    WHEN Notes IS NULL THEN @VerificationNotes
                    ELSE Notes + CHAR(13) + CHAR(10) + @VerificationNotes
                END,
            LastModified = SYSDATETIME()
        WHERE PaymentID = @PaymentID;

        -- Records the payment status change
        INSERT INTO PaymentStatusHistory
        (
            PaymentID,
            PreviousStatus,
            NewStatus,
            ChangedBy,
            ChangeReason,
            DateChanged
        )
        VALUES
        (
            @PaymentID,
            @PreviousStatus,
            'Verified',
            @VerifiedBy,
            ISNULL(@VerificationNotes, 'Payment verified by administrator.'),
            SYSDATETIME()
        );

        COMMIT TRANSACTION;

        SELECT
            @PaymentID AS PaymentID,
            'Verified' AS PaymentStatus,
            @PaymentAmount AS VerifiedAmount,
            @VerifiedTotal + @PaymentAmount AS TotalVerifiedPayments,
            @OrderTotal - (@VerifiedTotal + @PaymentAmount) AS RemainingBalance,
            'Payment successfully verified.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Rejects a submitted customer payment
CREATE PROCEDURE usp_RejectPayment
    @PaymentID BIGINT,
    @RejectedBy INT,
    @RejectionReason NVARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @PreviousStatus NVARCHAR(25);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @PreviousStatus = PaymentStatus
        FROM Payments WITH (UPDLOCK, HOLDLOCK)
        WHERE PaymentID = @PaymentID;

        IF @PreviousStatus IS NULL
        BEGIN
            RAISERROR('Payment record was not found.', 16, 1);
        END;

        IF @PreviousStatus <> 'Submitted'
        BEGIN
            RAISERROR('Only submitted payments can be rejected.', 16, 1);
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM Users
            WHERE UserID = @RejectedBy
              AND IsActive = 1
        )
        BEGIN
            RAISERROR('The rejecting administrator is invalid or inactive.', 16, 1);
        END;

        IF @RejectionReason IS NULL
           OR LTRIM(RTRIM(@RejectionReason)) = ''
        BEGIN
            RAISERROR('A rejection reason is required.', 16, 1);
        END;

        UPDATE Payments
        SET
            PaymentStatus = 'Rejected',
            RejectionReason = @RejectionReason,
            VerifiedBy = NULL,
            VerifiedAt = NULL,
            LastModified = SYSDATETIME()
        WHERE PaymentID = @PaymentID;

        INSERT INTO PaymentStatusHistory
        (
            PaymentID,
            PreviousStatus,
            NewStatus,
            ChangedBy,
            ChangeReason,
            DateChanged
        )
        VALUES
        (
            @PaymentID,
            @PreviousStatus,
            'Rejected',
            @RejectedBy,
            @RejectionReason,
            SYSDATETIME()
        );

        COMMIT TRANSACTION;

        SELECT
            @PaymentID AS PaymentID,
            'Rejected' AS PaymentStatus,
            @RejectionReason AS RejectionReason,
            'Payment successfully rejected.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Displays customer payments awaiting verification
CREATE VIEW vw_PendingPaymentVerifications
AS
SELECT
    P.PaymentID,
    P.PaymentNumber,
    P.OrderID,
    O.OrderNumber,
    P.PreOrderID,
    PO.PreOrderNumber,
    P.PaymentType,
    P.PaymentMethod,
    P.PaymentChannel,
    P.Amount,
    P.PaymentReference,
    P.ProofOfPaymentPath,
    P.SubmittedAt,
    P.PaymentStatus,

    CASE
        WHEN P.OrderID IS NOT NULL THEN 'Regular Order'
        WHEN P.PreOrderID IS NOT NULL THEN 'Pre-Order'
    END AS TransactionType

FROM Payments P

LEFT JOIN Orders O
    ON P.OrderID = O.OrderID

LEFT JOIN PreOrders PO
    ON P.PreOrderID = PO.PreOrderID

WHERE P.PaymentStatus = 'Submitted';
GO

-- Displays the complete payment verification history
CREATE VIEW vw_PaymentVerificationHistory
AS
SELECT
    PSH.PaymentStatusHistoryID,
    P.PaymentID,
    P.PaymentNumber,
    PSH.PreviousStatus,
    PSH.NewStatus,
    U.FullName AS ChangedByName,
    PSH.ChangeReason,
    PSH.DateChanged

FROM PaymentStatusHistory PSH

INNER JOIN Payments P
    ON PSH.PaymentID = P.PaymentID

LEFT JOIN Users U
    ON PSH.ChangedBy = U.UserID;
GO

-- Stock Reservation Foundation
-- Records inventory reserved for regular orders and pre-orders
CREATE TABLE StockReservations
(
    StockReservationID BIGINT IDENTITY(1,1) PRIMARY KEY,

    ReservationNumber NVARCHAR(40) NOT NULL UNIQUE,

    OrderID BIGINT NULL,
    OrderItemID BIGINT NULL,

    PreOrderID BIGINT NULL,
    PreOrderItemID BIGINT NULL,

    ProductID BIGINT NOT NULL,

    RequestedQuantity DECIMAL(18,3) NOT NULL,

    ReservedQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,

    ReleasedQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,

    FulfilledQuantity DECIMAL(18,3) NOT NULL DEFAULT 0,

    ReservationStatus NVARCHAR(25) NOT NULL
        DEFAULT 'Pending',

    ReservedAt DATETIME2 NULL,

    ExpiresAt DATETIME2 NULL,

    ReleasedAt DATETIME2 NULL,

    CompletedAt DATETIME2 NULL,

    ReservationNotes NVARCHAR(1000) NULL,

    DateCreated DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    LastModified DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    CONSTRAINT FK_StockReservations_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT FK_StockReservations_OrderItems
        FOREIGN KEY (OrderItemID)
        REFERENCES OrderItems(OrderItemID),

    CONSTRAINT FK_StockReservations_PreOrders
        FOREIGN KEY (PreOrderID)
        REFERENCES PreOrders(PreOrderID),

    CONSTRAINT FK_StockReservations_PreOrderItems
        FOREIGN KEY (PreOrderItemID)
        REFERENCES PreOrderItems(PreOrderItemID),

    CONSTRAINT FK_StockReservations_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT CK_StockReservations_Reference
        CHECK
        (
            (
                OrderID IS NOT NULL
                AND OrderItemID IS NOT NULL
                AND PreOrderID IS NULL
                AND PreOrderItemID IS NULL
            )
            OR
            (
                OrderID IS NULL
                AND OrderItemID IS NULL
                AND PreOrderID IS NOT NULL
                AND PreOrderItemID IS NOT NULL
            )
        ),

    CONSTRAINT CK_StockReservations_Requested
        CHECK (RequestedQuantity > 0),

    CONSTRAINT CK_StockReservations_Reserved
        CHECK (ReservedQuantity >= 0),

    CONSTRAINT CK_StockReservations_Released
        CHECK (ReleasedQuantity >= 0),

    CONSTRAINT CK_StockReservations_Fulfilled
        CHECK (FulfilledQuantity >= 0),

    CONSTRAINT CK_StockReservations_QuantityBalance
        CHECK
        (
            ReservedQuantity >=
            ReleasedQuantity + FulfilledQuantity
        ),

    CONSTRAINT CK_StockReservations_Status
        CHECK
        (
            ReservationStatus IN
            (
                'Pending',
                'Reserved',
                'PartiallyReserved',
                'Unavailable',
                'PartiallyReleased',
                'Released',
                'PartiallyFulfilled',
                'Fulfilled',
                'Expired'
            )
        )
);
GO

-- Prevents duplicate reservation records for the same regular order item
CREATE UNIQUE INDEX UX_StockReservations_OrderItem
ON StockReservations(OrderItemID)
WHERE OrderItemID IS NOT NULL;
GO

-- Prevents duplicate reservation records for the same pre-order item
CREATE UNIQUE INDEX UX_StockReservations_PreOrderItem
ON StockReservations(PreOrderItemID)
WHERE PreOrderItemID IS NOT NULL;
GO

-- Makes it easier to retrieve reservations by product and status
CREATE INDEX IX_StockReservations_ProductStatus
ON StockReservations(ProductID, ReservationStatus);
GO

-- Makes it easier to retrieve reservations by regular order
CREATE INDEX IX_StockReservations_Order
ON StockReservations(OrderID, ReservationStatus)
WHERE OrderID IS NOT NULL;
GO

-- Makes it easier to retrieve reservations by pre-order
CREATE INDEX IX_StockReservations_PreOrder
ON StockReservations(PreOrderID, ReservationStatus)
WHERE PreOrderID IS NOT NULL;
GO

-- Displays reservation details for administrators
CREATE VIEW vw_StockReservationDetails
AS
SELECT
    SR.StockReservationID,
    SR.ReservationNumber,

    SR.OrderID,
    O.OrderNumber,

    SR.PreOrderID,
    PO.PreOrderNumber,

    SR.ProductID,
    P.ProductCode,
    P.ProductName,

    SR.RequestedQuantity,
    SR.ReservedQuantity,
    SR.ReleasedQuantity,
    SR.FulfilledQuantity,

    SR.ReservedQuantity
        - SR.ReleasedQuantity
        - SR.FulfilledQuantity AS ActiveReservedQuantity,

    SR.ReservationStatus,

    SR.ReservedAt,
    SR.ExpiresAt,
    SR.ReleasedAt,
    SR.CompletedAt,

    SR.DateCreated,
    SR.LastModified

FROM StockReservations SR

INNER JOIN Products P
    ON SR.ProductID = P.ProductID

LEFT JOIN Orders O
    ON SR.OrderID = O.OrderID

LEFT JOIN PreOrders PO
    ON SR.PreOrderID = PO.PreOrderID;
GO

-- Summarizes reserved stock for each product
CREATE VIEW vw_ProductReservedStock
AS
SELECT
    P.ProductID,
    P.ProductCode,
    P.ProductName,

    ISNULL
    (
        SUM
        (
            CASE
                WHEN SR.ReservationStatus IN
                (
                    'Reserved',
                    'PartiallyReserved',
                    'PartiallyReleased',
                    'PartiallyFulfilled'
                )
                THEN
                    SR.ReservedQuantity
                    - SR.ReleasedQuantity
                    - SR.FulfilledQuantity
                ELSE 0
            END
        ),
        0
    ) AS ActiveReservedQuantity,

    PI.QuantityOnHand,

    PI.QuantityOnHand - PI.QuantityReserved
        AS AvailableInventoryQuantity

FROM Products P

LEFT JOIN StockReservations SR
    ON P.ProductID = SR.ProductID

LEFT JOIN ProductInventory PI
    ON P.ProductID = PI.ProductID

GROUP BY
    P.ProductID,
    P.ProductCode,
    P.ProductName,
    PI.QuantityOnHand,
    PI.QuantityReserved;
GO

-- Regular Order Stock Reservation Procedure
-- Reserves available inventory for a regular order after payment validation
CREATE PROCEDURE usp_ReserveOrderStock
    @OrderID BIGINT,
    @PerformedBy INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @OrderTotal DECIMAL(12,2),
        @VerifiedPayments DECIMAL(12,2),
        @RequiredPayment DECIMAL(12,2),
        @StockPreference NVARCHAR(30),
        @OrderStatus NVARCHAR(30),
        @OrderItemID BIGINT,
        @ProductID BIGINT,
        @RequestedQuantity DECIMAL(18,3),
        @AvailableQuantity DECIMAL(18,3),
        @QuantityToReserve DECIMAL(18,3),
        @ReservedCount INT = 0,
        @UnavailableCount INT = 0,
        @PartialCount INT = 0,
        @FullyReserved BIT = 1,
        @ReservationStatus NVARCHAR(25),
        @ReservationNumber NVARCHAR(40);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Locks the order while reservation is being processed
        SELECT
            @OrderTotal = TotalAmount,
            @StockPreference = StockFulfillmentPreference,
            @OrderStatus = OrderStatus
        FROM Orders WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID;

        IF @OrderTotal IS NULL
        BEGIN
            RAISERROR('Regular order was not found.', 16, 1);
        END;

        IF @OrderStatus NOT IN ('PendingPayment', 'Processing', 'AwaitingStock')
        BEGIN
            RAISERROR('This order is not eligible for stock reservation.', 16, 1);
        END;

        IF EXISTS
        (
            SELECT 1
            FROM StockReservations
            WHERE OrderID = @OrderID
        )
        BEGIN
            RAISERROR('Stock reservation records already exist for this order.', 16, 1);
        END;

        -- Calculates the required payment using the existing payment policy
        DECLARE @PaymentRequirement TABLE
        (
            OrderID BIGINT,
            OrderTotal DECIMAL(12,2),
            RequiresDownpayment BIT,
            RequiredPercentage DECIMAL(5,2),
            RequiredPayment DECIMAL(12,2),
            PaymentRequirement NVARCHAR(50)
        );

        INSERT INTO @PaymentRequirement
        EXEC usp_GetOrderPaymentRequirement
            @OrderID = @OrderID;

        SELECT
            @RequiredPayment = RequiredPayment
        FROM @PaymentRequirement;

        SELECT
            @VerifiedPayments = ISNULL(SUM(Amount), 0)
        FROM Payments
        WHERE OrderID = @OrderID
          AND PaymentStatus = 'Verified';

        IF @VerifiedPayments < @RequiredPayment
        BEGIN
            RAISERROR('Verified payment is insufficient for stock reservation.', 16, 1);
        END;

        -- Processes each order item separately
        DECLARE OrderItemCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT
            OrderItemID,
            ProductID,
            InventoryQuantity
        FROM OrderItems
        WHERE OrderID = @OrderID
          AND PendingQuantity > 0;

        OPEN OrderItemCursor;

        FETCH NEXT FROM OrderItemCursor
        INTO @OrderItemID, @ProductID, @RequestedQuantity;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @AvailableQuantity = 0;
            SET @QuantityToReserve = 0;

            -- Locks the product inventory record to prevent simultaneous reservations
            SELECT
                @AvailableQuantity =
                    QuantityOnHand - QuantityReserved
            FROM ProductInventory WITH (UPDLOCK, HOLDLOCK)
            WHERE ProductID = @ProductID;

            IF @AvailableQuantity IS NULL
            BEGIN
                SET @AvailableQuantity = 0;
            END;

            -- Determines how much stock can be reserved
            IF @AvailableQuantity >= @RequestedQuantity
            BEGIN
                SET @QuantityToReserve = @RequestedQuantity;
                SET @ReservationStatus = 'Reserved';
            END
            ELSE IF @StockPreference = 'PartialDelivery'
                 AND @AvailableQuantity > 0
            BEGIN
                SET @QuantityToReserve = @AvailableQuantity;
                SET @ReservationStatus = 'PartiallyReserved';
                SET @PartialCount = @PartialCount + 1;
                SET @FullyReserved = 0;
            END
            ELSE
            BEGIN
                SET @QuantityToReserve = 0;
                SET @ReservationStatus = 'Unavailable';
                SET @UnavailableCount = @UnavailableCount + 1;
                SET @FullyReserved = 0;
            END;

            -- Creates the reservation record
            SET @ReservationNumber =
                CONCAT('SR-O-', @OrderID, '-', @OrderItemID);

            INSERT INTO StockReservations
            (
                ReservationNumber,
                OrderID,
                OrderItemID,
                ProductID,
                RequestedQuantity,
                ReservedQuantity,
                ReservationStatus,
                ReservedAt,
                ReservationNotes
            )
            VALUES
            (
                @ReservationNumber,
                @OrderID,
                @OrderItemID,
                @ProductID,
                @RequestedQuantity,
                @QuantityToReserve,
                @ReservationStatus,
                CASE
                    WHEN @QuantityToReserve > 0 THEN SYSDATETIME()
                    ELSE NULL
                END,
                CASE
                    WHEN @ReservationStatus = 'Unavailable'
                        THEN 'No available inventory at reservation time.'
                    WHEN @ReservationStatus = 'PartiallyReserved'
                        THEN 'Only part of the requested inventory was available.'
                    ELSE 'Inventory successfully reserved.'
                END
            );

            -- Updates inventory only when stock was actually reserved
            IF @QuantityToReserve > 0
            BEGIN
                UPDATE ProductInventory
                SET
                    QuantityReserved = QuantityReserved + @QuantityToReserve,
                    LastStockUpdated = SYSDATETIME()
                WHERE ProductID = @ProductID;

                INSERT INTO InventoryTransactions
                (
                    ProductID,
                    TransactionType,
                    QuantityChange,
                    QuantityBefore,
                    QuantityAfter,
                    ReferenceType,
                    ReferenceID,
                    Remarks,
                    PerformedBy
                )
                VALUES
                (
                    @ProductID,
                    'StockReserved',
                    @QuantityToReserve,
                    @AvailableQuantity,
                    @AvailableQuantity - @QuantityToReserve,
                    'RegularOrder',
                    @OrderID,
                    'Inventory reserved for a regular customer order.',
                    @PerformedBy
                );

                SET @ReservedCount = @ReservedCount + 1;
            END;

            FETCH NEXT FROM OrderItemCursor
            INTO @OrderItemID, @ProductID, @RequestedQuantity;
        END;

        CLOSE OrderItemCursor;
        DEALLOCATE OrderItemCursor;

        -- Updates the order status based on reservation results
        UPDATE Orders
        SET
            OrderStatus =
                CASE
                    WHEN @FullyReserved = 1
                        THEN 'Processing'
                    WHEN @ReservedCount > 0
                        THEN 'PartiallyFulfilled'
                    ELSE 'AwaitingStock'
                END
        WHERE OrderID = @OrderID;

        COMMIT TRANSACTION;

        SELECT
            @OrderID AS OrderID,
            @VerifiedPayments AS VerifiedPayments,
            @RequiredPayment AS RequiredPayment,
            @ReservedCount AS ItemsWithReservedStock,
            @PartialCount AS PartiallyReservedItems,
            @UnavailableCount AS UnavailableItems,
            CASE
                WHEN @FullyReserved = 1 THEN 'Fully Reserved'
                WHEN @ReservedCount > 0 THEN 'Partially Reserved'
                ELSE 'Awaiting Stock'
            END AS ReservationResult;

    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'OrderItemCursor') >= 0
            CLOSE OrderItemCursor;

        IF CURSOR_STATUS('local', 'OrderItemCursor') > -3
            DEALLOCATE OrderItemCursor;

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Pre-Order Stock Reservation System
-- Reserves available inventory for a pre-order after payment validation
CREATE PROCEDURE usp_ReservePreOrderStock
    @PreOrderID BIGINT,
    @PerformedBy INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @PreOrderTotal DECIMAL(12,2),
        @VerifiedPayments DECIMAL(12,2),
        @RequiredPayment DECIMAL(12,2),
        @RequestedFulfillmentDate DATE,
        @PreOrderStatus NVARCHAR(30),
        @OrderItemID BIGINT,
        @ProductID BIGINT,
        @RequestedQuantity DECIMAL(18,3),
        @AvailableQuantity DECIMAL(18,3),
        @QuantityToReserve DECIMAL(18,3),
        @ReservedCount INT = 0,
        @UnavailableCount INT = 0,
        @PartialCount INT = 0,
        @FullyReserved BIT = 1,
        @ReservationStatus NVARCHAR(25),
        @ReservationNumber NVARCHAR(40);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Locks the pre-order while reservation is being processed
        SELECT
            @PreOrderTotal = PreOrderTotal,
            @RequestedFulfillmentDate = RequestedFulfillmentDate,
            @PreOrderStatus = PreOrderStatus
        FROM PreOrders WITH (UPDLOCK, HOLDLOCK)
        WHERE PreOrderID = @PreOrderID;

        IF @PreOrderTotal IS NULL
        BEGIN
            RAISERROR('Pre-order was not found.', 16, 1);
        END;

        IF @PreOrderStatus NOT IN
        (
            'PendingPayment',
            'Confirmed',
            'Preparing',
            'AwaitingStock'
        )
        BEGIN
            RAISERROR('This pre-order is not eligible for stock reservation.', 16, 1);
        END;

        IF EXISTS
        (
            SELECT 1
            FROM StockReservations
            WHERE PreOrderID = @PreOrderID
        )
        BEGIN
            RAISERROR('Stock reservation records already exist for this pre-order.', 16, 1);
        END;

        -- Calculates the required payment using the existing payment policy
        DECLARE @PaymentRequirement TABLE
        (
            PreOrderID BIGINT,
            PreOrderTotal DECIMAL(12,2),
            RequiresDownpayment BIT,
            RequiredPercentage DECIMAL(5,2),
            RequiredPayment DECIMAL(12,2),
            PaymentRequirement NVARCHAR(50)
        );

        INSERT INTO @PaymentRequirement
        EXEC usp_GetPreOrderPaymentRequirement
            @PreOrderID = @PreOrderID;

        SELECT
            @RequiredPayment = RequiredPayment
        FROM @PaymentRequirement;

        SELECT
            @VerifiedPayments = ISNULL(SUM(Amount), 0)
        FROM Payments
        WHERE PreOrderID = @PreOrderID
          AND PaymentStatus = 'Verified';

        IF @VerifiedPayments < @RequiredPayment
        BEGIN
            RAISERROR('Verified payment is insufficient for pre-order stock reservation.', 16, 1);
        END;

        -- Processes each pre-order item separately
        DECLARE PreOrderItemCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT
            PreOrderItemID,
            ProductID,
            InventoryQuantity
        FROM PreOrderItems
        WHERE PreOrderID = @PreOrderID
          AND PendingQuantity > 0;

        OPEN PreOrderItemCursor;

        FETCH NEXT FROM PreOrderItemCursor
        INTO @OrderItemID, @ProductID, @RequestedQuantity;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @AvailableQuantity = 0;
            SET @QuantityToReserve = 0;

            -- Locks inventory to prevent simultaneous reservations
            SELECT
                @AvailableQuantity =
                    QuantityOnHand - QuantityReserved
            FROM ProductInventory WITH (UPDLOCK, HOLDLOCK)
            WHERE ProductID = @ProductID;

            IF @AvailableQuantity IS NULL
                SET @AvailableQuantity = 0;

            -- Reserves all available stock or records partial availability
            IF @AvailableQuantity >= @RequestedQuantity
            BEGIN
                SET @QuantityToReserve = @RequestedQuantity;
                SET @ReservationStatus = 'Reserved';
            END
            ELSE IF @AvailableQuantity > 0
            BEGIN
                SET @QuantityToReserve = @AvailableQuantity;
                SET @ReservationStatus = 'PartiallyReserved';
                SET @PartialCount = @PartialCount + 1;
                SET @FullyReserved = 0;
            END
            ELSE
            BEGIN
                SET @QuantityToReserve = 0;
                SET @ReservationStatus = 'Unavailable';
                SET @UnavailableCount = @UnavailableCount + 1;
                SET @FullyReserved = 0;
            END;

            -- Creates the pre-order reservation record
            SET @ReservationNumber =
                CONCAT('SR-P-', @PreOrderID, '-', @OrderItemID);

            INSERT INTO StockReservations
            (
                ReservationNumber,
                PreOrderID,
                PreOrderItemID,
                ProductID,
                RequestedQuantity,
                ReservedQuantity,
                ReservationStatus,
                ReservedAt,
                ReservationNotes
            )
            VALUES
            (
                @ReservationNumber,
                @PreOrderID,
                @OrderItemID,
                @ProductID,
                @RequestedQuantity,
                @QuantityToReserve,
                @ReservationStatus,
                CASE
                    WHEN @QuantityToReserve > 0 THEN SYSDATETIME()
                    ELSE NULL
                END,
                CASE
                    WHEN @ReservationStatus = 'Unavailable'
                        THEN 'Stock is not currently available. Restocking or production is required.'
                    WHEN @ReservationStatus = 'PartiallyReserved'
                        THEN 'Only part of the requested stock was available.'
                    ELSE 'Stock reserved for the scheduled pre-order.'
                END
            );

            -- Updates inventory and records the reservation transaction
            IF @QuantityToReserve > 0
            BEGIN
                UPDATE ProductInventory
                SET
                    QuantityReserved = QuantityReserved + @QuantityToReserve,
                    LastStockUpdated = SYSDATETIME()
                WHERE ProductID = @ProductID;

                INSERT INTO InventoryTransactions
                (
                    ProductID,
                    TransactionType,
                    QuantityChange,
                    QuantityBefore,
                    QuantityAfter,
                    ReferenceType,
                    ReferenceID,
                    Remarks,
                    PerformedBy
                )
                VALUES
                (
                    @ProductID,
                    'StockReserved',
                    @QuantityToReserve,
                    @AvailableQuantity,
                    @AvailableQuantity - @QuantityToReserve,
                    'PreOrder',
                    @PreOrderID,
                    'Inventory reserved for a scheduled pre-order.',
                    @PerformedBy
                );

                SET @ReservedCount = @ReservedCount + 1;
            END;

            FETCH NEXT FROM PreOrderItemCursor
            INTO @OrderItemID, @ProductID, @RequestedQuantity;
        END;

        CLOSE PreOrderItemCursor;
        DEALLOCATE PreOrderItemCursor;

        -- Updates the pre-order status according to stock availability
        UPDATE PreOrders
        SET
            PreOrderStatus =
                CASE
                    WHEN @FullyReserved = 1
                        THEN 'Confirmed'
                    WHEN @ReservedCount > 0
                        THEN 'Preparing'
                    ELSE 'AwaitingStock'
                END
        WHERE PreOrderID = @PreOrderID;

        COMMIT TRANSACTION;

        SELECT
            @PreOrderID AS PreOrderID,
            @RequestedFulfillmentDate AS RequestedFulfillmentDate,
            @VerifiedPayments AS VerifiedPayments,
            @RequiredPayment AS RequiredPayment,
            @ReservedCount AS ItemsWithReservedStock,
            @PartialCount AS PartiallyReservedItems,
            @UnavailableCount AS UnavailableItems,
            CASE
                WHEN @FullyReserved = 1 THEN 'Fully Reserved'
                WHEN @ReservedCount > 0 THEN 'Partially Reserved'
                ELSE 'Awaiting Stock'
            END AS ReservationResult;

    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'PreOrderItemCursor') >= 0
            CLOSE PreOrderItemCursor;

        IF CURSOR_STATUS('local', 'PreOrderItemCursor') > -3
            DEALLOCATE PreOrderItemCursor;

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Stock Release and Reservation Expiration System
-- Releases unused reserved inventory for a regular order or pre-order
CREATE PROCEDURE usp_ReleaseStockReservation
    @StockReservationID BIGINT,
    @PerformedBy INT = NULL,
    @ReleaseReason NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @ProductID BIGINT,
        @OrderID BIGINT,
        @PreOrderID BIGINT,
        @ReservedQuantity DECIMAL(18,3),
        @ReleasedQuantity DECIMAL(18,3),
        @FulfilledQuantity DECIMAL(18,3),
        @ActiveReservedQuantity DECIMAL(18,3),
        @QuantityOnHand DECIMAL(18,3),
        @QuantityReserved DECIMAL(18,3),
        @PreviousStatus NVARCHAR(25);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @ProductID = ProductID,
            @OrderID = OrderID,
            @PreOrderID = PreOrderID,
            @ReservedQuantity = ReservedQuantity,
            @ReleasedQuantity = ReleasedQuantity,
            @FulfilledQuantity = FulfilledQuantity,
            @PreviousStatus = ReservationStatus
        FROM StockReservations WITH (UPDLOCK, HOLDLOCK)
        WHERE StockReservationID = @StockReservationID;

        IF @ProductID IS NULL
        BEGIN
            RAISERROR('Stock reservation was not found.', 16, 1);
        END;

        SET @ActiveReservedQuantity =
            @ReservedQuantity - @ReleasedQuantity - @FulfilledQuantity;

        IF @ActiveReservedQuantity <= 0
        BEGIN
            RAISERROR('This reservation has no remaining stock to release.', 16, 1);
        END;

        -- Locks the product inventory record
        SELECT
            @QuantityOnHand = QuantityOnHand,
            @QuantityReserved = QuantityReserved
        FROM ProductInventory WITH (UPDLOCK, HOLDLOCK)
        WHERE ProductID = @ProductID;

        IF @QuantityReserved < @ActiveReservedQuantity
        BEGIN
            RAISERROR('Inventory reservation balance is inconsistent.', 16, 1);
        END;

        -- Releases the reserved inventory
        UPDATE ProductInventory
        SET
            QuantityReserved = QuantityReserved - @ActiveReservedQuantity,
            LastStockUpdated = SYSDATETIME()
        WHERE ProductID = @ProductID;

        -- Records the release transaction
        INSERT INTO InventoryTransactions
        (
            ProductID,
            TransactionType,
            QuantityChange,
            QuantityBefore,
            QuantityAfter,
            ReferenceType,
            ReferenceID,
            Remarks,
            PerformedBy
        )
        VALUES
        (
            @ProductID,
            'StockReleased',
            @ActiveReservedQuantity,
            @QuantityOnHand - @QuantityReserved,
            @QuantityOnHand - @QuantityReserved + @ActiveReservedQuantity,
            CASE
                WHEN @OrderID IS NOT NULL THEN 'RegularOrder'
                ELSE 'PreOrder'
            END,
            COALESCE(@OrderID, @PreOrderID),
            ISNULL(@ReleaseReason, 'Reserved inventory released.'),
            @PerformedBy
        );

        -- Updates the reservation record
        UPDATE StockReservations
        SET
            ReleasedQuantity = ReleasedQuantity + @ActiveReservedQuantity,
            ReservationStatus =
                CASE
                    WHEN FulfilledQuantity > 0
                        THEN 'PartiallyFulfilled'
                    ELSE 'Released'
                END,
            ReleasedAt = SYSDATETIME(),
            ReservationNotes =
                CASE
                    WHEN @ReleaseReason IS NULL THEN ReservationNotes
                    WHEN ReservationNotes IS NULL THEN @ReleaseReason
                    ELSE ReservationNotes + CHAR(13) + CHAR(10) + @ReleaseReason
                END,
            LastModified = SYSDATETIME()
        WHERE StockReservationID = @StockReservationID;

        COMMIT TRANSACTION;

        SELECT
            @StockReservationID AS StockReservationID,
            @ProductID AS ProductID,
            @ActiveReservedQuantity AS ReleasedQuantity,
            'Stock successfully released.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Releases all remaining reserved inventory for a regular order
CREATE PROCEDURE usp_ReleaseOrderStock
    @OrderID BIGINT,
    @PerformedBy INT = NULL,
    @ReleaseReason NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @StockReservationID BIGINT;

    DECLARE ReservationCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT StockReservationID
    FROM StockReservations
    WHERE OrderID = @OrderID
      AND ReservedQuantity > ReleasedQuantity + FulfilledQuantity
      AND ReservationStatus IN
      (
          'Reserved',
          'PartiallyReserved',
          'PartiallyReleased',
          'PartiallyFulfilled'
      );

    OPEN ReservationCursor;

    FETCH NEXT FROM ReservationCursor
    INTO @StockReservationID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC usp_ReleaseStockReservation
            @StockReservationID = @StockReservationID,
            @PerformedBy = @PerformedBy,
            @ReleaseReason = @ReleaseReason;

        FETCH NEXT FROM ReservationCursor
        INTO @StockReservationID;
    END;

    CLOSE ReservationCursor;
    DEALLOCATE ReservationCursor;
END;
GO

-- Releases all remaining reserved inventory for a pre-order
CREATE PROCEDURE usp_ReleasePreOrderStock
    @PreOrderID BIGINT,
    @PerformedBy INT = NULL,
    @ReleaseReason NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @StockReservationID BIGINT;

    DECLARE ReservationCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT StockReservationID
    FROM StockReservations
    WHERE PreOrderID = @PreOrderID
      AND ReservedQuantity > ReleasedQuantity + FulfilledQuantity
      AND ReservationStatus IN
      (
          'Reserved',
          'PartiallyReserved',
          'PartiallyReleased',
          'PartiallyFulfilled'
      );

    OPEN ReservationCursor;

    FETCH NEXT FROM ReservationCursor
    INTO @StockReservationID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC usp_ReleaseStockReservation
            @StockReservationID = @StockReservationID,
            @PerformedBy = @PerformedBy,
            @ReleaseReason = @ReleaseReason;

        FETCH NEXT FROM ReservationCursor
        INTO @StockReservationID;
    END;

    CLOSE ReservationCursor;
    DEALLOCATE ReservationCursor;
END;
GO

-- Automatically releases reservations that have passed their expiration date
CREATE PROCEDURE usp_ExpireStockReservations
    @PerformedBy INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @StockReservationID BIGINT,
        @ExpiredCount INT = 0;

    DECLARE ExpirationCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT StockReservationID
    FROM StockReservations
    WHERE ExpiresAt IS NOT NULL
      AND ExpiresAt <= SYSDATETIME()
      AND ReservedQuantity > ReleasedQuantity + FulfilledQuantity
      AND ReservationStatus IN
      (
          'Reserved',
          'PartiallyReserved',
          'PartiallyReleased',
          'PartiallyFulfilled'
      );

    OPEN ExpirationCursor;

    FETCH NEXT FROM ExpirationCursor
    INTO @StockReservationID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC usp_ReleaseStockReservation
            @StockReservationID = @StockReservationID,
            @PerformedBy = @PerformedBy,
            @ReleaseReason = 'Reservation expired. Reserved inventory returned to available stock.';

        UPDATE StockReservations
        SET
            ReservationStatus = 'Expired',
            LastModified = SYSDATETIME()
        WHERE StockReservationID = @StockReservationID
          AND ReleasedQuantity = ReservedQuantity - FulfilledQuantity;

        SET @ExpiredCount = @ExpiredCount + 1;

        FETCH NEXT FROM ExpirationCursor
        INTO @StockReservationID;
    END;

    CLOSE ExpirationCursor;
    DEALLOCATE ExpirationCursor;

    SELECT
        @ExpiredCount AS ExpiredReservations,
        'Reservation expiration process completed.' AS ResultMessage;
END;
GO

-- Displays active reservations approaching their expiration date
CREATE VIEW vw_ExpiringStockReservations
AS
SELECT
    SR.StockReservationID,
    SR.ReservationNumber,
    SR.OrderID,
    O.OrderNumber,
    SR.PreOrderID,
    PO.PreOrderNumber,
    SR.ProductID,
    P.ProductName,
    SR.ReservedQuantity,
    SR.ReleasedQuantity,
    SR.FulfilledQuantity,

    SR.ReservedQuantity
        - SR.ReleasedQuantity
        - SR.FulfilledQuantity AS ActiveReservedQuantity,

    SR.ReservedAt,
    SR.ExpiresAt,

    CASE
        WHEN SR.ExpiresAt <= SYSDATETIME()
            THEN 'Expired'
        WHEN SR.ExpiresAt <= DATEADD(HOUR, 24, SYSDATETIME())
            THEN 'Expires Within 24 Hours'
        WHEN SR.ExpiresAt <= DATEADD(DAY, 3, SYSDATETIME())
            THEN 'Expires Within 3 Days'
        ELSE 'Active'
    END AS ExpirationStatus

FROM StockReservations SR

INNER JOIN Products P
    ON SR.ProductID = P.ProductID

LEFT JOIN Orders O
    ON SR.OrderID = O.OrderID

LEFT JOIN PreOrders PO
    ON SR.PreOrderID = PO.PreOrderID

WHERE SR.ExpiresAt IS NOT NULL
  AND SR.ReservedQuantity > SR.ReleasedQuantity + SR.FulfilledQuantity
  AND SR.ReservationStatus IN
  (
      'Reserved',
      'PartiallyReserved',
      'PartiallyReleased',
      'PartiallyFulfilled'
  );
GO

-- Stock Fulfillment
-- Fulfills reserved inventory for a regular order or pre-order
CREATE PROCEDURE usp_FulfillStockReservation
    @StockReservationID BIGINT,
    @QuantityToFulfill DECIMAL(18,3),
    @PerformedBy INT = NULL,
    @FulfillmentReference NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @ProductID BIGINT,
        @OrderID BIGINT,
        @PreOrderID BIGINT,
        @OrderItemID BIGINT,
        @PreOrderItemID BIGINT,
        @RequestedQuantity DECIMAL(18,3),
        @ReservedQuantity DECIMAL(18,3),
        @ReleasedQuantity DECIMAL(18,3),
        @FulfilledQuantity DECIMAL(18,3),
        @ActiveReservedQuantity DECIMAL(18,3),
        @QuantityOnHand DECIMAL(18,3),
        @QuantityReserved DECIMAL(18,3),
        @NewFulfilledQuantity DECIMAL(18,3),
        @NewReservationStatus NVARCHAR(25);

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @QuantityToFulfill IS NULL OR @QuantityToFulfill <= 0
        BEGIN
            RAISERROR('Fulfillment quantity must be greater than zero.', 16, 1);
        END;

        -- Locks the reservation record
        SELECT
            @ProductID = ProductID,
            @OrderID = OrderID,
            @PreOrderID = PreOrderID,
            @OrderItemID = OrderItemID,
            @PreOrderItemID = PreOrderItemID,
            @RequestedQuantity = RequestedQuantity,
            @ReservedQuantity = ReservedQuantity,
            @ReleasedQuantity = ReleasedQuantity,
            @FulfilledQuantity = FulfilledQuantity
        FROM StockReservations WITH (UPDLOCK, HOLDLOCK)
        WHERE StockReservationID = @StockReservationID;

        IF @ProductID IS NULL
        BEGIN
            RAISERROR('Stock reservation was not found.', 16, 1);
        END;

        SET @ActiveReservedQuantity =
            @ReservedQuantity - @ReleasedQuantity - @FulfilledQuantity;

        IF @QuantityToFulfill > @ActiveReservedQuantity
        BEGIN
            RAISERROR('Fulfillment quantity exceeds the remaining reserved quantity.', 16, 1);
        END;

        -- Locks the product inventory
        SELECT
            @QuantityOnHand = QuantityOnHand,
            @QuantityReserved = QuantityReserved
        FROM ProductInventory WITH (UPDLOCK, HOLDLOCK)
        WHERE ProductID = @ProductID;

        IF @QuantityOnHand IS NULL
        BEGIN
            RAISERROR('Product inventory record was not found.', 16, 1);
        END;

        IF @QuantityOnHand < @QuantityToFulfill
           OR @QuantityReserved < @QuantityToFulfill
        BEGIN
            RAISERROR('Physical inventory or reserved inventory is insufficient.', 16, 1);
        END;

        -- Validates the linked order item
        IF @OrderItemID IS NOT NULL
        BEGIN
            IF NOT EXISTS
            (
                SELECT 1
                FROM OrderItems WITH (UPDLOCK, HOLDLOCK)
                WHERE OrderItemID = @OrderItemID
                  AND OrderID = @OrderID
                  AND ProductID = @ProductID
                  AND Quantity - FulfilledQuantity - CancelledQuantity
                      >= @QuantityToFulfill
            )
            BEGIN
                RAISERROR('Regular order item cannot accept this fulfillment quantity.', 16, 1);
            END;
        END;

        -- Validates the linked pre-order item
        IF @PreOrderItemID IS NOT NULL
        BEGIN
            IF NOT EXISTS
            (
                SELECT 1
                FROM PreOrderItems WITH (UPDLOCK, HOLDLOCK)
                WHERE PreOrderItemID = @PreOrderItemID
                  AND PreOrderID = @PreOrderID
                  AND ProductID = @ProductID
                  AND Quantity - FulfilledQuantity - CancelledQuantity
                      >= @QuantityToFulfill
            )
            BEGIN
                RAISERROR('Pre-order item cannot accept this fulfillment quantity.', 16, 1);
            END;
        END;

        -- Deducts physical stock and reduces reserved stock
        UPDATE ProductInventory
        SET
            QuantityOnHand = QuantityOnHand - @QuantityToFulfill,
            QuantityReserved = QuantityReserved - @QuantityToFulfill,
            LastStockUpdated = SYSDATETIME()
        WHERE ProductID = @ProductID;

        -- Records the actual stock fulfillment transaction
        INSERT INTO InventoryTransactions
        (
            ProductID,
            TransactionType,
            QuantityChange,
            QuantityBefore,
            QuantityAfter,
            ReferenceType,
            ReferenceID,
            Remarks,
            PerformedBy
        )
        VALUES
        (
            @ProductID,
            'StockFulfilled',
            -@QuantityToFulfill,
            @QuantityOnHand,
            @QuantityOnHand - @QuantityToFulfill,
            CASE
                WHEN @OrderID IS NOT NULL THEN 'RegularOrder'
                ELSE 'PreOrder'
            END,
            COALESCE(@OrderID, @PreOrderID),
            CONCAT(
                'Reserved inventory fulfilled.',
                CASE
                    WHEN @FulfillmentReference IS NOT NULL
                        THEN CONCAT(' Reference: ', @FulfillmentReference)
                    ELSE ''
                END
            ),
            @PerformedBy
        );

        -- Updates the regular order item
        IF @OrderItemID IS NOT NULL
        BEGIN
            UPDATE OrderItems
            SET FulfilledQuantity = FulfilledQuantity + @QuantityToFulfill
            WHERE OrderItemID = @OrderItemID;
        END;

        -- Updates the pre-order item
        IF @PreOrderItemID IS NOT NULL
        BEGIN
            UPDATE PreOrderItems
            SET FulfilledQuantity = FulfilledQuantity + @QuantityToFulfill
            WHERE PreOrderItemID = @PreOrderItemID;
        END;

        -- Updates the stock reservation record
        SET @NewFulfilledQuantity =
            @FulfilledQuantity + @QuantityToFulfill;

        SET @NewReservationStatus =
            CASE
                WHEN @NewFulfilledQuantity >= @RequestedQuantity
                     AND @ReleasedQuantity = 0
                    THEN 'Fulfilled'
                WHEN @NewFulfilledQuantity > 0
                    THEN 'PartiallyFulfilled'
                ELSE 'Reserved'
            END;

        UPDATE StockReservations
        SET
            FulfilledQuantity = @NewFulfilledQuantity,
            ReservationStatus = @NewReservationStatus,
            CompletedAt =
                CASE
                    WHEN @NewReservationStatus = 'Fulfilled'
                        THEN SYSDATETIME()
                    ELSE CompletedAt
                END,
            LastModified = SYSDATETIME()
        WHERE StockReservationID = @StockReservationID;

        -- Updates the regular order status
        IF @OrderID IS NOT NULL
        BEGIN
            UPDATE Orders
            SET OrderStatus =
                CASE
                    WHEN NOT EXISTS
                    (
                        SELECT 1
                        FROM OrderItems
                        WHERE OrderID = @OrderID
                          AND FulfilledQuantity + CancelledQuantity < Quantity
                    )
                        THEN 'Completed'
                    WHEN EXISTS
                    (
                        SELECT 1
                        FROM OrderItems
                        WHERE OrderID = @OrderID
                          AND FulfilledQuantity > 0
                    )
                        THEN 'PartiallyFulfilled'
                    ELSE OrderStatus
                END
            WHERE OrderID = @OrderID;
        END;

        -- Updates the pre-order status
        IF @PreOrderID IS NOT NULL
        BEGIN
            UPDATE PreOrders
            SET PreOrderStatus =
                CASE
                    WHEN NOT EXISTS
                    (
                        SELECT 1
                        FROM PreOrderItems
                        WHERE PreOrderID = @PreOrderID
                          AND FulfilledQuantity + CancelledQuantity < Quantity
                    )
                        THEN 'Completed'
                    WHEN EXISTS
                    (
                        SELECT 1
                        FROM PreOrderItems
                        WHERE PreOrderID = @PreOrderID
                          AND FulfilledQuantity > 0
                    )
                        THEN 'PartiallyFulfilled'
                    ELSE PreOrderStatus
                END
            WHERE PreOrderID = @PreOrderID;
        END;

        COMMIT TRANSACTION;

        SELECT
            @StockReservationID AS StockReservationID,
            @ProductID AS ProductID,
            @QuantityToFulfill AS QuantityFulfilled,
            @NewFulfilledQuantity AS TotalFulfilledQuantity,
            @NewReservationStatus AS ReservationStatus,
            'Stock fulfillment completed successfully.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE VIEW vw_OrderItemFulfillmentProgress
AS

SELECT
    'Regular Order' AS OrderType,
    O.OrderID AS ParentOrderID,
    O.OrderNumber AS ParentOrderNumber,
    OI.OrderItemID AS OrderItemID,
    OI.ProductID,
    OI.ProductNameSnapshot AS ProductName,
    OI.Quantity AS OrderedQuantity,
    OI.FulfilledQuantity,
    OI.CancelledQuantity,
    OI.PendingQuantity,

    ISNULL(SUM(SR.ReservedQuantity), 0) AS TotalReservedQuantity,

    ISNULL(SUM(SR.ReleasedQuantity), 0) AS TotalReleasedQuantity,

    ISNULL(SUM(
        SR.ReservedQuantity
        - SR.ReleasedQuantity
        - SR.FulfilledQuantity
    ), 0) AS ActiveReservedQuantity,

    CASE
        WHEN OI.FulfilledQuantity + OI.CancelledQuantity >= OI.Quantity
            THEN 'Completed'
        WHEN OI.FulfilledQuantity > 0
            THEN 'Partially Fulfilled'
        WHEN ISNULL(SUM(SR.ReservedQuantity), 0) > 0
            THEN 'Reserved'
        ELSE 'Awaiting Stock'
    END AS FulfillmentProgress

FROM Orders O
INNER JOIN OrderItems OI
    ON O.OrderID = OI.OrderID
LEFT JOIN StockReservations SR
    ON OI.OrderItemID = SR.OrderItemID
GROUP BY
    O.OrderID,
    O.OrderNumber,
    OI.OrderItemID,
    OI.ProductID,
    OI.ProductNameSnapshot,
    OI.Quantity,
    OI.FulfilledQuantity,
    OI.CancelledQuantity,
    OI.PendingQuantity

UNION ALL

SELECT
    'Pre-Order',
    PO.PreOrderID,
    PO.PreOrderNumber,
    POI.PreOrderItemID,
    POI.ProductID,
    POI.ProductNameSnapshot,
    POI.Quantity,
    POI.FulfilledQuantity,
    POI.CancelledQuantity,
    POI.PendingQuantity,

    ISNULL(SUM(SR.ReservedQuantity), 0),

    ISNULL(SUM(SR.ReleasedQuantity), 0),

    ISNULL(SUM(
        SR.ReservedQuantity
        - SR.ReleasedQuantity
        - SR.FulfilledQuantity
    ), 0),

    CASE
        WHEN POI.FulfilledQuantity + POI.CancelledQuantity >= POI.Quantity
            THEN 'Completed'
        WHEN POI.FulfilledQuantity > 0
            THEN 'Partially Fulfilled'
        WHEN ISNULL(SUM(SR.ReservedQuantity), 0) > 0
            THEN 'Reserved'
        ELSE 'Awaiting Stock'
    END

FROM PreOrders PO
INNER JOIN PreOrderItems POI
    ON PO.PreOrderID = POI.PreOrderID
LEFT JOIN StockReservations SR
    ON POI.PreOrderItemID = SR.PreOrderItemID
GROUP BY
    PO.PreOrderID,
    PO.PreOrderNumber,
    POI.PreOrderItemID,
    POI.ProductID,
    POI.ProductNameSnapshot,
    POI.Quantity,
    POI.FulfilledQuantity,
    POI.CancelledQuantity,
    POI.PendingQuantity;
GO

-- Stock Fulfillment System
-- Deducts reserved inventory when a regular order is fulfilled
CREATE PROCEDURE usp_CompleteOrderFulfillment
    @OrderID BIGINT,
    @PerformedBy INT = NULL,
    @FulfillmentNotes NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @StockReservationID BIGINT,
        @OrderItemID BIGINT,
        @ProductID BIGINT,
        @QuantityToFulfill DECIMAL(18,3),
        @QuantityOnHand DECIMAL(18,3),
        @QuantityReserved DECIMAL(18,3),
        @OrderStatus NVARCHAR(30),
        @FulfilledItems INT = 0,
        @FulfilledQuantityTotal DECIMAL(18,3) = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @OrderStatus = OrderStatus
        FROM Orders WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID;

        IF @OrderStatus IS NULL
        BEGIN
            RAISERROR('Order was not found.', 16, 1);
        END;

        IF @OrderStatus IN ('Cancelled', 'CancellationRequested', 'OnHold')
        BEGIN
            RAISERROR('This order cannot be fulfilled in its current status.', 16, 1);
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM StockReservations
            WHERE OrderID = @OrderID
              AND ReservedQuantity > ReleasedQuantity + FulfilledQuantity
        )
        BEGIN
            RAISERROR('No active reserved stock is available for fulfillment.', 16, 1);
        END;

        DECLARE FulfillmentCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT
            StockReservationID,
            OrderItemID,
            ProductID,
            ReservedQuantity - ReleasedQuantity - FulfilledQuantity
        FROM StockReservations WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID
          AND ReservedQuantity > ReleasedQuantity + FulfilledQuantity
          AND ReservationStatus IN
          (
              'Reserved',
              'PartiallyReserved',
              'PartiallyReleased',
              'PartiallyFulfilled'
          );

        OPEN FulfillmentCursor;

        FETCH NEXT FROM FulfillmentCursor
        INTO
            @StockReservationID,
            @OrderItemID,
            @ProductID,
            @QuantityToFulfill;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT
                @QuantityOnHand = QuantityOnHand,
                @QuantityReserved = QuantityReserved
            FROM ProductInventory WITH (UPDLOCK, HOLDLOCK)
            WHERE ProductID = @ProductID;

            IF @QuantityOnHand IS NULL
            BEGIN
                RAISERROR('Product inventory record was not found.', 16, 1);
            END;

            IF @QuantityOnHand < @QuantityToFulfill
               OR @QuantityReserved < @QuantityToFulfill
            BEGIN
                RAISERROR('Physical inventory and reserved inventory do not match.', 16, 1);
            END;

            -- Deducts the fulfilled stock from physical inventory
            UPDATE ProductInventory
            SET
                QuantityOnHand = QuantityOnHand - @QuantityToFulfill,
                QuantityReserved = QuantityReserved - @QuantityToFulfill,
                LastStockUpdated = SYSDATETIME()
            WHERE ProductID = @ProductID;

            -- Updates the reservation fulfillment balance
            UPDATE StockReservations
            SET
                FulfilledQuantity = FulfilledQuantity + @QuantityToFulfill,
                ReservationStatus =
                    CASE
                        WHEN ReleasedQuantity + FulfilledQuantity + @QuantityToFulfill
                             >= ReservedQuantity
                        THEN
                            CASE
                                WHEN ReleasedQuantity > 0 THEN 'PartiallyReleased'
                                ELSE 'Fulfilled'
                            END
                        ELSE 'PartiallyFulfilled'
                    END,
                CompletedAt =
                    CASE
                        WHEN ReleasedQuantity + FulfilledQuantity + @QuantityToFulfill
                             >= ReservedQuantity
                        THEN SYSDATETIME()
                        ELSE CompletedAt
                    END,
                LastModified = SYSDATETIME()
            WHERE StockReservationID = @StockReservationID;

            -- Updates the order item's fulfilled quantity
            UPDATE OrderItems
            SET
                FulfilledQuantity = FulfilledQuantity + @QuantityToFulfill
            WHERE OrderItemID = @OrderItemID
              AND OrderID = @OrderID
              AND FulfilledQuantity + @QuantityToFulfill
                  <= Quantity - CancelledQuantity;

            IF @@ROWCOUNT = 0
            BEGIN
                RAISERROR('Order item fulfillment quantity exceeds its remaining quantity.', 16, 1);
            END;

            -- Records the physical inventory deduction
            INSERT INTO InventoryTransactions
            (
                ProductID,
                TransactionType,
                QuantityChange,
                QuantityBefore,
                QuantityAfter,
                ReferenceType,
                ReferenceID,
                Remarks,
                PerformedBy
            )
            VALUES
            (
                @ProductID,
                'StockFulfilled',
                -@QuantityToFulfill,
                @QuantityOnHand,
                @QuantityOnHand - @QuantityToFulfill,
                'RegularOrder',
                @OrderID,
                ISNULL(@FulfillmentNotes, 'Reserved stock fulfilled for regular order.'),
                @PerformedBy
            );

            SET @FulfilledItems = @FulfilledItems + 1;
            SET @FulfilledQuantityTotal =
                @FulfilledQuantityTotal + @QuantityToFulfill;

            FETCH NEXT FROM FulfillmentCursor
            INTO
                @StockReservationID,
                @OrderItemID,
                @ProductID,
                @QuantityToFulfill;
        END;

        CLOSE FulfillmentCursor;
        DEALLOCATE FulfillmentCursor;

        -- Updates order status based on remaining quantities
        UPDATE Orders
        SET OrderStatus =
            CASE
                WHEN NOT EXISTS
                (
                    SELECT 1
                    FROM OrderItems
                    WHERE OrderID = @OrderID
                      AND PendingQuantity > 0
                )
                THEN 'Completed'
                WHEN EXISTS
                (
                    SELECT 1
                    FROM OrderItems
                    WHERE OrderID = @OrderID
                      AND FulfilledQuantity > 0
                )
                THEN 'PartiallyFulfilled'
                ELSE 'AwaitingStock'
            END
        WHERE OrderID = @OrderID;

        COMMIT TRANSACTION;

        SELECT
            @OrderID AS OrderID,
            @FulfilledItems AS ItemsFulfilled,
            @FulfilledQuantityTotal AS TotalQuantityFulfilled,
            'Order stock fulfillment completed.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'FulfillmentCursor') >= 0
            CLOSE FulfillmentCursor;

        IF CURSOR_STATUS('local', 'FulfillmentCursor') > -3
            DEALLOCATE FulfillmentCursor;

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Shows fulfillment progress for each regular order item
CREATE VIEW vw_OrderStockFulfillment
AS
SELECT
    O.OrderID,
    O.OrderNumber,
    O.OrderStatus,
    OI.OrderItemID,
    OI.ProductID,
    OI.ProductNameSnapshot,
    OI.Quantity AS OrderedQuantity,
    OI.FulfilledQuantity,
    OI.CancelledQuantity,
    OI.PendingQuantity,

    ISNULL(SUM(SR.ReservedQuantity), 0) AS TotalReservedQuantity,
    ISNULL(SUM(SR.ReleasedQuantity), 0) AS TotalReleasedQuantity,

    CASE
        WHEN OI.PendingQuantity = 0 THEN 'Fulfilled'
        WHEN OI.FulfilledQuantity > 0 THEN 'Partially Fulfilled'
        WHEN ISNULL(SUM(SR.ReservedQuantity), 0) > 0
            THEN 'Reserved'
        ELSE 'Awaiting Stock'
    END AS FulfillmentStatus

FROM Orders O
INNER JOIN OrderItems OI
    ON O.OrderID = OI.OrderID
LEFT JOIN StockReservations SR
    ON OI.OrderItemID = SR.OrderItemID

GROUP BY
    O.OrderID,
    O.OrderNumber,
    O.OrderStatus,
    OI.OrderItemID,
    OI.ProductID,
    OI.ProductNameSnapshot,
    OI.Quantity,
    OI.FulfilledQuantity,
    OI.CancelledQuantity,
    OI.PendingQuantity;
GO

-- Pre-Order Stock Fulfillment System
-- Deducts reserved inventory when a pre-order is fulfilled
CREATE PROCEDURE usp_CompletePreOrderFulfillment
    @PreOrderID BIGINT,
    @PerformedBy INT = NULL,
    @FulfillmentNotes NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @StockReservationID BIGINT,
        @PreOrderItemID BIGINT,
        @ProductID BIGINT,
        @QuantityToFulfill DECIMAL(18,3),
        @QuantityOnHand DECIMAL(18,3),
        @QuantityReserved DECIMAL(18,3),
        @PreOrderStatus NVARCHAR(30),
        @RequestedFulfillmentDate DATE,
        @FulfilledItems INT = 0,
        @FulfilledQuantityTotal DECIMAL(18,3) = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @PreOrderStatus = PreOrderStatus,
            @RequestedFulfillmentDate = RequestedFulfillmentDate
        FROM PreOrders WITH (UPDLOCK, HOLDLOCK)
        WHERE PreOrderID = @PreOrderID;

        IF @PreOrderStatus IS NULL
        BEGIN
            RAISERROR('Pre-order was not found.', 16, 1);
        END;

        IF @PreOrderStatus IN
        (
            'Cancelled',
            'CancellationRequested',
            'OnHold',
            'Expired'
        )
        BEGIN
            RAISERROR('This pre-order cannot be fulfilled in its current status.', 16, 1);
        END;

        IF @RequestedFulfillmentDate > CAST(SYSDATETIME() AS DATE)
        BEGIN
            RAISERROR('The requested fulfillment date has not arrived yet.', 16, 1);
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM StockReservations
            WHERE PreOrderID = @PreOrderID
              AND ReservedQuantity > ReleasedQuantity + FulfilledQuantity
        )
        BEGIN
            RAISERROR('No active reserved stock is available for fulfillment.', 16, 1);
        END;

        DECLARE PreOrderFulfillmentCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT
            StockReservationID,
            PreOrderItemID,
            ProductID,
            ReservedQuantity - ReleasedQuantity - FulfilledQuantity
        FROM StockReservations WITH (UPDLOCK, HOLDLOCK)
        WHERE PreOrderID = @PreOrderID
          AND ReservedQuantity > ReleasedQuantity + FulfilledQuantity
          AND ReservationStatus IN
          (
              'Reserved',
              'PartiallyReserved',
              'PartiallyReleased',
              'PartiallyFulfilled'
          );

        OPEN PreOrderFulfillmentCursor;

        FETCH NEXT FROM PreOrderFulfillmentCursor
        INTO
            @StockReservationID,
            @PreOrderItemID,
            @ProductID,
            @QuantityToFulfill;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT
                @QuantityOnHand = QuantityOnHand,
                @QuantityReserved = QuantityReserved
            FROM ProductInventory WITH (UPDLOCK, HOLDLOCK)
            WHERE ProductID = @ProductID;

            IF @QuantityOnHand IS NULL
            BEGIN
                RAISERROR('Product inventory record was not found.', 16, 1);
            END;

            IF @QuantityOnHand < @QuantityToFulfill
               OR @QuantityReserved < @QuantityToFulfill
            BEGIN
                RAISERROR('Physical inventory and reserved inventory do not match.', 16, 1);
            END;

            -- Deducts fulfilled stock from physical inventory
            UPDATE ProductInventory
            SET
                QuantityOnHand = QuantityOnHand - @QuantityToFulfill,
                QuantityReserved = QuantityReserved - @QuantityToFulfill,
                LastStockUpdated = SYSDATETIME()
            WHERE ProductID = @ProductID;

            -- Updates the stock reservation
            UPDATE StockReservations
            SET
                FulfilledQuantity = FulfilledQuantity + @QuantityToFulfill,
                ReservationStatus =
                    CASE
                        WHEN ReleasedQuantity + FulfilledQuantity + @QuantityToFulfill
                             >= ReservedQuantity
                        THEN
                            CASE
                                WHEN ReleasedQuantity > 0 THEN 'PartiallyReleased'
                                ELSE 'Fulfilled'
                            END
                        ELSE 'PartiallyFulfilled'
                    END,
                CompletedAt =
                    CASE
                        WHEN ReleasedQuantity + FulfilledQuantity + @QuantityToFulfill
                             >= ReservedQuantity
                        THEN SYSDATETIME()
                        ELSE CompletedAt
                    END,
                LastModified = SYSDATETIME()
            WHERE StockReservationID = @StockReservationID;

            -- Updates the pre-order item's fulfilled quantity
            UPDATE PreOrderItems
            SET
                FulfilledQuantity = FulfilledQuantity + @QuantityToFulfill
            WHERE PreOrderItemID = @PreOrderItemID
              AND PreOrderID = @PreOrderID
              AND FulfilledQuantity + @QuantityToFulfill
                  <= Quantity - CancelledQuantity;

            IF @@ROWCOUNT = 0
            BEGIN
                RAISERROR('Pre-order item fulfillment quantity exceeds its remaining quantity.', 16, 1);
            END;

            -- Records physical inventory deduction
            INSERT INTO InventoryTransactions
            (
                ProductID,
                TransactionType,
                QuantityChange,
                QuantityBefore,
                QuantityAfter,
                ReferenceType,
                ReferenceID,
                Remarks,
                PerformedBy
            )
            VALUES
            (
                @ProductID,
                'StockFulfilled',
                -@QuantityToFulfill,
                @QuantityOnHand,
                @QuantityOnHand - @QuantityToFulfill,
                'PreOrder',
                @PreOrderID,
                ISNULL(@FulfillmentNotes, 'Reserved stock fulfilled for scheduled pre-order.'),
                @PerformedBy
            );

            SET @FulfilledItems = @FulfilledItems + 1;
            SET @FulfilledQuantityTotal =
                @FulfilledQuantityTotal + @QuantityToFulfill;

            FETCH NEXT FROM PreOrderFulfillmentCursor
            INTO
                @StockReservationID,
                @PreOrderItemID,
                @ProductID,
                @QuantityToFulfill;
        END;

        CLOSE PreOrderFulfillmentCursor;
        DEALLOCATE PreOrderFulfillmentCursor;

        -- Updates pre-order status based on remaining quantities
        UPDATE PreOrders
        SET PreOrderStatus =
            CASE
                WHEN NOT EXISTS
                (
                    SELECT 1
                    FROM PreOrderItems
                    WHERE PreOrderID = @PreOrderID
                      AND PendingQuantity > 0
                )
                THEN 'Completed'
                WHEN EXISTS
                (
                    SELECT 1
                    FROM PreOrderItems
                    WHERE PreOrderID = @PreOrderID
                      AND FulfilledQuantity > 0
                )
                THEN 'PartiallyFulfilled'
                ELSE 'AwaitingStock'
            END
        WHERE PreOrderID = @PreOrderID;

        COMMIT TRANSACTION;

        SELECT
            @PreOrderID AS PreOrderID,
            @RequestedFulfillmentDate AS RequestedFulfillmentDate,
            @FulfilledItems AS ItemsFulfilled,
            @FulfilledQuantityTotal AS TotalQuantityFulfilled,
            'Pre-order stock fulfillment completed.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'PreOrderFulfillmentCursor') >= 0
            CLOSE PreOrderFulfillmentCursor;

        IF CURSOR_STATUS('local', 'PreOrderFulfillmentCursor') > -3
            DEALLOCATE PreOrderFulfillmentCursor;

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Shows reserved, fulfilled, released, and remaining pre-order quantities
CREATE VIEW vw_PreOrderStockFulfillment
AS
SELECT
    PO.PreOrderID,
    PO.PreOrderNumber,
    PO.RequestedFulfillmentDate,
    PO.RequestedFulfillmentTime,
    PO.PreOrderStatus,

    POI.PreOrderItemID,
    POI.ProductID,
    POI.ProductNameSnapshot,
    POI.Quantity AS OrderedQuantity,
    POI.FulfilledQuantity,
    POI.CancelledQuantity,
    POI.PendingQuantity,

    ISNULL(SUM(SR.ReservedQuantity), 0) AS TotalReservedQuantity,
    ISNULL(SUM(SR.ReleasedQuantity), 0) AS TotalReleasedQuantity,

    CASE
        WHEN POI.PendingQuantity = 0 THEN 'Fulfilled'
        WHEN POI.FulfilledQuantity > 0 THEN 'Partially Fulfilled'
        WHEN ISNULL(SUM(SR.ReservedQuantity), 0) > 0
            THEN 'Reserved'
        ELSE 'Awaiting Stock'
    END AS FulfillmentStatus

FROM PreOrders PO
INNER JOIN PreOrderItems POI
    ON PO.PreOrderID = POI.PreOrderID
LEFT JOIN StockReservations SR
    ON POI.PreOrderItemID = SR.PreOrderItemID

GROUP BY
    PO.PreOrderID,
    PO.PreOrderNumber,
    PO.RequestedFulfillmentDate,
    PO.RequestedFulfillmentTime,
    PO.PreOrderStatus,
    POI.PreOrderItemID,
    POI.ProductID,
    POI.ProductNameSnapshot,
    POI.Quantity,
    POI.FulfilledQuantity,
    POI.CancelledQuantity,
    POI.PendingQuantity;
GO

-- Automatic Restock Allocation
-- Allocates newly available stock to waiting orders using FIFO priority
CREATE PROCEDURE usp_AllocateRestockedInventory
    @ProductID BIGINT,
    @PerformedBy INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @StockReservationID BIGINT,
        @OrderID BIGINT,
        @PreOrderID BIGINT,
        @OrderDate DATETIME2,
        @ReservationType NVARCHAR(20),
        @RequestedQuantity DECIMAL(18,3),
        @ReservedQuantity DECIMAL(18,3),
        @ReleasedQuantity DECIMAL(18,3),
        @FulfilledQuantity DECIMAL(18,3),
        @AllocationQuantity DECIMAL(18,3),
        @AvailableQuantity DECIMAL(18,3),
        @RemainingDemand DECIMAL(18,3),
        @AllocatedTotal DECIMAL(18,3) = 0,
        @AllocatedReservations INT = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Locks inventory while stock is being allocated
        SELECT
            @AvailableQuantity = QuantityOnHand - QuantityReserved
        FROM ProductInventory WITH (UPDLOCK, HOLDLOCK)
        WHERE ProductID = @ProductID;

        IF @AvailableQuantity IS NULL
        BEGIN
            RAISERROR('Product inventory record was not found.', 16, 1);
        END;

        IF @AvailableQuantity <= 0
        BEGIN
            RAISERROR('There is no available stock to allocate.', 16, 1);
        END;

        -- Processes waiting regular orders and pre-orders together
        DECLARE AllocationCursor CURSOR LOCAL FAST_FORWARD FOR

        SELECT
            SR.StockReservationID,
            SR.OrderID,
            SR.PreOrderID,
            O.OrderDate AS RequestDate,
            CAST('RegularOrder' AS NVARCHAR(20)) AS ReservationType,
            SR.RequestedQuantity,
            SR.ReservedQuantity,
            SR.ReleasedQuantity,
            SR.FulfilledQuantity
        FROM StockReservations SR
        INNER JOIN Orders O
            ON SR.OrderID = O.OrderID
        INNER JOIN OrderItems OI
            ON SR.OrderItemID = OI.OrderItemID
        WHERE SR.ProductID = @ProductID
          AND O.OrderStatus IN ('Processing', 'AwaitingStock')
          AND OI.PendingQuantity > 0
          AND SR.ReservedQuantity - SR.ReleasedQuantity
              < SR.RequestedQuantity

        UNION ALL

        SELECT
            SR.StockReservationID,
            SR.OrderID,
            SR.PreOrderID,
            CAST(PO.PreOrderDate AS DATETIME2) AS RequestDate,
            CAST('PreOrder' AS NVARCHAR(20)) AS ReservationType,
            SR.RequestedQuantity,
            SR.ReservedQuantity,
            SR.ReleasedQuantity,
            SR.FulfilledQuantity
        FROM StockReservations SR
        INNER JOIN PreOrders PO
            ON SR.PreOrderID = PO.PreOrderID
        INNER JOIN PreOrderItems POI
            ON SR.PreOrderItemID = POI.PreOrderItemID
        WHERE SR.ProductID = @ProductID
          AND PO.PreOrderStatus IN
          (
              'Confirmed',
              'Preparing',
              'AwaitingStock'
          )
          AND POI.PendingQuantity > 0
          AND SR.ReservedQuantity - SR.ReleasedQuantity
              < SR.RequestedQuantity

        ORDER BY RequestDate, StockReservationID;

        OPEN AllocationCursor;

        FETCH NEXT FROM AllocationCursor
        INTO
            @StockReservationID,
            @OrderID,
            @PreOrderID,
            @OrderDate,
            @ReservationType,
            @RequestedQuantity,
            @ReservedQuantity,
            @ReleasedQuantity,
            @FulfilledQuantity;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @RemainingDemand =
                @RequestedQuantity
                - @ReservedQuantity
                + @ReleasedQuantity;

            IF @RemainingDemand > 0
               AND @AvailableQuantity > 0
            BEGIN
                SET @AllocationQuantity =
                    CASE
                        WHEN @AvailableQuantity >= @RemainingDemand
                            THEN @RemainingDemand
                        ELSE @AvailableQuantity
                    END;

                -- Adds the newly allocated quantity to the existing reservation
                UPDATE StockReservations
                SET
                    ReservedQuantity =
                        ReservedQuantity + @AllocationQuantity,

                    ReservationStatus =
                        CASE
                            WHEN FulfilledQuantity > 0
                                THEN 'PartiallyFulfilled'
                            WHEN ReservedQuantity + @AllocationQuantity
                                 - ReleasedQuantity
                                 >= RequestedQuantity
                                THEN 'Reserved'
                            ELSE 'PartiallyReserved'
                        END,

                    ReservedAt = ISNULL(ReservedAt, SYSDATETIME()),
                    ReservationNotes =
                        CASE
                            WHEN ReservationNotes IS NULL
                                THEN 'Additional stock allocated through restocking.'
                            ELSE ReservationNotes
                                + CHAR(13) + CHAR(10)
                                + 'Additional stock allocated through restocking.'
                        END,
                    LastModified = SYSDATETIME()
                WHERE StockReservationID = @StockReservationID;

                -- Updates reserved inventory
                UPDATE ProductInventory
                SET
                    QuantityReserved =
                        QuantityReserved + @AllocationQuantity,
                    LastStockUpdated = SYSDATETIME()
                WHERE ProductID = @ProductID;

                -- Records the allocation transaction
                INSERT INTO InventoryTransactions
                (
                    ProductID,
                    TransactionType,
                    QuantityChange,
                    QuantityBefore,
                    QuantityAfter,
                    ReferenceType,
                    ReferenceID,
                    Remarks,
                    PerformedBy
                )
                VALUES
                (
                    @ProductID,
                    'StockReserved',
                    @AllocationQuantity,
                    @AvailableQuantity,
                    @AvailableQuantity - @AllocationQuantity,
                    @ReservationType,
                    COALESCE(@OrderID, @PreOrderID),
                    'Additional inventory allocated to a waiting customer order.',
                    @PerformedBy
                );

                SET @AvailableQuantity =
                    @AvailableQuantity - @AllocationQuantity;

                SET @AllocatedTotal =
                    @AllocatedTotal + @AllocationQuantity;

                SET @AllocatedReservations =
                    @AllocatedReservations + 1;
            END;

            FETCH NEXT FROM AllocationCursor
            INTO
                @StockReservationID,
                @OrderID,
                @PreOrderID,
                @OrderDate,
                @ReservationType,
                @RequestedQuantity,
                @ReservedQuantity,
                @ReleasedQuantity,
                @FulfilledQuantity;
        END;

        CLOSE AllocationCursor;
        DEALLOCATE AllocationCursor;

        -- Updates regular order statuses after allocation
        UPDATE O
        SET OrderStatus =
            CASE
                WHEN EXISTS
                (
                    SELECT 1
                    FROM StockReservations SR
                    INNER JOIN OrderItems OI
                        ON SR.OrderItemID = OI.OrderItemID
                    WHERE SR.OrderID = O.OrderID
                      AND OI.PendingQuantity > 0
                      AND SR.ReservedQuantity - SR.ReleasedQuantity
                          < SR.RequestedQuantity
                )
                THEN 'AwaitingStock'
                ELSE 'Processing'
            END
        FROM Orders O
        WHERE O.OrderStatus IN ('Processing', 'AwaitingStock')
          AND EXISTS
          (
              SELECT 1
              FROM StockReservations SR
              WHERE SR.OrderID = O.OrderID
                AND SR.ProductID = @ProductID
          );

        -- Updates pre-order statuses after allocation
        UPDATE PO
        SET PreOrderStatus =
            CASE
                WHEN EXISTS
                (
                    SELECT 1
                    FROM StockReservations SR
                    INNER JOIN PreOrderItems POI
                        ON SR.PreOrderItemID = POI.PreOrderItemID
                    WHERE SR.PreOrderID = PO.PreOrderID
                      AND POI.PendingQuantity > 0
                      AND SR.ReservedQuantity - SR.ReleasedQuantity
                          < SR.RequestedQuantity
                )
                THEN 'AwaitingStock'
                ELSE 'Preparing'
            END
        FROM PreOrders PO
        WHERE PO.PreOrderStatus IN
        (
            'Confirmed',
            'Preparing',
            'AwaitingStock'
        )
          AND EXISTS
          (
              SELECT 1
              FROM StockReservations SR
              WHERE SR.PreOrderID = PO.PreOrderID
                AND SR.ProductID = @ProductID
          );

        COMMIT TRANSACTION;

        SELECT
            @ProductID AS ProductID,
            @AllocatedReservations AS ReservationsUpdated,
            @AllocatedTotal AS TotalQuantityAllocated,
            @AvailableQuantity AS RemainingAvailableStock,
            'FIFO stock allocation completed.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'AllocationCursor') >= 0
            CLOSE AllocationCursor;

        IF CURSOR_STATUS('local', 'AllocationCursor') > -3
            DEALLOCATE AllocationCursor;

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Shows the FIFO waiting list for products that need additional stock
CREATE VIEW vw_StockAllocationQueue
AS

SELECT
    SR.StockReservationID,
    SR.ReservationNumber,
    SR.ProductID,
    P.ProductName,

    'Regular Order' AS OrderType,
    O.OrderID AS ReferenceID,
    O.OrderNumber AS ReferenceNumber,
    O.OrderDate AS RequestDate,
    O.CustomerID,

    SR.RequestedQuantity,
    SR.ReservedQuantity,
    SR.ReleasedQuantity,
    SR.FulfilledQuantity,

    SR.RequestedQuantity
        - SR.ReservedQuantity
        + SR.ReleasedQuantity AS RemainingStockNeeded,

    O.OrderStatus AS CurrentStatus

FROM StockReservations SR
INNER JOIN Orders O
    ON SR.OrderID = O.OrderID
INNER JOIN OrderItems OI
    ON SR.OrderItemID = OI.OrderItemID
INNER JOIN Products P
    ON SR.ProductID = P.ProductID
WHERE OI.PendingQuantity > 0
  AND SR.ReservedQuantity - SR.ReleasedQuantity
      < SR.RequestedQuantity
  AND O.OrderStatus IN ('Processing', 'AwaitingStock')

UNION ALL

SELECT
    SR.StockReservationID,
    SR.ReservationNumber,
    SR.ProductID,
    P.ProductName,

    'Pre-Order' AS OrderType,
    PO.PreOrderID AS ReferenceID,
    PO.PreOrderNumber AS ReferenceNumber,
    PO.PreOrderDate AS RequestDate,
    PO.CustomerID,

    SR.RequestedQuantity,
    SR.ReservedQuantity,
    SR.ReleasedQuantity,
    SR.FulfilledQuantity,

    SR.RequestedQuantity
        - SR.ReservedQuantity
        + SR.ReleasedQuantity AS RemainingStockNeeded,

    PO.PreOrderStatus AS CurrentStatus

FROM StockReservations SR
INNER JOIN PreOrders PO
    ON SR.PreOrderID = PO.PreOrderID
INNER JOIN PreOrderItems POI
    ON SR.PreOrderItemID = POI.PreOrderItemID
INNER JOIN Products P
    ON SR.ProductID = P.ProductID
WHERE POI.PendingQuantity > 0
  AND SR.ReservedQuantity - SR.ReleasedQuantity
      < SR.RequestedQuantity
  AND PO.PreOrderStatus IN
  (
      'Confirmed',
      'Preparing',
      'AwaitingStock'
  );
GO

/* How the admin uses it
After receiving new stock, the admin can allocate it to waiting customers by running:
EXEC usp_AllocateRestockedInventory
    @ProductID = 1,
    @PerformedBy = 1;
GO

Replace the IDs with the actual product and admin user IDs.

To inspect the waiting list:
SELECT *
FROM vw_StockAllocationQueue
ORDER BY RequestDate, StockReservationID;
GO*/

-- Order and Pre-Order Status Synchronization
-- Recalculates a regular order status using its current payment and fulfillment state
CREATE PROCEDURE usp_SynchronizeOrderStatus
    @OrderID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @CurrentStatus NVARCHAR(30),
        @TotalItems INT,
        @PendingItems INT,
        @FulfilledItems INT,
        @VerifiedPayments DECIMAL(12,2),
        @RequiredPayment DECIMAL(12,2),
        @NewStatus NVARCHAR(30);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @CurrentStatus = OrderStatus
        FROM Orders WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID;

        IF @CurrentStatus IS NULL
        BEGIN
            RAISERROR('Order was not found.', 16, 1);
        END;

        IF @CurrentStatus IN
        (
            'Cancelled',
            'CancellationRequested',
            'OnHold'
        )
        BEGIN
            COMMIT TRANSACTION;
            SELECT @OrderID AS OrderID,
                   @CurrentStatus AS OrderStatus,
                   'Status preserved because the order requires special handling.' AS ResultMessage;
            RETURN;
        END;

        SELECT
            @TotalItems = COUNT(*),
            @PendingItems = SUM(CASE WHEN PendingQuantity > 0 THEN 1 ELSE 0 END),
            @FulfilledItems = SUM(CASE WHEN FulfilledQuantity > 0 THEN 1 ELSE 0 END)
        FROM OrderItems
        WHERE OrderID = @OrderID;

        IF ISNULL(@TotalItems, 0) = 0
        BEGIN
            RAISERROR('Order has no items.', 16, 1);
        END;

        SELECT
            @VerifiedPayments = ISNULL(SUM(Amount), 0)
        FROM Payments
        WHERE OrderID = @OrderID
          AND PaymentStatus = 'Verified';

        DECLARE @PaymentRequirement TABLE
        (
            OrderID BIGINT,
            OrderTotal DECIMAL(12,2),
            RequiresDownpayment BIT,
            RequiredPercentage DECIMAL(5,2),
            RequiredPayment DECIMAL(12,2),
            PaymentRequirement NVARCHAR(50)
        );

        INSERT INTO @PaymentRequirement
        EXEC usp_GetOrderPaymentRequirement
            @OrderID = @OrderID;

        SELECT @RequiredPayment = RequiredPayment
        FROM @PaymentRequirement;

        IF @VerifiedPayments < @RequiredPayment
        BEGIN
            SET @NewStatus = 'PendingPayment';
        END
        ELSE IF @PendingItems = 0
        BEGIN
            SET @NewStatus = 'Completed';
        END
        ELSE IF @FulfilledItems > 0
        BEGIN
            SET @NewStatus = 'PartiallyFulfilled';
        END
        ELSE IF EXISTS
        (
            SELECT 1
            FROM StockReservations
            WHERE OrderID = @OrderID
              AND ReservedQuantity > ReleasedQuantity + FulfilledQuantity
        )
        AND NOT EXISTS
        (
            SELECT 1
            FROM OrderItems OI
            WHERE OI.OrderID = @OrderID
              AND OI.PendingQuantity > 0
              AND NOT EXISTS
              (
                  SELECT 1
                  FROM StockReservations SR
                  WHERE SR.OrderItemID = OI.OrderItemID
                    AND SR.ReservedQuantity > SR.ReleasedQuantity + SR.FulfilledQuantity
              )
        )
        BEGIN
            SET @NewStatus = 'Processing';
        END
        ELSE
        BEGIN
            SET @NewStatus = 'AwaitingStock';
        END;

        UPDATE Orders
        SET OrderStatus = @NewStatus
        WHERE OrderID = @OrderID;

        COMMIT TRANSACTION;

        SELECT
            @OrderID AS OrderID,
            @NewStatus AS OrderStatus,
            @VerifiedPayments AS VerifiedPayments,
            @RequiredPayment AS RequiredPayment,
            'Order status synchronized successfully.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Recalculates a pre-order status using its current payment and fulfillment state
CREATE PROCEDURE usp_SynchronizePreOrderStatus
    @PreOrderID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @CurrentStatus NVARCHAR(30),
        @TotalItems INT,
        @PendingItems INT,
        @FulfilledItems INT,
        @VerifiedPayments DECIMAL(12,2),
        @RequiredPayment DECIMAL(12,2),
        @NewStatus NVARCHAR(30);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @CurrentStatus = PreOrderStatus
        FROM PreOrders WITH (UPDLOCK, HOLDLOCK)
        WHERE PreOrderID = @PreOrderID;

        IF @CurrentStatus IS NULL
        BEGIN
            RAISERROR('Pre-order was not found.', 16, 1);
        END;

        IF @CurrentStatus IN
        (
            'Cancelled',
            'CancellationRequested',
            'OnHold',
            'Expired'
        )
        BEGIN
            COMMIT TRANSACTION;
            SELECT @PreOrderID AS PreOrderID,
                   @CurrentStatus AS PreOrderStatus,
                   'Status preserved because the pre-order requires special handling.' AS ResultMessage;
            RETURN;
        END;

        SELECT
            @TotalItems = COUNT(*),
            @PendingItems = SUM(CASE WHEN PendingQuantity > 0 THEN 1 ELSE 0 END),
            @FulfilledItems = SUM(CASE WHEN FulfilledQuantity > 0 THEN 1 ELSE 0 END)
        FROM PreOrderItems
        WHERE PreOrderID = @PreOrderID;

        IF ISNULL(@TotalItems, 0) = 0
        BEGIN
            RAISERROR('Pre-order has no items.', 16, 1);
        END;

        SELECT
            @VerifiedPayments = ISNULL(SUM(Amount), 0)
        FROM Payments
        WHERE PreOrderID = @PreOrderID
          AND PaymentStatus = 'Verified';

        DECLARE @PaymentRequirement TABLE
        (
            PreOrderID BIGINT,
            PreOrderTotal DECIMAL(12,2),
            RequiresDownpayment BIT,
            RequiredPercentage DECIMAL(5,2),
            RequiredPayment DECIMAL(12,2),
            PaymentRequirement NVARCHAR(50)
        );

        INSERT INTO @PaymentRequirement
        EXEC usp_GetPreOrderPaymentRequirement
            @PreOrderID = @PreOrderID;

        SELECT @RequiredPayment = RequiredPayment
        FROM @PaymentRequirement;

        IF @VerifiedPayments < @RequiredPayment
        BEGIN
            SET @NewStatus = 'PendingPayment';
        END
        ELSE IF @PendingItems = 0
        BEGIN
            SET @NewStatus = 'Completed';
        END
        ELSE IF @FulfilledItems > 0
        BEGIN
            SET @NewStatus = 'PartiallyFulfilled';
        END
        ELSE IF EXISTS
        (
            SELECT 1
            FROM StockReservations
            WHERE PreOrderID = @PreOrderID
              AND ReservedQuantity > ReleasedQuantity + FulfilledQuantity
        )
        AND NOT EXISTS
        (
            SELECT 1
            FROM PreOrderItems POI
            WHERE POI.PreOrderID = @PreOrderID
              AND POI.PendingQuantity > 0
              AND NOT EXISTS
              (
                  SELECT 1
                  FROM StockReservations SR
                  WHERE SR.PreOrderItemID = POI.PreOrderItemID
                    AND SR.ReservedQuantity > SR.ReleasedQuantity + SR.FulfilledQuantity
              )
        )
        BEGIN
            SET @NewStatus = 'Preparing';
        END
        ELSE
        BEGIN
            SET @NewStatus = 'AwaitingStock';
        END;

        UPDATE PreOrders
        SET PreOrderStatus = @NewStatus
        WHERE PreOrderID = @PreOrderID;

        COMMIT TRANSACTION;

        SELECT
            @PreOrderID AS PreOrderID,
            @NewStatus AS PreOrderStatus,
            @VerifiedPayments AS VerifiedPayments,
            @RequiredPayment AS RequiredPayment,
            'Pre-order status synchronized successfully.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Displays payment, stock, and fulfillment information together
CREATE VIEW vw_OrderOperationalStatus
AS
SELECT
    O.OrderID,
    O.OrderNumber,
    O.CustomerID,
    O.OrderDate,
    O.OrderStatus,
    O.TotalAmount,

    ISNULL(P.PaymentTotal, 0) AS VerifiedPayments,

    ISNULL(S.StockReserved, 0) AS StockReserved,
    ISNULL(S.StockFulfilled, 0) AS StockFulfilled,
    ISNULL(S.StockReleased, 0) AS StockReleased,

    ISNULL(I.TotalItems, 0) AS TotalItems,
    ISNULL(I.PendingItems, 0) AS PendingItems,

    CASE
        WHEN O.OrderStatus = 'Cancelled' THEN 'Cancelled'
        WHEN O.OrderStatus = 'CancellationRequested' THEN 'Cancellation Review'
        WHEN O.OrderStatus = 'OnHold' THEN 'On Hold'
        WHEN ISNULL(P.PaymentTotal, 0) = 0 THEN 'Unpaid'
        WHEN ISNULL(P.PaymentTotal, 0) < O.TotalAmount THEN 'Partially Paid'
        ELSE 'Fully Paid'
    END AS PaymentProgress

FROM Orders O

OUTER APPLY
(
    SELECT SUM(Amount) AS PaymentTotal
    FROM Payments
    WHERE OrderID = O.OrderID
      AND PaymentStatus = 'Verified'
) P

OUTER APPLY
(
    SELECT
        SUM(ReservedQuantity) AS StockReserved,
        SUM(FulfilledQuantity) AS StockFulfilled,
        SUM(ReleasedQuantity) AS StockReleased
    FROM StockReservations
    WHERE OrderID = O.OrderID
) S

OUTER APPLY
(
    SELECT
        COUNT(*) AS TotalItems,
        SUM(CASE WHEN PendingQuantity > 0 THEN 1 ELSE 0 END) AS PendingItems
    FROM OrderItems
    WHERE OrderID = O.OrderID
) I;
GO

-- Displays scheduled date, payment, stock, and fulfillment progress
CREATE VIEW vw_PreOrderOperationalStatus
AS
SELECT
    PO.PreOrderID,
    PO.PreOrderNumber,
    PO.CustomerID,
    PO.PreOrderDate,
    PO.RequestedFulfillmentDate,
    PO.RequestedFulfillmentTime,
    PO.PreOrderStatus,
    PO.PreOrderTotal,

    ISNULL(P.PaymentTotal, 0) AS VerifiedPayments,

    ISNULL(S.StockReserved, 0) AS StockReserved,
    ISNULL(S.StockFulfilled, 0) AS StockFulfilled,
    ISNULL(S.StockReleased, 0) AS StockReleased,

    ISNULL(I.TotalItems, 0) AS TotalItems,
    ISNULL(I.PendingItems, 0) AS PendingItems,

    CASE
        WHEN PO.PreOrderStatus = 'Cancelled' THEN 'Cancelled'
        WHEN PO.PreOrderStatus = 'CancellationRequested' THEN 'Cancellation Review'
        WHEN PO.PreOrderStatus = 'OnHold' THEN 'On Hold'
        WHEN PO.PreOrderStatus = 'Expired' THEN 'Expired'
        WHEN ISNULL(P.PaymentTotal, 0) = 0 THEN 'Unpaid'
        WHEN ISNULL(P.PaymentTotal, 0) < PO.PreOrderTotal THEN 'Partially Paid'
        ELSE 'Fully Paid'
    END AS PaymentProgress

FROM PreOrders PO

OUTER APPLY
(
    SELECT SUM(Amount) AS PaymentTotal
    FROM Payments
    WHERE PreOrderID = PO.PreOrderID
      AND PaymentStatus = 'Verified'
) P

OUTER APPLY
(
    SELECT
        SUM(ReservedQuantity) AS StockReserved,
        SUM(FulfilledQuantity) AS StockFulfilled,
        SUM(ReleasedQuantity) AS StockReleased
    FROM StockReservations
    WHERE PreOrderID = PO.PreOrderID
) S

OUTER APPLY
(
    SELECT
        COUNT(*) AS TotalItems,
        SUM(CASE WHEN PendingQuantity > 0 THEN 1 ELSE 0 END) AS PendingItems
    FROM PreOrderItems
    WHERE PreOrderID = PO.PreOrderID
) I;
GO

-- Payment Submission and Remaining Balance System
-- Allows customers to submit payments for regular orders
CREATE PROCEDURE usp_SubmitOrderPayment
    @OrderID BIGINT,
    @PaymentMethod NVARCHAR(30),
    @Amount DECIMAL(12,2),
    @PaymentReference NVARCHAR(150) = NULL,
    @PaymentChannel NVARCHAR(50) = NULL,
    @ProofOfPaymentPath NVARCHAR(500) = NULL,
    @Notes NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @OrderTotal DECIMAL(12,2),
        @VerifiedPayments DECIMAL(12,2),
        @PendingPayments DECIMAL(12,2),
        @RemainingBalance DECIMAL(12,2),
        @RequiredPayment DECIMAL(12,2),
        @PaymentType NVARCHAR(20),
        @PaymentNumber NVARCHAR(50),
        @OrderStatus NVARCHAR(30);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @OrderTotal = TotalAmount,
            @OrderStatus = OrderStatus
        FROM Orders WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID;

        IF @OrderTotal IS NULL
        BEGIN
            RAISERROR('Order was not found.', 16, 1);
        END;

        IF @OrderStatus IN
        (
            'Cancelled',
            'CancellationRequested',
            'OnHold',
            'Completed'
        )
        BEGIN
            RAISERROR('Payments cannot be submitted for this order in its current status.', 16, 1);
        END;

        IF @Amount <= 0
        BEGIN
            RAISERROR('Payment amount must be greater than zero.', 16, 1);
        END;

        IF @PaymentMethod NOT IN
        (
            'GCash',
            'Maya',
            'Bank Transfer',
            'Card',
            'Cash',
            'Other'
        )
        BEGIN
            RAISERROR('Invalid payment method.', 16, 1);
        END;

        SELECT
            @VerifiedPayments = ISNULL(SUM(
                CASE WHEN PaymentStatus = 'Verified'
                     THEN Amount ELSE 0 END
            ), 0),
            @PendingPayments = ISNULL(SUM(
                CASE WHEN PaymentStatus = 'Submitted'
                     THEN Amount ELSE 0 END
            ), 0)
        FROM Payments
        WHERE OrderID = @OrderID;

        SET @RemainingBalance =
            @OrderTotal - @VerifiedPayments - @PendingPayments;

        IF @Amount > @RemainingBalance
        BEGIN
            RAISERROR('Payment exceeds the remaining amount available for submission.', 16, 1);
        END;

        DECLARE @PaymentRequirement TABLE
        (
            OrderID BIGINT,
            OrderTotal DECIMAL(12,2),
            RequiresDownpayment BIT,
            RequiredPercentage DECIMAL(5,2),
            RequiredPayment DECIMAL(12,2),
            PaymentRequirement NVARCHAR(50)
        );

        INSERT INTO @PaymentRequirement
        EXEC usp_GetOrderPaymentRequirement
            @OrderID = @OrderID;

        SELECT @RequiredPayment = RequiredPayment
        FROM @PaymentRequirement;

        IF @VerifiedPayments + @Amount < @RequiredPayment
           AND @VerifiedPayments + @PendingPayments + @Amount >= @RequiredPayment
        BEGIN
            SET @PaymentType = 'Downpayment';
        END
        ELSE IF @VerifiedPayments + @Amount >= @OrderTotal
        BEGIN
            SET @PaymentType = 'Final';
        END
        ELSE IF @VerifiedPayments = 0
        BEGIN
            SET @PaymentType = 'Downpayment';
        END
        ELSE
        BEGIN
            SET @PaymentType = 'Partial';
        END;

        IF @VerifiedPayments + @PendingPayments + @Amount >= @OrderTotal
           AND @VerifiedPayments = 0
        BEGIN
            SET @PaymentType = 'Full';
        END;

        SET @PaymentNumber =
            CONCAT(
                'PAY-',
                CONVERT(CHAR(8), GETDATE(), 112),
                '-',
                RIGHT(REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', ''), 10)
            );

        INSERT INTO Payments
        (
            PaymentNumber,
            OrderID,
            PaymentType,
            PaymentMethod,
            PaymentChannel,
            Amount,
            PaymentStatus,
            PaymentReference,
            ProofOfPaymentPath,
            SubmittedAt,
            Notes,
            DateCreated,
            LastModified
        )
        VALUES
        (
            @PaymentNumber,
            @OrderID,
            @PaymentType,
            @PaymentMethod,
            @PaymentChannel,
            @Amount,
            'Submitted',
            @PaymentReference,
            @ProofOfPaymentPath,
            SYSDATETIME(),
            @Notes,
            SYSDATETIME(),
            SYSDATETIME()
        );

        COMMIT TRANSACTION;

        SELECT
            SCOPE_IDENTITY() AS PaymentID,
            @PaymentNumber AS PaymentNumber,
            @PaymentType AS PaymentType,
            @Amount AS SubmittedAmount,
            @RemainingBalance - @Amount AS RemainingUnsubmittedBalance,
            'Payment submitted and awaiting verification.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Allows customers to submit payments for pre-orders
CREATE PROCEDURE usp_SubmitPreOrderPayment
    @PreOrderID BIGINT,
    @PaymentMethod NVARCHAR(30),
    @Amount DECIMAL(12,2),
    @PaymentReference NVARCHAR(150) = NULL,
    @PaymentChannel NVARCHAR(50) = NULL,
    @ProofOfPaymentPath NVARCHAR(500) = NULL,
    @Notes NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @PreOrderTotal DECIMAL(12,2),
        @VerifiedPayments DECIMAL(12,2),
        @PendingPayments DECIMAL(12,2),
        @RemainingBalance DECIMAL(12,2),
        @RequiredPayment DECIMAL(12,2),
        @PaymentType NVARCHAR(20),
        @PaymentNumber NVARCHAR(50),
        @PreOrderStatus NVARCHAR(30);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @PreOrderTotal = PreOrderTotal,
            @PreOrderStatus = PreOrderStatus
        FROM PreOrders WITH (UPDLOCK, HOLDLOCK)
        WHERE PreOrderID = @PreOrderID;

        IF @PreOrderTotal IS NULL
        BEGIN
            RAISERROR('Pre-order was not found.', 16, 1);
        END;

        IF @PreOrderStatus IN
        (
            'Cancelled',
            'CancellationRequested',
            'OnHold',
            'Completed',
            'Expired'
        )
        BEGIN
            RAISERROR('Payments cannot be submitted for this pre-order in its current status.', 16, 1);
        END;

        IF @Amount <= 0
        BEGIN
            RAISERROR('Payment amount must be greater than zero.', 16, 1);
        END;

        IF @PaymentMethod NOT IN
        (
            'GCash',
            'Maya',
            'Bank Transfer',
            'Card',
            'Cash',
            'Other'
        )
        BEGIN
            RAISERROR('Invalid payment method.', 16, 1);
        END;

        SELECT
            @VerifiedPayments = ISNULL(SUM(
                CASE WHEN PaymentStatus = 'Verified'
                     THEN Amount ELSE 0 END
            ), 0),
            @PendingPayments = ISNULL(SUM(
                CASE WHEN PaymentStatus = 'Submitted'
                     THEN Amount ELSE 0 END
            ), 0)
        FROM Payments
        WHERE PreOrderID = @PreOrderID;

        SET @RemainingBalance =
            @PreOrderTotal - @VerifiedPayments - @PendingPayments;

        IF @Amount > @RemainingBalance
        BEGIN
            RAISERROR('Payment exceeds the remaining amount available for submission.', 16, 1);
        END;

        DECLARE @PaymentRequirement TABLE
        (
            PreOrderID BIGINT,
            PreOrderTotal DECIMAL(12,2),
            RequiresDownpayment BIT,
            RequiredPercentage DECIMAL(5,2),
            RequiredPayment DECIMAL(12,2),
            PaymentRequirement NVARCHAR(50)
        );

        INSERT INTO @PaymentRequirement
        EXEC usp_GetPreOrderPaymentRequirement
            @PreOrderID = @PreOrderID;

        SELECT @RequiredPayment = RequiredPayment
        FROM @PaymentRequirement;

        IF @VerifiedPayments + @Amount >= @PreOrderTotal
        BEGIN
            SET @PaymentType = 'Final';
        END
        ELSE IF @VerifiedPayments = 0
        BEGIN
            SET @PaymentType = 'Downpayment';
        END
        ELSE
        BEGIN
            SET @PaymentType = 'Partial';
        END;

        IF @VerifiedPayments + @PendingPayments + @Amount >= @PreOrderTotal
           AND @VerifiedPayments = 0
        BEGIN
            SET @PaymentType = 'Full';
        END;

        SET @PaymentNumber =
            CONCAT(
                'PAY-',
                CONVERT(CHAR(8), GETDATE(), 112),
                '-',
                RIGHT(REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', ''), 10)
            );

        INSERT INTO Payments
        (
            PaymentNumber,
            PreOrderID,
            PaymentType,
            PaymentMethod,
            PaymentChannel,
            Amount,
            PaymentStatus,
            PaymentReference,
            ProofOfPaymentPath,
            SubmittedAt,
            Notes,
            DateCreated,
            LastModified
        )
        VALUES
        (
            @PaymentNumber,
            @PreOrderID,
            @PaymentType,
            @PaymentMethod,
            @PaymentChannel,
            @Amount,
            'Submitted',
            @PaymentReference,
            @ProofOfPaymentPath,
            SYSDATETIME(),
            @Notes,
            SYSDATETIME(),
            SYSDATETIME()
        );

        COMMIT TRANSACTION;

        SELECT
            SCOPE_IDENTITY() AS PaymentID,
            @PaymentNumber AS PaymentNumber,
            @PaymentType AS PaymentType,
            @Amount AS SubmittedAmount,
            @RemainingBalance - @Amount AS RemainingUnsubmittedBalance,
            'Pre-order payment submitted and awaiting verification.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Displays verified payments, pending payments, and remaining balances
CREATE VIEW vw_OrderPaymentBalances
AS
SELECT
    O.OrderID,
    O.OrderNumber,
    O.CustomerID,
    O.OrderDate,
    O.TotalAmount,

    ISNULL(SUM(
        CASE WHEN P.PaymentStatus = 'Verified'
             THEN P.Amount ELSE 0 END
    ), 0) AS VerifiedPayments,

    ISNULL(SUM(
        CASE WHEN P.PaymentStatus = 'Submitted'
             THEN P.Amount ELSE 0 END
    ), 0) AS PendingVerificationPayments,

    O.TotalAmount -
    ISNULL(SUM(
        CASE WHEN P.PaymentStatus = 'Verified'
             THEN P.Amount ELSE 0 END
    ), 0) AS RemainingVerifiedBalance,

    O.TotalAmount -
    ISNULL(SUM(
        CASE WHEN P.PaymentStatus IN ('Verified', 'Submitted')
             THEN P.Amount ELSE 0 END
    ), 0) AS RemainingUnsubmittedBalance

FROM Orders O
LEFT JOIN Payments P
    ON O.OrderID = P.OrderID

GROUP BY
    O.OrderID,
    O.OrderNumber,
    O.CustomerID,
    O.OrderDate,
    O.TotalAmount;
GO

-- Displays verified payments, pending payments, and remaining pre-order balances
CREATE VIEW vw_PreOrderPaymentBalances
AS
SELECT
    PO.PreOrderID,
    PO.PreOrderNumber,
    PO.CustomerID,
    PO.PreOrderDate,
    PO.RequestedFulfillmentDate,
    PO.PreOrderTotal,

    ISNULL(SUM(
        CASE WHEN P.PaymentStatus = 'Verified'
             THEN P.Amount ELSE 0 END
    ), 0) AS VerifiedPayments,

    ISNULL(SUM(
        CASE WHEN P.PaymentStatus = 'Submitted'
             THEN P.Amount ELSE 0 END
    ), 0) AS PendingVerificationPayments,

    PO.PreOrderTotal -
    ISNULL(SUM(
        CASE WHEN P.PaymentStatus = 'Verified'
             THEN P.Amount ELSE 0 END
    ), 0) AS RemainingVerifiedBalance,

    PO.PreOrderTotal -
    ISNULL(SUM(
        CASE WHEN P.PaymentStatus IN ('Verified', 'Submitted')
             THEN P.Amount ELSE 0 END
    ), 0) AS RemainingUnsubmittedBalance

FROM PreOrders PO
LEFT JOIN Payments P
    ON PO.PreOrderID = P.PreOrderID

GROUP BY
    PO.PreOrderID,
    PO.PreOrderNumber,
    PO.CustomerID,
    PO.PreOrderDate,
    PO.RequestedFulfillmentDate,
    PO.PreOrderTotal;
GO


-- Automatic Payment Notifications and Payment Status Updates
-- Adds notification types for payment-related events

IF NOT EXISTS (
    SELECT 1 FROM NotificationTypes
    WHERE TypeCode = 'PAYMENT_SUBMITTED'
)
BEGIN
    INSERT INTO NotificationTypes
    (
        TypeCode,
        TypeName,
        Description,
        IsActive
    )
    VALUES
    (
        'PAYMENT_SUBMITTED',
        'Payment Submitted',
        'Notifies the customer that a payment was submitted and is awaiting verification.',
        1
    );
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM NotificationTypes
    WHERE TypeCode = 'PAYMENT_VERIFIED'
)
BEGIN
    INSERT INTO NotificationTypes
    (
        TypeCode,
        TypeName,
        Description,
        IsActive
    )
    VALUES
    (
        'PAYMENT_VERIFIED',
        'Payment Verified',
        'Notifies the customer that their payment has been verified.',
        1
    );
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM NotificationTypes
    WHERE TypeCode = 'PAYMENT_REJECTED'
)
BEGIN
    INSERT INTO NotificationTypes
    (
        TypeCode,
        TypeName,
        Description,
        IsActive
    )
    VALUES
    (
        'PAYMENT_REJECTED',
        'Payment Rejected',
        'Notifies the customer that their submitted payment was rejected.',
        1
    );
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM NotificationTypes
    WHERE TypeCode = 'PAYMENT_BALANCE_DUE'
)
BEGIN
    INSERT INTO NotificationTypes
    (
        TypeCode,
        TypeName,
        Description,
        IsActive
    )
    VALUES
    (
        'PAYMENT_BALANCE_DUE',
        'Payment Balance Due',
        'Reminds the customer that an outstanding payment balance remains.',
        1
    );
END;
GO

-- Creates an in-app notification for a customer
CREATE PROCEDURE usp_CreateCustomerNotification
    @CustomerID INT,
    @NotificationTypeCode NVARCHAR(50),
    @Title NVARCHAR(150),
    @Message NVARCHAR(1000),
    @ReferenceType NVARCHAR(50) = NULL,
    @ReferenceID BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @UserID INT,
        @NotificationTypeID INT;

    BEGIN TRY
        SELECT @UserID = UserID
        FROM Customers
        WHERE CustomerID = @CustomerID
          AND IsActive = 1;

        IF @UserID IS NULL
        BEGIN
            RAISERROR('Active customer account was not found.', 16, 1);
            RETURN;
        END;

        SELECT @NotificationTypeID = NotificationTypeID
        FROM NotificationTypes
        WHERE TypeCode = @NotificationTypeCode
          AND IsActive = 1;

        IF @NotificationTypeID IS NULL
        BEGIN
            RAISERROR('Notification type was not found or is inactive.', 16, 1);
            RETURN;
        END;

        INSERT INTO Notifications
        (
            UserID,
            NotificationTypeID,
            Title,
            Message,
            ReferenceType,
            ReferenceID,
            IsRead,
            DateCreated
        )
        VALUES
        (
            @UserID,
            @NotificationTypeID,
            @Title,
            @Message,
            @ReferenceType,
            @ReferenceID,
            0,
            SYSDATETIME()
        );

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Creates an in-app notification after regular-order payment submission
CREATE PROCEDURE usp_NotifyOrderPaymentSubmitted
    @PaymentID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @CustomerID INT,
        @OrderNumber NVARCHAR(50),
        @PaymentNumber NVARCHAR(50),
        @Amount DECIMAL(12,2),
        @NotificationMessage NVARCHAR(1000);

    SELECT
        @CustomerID = O.CustomerID,
        @OrderNumber = O.OrderNumber,
        @PaymentNumber = P.PaymentNumber,
        @Amount = P.Amount
    FROM Payments P
    INNER JOIN Orders O
        ON P.OrderID = O.OrderID
    WHERE P.PaymentID = @PaymentID
      AND P.PaymentStatus = 'Submitted';

    IF @CustomerID IS NULL
    BEGIN
        RAISERROR('Submitted regular-order payment was not found.', 16, 1);
        RETURN;
    END;

    SET @NotificationMessage = CONCAT(
        N'Your payment of ₱',
        FORMAT(@Amount, 'N2'),
        N' for order ',
        @OrderNumber,
        N' has been submitted. Reference: ',
        @PaymentNumber,
        N'. Please wait for verification.'
    );

    EXEC usp_CreateCustomerNotification
        @CustomerID = @CustomerID,
        @NotificationTypeCode = 'PAYMENT_SUBMITTED',
        @Title = 'Payment Submitted',
        @Message = @NotificationMessage,
        @ReferenceType = 'Payment',
        @ReferenceID = @PaymentID;
END;
GO

-- Creates an in-app notification after pre-order payment submission
CREATE PROCEDURE usp_NotifyPreOrderPaymentSubmitted
    @PaymentID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @CustomerID INT,
        @PreOrderNumber NVARCHAR(50),
        @PaymentNumber NVARCHAR(50),
        @Amount DECIMAL(12,2),
        @NotificationMessage NVARCHAR(1000);

    SELECT
        @CustomerID = PO.CustomerID,
        @PreOrderNumber = PO.PreOrderNumber,
        @PaymentNumber = P.PaymentNumber,
        @Amount = P.Amount
    FROM Payments P
    INNER JOIN PreOrders PO
        ON P.PreOrderID = PO.PreOrderID
    WHERE P.PaymentID = @PaymentID
      AND P.PaymentStatus = 'Submitted';

    IF @CustomerID IS NULL
    BEGIN
        RAISERROR('Submitted pre-order payment was not found.', 16, 1);
        RETURN;
    END;

    SET @NotificationMessage = CONCAT(
        N'Your payment of ₱',
        FORMAT(@Amount, 'N2'),
        N' for pre-order ',
        @PreOrderNumber,
        N' has been submitted. Reference: ',
        @PaymentNumber,
        N'. Please wait for verification.'
    );

    EXEC usp_CreateCustomerNotification
        @CustomerID = @CustomerID,
        @NotificationTypeCode = 'PAYMENT_SUBMITTED',
        @Title = 'Pre-Order Payment Submitted',
        @Message = @NotificationMessage,
        @ReferenceType = 'Payment',
        @ReferenceID = @PaymentID;
END;
GO

-- Notifies the customer when a payment is verified or rejected
CREATE PROCEDURE usp_NotifyPaymentDecision
    @PaymentID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @CustomerID INT,
        @OrderID BIGINT,
        @PreOrderID BIGINT,
        @PaymentNumber NVARCHAR(50),
        @PaymentStatus NVARCHAR(30),
        @Amount DECIMAL(12,2),
        @RejectionReason NVARCHAR(500),
        @ReferenceNumber NVARCHAR(50),
        @NotificationTitle NVARCHAR(150),
        @NotificationMessage NVARCHAR(1000),
        @NotificationTypeCode NVARCHAR(50);

    SELECT
        @OrderID = P.OrderID,
        @PreOrderID = P.PreOrderID,
        @PaymentNumber = P.PaymentNumber,
        @PaymentStatus = P.PaymentStatus,
        @Amount = P.Amount,
        @RejectionReason = P.RejectionReason
    FROM Payments P
    WHERE P.PaymentID = @PaymentID;

    IF @PaymentStatus IS NULL
    BEGIN
        RAISERROR('Payment was not found.', 16, 1);
        RETURN;
    END;

    IF @OrderID IS NOT NULL
    BEGIN
        SELECT
            @CustomerID = CustomerID,
            @ReferenceNumber = OrderNumber
        FROM Orders
        WHERE OrderID = @OrderID;
    END
    ELSE
    BEGIN
        SELECT
            @CustomerID = CustomerID,
            @ReferenceNumber = PreOrderNumber
        FROM PreOrders
        WHERE PreOrderID = @PreOrderID;
    END;

    IF @PaymentStatus = 'Verified'
    BEGIN
        SET @NotificationTypeCode = 'PAYMENT_VERIFIED';
        SET @NotificationTitle = 'Payment Verified';

        SET @NotificationMessage = CONCAT(
            N'Your payment of ₱',
            FORMAT(@Amount, 'N2'),
            N' for ',
            @ReferenceNumber,
            N' has been verified. Payment reference: ',
            @PaymentNumber,
            N'. Thank you!'
        );
    END
    ELSE IF @PaymentStatus = 'Rejected'
    BEGIN
        SET @NotificationTypeCode = 'PAYMENT_REJECTED';
        SET @NotificationTitle = 'Payment Rejected';

        SET @NotificationMessage = CONCAT(
            N'Your payment of ₱',
            FORMAT(@Amount, 'N2'),
            N' for ',
            @ReferenceNumber,
            N' was rejected. Reason: ',
            ISNULL(@RejectionReason, N'Please contact customer support.'),
            N' Payment reference: ',
            @PaymentNumber,
            N'.'
        );
    END
    ELSE
    BEGIN
        RAISERROR('Only verified or rejected payments can trigger this notification.', 16, 1);
        RETURN;
    END;

    EXEC usp_CreateCustomerNotification
        @CustomerID = @CustomerID,
        @NotificationTypeCode = @NotificationTypeCode,
        @Title = @NotificationTitle,
        @Message = @NotificationMessage,
        @ReferenceType = 'Payment',
        @ReferenceID = @PaymentID;
END;
GO

-- Sends an in-app reminder about an outstanding regular-order balance
CREATE PROCEDURE usp_NotifyOrderBalanceDue
    @OrderID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @CustomerID INT,
        @OrderNumber NVARCHAR(50),
        @TotalAmount DECIMAL(12,2),
        @VerifiedPayments DECIMAL(12,2),
        @RemainingBalance DECIMAL(12,2),
        @NotificationMessage NVARCHAR(1000);

    SELECT
        @CustomerID = O.CustomerID,
        @OrderNumber = O.OrderNumber,
        @TotalAmount = O.TotalAmount,
        @VerifiedPayments = ISNULL(P.VerifiedPayments, 0)
    FROM Orders O
    OUTER APPLY
    (
        SELECT SUM(Amount) AS VerifiedPayments
        FROM Payments
        WHERE OrderID = O.OrderID
          AND PaymentStatus = 'Verified'
    ) P
    WHERE O.OrderID = @OrderID;

    IF @CustomerID IS NULL
    BEGIN
        RAISERROR('Order was not found.', 16, 1);
        RETURN;
    END;

    SET @RemainingBalance = @TotalAmount - @VerifiedPayments;

    IF @RemainingBalance <= 0
    BEGIN
        RAISERROR('This order has no remaining verified payment balance.', 16, 1);
        RETURN;
    END;

    SET @NotificationMessage = CONCAT(
        N'Your order ',
        @OrderNumber,
        N' has an outstanding balance of ₱',
        FORMAT(@RemainingBalance, 'N2'),
        N'. Please review your payment details.'
    );

    EXEC usp_CreateCustomerNotification
        @CustomerID = @CustomerID,
        @NotificationTypeCode = 'PAYMENT_BALANCE_DUE',
        @Title = 'Order Payment Balance',
        @Message = @NotificationMessage,
        @ReferenceType = 'RegularOrder',
        @ReferenceID = @OrderID;
END;
GO

-- Displays payment-related notifications for customer service and administration
CREATE VIEW vw_PaymentNotificationHistory
AS
SELECT
    N.NotificationID,
    N.UserID,
    U.FullName AS CustomerName,
    NT.TypeCode,
    NT.TypeName,
    N.Title,
    N.Message,
    N.ReferenceType,
    N.ReferenceID,
    N.IsRead,
    N.DateCreated
FROM Notifications N
INNER JOIN NotificationTypes NT
    ON N.NotificationTypeID = NT.NotificationTypeID
INNER JOIN Users U
    ON N.UserID = U.UserID
WHERE NT.TypeCode IN
(
    'PAYMENT_SUBMITTED',
    'PAYMENT_VERIFIED',
    'PAYMENT_REJECTED',
    'PAYMENT_BALANCE_DUE'
);
GO

-- Customer Order History and Tracking System
-- Combines regular orders and pre-orders into one customer history
CREATE VIEW vw_CustomerOrderHistory
AS

SELECT
    'Regular Order' AS TransactionType,
    O.OrderID AS TransactionID,
    O.OrderNumber AS TransactionNumber,
    O.CustomerID,
    C.FullName AS CustomerName,
    O.OrderDate AS TransactionDate,

    O.OrderStatus AS TransactionStatus,
    O.FulfillmentMethod,
    O.StockFulfillmentPreference,

    O.Subtotal,
    O.DiscountAmount,
    O.DeliveryFee,
    O.TotalAmount AS TransactionTotal,

    ISNULL(P.VerifiedPayments, 0) AS VerifiedPayments,
    ISNULL(P.PendingPayments, 0) AS PendingPayments,

    CASE
        WHEN O.TotalAmount - ISNULL(P.VerifiedPayments, 0) < 0
            THEN 0
        ELSE O.TotalAmount - ISNULL(P.VerifiedPayments, 0)
    END AS RemainingBalance,

    O.DeliveryAddressID,
    A.RecipientName,
    A.ContactNumber AS DeliveryContactNumber,
    A.HouseNumber,
    A.Street,
    A.Barangay,
    A.Municipality,
    A.Province,
    A.PostalCode,

    F.FulfillmentID,
    F.FulfillmentStatus,
    F.ScheduledDate,
    F.DispatchedDate,
    F.DeliveredDate,
    F.TrackingNumber,

    F.LatestTrackingStatus,
    F.LatestTrackingRemarks,
    F.LatestTrackingDate

FROM Orders O

INNER JOIN Customers C
    ON O.CustomerID = C.CustomerID

LEFT JOIN CustomerAddresses A
    ON O.DeliveryAddressID = A.AddressID

OUTER APPLY
(
    SELECT
        SUM(
            CASE
                WHEN PaymentStatus = 'Verified' THEN Amount
                ELSE 0
            END
        ) AS VerifiedPayments,

        SUM(
            CASE
                WHEN PaymentStatus = 'Submitted' THEN Amount
                ELSE 0
            END
        ) AS PendingPayments

    FROM Payments
    WHERE OrderID = O.OrderID
) P

OUTER APPLY
(
    SELECT TOP 1
        OFU.FulfillmentID,
        OFU.FulfillmentStatus,
        OFU.ScheduledDate,
        OFU.DispatchedDate,
        OFU.DeliveredDate,
        OFU.TrackingNumber,
        TH.NewStatus AS LatestTrackingStatus,
        TH.StatusRemarks AS LatestTrackingRemarks,
        TH.DateCreated AS LatestTrackingDate

    FROM OrderFulfillments OFU

    OUTER APPLY
    (
        SELECT TOP 1
            H.NewStatus,
            H.StatusRemarks,
            H.DateCreated
        FROM FulfillmentTrackingHistory H
        WHERE H.FulfillmentID = OFU.FulfillmentID
        ORDER BY H.DateCreated DESC, H.TrackingHistoryID DESC
    ) TH

    WHERE OFU.OrderType = 'Regular'
      AND OFU.OrderID = O.OrderID

    ORDER BY OFU.DateCreated DESC, OFU.FulfillmentID DESC
) F

UNION ALL

SELECT
    'Pre-Order' AS TransactionType,
    PO.PreOrderID AS TransactionID,
    PO.PreOrderNumber AS TransactionNumber,
    PO.CustomerID,
    C.FullName AS CustomerName,
    PO.PreOrderDate AS TransactionDate,

    PO.PreOrderStatus AS TransactionStatus,
    PO.FulfillmentMethod,
    CAST(NULL AS NVARCHAR(30)) AS StockFulfillmentPreference,

    PO.Subtotal,
    PO.DiscountAmount,
    PO.DeliveryFee,
    PO.PreOrderTotal AS TransactionTotal,

    ISNULL(P.VerifiedPayments, 0) AS VerifiedPayments,
    ISNULL(P.PendingPayments, 0) AS PendingPayments,

    CASE
        WHEN PO.PreOrderTotal - ISNULL(P.VerifiedPayments, 0) < 0
            THEN 0
        ELSE PO.PreOrderTotal - ISNULL(P.VerifiedPayments, 0)
    END AS RemainingBalance,

    PO.DeliveryAddressID,
    A.RecipientName,
    A.ContactNumber AS DeliveryContactNumber,
    A.HouseNumber,
    A.Street,
    A.Barangay,
    A.Municipality,
    A.Province,
    A.PostalCode,

    F.FulfillmentID,
    F.FulfillmentStatus,
    F.ScheduledDate,
    F.DispatchedDate,
    F.DeliveredDate,
    F.TrackingNumber,

    F.LatestTrackingStatus,
    F.LatestTrackingRemarks,
    F.LatestTrackingDate

FROM PreOrders PO

INNER JOIN Customers C
    ON PO.CustomerID = C.CustomerID

LEFT JOIN CustomerAddresses A
    ON PO.DeliveryAddressID = A.AddressID

OUTER APPLY
(
    SELECT
        SUM(
            CASE
                WHEN PaymentStatus = 'Verified' THEN Amount
                ELSE 0
            END
        ) AS VerifiedPayments,

        SUM(
            CASE
                WHEN PaymentStatus = 'Submitted' THEN Amount
                ELSE 0
            END
        ) AS PendingPayments

    FROM Payments
    WHERE PreOrderID = PO.PreOrderID
) P

OUTER APPLY
(
    SELECT TOP 1
        OFU.FulfillmentID,
        OFU.FulfillmentStatus,
        OFU.ScheduledDate,
        OFU.DispatchedDate,
        OFU.DeliveredDate,
        OFU.TrackingNumber,
        TH.NewStatus AS LatestTrackingStatus,
        TH.StatusRemarks AS LatestTrackingRemarks,
        TH.DateCreated AS LatestTrackingDate

    FROM OrderFulfillments OFU

    OUTER APPLY
    (
        SELECT TOP 1
            H.NewStatus,
            H.StatusRemarks,
            H.DateCreated
        FROM FulfillmentTrackingHistory H
        WHERE H.FulfillmentID = OFU.FulfillmentID
        ORDER BY H.DateCreated DESC, H.TrackingHistoryID DESC
    ) TH

    WHERE OFU.OrderType = 'PreOrder'
      AND OFU.OrderID = PO.PreOrderID

    ORDER BY OFU.DateCreated DESC, OFU.FulfillmentID DESC
) F;
GO

-- Displays the fulfillment tracking timeline for regular orders and pre-orders
CREATE VIEW vw_CustomerOrderTrackingTimeline
AS

SELECT
    'Regular Order' AS TransactionType,
    O.OrderID AS TransactionID,
    O.OrderNumber AS TransactionNumber,
    O.CustomerID,

    F.FulfillmentID,
    H.TrackingHistoryID,

    H.PreviousStatus,
    H.NewStatus,
    H.StatusRemarks,
    H.UpdatedBy,
    U.FullName AS UpdatedByName,

    H.DateCreated AS TrackingDate

FROM FulfillmentTrackingHistory H

INNER JOIN OrderFulfillments F
    ON H.FulfillmentID = F.FulfillmentID

INNER JOIN Orders O
    ON F.OrderType = 'Regular'
   AND F.OrderID = O.OrderID

LEFT JOIN Users U
    ON H.UpdatedBy = U.UserID

UNION ALL

SELECT
    'Pre-Order' AS TransactionType,
    PO.PreOrderID AS TransactionID,
    PO.PreOrderNumber AS TransactionNumber,
    PO.CustomerID,

    F.FulfillmentID,
    H.TrackingHistoryID,

    H.PreviousStatus,
    H.NewStatus,
    H.StatusRemarks,
    H.UpdatedBy,
    U.FullName AS UpdatedByName,

    H.DateCreated AS TrackingDate

FROM FulfillmentTrackingHistory H

INNER JOIN OrderFulfillments F
    ON H.FulfillmentID = F.FulfillmentID

INNER JOIN PreOrders PO
    ON F.OrderType = 'PreOrder'
   AND F.OrderID = PO.PreOrderID

LEFT JOIN Users U
    ON H.UpdatedBy = U.UserID;
GO

-- Retrieves a customer's order history, newest transactions first
CREATE PROCEDURE usp_GetCustomerOrderHistory
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM Customers
        WHERE CustomerID = @CustomerID
    )
    BEGIN
        RAISERROR('Customer account was not found.', 16, 1);
        RETURN;
    END;

    SELECT *
    FROM vw_CustomerOrderHistory
    WHERE CustomerID = @CustomerID
    ORDER BY TransactionDate DESC, TransactionID DESC;
END;
GO

-- Retrieves tracking updates for a specific regular order or pre-order
CREATE PROCEDURE usp_GetCustomerOrderTracking
    @CustomerID INT,
    @TransactionType NVARCHAR(20),
    @TransactionID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @TransactionType NOT IN ('Regular', 'PreOrder')
    BEGIN
        RAISERROR('Invalid transaction type.', 16, 1);
        RETURN;
    END;

    IF NOT EXISTS
    (
        SELECT 1
        FROM vw_CustomerOrderHistory
        WHERE CustomerID = @CustomerID
          AND TransactionID = @TransactionID
          AND
          (
              (@TransactionType = 'Regular'
               AND TransactionType = 'Regular Order')
              OR
              (@TransactionType = 'PreOrder'
               AND TransactionType = 'Pre-Order')
          )
    )
    BEGIN
        RAISERROR('The requested order was not found for this customer.', 16, 1);
        RETURN;
    END;

    SELECT
        TransactionType,
        TransactionNumber,
        FulfillmentID,
        PreviousStatus,
        NewStatus,
        StatusRemarks,
        UpdatedByName,
        TrackingDate

    FROM vw_CustomerOrderTrackingTimeline

    WHERE CustomerID = @CustomerID
      AND TransactionID = @TransactionID
      AND
      (
          (@TransactionType = 'Regular'
           AND TransactionType = 'Regular Order')
          OR
          (@TransactionType = 'PreOrder'
           AND TransactionType = 'Pre-Order')
      )

    ORDER BY TrackingDate ASC, TrackingHistoryID ASC;
END;
GO

-- Order Fulfillment Status Update System
-- Allows pickup orders to have their own completed status
ALTER TABLE OrderFulfillments
DROP CONSTRAINT CK_OrderFulfillments_Status;
GO

ALTER TABLE OrderFulfillments
ADD CONSTRAINT CK_OrderFulfillments_Status
CHECK
(
    FulfillmentStatus IN
    (
        'Pending',
        'Preparing',
        'ReadyForPickup',
        'Assigned',
        'Dispatched',
        'Delivered',
        'PickedUp',
        'Failed',
        'Cancelled',
        'Returned'
    )
);
GO

-- Updates fulfillment status and automatically records tracking history
CREATE PROCEDURE usp_UpdateFulfillmentStatus
    @FulfillmentID BIGINT,
    @NewStatus NVARCHAR(30),
    @UpdatedBy INT,
    @StatusRemarks NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @PreviousStatus NVARCHAR(30),
        @RequiresAddress BIT,
        @CurrentDate DATETIME2 = SYSDATETIME();

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @PreviousStatus = F.FulfillmentStatus,
            @RequiresAddress = FM.RequiresAddress
        FROM OrderFulfillments F WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN FulfillmentMethods FM
            ON F.FulfillmentMethodID = FM.FulfillmentMethodID
        WHERE F.FulfillmentID = @FulfillmentID;

        IF @PreviousStatus IS NULL
        BEGIN
            RAISERROR('Fulfillment record was not found.', 16, 1);
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM Users
            WHERE UserID = @UpdatedBy
              AND IsActive = 1
        )
        BEGIN
            RAISERROR('The staff account is invalid or inactive.', 16, 1);
        END;

        IF @NewStatus NOT IN
        (
            'Pending',
            'Preparing',
            'ReadyForPickup',
            'Assigned',
            'Dispatched',
            'Delivered',
            'PickedUp',
            'Failed',
            'Cancelled',
            'Returned'
        )
        BEGIN
            RAISERROR('Invalid fulfillment status.', 16, 1);
        END;

        IF @PreviousStatus = @NewStatus
        BEGIN
            RAISERROR('The fulfillment already has this status.', 16, 1);
        END;

        -- Validates the pickup workflow
        IF @NewStatus = 'PickedUp' AND @RequiresAddress = 1
        BEGIN
            RAISERROR('Only pickup fulfillment methods can use the PickedUp status.', 16, 1);
        END;

        -- Validates the delivery workflow
        IF @NewStatus = 'Delivered' AND @RequiresAddress = 0
        BEGIN
            RAISERROR('Pickup fulfillment methods must use the PickedUp status.', 16, 1);
        END;

        -- Validates permitted status transitions
        IF NOT
        (
            (@PreviousStatus = 'Pending'
                AND @NewStatus IN ('Preparing', 'Cancelled'))

            OR

            (@PreviousStatus = 'Preparing'
                AND @NewStatus IN ('ReadyForPickup', 'Assigned', 'Cancelled'))

            OR

            (@PreviousStatus = 'ReadyForPickup'
                AND @NewStatus IN ('PickedUp', 'Cancelled'))

            OR

            (@PreviousStatus = 'Assigned'
                AND @NewStatus IN ('Dispatched', 'Cancelled'))

            OR

            (@PreviousStatus = 'Dispatched'
                AND @NewStatus IN ('Delivered', 'Failed', 'Returned'))

            OR

            (@PreviousStatus = 'Failed'
                AND @NewStatus IN ('Assigned', 'Dispatched', 'Cancelled'))

            OR

            (@PreviousStatus = 'Delivered'
                AND @NewStatus = 'Returned')
        )
        BEGIN
            RAISERROR('This fulfillment status transition is not permitted.', 16, 1);
        END;

        UPDATE OrderFulfillments
        SET
            FulfillmentStatus = @NewStatus,

            DispatchedDate =
                CASE
                    WHEN @NewStatus = 'Dispatched'
                        THEN @CurrentDate
                    ELSE DispatchedDate
                END,

            DeliveredDate =
                CASE
                    WHEN @NewStatus IN ('Delivered', 'PickedUp')
                        THEN @CurrentDate
                    ELSE DeliveredDate
                END,

            DateUpdated = @CurrentDate

        WHERE FulfillmentID = @FulfillmentID;

        INSERT INTO FulfillmentTrackingHistory
        (
            FulfillmentID,
            PreviousStatus,
            NewStatus,
            StatusRemarks,
            UpdatedBy,
            DateCreated
        )
        VALUES
        (
            @FulfillmentID,
            @PreviousStatus,
            @NewStatus,
            @StatusRemarks,
            @UpdatedBy,
            @CurrentDate
        );

        COMMIT TRANSACTION;

        SELECT
            @FulfillmentID AS FulfillmentID,
            @PreviousStatus AS PreviousStatus,
            @NewStatus AS NewStatus,
            @CurrentDate AS DateUpdated,
            'Fulfillment status updated successfully.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Displays all fulfillment assignments and their latest tracking updates
CREATE VIEW vw_AdminFulfillmentMonitoring
AS
SELECT
    F.FulfillmentID,
    F.OrderType,
    F.OrderID,

    CASE
        WHEN F.OrderType = 'Regular'
            THEN O.OrderNumber
        ELSE PO.PreOrderNumber
    END AS TransactionNumber,

    CASE
        WHEN F.OrderType = 'Regular'
            THEN O.CustomerID
        ELSE PO.CustomerID
    END AS CustomerID,

    CASE
        WHEN F.OrderType = 'Regular'
            THEN C1.FullName
        ELSE C2.FullName
    END AS CustomerName,

    FM.MethodName,
    FM.RequiresAddress,

    F.FulfillmentStatus,
    F.ScheduledDate,
    F.DispatchedDate,
    F.DeliveredDate,

    F.AssignedDriverID,
    U.FullName AS AssignedDriver,

    F.TrackingNumber,
    F.DeliveryFee,

    TH.NewStatus AS LatestTrackingStatus,
    TH.StatusRemarks AS LatestTrackingRemarks,
    TH.DateCreated AS LatestTrackingDate,

    F.DateCreated,
    F.DateUpdated

FROM OrderFulfillments F

INNER JOIN FulfillmentMethods FM
    ON F.FulfillmentMethodID = FM.FulfillmentMethodID

LEFT JOIN Orders O
    ON F.OrderType = 'Regular'
   AND F.OrderID = O.OrderID

LEFT JOIN Customers C1
    ON O.CustomerID = C1.CustomerID

LEFT JOIN PreOrders PO
    ON F.OrderType = 'PreOrder'
   AND F.OrderID = PO.PreOrderID

LEFT JOIN Customers C2
    ON PO.CustomerID = C2.CustomerID

LEFT JOIN Users U
    ON F.AssignedDriverID = U.UserID

OUTER APPLY
(
    SELECT TOP 1
        H.NewStatus,
        H.StatusRemarks,
        H.DateCreated

    FROM FulfillmentTrackingHistory H

    WHERE H.FulfillmentID = F.FulfillmentID

    ORDER BY
        H.DateCreated DESC,
        H.TrackingHistoryID DESC
) TH;
GO

-- Assigns an active delivery staff member to a fulfillment
CREATE PROCEDURE usp_AssignFulfillmentDriver
    @FulfillmentID BIGINT,
    @DriverID INT,
    @AssignedBy INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS
        (
            SELECT 1
            FROM Users U
            INNER JOIN UserRoles UR
                ON U.UserID = UR.UserID
            INNER JOIN Roles R
                ON UR.RoleID = R.RoleID
            WHERE U.UserID = @DriverID
              AND U.IsActive = 1
              AND R.RoleName = 'Delivery Staff'
        )
        BEGIN
            RAISERROR('The selected user is not an active delivery staff member.', 16, 1);
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM Users
            WHERE UserID = @AssignedBy
              AND IsActive = 1
        )
        BEGIN
            RAISERROR('The assigning staff account is invalid or inactive.', 16, 1);
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM OrderFulfillments WITH (UPDLOCK, HOLDLOCK)
            WHERE FulfillmentID = @FulfillmentID
              AND FulfillmentStatus IN ('Pending', 'Preparing', 'Assigned', 'Failed')
        )
        BEGIN
            RAISERROR('Fulfillment cannot receive a driver assignment in its current status.', 16, 1);
        END;

        UPDATE OrderFulfillments
        SET
            AssignedDriverID = @DriverID,
            DateUpdated = SYSDATETIME()
        WHERE FulfillmentID = @FulfillmentID;

        COMMIT TRANSACTION;

        SELECT
            @FulfillmentID AS FulfillmentID,
            @DriverID AS AssignedDriverID,
            'Driver assigned successfully.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Adds notification types for fulfillment events
IF NOT EXISTS (
    SELECT 1 FROM NotificationTypes
    WHERE TypeCode = 'FULFILLMENT_UPDATE'
)
BEGIN
    INSERT INTO NotificationTypes
    (
        TypeCode,
        TypeName,
        Description
    )
    VALUES
    (
        'FULFILLMENT_UPDATE',
        'Fulfillment Update',
        'Notifies customers about preparation, dispatch, delivery and pickup progress.'
    );
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM NotificationTypes
    WHERE TypeCode = 'DELIVERY_ATTEMPT_FAILED'
)
BEGIN
    INSERT INTO NotificationTypes
    (
        TypeCode,
        TypeName,
        Description
    )
    VALUES
    (
        'DELIVERY_ATTEMPT_FAILED',
        'Delivery Attempt Failed',
        'Notifies customers when a delivery attempt is unsuccessful.'
    );
END;
GO

-- Creates a customer notification using the actual notification table structure
CREATE OR ALTER PROCEDURE usp_CreateCustomerNotification
    @CustomerID INT,
    @NotificationTypeCode NVARCHAR(50),
    @Title NVARCHAR(180),
    @Message NVARCHAR(1000),
    @ReferenceType NVARCHAR(50) = NULL,
    @ReferenceID BIGINT = NULL,
    @Priority NVARCHAR(20) = 'Normal'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @UserID INT,
        @NotificationTypeID INT,
        @AllowInApp BIT = 1,
        @NotificationID BIGINT;

    BEGIN TRY
        SELECT @UserID = UserID
        FROM Customers
        WHERE CustomerID = @CustomerID
          AND IsActive = 1;

        IF @UserID IS NULL
        BEGIN
            RETURN;
        END;

        SELECT @NotificationTypeID = NotificationTypeID
        FROM NotificationTypes
        WHERE TypeCode = @NotificationTypeCode
          AND IsActive = 1;

        IF @NotificationTypeID IS NULL
        BEGIN
            RAISERROR('Notification type was not found or is inactive.', 16, 1);
            RETURN;
        END;

        IF @Priority NOT IN ('Low', 'Normal', 'High', 'Urgent')
        BEGIN
            RAISERROR('Invalid notification priority.', 16, 1);
            RETURN;
        END;

        SELECT @AllowInApp = AllowInApp
        FROM UserNotificationPreferences
        WHERE UserID = @UserID
          AND NotificationTypeID = @NotificationTypeID;

        IF @AllowInApp = 0
        BEGIN
            RETURN;
        END;

        INSERT INTO Notifications
        (
            UserID,
            NotificationTypeID,
            Title,
            Message,
            ReferenceType,
            ReferenceID,
            Priority,
            IsRead,
            DateCreated
        )
        VALUES
        (
            @UserID,
            @NotificationTypeID,
            @Title,
            @Message,
            @ReferenceType,
            @ReferenceID,
            @Priority,
            0,
            SYSDATETIME()
        );

        SET @NotificationID = SCOPE_IDENTITY();

        INSERT INTO NotificationDeliveries
        (
            NotificationID,
            DeliveryChannel,
            DeliveryStatus,
            AttemptCount,
            SentDate
        )
        VALUES
        (
            @NotificationID,
            'InApp',
            'Sent',
            1,
            SYSDATETIME()
        );

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Sends customer notifications for fulfillment status changes
CREATE OR ALTER PROCEDURE usp_NotifyFulfillmentStatus
    @FulfillmentID BIGINT,
    @NewStatus NVARCHAR(30),
    @StatusRemarks NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @CustomerID INT,
        @OrderType NVARCHAR(20),
        @OrderNumber NVARCHAR(50),
        @NotificationTitle NVARCHAR(180),
        @NotificationMessage NVARCHAR(1000),
        @NotificationTypeCode NVARCHAR(50),
        @Priority NVARCHAR(20) = 'Normal';

    SELECT
        @OrderType = F.OrderType,
        @CustomerID =
            CASE
                WHEN F.OrderType = 'Regular' THEN O.CustomerID
                WHEN F.OrderType = 'PreOrder' THEN PO.CustomerID
            END,
        @OrderNumber =
            CASE
                WHEN F.OrderType = 'Regular' THEN O.OrderNumber
                WHEN F.OrderType = 'PreOrder' THEN PO.PreOrderNumber
            END
    FROM OrderFulfillments F
    LEFT JOIN Orders O
        ON F.OrderType = 'Regular'
       AND F.OrderID = O.OrderID
    LEFT JOIN PreOrders PO
        ON F.OrderType = 'PreOrder'
       AND F.OrderID = PO.PreOrderID
    WHERE F.FulfillmentID = @FulfillmentID;

    IF @CustomerID IS NULL
    BEGIN
        RAISERROR('Fulfillment or associated customer was not found.', 16, 1);
        RETURN;
    END;

    SET @NotificationTypeCode =
        CASE
            WHEN @NewStatus = 'Failed'
                THEN 'DELIVERY_ATTEMPT_FAILED'
            ELSE 'FULFILLMENT_UPDATE'
        END;

    SET @NotificationTitle =
        CASE @NewStatus
            WHEN 'Preparing' THEN 'Your Order Is Being Prepared'
            WHEN 'ReadyForPickup' THEN 'Your Order Is Ready for Pickup'
            WHEN 'Assigned' THEN 'Delivery Staff Assigned'
            WHEN 'Dispatched' THEN 'Your Order Is on Its Way'
            WHEN 'Delivered' THEN 'Your Order Has Been Delivered'
            WHEN 'PickedUp' THEN 'Your Order Has Been Picked Up'
            WHEN 'Failed' THEN 'Delivery Attempt Unsuccessful'
            WHEN 'Cancelled' THEN 'Fulfillment Cancelled'
            WHEN 'Returned' THEN 'Order Returned'
            ELSE 'Order Fulfillment Updated'
        END;

    SET @NotificationMessage =
        CONCAT(
            'Update for ',
            CASE
                WHEN @OrderType = 'Regular' THEN 'order '
                ELSE 'pre-order '
            END,
            @OrderNumber,
            ': ',
            @NotificationTitle,
            '.',
            CASE
                WHEN NULLIF(@StatusRemarks, '') IS NOT NULL
                    THEN CONCAT(' Details: ', @StatusRemarks)
                ELSE ''
            END
        );

    IF @NewStatus IN ('Failed', 'Returned')
        SET @Priority = 'High';

    EXEC usp_CreateCustomerNotification
        @CustomerID = @CustomerID,
        @NotificationTypeCode = @NotificationTypeCode,
        @Title = @NotificationTitle,
        @Message = @NotificationMessage,
        @ReferenceType = 'Fulfillment',
        @ReferenceID = @FulfillmentID,
        @Priority = @Priority;
END;
GO

-- Updates fulfillment and automatically notifies the customer
CREATE OR ALTER PROCEDURE usp_UpdateFulfillmentAndNotify
    @FulfillmentID BIGINT,
    @NewStatus NVARCHAR(30),
    @UpdatedBy INT,
    @StatusRemarks NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        EXEC usp_UpdateFulfillmentStatus
            @FulfillmentID = @FulfillmentID,
            @NewStatus = @NewStatus,
            @UpdatedBy = @UpdatedBy,
            @StatusRemarks = @StatusRemarks;

        EXEC usp_NotifyFulfillmentStatus
            @FulfillmentID = @FulfillmentID,
            @NewStatus = @NewStatus,
            @StatusRemarks = @StatusRemarks;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

-- Displays fulfillment notifications and their delivery records
CREATE VIEW vw_FulfillmentNotificationHistory
AS
SELECT
    N.NotificationID,
    N.UserID,
    U.FullName AS CustomerName,

    NT.TypeCode,
    NT.TypeName,

    N.Title,
    N.Message,

    N.ReferenceType,
    N.ReferenceID,

    ND.DeliveryChannel,
    ND.DeliveryStatus,
    ND.AttemptCount,
    ND.SentDate,
    ND.FailureReason,

    N.IsRead,
    N.DateCreated

FROM Notifications N

INNER JOIN NotificationTypes NT
    ON N.NotificationTypeID = NT.NotificationTypeID

INNER JOIN Users U
    ON N.UserID = U.UserID

LEFT JOIN NotificationDeliveries ND
    ON N.NotificationID = ND.NotificationID

WHERE NT.TypeCode IN
(
    'FULFILLMENT_UPDATE',
    'DELIVERY_ATTEMPT_FAILED'
);
GO

-- Connects each fulfillment record to its specific order or pre-order items
CREATE TABLE OrderFulfillmentItems
(
    FulfillmentItemID BIGINT IDENTITY(1,1) PRIMARY KEY,

    FulfillmentID BIGINT NOT NULL,

    OrderItemID BIGINT NULL,
    PreOrderItemID BIGINT NULL,

    QuantityToFulfill DECIMAL(18,3) NOT NULL,
    QuantityFulfilled DECIMAL(18,3) NOT NULL DEFAULT 0,

    QuantityPending AS
    (
        QuantityToFulfill - QuantityFulfilled
    ) PERSISTED,

    DateCreated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    DateUpdated DATETIME2 NULL,

    CONSTRAINT FK_OrderFulfillmentItems_Fulfillment
        FOREIGN KEY (FulfillmentID)
        REFERENCES OrderFulfillments(FulfillmentID),

    CONSTRAINT FK_OrderFulfillmentItems_OrderItem
        FOREIGN KEY (OrderItemID)
        REFERENCES OrderItems(OrderItemID),

    CONSTRAINT FK_OrderFulfillmentItems_PreOrderItem
        FOREIGN KEY (PreOrderItemID)
        REFERENCES PreOrderItems(PreOrderItemID),

    CONSTRAINT CK_OrderFulfillmentItems_ItemReference
        CHECK
        (
            (OrderItemID IS NOT NULL AND PreOrderItemID IS NULL)
            OR
            (OrderItemID IS NULL AND PreOrderItemID IS NOT NULL)
        ),

    CONSTRAINT CK_OrderFulfillmentItems_Quantity
        CHECK
        (
            QuantityToFulfill > 0
            AND QuantityFulfilled >= 0
            AND QuantityFulfilled <= QuantityToFulfill
        )
);
GO

-- Prevents duplicate regular order items within one fulfillment
CREATE UNIQUE INDEX UX_OrderFulfillmentItems_OrderItem
ON OrderFulfillmentItems(FulfillmentID, OrderItemID)
WHERE OrderItemID IS NOT NULL;
GO

-- Prevents duplicate pre-order items within one fulfillment
CREATE UNIQUE INDEX UX_OrderFulfillmentItems_PreOrderItem
ON OrderFulfillmentItems(FulfillmentID, PreOrderItemID)
WHERE PreOrderItemID IS NOT NULL;
GO

-- Supports fulfillment item lookups
CREATE INDEX IX_OrderFulfillmentItems_FulfillmentID
ON OrderFulfillmentItems(FulfillmentID);
GO

-- Validates fulfillment item ownership and allocated quantities
CREATE TRIGGER TR_OrderFulfillmentItems_Validate
ON OrderFulfillmentItems
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Validates that each item belongs to the fulfillment's transaction
    IF EXISTS
    (
        SELECT 1
        FROM inserted I
        INNER JOIN OrderFulfillments F
            ON I.FulfillmentID = F.FulfillmentID
        LEFT JOIN OrderItems OI
            ON I.OrderItemID = OI.OrderItemID
        LEFT JOIN PreOrderItems POI
            ON I.PreOrderItemID = POI.PreOrderItemID
        WHERE
            (
                F.OrderType = 'Regular'
                AND
                (
                    I.OrderItemID IS NULL
                    OR OI.OrderID IS NULL
                    OR OI.OrderID <> F.OrderID
                )
            )
            OR
            (
                F.OrderType = 'PreOrder'
                AND
                (
                    I.PreOrderItemID IS NULL
                    OR POI.PreOrderID IS NULL
                    OR POI.PreOrderID <> F.OrderID
                )
            )
    )
    BEGIN
        RAISERROR(
            'The selected item does not belong to this fulfillment transaction.',
            16, 1
        );

        ROLLBACK TRANSACTION;
        RETURN;
    END;

    -- Prevents regular order quantities from being overallocated
    IF EXISTS
    (
        SELECT 1
        FROM
        (
            SELECT DISTINCT OrderItemID
            FROM inserted
            WHERE OrderItemID IS NOT NULL
        ) A
        INNER JOIN OrderItems OI
            ON A.OrderItemID = OI.OrderItemID
        CROSS APPLY
        (
            SELECT
                SUM(QuantityToFulfill) AS AllocatedQuantity,
                SUM(QuantityFulfilled) AS FulfilledAllocation
            FROM OrderFulfillmentItems
            WHERE OrderItemID = A.OrderItemID
        ) X
        WHERE
            X.AllocatedQuantity
            +
            CASE
                WHEN OI.FulfilledQuantity > X.FulfilledAllocation
                    THEN OI.FulfilledQuantity - X.FulfilledAllocation
                ELSE 0
            END
            > OI.Quantity - OI.CancelledQuantity
    )
    BEGIN
        RAISERROR(
            'Allocated fulfillment quantity exceeds the remaining regular order item quantity.',
            16, 1
        );

        ROLLBACK TRANSACTION;
        RETURN;
    END;

    -- Prevents pre-order quantities from being overallocated
    IF EXISTS
    (
        SELECT 1
        FROM
        (
            SELECT DISTINCT PreOrderItemID
            FROM inserted
            WHERE PreOrderItemID IS NOT NULL
        ) A
        INNER JOIN PreOrderItems POI
            ON A.PreOrderItemID = POI.PreOrderItemID
        CROSS APPLY
        (
            SELECT
                SUM(QuantityToFulfill) AS AllocatedQuantity,
                SUM(QuantityFulfilled) AS FulfilledAllocation
            FROM OrderFulfillmentItems
            WHERE PreOrderItemID = A.PreOrderItemID
        ) X
        WHERE
            X.AllocatedQuantity
            +
            CASE
                WHEN POI.FulfilledQuantity > X.FulfilledAllocation
                    THEN POI.FulfilledQuantity - X.FulfilledAllocation
                ELSE 0
            END
            > POI.Quantity - POI.CancelledQuantity
    )
    BEGIN
        RAISERROR(
            'Allocated fulfillment quantity exceeds the remaining pre-order item quantity.',
            16, 1
        );

        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
GO


CREATE VIEW vw_OrderFulfillmentItems
AS

SELECT
    FI.FulfillmentItemID,
    FI.FulfillmentID,

    F.OrderType,
    F.OrderID,

    O.OrderNumber AS TransactionNumber,

    OI.OrderItemID AS TransactionItemID,
    OI.ProductID,
    OI.ProductCodeSnapshot AS ProductCode,
    OI.ProductNameSnapshot AS ProductName,
    OI.UnitNameSnapshot AS UnitName,

    OI.Quantity AS OriginalQuantity,
    OI.FulfilledQuantity AS TotalFulfilledQuantity,
    OI.CancelledQuantity,

    FI.QuantityToFulfill,
    FI.QuantityFulfilled,
    FI.QuantityPending,

    F.FulfillmentStatus,

    FI.DateCreated,
    FI.DateUpdated

FROM OrderFulfillmentItems FI
INNER JOIN OrderFulfillments F
    ON FI.FulfillmentID = F.FulfillmentID
INNER JOIN Orders O
    ON F.OrderType = 'Regular'
   AND F.OrderID = O.OrderID
INNER JOIN OrderItems OI
    ON FI.OrderItemID = OI.OrderItemID

UNION ALL

SELECT
    FI.FulfillmentItemID,
    FI.FulfillmentID,

    F.OrderType,
    F.OrderID,

    PO.PreOrderNumber AS TransactionNumber,

    POI.PreOrderItemID AS TransactionItemID,
    POI.ProductID,
    POI.ProductCodeSnapshot AS ProductCode,
    POI.ProductNameSnapshot AS ProductName,
    POI.UnitNameSnapshot AS UnitName,

    POI.Quantity AS OriginalQuantity,
    POI.FulfilledQuantity AS TotalFulfilledQuantity,
    POI.CancelledQuantity,

    FI.QuantityToFulfill,
    FI.QuantityFulfilled,
    FI.QuantityPending,

    F.FulfillmentStatus,

    FI.DateCreated,
    FI.DateUpdated

FROM OrderFulfillmentItems FI
INNER JOIN OrderFulfillments F
    ON FI.FulfillmentID = F.FulfillmentID
INNER JOIN PreOrders PO
    ON F.OrderType = 'PreOrder'
   AND F.OrderID = PO.PreOrderID
INNER JOIN PreOrderItems POI
    ON FI.PreOrderItemID = POI.PreOrderItemID;
GO


CREATE OR ALTER PROCEDURE usp_CompleteFulfillmentItems
    @FulfillmentID BIGINT,
    @PerformedBy INT = NULL,
    @FulfillmentNotes NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @OrderType NVARCHAR(20),
        @OrderID BIGINT,
        @PreOrderID BIGINT,
        @FulfillmentStatus NVARCHAR(30),

        @FulfillmentItemID BIGINT,
        @OrderItemID BIGINT,
        @PreOrderItemID BIGINT,
        @ProductID BIGINT,

        @SalesQuantity DECIMAL(18,3),
        @InventoryQuantity DECIMAL(18,3),
        @ConversionFactor DECIMAL(18,3),

        @StockReservationID BIGINT,
        @ReservedAvailable DECIMAL(18,3),

        @QuantityOnHand DECIMAL(18,3),
        @QuantityReserved DECIMAL(18,3),

        @CompletedItems INT = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @OrderType = OrderType,
            @FulfillmentStatus = FulfillmentStatus,
            @OrderID = CASE WHEN OrderType = 'Regular' THEN OrderID END,
            @PreOrderID = CASE WHEN OrderType = 'PreOrder' THEN OrderID END
        FROM OrderFulfillments WITH (UPDLOCK, HOLDLOCK)
        WHERE FulfillmentID = @FulfillmentID;

        IF @OrderType IS NULL
        BEGIN
            RAISERROR('Fulfillment record was not found.', 16, 1);
        END;

        IF @FulfillmentStatus NOT IN ('Delivered', 'PickedUp')
        BEGIN
            RAISERROR('Only delivered or picked-up fulfillments can be completed.', 16, 1);
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM OrderFulfillmentItems
            WHERE FulfillmentID = @FulfillmentID
              AND QuantityFulfilled < QuantityToFulfill
        )
        BEGIN
            RAISERROR('No pending fulfillment items were found.', 16, 1);
        END;

        DECLARE FulfillmentItemCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT
            FI.FulfillmentItemID,
            FI.OrderItemID,
            FI.PreOrderItemID,
            CASE
                WHEN @OrderType = 'Regular' THEN OI.ProductID
                ELSE POI.ProductID
            END AS ProductID,
            FI.QuantityToFulfill - FI.QuantityFulfilled AS SalesQuantity,
            CASE
                WHEN @OrderType = 'Regular' THEN OI.ConversionFactorSnapshot
                ELSE POI.ConversionFactorSnapshot
            END AS ConversionFactor
        FROM OrderFulfillmentItems FI
        LEFT JOIN OrderItems OI
            ON FI.OrderItemID = OI.OrderItemID
        LEFT JOIN PreOrderItems POI
            ON FI.PreOrderItemID = POI.PreOrderItemID
        WHERE FI.FulfillmentID = @FulfillmentID
          AND FI.QuantityFulfilled < FI.QuantityToFulfill;

        OPEN FulfillmentItemCursor;

        FETCH NEXT FROM FulfillmentItemCursor
        INTO
            @FulfillmentItemID,
            @OrderItemID,
            @PreOrderItemID,
            @ProductID,
            @SalesQuantity,
            @ConversionFactor;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @ProductID IS NULL
               OR @ConversionFactor IS NULL
               OR @ConversionFactor <= 0
            BEGIN
                RAISERROR('Fulfillment item has an invalid product or conversion factor.', 16, 1);
            END;

            SET @InventoryQuantity =
                @SalesQuantity * @ConversionFactor;

            SET @StockReservationID = NULL;
            SET @ReservedAvailable = 0;

            IF @OrderType = 'Regular'
            BEGIN
                SELECT
                    @StockReservationID = StockReservationID,
                    @ReservedAvailable =
                        ReservedQuantity - ReleasedQuantity - FulfilledQuantity
                FROM StockReservations WITH (UPDLOCK, HOLDLOCK)
                WHERE OrderItemID = @OrderItemID
                  AND OrderID = @OrderID;
            END;
            ELSE
            BEGIN
                SELECT
                    @StockReservationID = StockReservationID,
                    @ReservedAvailable =
                        ReservedQuantity - ReleasedQuantity - FulfilledQuantity
                FROM StockReservations WITH (UPDLOCK, HOLDLOCK)
                WHERE PreOrderItemID = @PreOrderItemID
                  AND PreOrderID = @PreOrderID;
            END;

            IF @StockReservationID IS NULL
            BEGIN
                RAISERROR('A stock reservation was not found for a fulfillment item.', 16, 1);
            END;

            IF @ReservedAvailable < @InventoryQuantity
            BEGIN
                RAISERROR('Reserved stock is insufficient for the fulfillment quantity.', 16, 1);
            END;

            SELECT
                @QuantityOnHand = QuantityOnHand,
                @QuantityReserved = QuantityReserved
            FROM ProductInventory WITH (UPDLOCK, HOLDLOCK)
            WHERE ProductID = @ProductID;

            IF @QuantityOnHand IS NULL
            BEGIN
                RAISERROR('Product inventory record was not found.', 16, 1);
            END;

            IF @QuantityOnHand < @InventoryQuantity
               OR @QuantityReserved < @InventoryQuantity
            BEGIN
                RAISERROR('Physical inventory and reserved inventory do not match.', 16, 1);
            END;

            UPDATE ProductInventory
            SET
                QuantityOnHand = QuantityOnHand - @InventoryQuantity,
                QuantityReserved = QuantityReserved - @InventoryQuantity,
                LastStockUpdated = SYSDATETIME()
            WHERE ProductID = @ProductID;

            UPDATE StockReservations
            SET
                FulfilledQuantity = FulfilledQuantity + @InventoryQuantity,
                ReservationStatus =
                    CASE
                        WHEN ReleasedQuantity + FulfilledQuantity + @InventoryQuantity
                             >= ReservedQuantity
                        THEN
                            CASE
                                WHEN ReleasedQuantity > 0 THEN 'PartiallyReleased'
                                ELSE 'Fulfilled'
                            END
                        ELSE 'PartiallyFulfilled'
                    END,
                CompletedAt =
                    CASE
                        WHEN ReleasedQuantity + FulfilledQuantity + @InventoryQuantity
                             >= ReservedQuantity
                        THEN SYSDATETIME()
                        ELSE CompletedAt
                    END,
                LastModified = SYSDATETIME()
            WHERE StockReservationID = @StockReservationID;

            IF @OrderType = 'Regular'
            BEGIN
                UPDATE OrderItems
                SET FulfilledQuantity = FulfilledQuantity + @SalesQuantity
                WHERE OrderItemID = @OrderItemID
                  AND OrderID = @OrderID
                  AND FulfilledQuantity + @SalesQuantity
                      <= Quantity - CancelledQuantity;

                IF @@ROWCOUNT = 0
                BEGIN
                    RAISERROR('Regular order item fulfillment exceeds its remaining quantity.', 16, 1);
                END;
            END;
            ELSE
            BEGIN
                UPDATE PreOrderItems
                SET FulfilledQuantity = FulfilledQuantity + @SalesQuantity
                WHERE PreOrderItemID = @PreOrderItemID
                  AND PreOrderID = @PreOrderID
                  AND FulfilledQuantity + @SalesQuantity
                      <= Quantity - CancelledQuantity;

                IF @@ROWCOUNT = 0
                BEGIN
                    RAISERROR('Pre-order item fulfillment exceeds its remaining quantity.', 16, 1);
                END;
            END;

            UPDATE OrderFulfillmentItems
            SET
                QuantityFulfilled = QuantityFulfilled + @SalesQuantity,
                DateUpdated = SYSDATETIME()
            WHERE FulfillmentItemID = @FulfillmentItemID;

            INSERT INTO InventoryTransactions
            (
                ProductID,
                TransactionType,
                QuantityChange,
                QuantityBefore,
                QuantityAfter,
                ReferenceType,
                ReferenceID,
                Remarks,
                PerformedBy
            )
            VALUES
            (
                @ProductID,
                'StockFulfilled',
                -@InventoryQuantity,
                @QuantityOnHand,
                @QuantityOnHand - @InventoryQuantity,
                'Fulfillment',
                @FulfillmentID,
                ISNULL(@FulfillmentNotes, 'Allocated fulfillment item completed.'),
                @PerformedBy
            );

            SET @CompletedItems = @CompletedItems + 1;

            FETCH NEXT FROM FulfillmentItemCursor
            INTO
                @FulfillmentItemID,
                @OrderItemID,
                @PreOrderItemID,
                @ProductID,
                @SalesQuantity,
                @ConversionFactor;
        END;

        CLOSE FulfillmentItemCursor;
        DEALLOCATE FulfillmentItemCursor;

        IF @OrderType = 'Regular'
        BEGIN
            EXEC usp_SynchronizeOrderStatus
                @OrderID = @OrderID;
        END;
        ELSE
        BEGIN
            EXEC usp_SynchronizePreOrderStatus
                @PreOrderID = @PreOrderID;
        END;

        COMMIT TRANSACTION;

        SELECT
            @FulfillmentID AS FulfillmentID,
            @CompletedItems AS CompletedItems,
            'Fulfillment item quantities have been completed successfully.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'FulfillmentItemCursor') >= 0
            CLOSE FulfillmentItemCursor;

        IF CURSOR_STATUS('local', 'FulfillmentItemCursor') > -3
            DEALLOCATE FulfillmentItemCursor;

        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO


CREATE OR ALTER PROCEDURE usp_UpdateFulfillmentAndNotify
    @FulfillmentID BIGINT,
    @NewStatus NVARCHAR(30),
    @UpdatedBy INT,
    @StatusRemarks NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        
        EXEC usp_UpdateFulfillmentStatus
            @FulfillmentID = @FulfillmentID,
            @NewStatus = @NewStatus,
            @UpdatedBy = @UpdatedBy,
            @StatusRemarks = @StatusRemarks;

        
        IF @NewStatus IN ('Delivered', 'PickedUp')
        BEGIN
            EXEC usp_CompleteFulfillmentItems
                @FulfillmentID = @FulfillmentID,
                @PerformedBy = @UpdatedBy,
                @FulfillmentNotes = @StatusRemarks;
        END;

        
        EXEC usp_NotifyFulfillmentStatus
            @FulfillmentID = @FulfillmentID,
            @NewStatus = @NewStatus,
            @StatusRemarks = @StatusRemarks;

        COMMIT TRANSACTION;

        SELECT
            @FulfillmentID AS FulfillmentID,
            @NewStatus AS NewStatus,
            'Fulfillment update, inventory processing, and customer notification completed.' AS ResultMessage;

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000);
        SET @ErrorMessage = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO