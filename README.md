# BanhKeo – Hệ thống Quản lý Thương mại Bánh Kẹo

Dự án hợp nhất Admin + User thành một ứng dụng web duy nhất chạy trên Apache Tomcat/TomEE với JDK 17.

## Cấu trúc dự án

```
BanhKeo/
├── src/java/
│   ├── controller/   ← Tất cả Servlet (Admin + User)
│   ├── dal/          ← Data Access Layer (DAO)
│   └── model/        ← Model classes
├── web/
│   ├── admin/        ← JSP trang Admin
│   ├── css/          ← CSS Admin
│   └── *.jsp         ← JSP trang User
├── lib/              ← ĐẶT CÁC FILE JAR VÀO ĐÂY
└── nbproject/        ← Cấu hình NetBeans
```

## Thư viện cần thiết (đặt vào thư mục `lib/`)

- `jakarta.servlet.jsp.jstl-2.0.0.jar`
- `jakarta.servlet.jsp.jstl-api-2.0.0.jar`
- `jaxb-api-2.1.jar`
- `mssql-jdbc-13.2.0.jre11.jar`

## Cấu hình Database

**Mặc định:** SQL Server tại `localhost:1433`, database `PRJ301Assignment`, user `sa`, pass `admin`

Để thay đổi, sửa file `src/java/dal/DBContext.java` hoặc set System Properties:
- `db.url` – JDBC URL đầy đủ
- `db.user` – Tên đăng nhập
- `db.pass` – Mật khẩu

## SQL Schema (chạy trước khi deploy)

```sql
-- Tạo database
CREATE DATABASE PRJ301Assignment;
USE PRJ301Assignment;

-- Bảng Users
CREATE TABLE Users (
    userID    INT PRIMARY KEY IDENTITY(1,1),
    fullName  NVARCHAR(100),
    userName  NVARCHAR(50) UNIQUE NOT NULL,
    email     NVARCHAR(100) UNIQUE NOT NULL,
    phone     NVARCHAR(20),
    address   NVARCHAR(255),
    password  NVARCHAR(255) NOT NULL,
    roleID    INT DEFAULT 2,          -- 1=Admin, 2=Customer, 3=Staff
    isBanned  BIT DEFAULT 0,
    bombCount INT DEFAULT 0,
    banReason NVARCHAR(255),
    bannedAt  DATETIME
);

-- Bảng Category
CREATE TABLE Category (
    categoryID   INT PRIMARY KEY IDENTITY(1,1),
    categoryName NVARCHAR(100) NOT NULL,
    status       INT DEFAULT 1        -- 1=active, 0=inactive
);

-- Bảng Products
CREATE TABLE Products (
    productID   INT PRIMARY KEY IDENTITY(1,1),
    productName NVARCHAR(200) NOT NULL,
    description NVARCHAR(MAX),
    price       DECIMAL(18,2),
    costPrice   DECIMAL(18,2),
    image       NVARCHAR(500),
    createDate  DATETIME DEFAULT GETDATE(),
    status      INT DEFAULT 1,
    isDeleted   BIT DEFAULT 0,
    categoryID  INT REFERENCES Category(categoryID)
);

-- Bảng ProductVariants
CREATE TABLE ProductVariants (
    variantID  INT PRIMARY KEY IDENTITY(1,1),
    productID  INT REFERENCES Products(productID),
    flavor     NVARCHAR(100),
    price      DECIMAL(18,2),
    stock      INT DEFAULT 0,
    status     INT DEFAULT 1
);

-- Bảng ProductImages
CREATE TABLE ProductImages (
    imageID   INT PRIMARY KEY IDENTITY(1,1),
    productID INT REFERENCES Products(productID),
    variantID INT REFERENCES ProductVariants(variantID),
    imageUrl  NVARCHAR(500),
    isMain    BIT DEFAULT 0
);

-- Bảng Voucher
CREATE TABLE Voucher (
    voucherID      INT PRIMARY KEY IDENTITY(1,1),
    code           NVARCHAR(50) UNIQUE NOT NULL,
    discountAmount DECIMAL(18,2),
    minOrderValue  DECIMAL(18,2) DEFAULT 0,
    quantity       INT DEFAULT 1,
    startDate      DATETIME,
    endDate        DATETIME,
    status         BIT DEFAULT 1
);

-- Bảng UserVoucher
CREATE TABLE UserVoucher (
    userID    INT REFERENCES Users(userID),
    voucherID INT REFERENCES Voucher(voucherID),
    qty       INT DEFAULT 1,
    PRIMARY KEY (userID, voucherID)
);

-- Bảng Orders
CREATE TABLE Orders (
    orderID     INT PRIMARY KEY IDENTITY(1,1),
    userID      INT REFERENCES Users(userID),
    orderDate   DATETIME DEFAULT GETDATE(),
    subTotal    DECIMAL(18,2),
    shippingFee DECIMAL(18,2) DEFAULT 0,
    totalAmount DECIMAL(18,2),
    status      NVARCHAR(50) DEFAULT 'Pending',
    voucherID   INT REFERENCES Voucher(voucherID),
    orderCode   NVARCHAR(50),
    adminLoss   DECIMAL(18,2) DEFAULT 0
);

-- Bảng OrderDetail
CREATE TABLE OrderDetail (
    orderDetailID     INT PRIMARY KEY IDENTITY(1,1),
    orderID           INT REFERENCES Orders(orderID),
    productID         INT REFERENCES Products(productID),
    variantID         INT REFERENCES ProductVariants(variantID),
    unitPriceSnapshot DECIMAL(18,2),
    quantity          INT,
    lineTotal         DECIMAL(18,2)
);

-- Bảng Shipment
CREATE TABLE Shipment (
    shipmentID    INT PRIMARY KEY IDENTITY(1,1),
    orderID       INT REFERENCES Orders(orderID),
    trackingNo    NVARCHAR(100),
    carrierName   NVARCHAR(100),
    shipTime      DATETIME,
    deliverTime   DATETIME,
    receiverName  NVARCHAR(100),
    receiverPhone NVARCHAR(20),
    addressText   NVARCHAR(255),
    status        NVARCHAR(50)
);

-- Bảng Payment
CREATE TABLE Payment (
    paymentID     INT PRIMARY KEY IDENTITY(1,1),
    orderID       INT REFERENCES Orders(orderID),
    method        NVARCHAR(50),
    transactionID NVARCHAR(100),
    paidTime      DATETIME,
    status        NVARCHAR(50)
);

-- Bảng Review
CREATE TABLE Review (
    reviewID   INT PRIMARY KEY IDENTITY(1,1),
    userID     INT REFERENCES Users(userID),
    productID  INT REFERENCES Products(productID),
    rating     INT,
    comment    NVARCHAR(MAX),
    createTime DATETIME DEFAULT GETDATE(),
    adminReply NVARCHAR(MAX),
    replyTime  DATETIME
);

-- Bảng Cart
CREATE TABLE Cart (
    cartID     INT PRIMARY KEY IDENTITY(1,1),
    userID     INT REFERENCES Users(userID),
    createDate DATETIME DEFAULT GETDATE()
);

-- Bảng CartItem
CREATE TABLE CartItem (
    cartItemID        INT PRIMARY KEY IDENTITY(1,1),
    cartID            INT REFERENCES Cart(cartID),
    productID         INT REFERENCES Products(productID),
    variantID         INT REFERENCES ProductVariants(variantID),
    quantity          INT DEFAULT 1,
    unitPriceSnapshot DECIMAL(18,2),
    isSelected        BIT DEFAULT 1,
    updatedAt         DATETIME DEFAULT GETDATE()
);

-- Bảng UserAddress
CREATE TABLE UserAddress (
    addressID     INT PRIMARY KEY IDENTITY(1,1),
    userID        INT REFERENCES Users(userID),
    receiverName  NVARCHAR(100),
    receiverPhone NVARCHAR(20),
    addressText   NVARCHAR(255),
    isDefault     BIT DEFAULT 0,
    createdAt     DATETIME DEFAULT GETDATE()
);

-- Bảng Inventory
CREATE TABLE Inventory (
    inventoryID INT PRIMARY KEY IDENTITY(1,1),
    productID   INT REFERENCES Products(productID),
    stockQty    INT DEFAULT 0,
    updatedTime DATETIME DEFAULT GETDATE(),
    updatedBy   INT REFERENCES Users(userID)
);

-- Bảng Notifications
CREATE TABLE Notifications (
    notificationID INT PRIMARY KEY IDENTITY(1,1),
    userID         INT REFERENCES Users(userID),
    message        NVARCHAR(MAX),
    createdDate    DATETIME DEFAULT GETDATE()
);

-- Bảng UserViolation
CREATE TABLE UserViolation (
    violationID   INT PRIMARY KEY IDENTITY(1,1),
    userID        INT REFERENCES Users(userID),
    orderID       INT REFERENCES Orders(orderID),
    violationType NVARCHAR(50),
    note          NVARCHAR(MAX)
);

-- Tài khoản Admin mặc định (password: admin123 – SHA-256)
INSERT INTO Users (fullName, userName, email, password, roleID)
VALUES (N'Quản trị viên', 'admin', 'admin@banhkeo.vn',
        'SHA256_HASH_CUA_admin123', 1);
```

> ⚠️ **Lưu ý password:** Tùy theo cách hash trong `UserDAO.login()`, hãy tạo admin với đúng format hash của dự án.

## Chạy dự án

1. Mở NetBeans → **File → Open Project** → chọn thư mục `BanhKeo`
2. Đặt các file JAR vào thư mục `lib/`
3. Chuột phải project → **Properties → Libraries** → Add JAR/Folder từ `lib/`
4. Set **Server**: Apache Tomcat or TomEE; **Java**: JDK 17
5. Chạy SQL Schema bên trên trong SQL Server Management Studio
6. Sửa kết nối DB trong `DBContext.java` nếu cần
7. **Run Project** (F6)

## Phân quyền

| Role | roleID | Truy cập |
|------|--------|---------|
| Admin | 1 | Toàn bộ hệ thống (admin + user) |
| Customer | 2 | Trang user (mua hàng, đơn hàng, ...) |
| Staff | 3 | Trang admin (quản lý đơn hàng, vận chuyển) |

## URL

- **Trang chủ**: `http://localhost:8080/BanhKeo/`
- **Đăng nhập**: `http://localhost:8080/BanhKeo/login`
- **Admin**: `http://localhost:8080/BanhKeo/admin-control`
