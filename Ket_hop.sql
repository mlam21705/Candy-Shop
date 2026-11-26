-- ================================
-- CREATE DATABASE
-- ================================
CREATE DATABASE PRJ301_Assignment;
GO
USE PRJ301_Assignment;
GO

-- ================================
-- 1. USERS
-- Merged: isBanned, banReason, bannedAt (from DBUser.sql)
-- ================================
CREATE TABLE Users (
    userID      INT IDENTITY(1,1) PRIMARY KEY,
    fullName    NVARCHAR(100),
    userName    VARCHAR(50)  UNIQUE NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    phone       VARCHAR(20),
    password    VARCHAR(255) NOT NULL,
    address     NVARCHAR(255),
    roleID      INT NOT NULL,
    isBanned    BIT DEFAULT 0,
    bombCount   INT DEFAULT 0,
    banReason   NVARCHAR(255),
    bannedAt    DATETIME,
    status      BIT DEFAULT 1
);

-- ================================
-- 2. CATEGORY
-- ================================
CREATE TABLE Category (
    categoryID   INT IDENTITY(1,1) PRIMARY KEY,
    categoryName NVARCHAR(100) NOT NULL,
    status       BIT DEFAULT 1
);

-- ================================
-- 3. PRODUCTS
-- ================================
CREATE TABLE Products (
    productID   INT IDENTITY(1,1) PRIMARY KEY,
    productName NVARCHAR(200) NOT NULL,
    description NVARCHAR(MAX),
    price       DECIMAL(18,2) NOT NULL,
    costPrice   DECIMAL(18,2) DEFAULT 0,
    image       NVARCHAR(MAX),
    createDate  DATETIME DEFAULT GETDATE(),
    status      BIT DEFAULT 1,
    isDeleted   BIT DEFAULT 0,
    categoryID  INT,
    CONSTRAINT FK_Product_Category FOREIGN KEY (categoryID) REFERENCES Category(categoryID)
);

-- ================================
-- 4. PRODUCT VARIANTS
-- ================================
CREATE TABLE ProductVariants (
    variantID INT IDENTITY(1,1) PRIMARY KEY,
    productID INT NOT NULL,
    flavor    NVARCHAR(100) NOT NULL,
    price     DECIMAL(18,2) NOT NULL,
    stock     INT DEFAULT 0,
    status    BIT DEFAULT 1,
    FOREIGN KEY (productID) REFERENCES Products(productID)
);

-- ================================
-- 5. PRODUCT IMAGES
-- Merged: variantID (from DBUser.sql)
-- ================================
CREATE TABLE ProductImages (
    imageID   INT IDENTITY(1,1) PRIMARY KEY,
    productID INT NOT NULL,
    imageUrl  NVARCHAR(300) NOT NULL,
    isMain    BIT DEFAULT 0,
    variantID INT,
    FOREIGN KEY (productID) REFERENCES Products(productID),
    FOREIGN KEY (variantID) REFERENCES ProductVariants(variantID)
);

-- ================================
-- 6. INVENTORY
-- ================================
CREATE TABLE Inventory (
    inventoryID       INT IDENTITY(1,1) PRIMARY KEY,
    productID         INT UNIQUE,
    stockQty          INT DEFAULT 0,
    warehouseLocation NVARCHAR(100),
    updatedBy         INT,
    updatedTime       DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (productID) REFERENCES Products(productID),
    FOREIGN KEY (updatedBy) REFERENCES Users(userID)
);

-- ================================
-- 7. REVIEW
-- Merged: adminReply, replyTime (from CreateTable.sql)
-- ================================
CREATE TABLE Review (
    reviewID   INT IDENTITY(1,1) PRIMARY KEY,
    userID     INT,
    productID  INT,
    rating     INT CHECK (rating BETWEEN 1 AND 5),
    comment    NVARCHAR(MAX),
    createTime DATETIME DEFAULT GETDATE(),
    adminReply NVARCHAR(MAX),
    replyTime  DATETIME,
    FOREIGN KEY (userID)    REFERENCES Users(userID),
    FOREIGN KEY (productID) REFERENCES Products(productID)
);

-- ================================
-- 8. CART
-- ================================
CREATE TABLE Cart (
    cartID     INT IDENTITY(1,1) PRIMARY KEY,
    userID     INT,
    createDate DATETIME DEFAULT GETDATE(),
    updateDate DATETIME,
    FOREIGN KEY (userID) REFERENCES Users(userID)
);

-- ================================
-- 9. CART ITEM
-- Merged: variantID, isSelected, updatedAt (from DBUser.sql)
-- ================================
CREATE TABLE CartItem (
    cartItemID        INT IDENTITY(1,1) PRIMARY KEY,
    cartID            INT NOT NULL,
    productID         INT NOT NULL,
    variantID         INT NOT NULL,
    quantity          INT DEFAULT 1,
    unitPriceSnapshot DECIMAL(18,2),
    isSelected        BIT DEFAULT 0,
    updatedAt         DATETIME,
    CONSTRAINT FK_CartItem_Cart        FOREIGN KEY (cartID)     REFERENCES Cart(cartID),
    CONSTRAINT FK_CartItem_Product     FOREIGN KEY (productID)  REFERENCES Products(productID),
    CONSTRAINT FK_CartItem_Variant     FOREIGN KEY (variantID)  REFERENCES ProductVariants(variantID),
    CONSTRAINT UQ_Cart_Product_Variant UNIQUE (cartID, productID, variantID)
);

-- ================================
-- 10. VOUCHER
-- ================================
CREATE TABLE Voucher (
    voucherID      INT IDENTITY(1,1) PRIMARY KEY,
    code           VARCHAR(50) UNIQUE NOT NULL,
    discountAmount DECIMAL(18,2) NOT NULL,
    minOrderValue  DECIMAL(18,2) DEFAULT 0,
    quantity       INT DEFAULT 0,
    startDate      DATETIME DEFAULT GETDATE(),
    endDate        DATETIME,
    status         BIT DEFAULT 1
);

-- ================================
-- 11. ORDERS
-- Merged: paymentMethod, receiverName, receiverPhone, addressText (from DBUser.sql)
-- ================================
CREATE TABLE Orders (
    orderID       INT IDENTITY(1,1) PRIMARY KEY,
    userID        INT NOT NULL,
    orderCode     VARCHAR(50) UNIQUE,
    orderDate     DATETIME DEFAULT GETDATE(),
    subTotal      DECIMAL(18,2),
    shippingFee   DECIMAL(18,2),
    totalAmount   DECIMAL(18,2),
    status        NVARCHAR(50),
    voucherID     INT,
    paymentMethod NVARCHAR(50),
    receiverName  NVARCHAR(100),
    receiverPhone VARCHAR(20),
    addressText   NVARCHAR(255),
    adminLoss     DECIMAL(18,2) DEFAULT 0,
    FOREIGN KEY (userID)    REFERENCES Users(userID),
    FOREIGN KEY (voucherID) REFERENCES Voucher(voucherID)
);

-- ================================
-- 12. ORDER DETAIL
-- Merged: variantID (from DBUser.sql)
-- ================================
CREATE TABLE OrderDetail (
    orderDetailID     INT IDENTITY(1,1) PRIMARY KEY,
    orderID           INT NOT NULL,
    productID         INT NOT NULL,
    variantID         INT,
    orderDetailDate   DATETIME DEFAULT GETDATE(),
    unitPriceSnapshot DECIMAL(18,2),
    quantity          INT NOT NULL,
    lineTotal         DECIMAL(18,2),
    FOREIGN KEY (orderID)   REFERENCES Orders(orderID),
    FOREIGN KEY (productID) REFERENCES Products(productID),
    FOREIGN KEY (variantID) REFERENCES ProductVariants(variantID)
);

-- ================================
-- 13. PAYMENT
-- ================================
CREATE TABLE Payment (
    paymentID     INT IDENTITY(1,1) PRIMARY KEY,
    orderID       INT UNIQUE,
    method        NVARCHAR(50),
    transactionID VARCHAR(100),
    paidTime      DATETIME,
    status        NVARCHAR(50),
    FOREIGN KEY (orderID) REFERENCES Orders(orderID)
);

-- ================================
-- 14. SHIPMENT
-- ================================
CREATE TABLE Shipment (
    shipmentID    INT IDENTITY(1,1) PRIMARY KEY,
    orderID       INT UNIQUE,
    trackingNo    VARCHAR(100),
    carrierName   NVARCHAR(100),
    shipTime      DATETIME,
    deliverTime   DATETIME,
    receiverName  NVARCHAR(100),
    receiverPhone VARCHAR(20),
    addressText   NVARCHAR(255),
    status        NVARCHAR(50),
    FOREIGN KEY (orderID) REFERENCES Orders(orderID)
);

-- ================================
-- 15. USER ADDRESS (from DBUser.sql)
-- ================================
CREATE TABLE UserAddress (
    addressID     INT IDENTITY(1,1) PRIMARY KEY,
    userID        INT NOT NULL,
    receiverName  NVARCHAR(100) NOT NULL,
    receiverPhone VARCHAR(20) NOT NULL,
    addressText   NVARCHAR(255) NOT NULL,
    isDefault     BIT DEFAULT 0,
    createdAt     DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (userID) REFERENCES Users(userID)
);

-- ================================
-- 16. USER VIOLATION (from DBUser.sql)
-- ================================
CREATE TABLE UserViolation (
    violationID   INT IDENTITY(1,1) PRIMARY KEY,
    userID        INT NOT NULL,
    orderID       INT,
    violationType NVARCHAR(100) NOT NULL,
    note          NVARCHAR(255),
    createdAt     DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (userID)   REFERENCES Users(userID),
    FOREIGN KEY (orderID)  REFERENCES Orders(orderID)
);

-- ================================
-- 17. USER VOUCHER (from DBUser.sql)
-- ================================
CREATE TABLE UserVoucher (
    userID    INT,
    voucherID INT,
    qty       INT DEFAULT 1,
    claimedAt DATETIME DEFAULT GETDATE(),
    PRIMARY KEY (userID, voucherID),
    FOREIGN KEY (userID)    REFERENCES Users(userID),
    FOREIGN KEY (voucherID) REFERENCES Voucher(voucherID)
);

-- ================================
-- 18. NOTIFICATIONS (from CreateTable.sql)
-- ================================
CREATE TABLE Notifications (
    notificationID INT IDENTITY(1,1) PRIMARY KEY,
    userID         INT,
    message        NVARCHAR(500),
    isRead         BIT DEFAULT 0,
    createdDate    DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (userID) REFERENCES Users(userID)
);

GO