/* =====================================================================
   POLY_SNEAKER - FULL DATABASE SCRIPT (SQL Server 2016 SP1+)
   BẢN GỘP: v18 + v19 (bán tại quầy) + v20 (kho chi nhánh, chuyển kho) + v21 (nhập hàng, giá vốn)
   + v22 (duyệt phiếu, nhận nhiều lần) + v23 (khóa đợt, công nợ) + v24 (chứng từ điều chỉnh) + v25 (1 quản lý / chi nhánh) + v26 (BOD duyệt mọi bước) + v27 (cấp hàng chi nhánh) + v28 (giữ hàng) + v29 (ứng viên) + email công ty
   v18: MÃ SKU TỰ SINH THEO HÃNG - chỉ THÊM, dữ liệu cũ giữ nguyên (xem mục 5b)
        Categories.SkuPrefix / Products.ProductCode / ProductDetails.Sku
        + dbo.fn_SkuPrefix + 3 trigger tự điền khi thêm mới.
        Tiền tố trùng thì tự lấy 3 ký tự (NK -> NKM), admin được sửa tay; mã đã cấp không đổi.
   Chạy lại nhiều lần vẫn an toàn. Dùng SSMS, hoặc sqlcmd với -I (cần cho filtered index).
   ===================================================================== */
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

IF DB_ID(N'Poly_Sneaker') IS NULL
    CREATE DATABASE Poly_Sneaker;
GO
USE Poly_Sneaker;
GO

/* ---------------------------------------------------------------------
   OPTIONAL RESET (uncomment ONLY when you want to wipe everything)
   ---------------------------------------------------------------------
IF OBJECT_ID('dbo.JobApplications', 'U') IS NOT NULL DROP TABLE dbo.JobApplications;
IF OBJECT_ID('dbo.sp_ReviewSupply', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ReviewSupply;
IF OBJECT_ID('dbo.sp_ReviewAdjustment', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ReviewAdjustment;
IF OBJECT_ID('dbo.vw_ReceiptDebt', 'V') IS NOT NULL DROP VIEW dbo.vw_ReceiptDebt;
IF OBJECT_ID('dbo.ReceiptAdjustments', 'U') IS NOT NULL DROP TABLE dbo.ReceiptAdjustments;
IF OBJECT_ID('dbo.sp_PaySupplier', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_PaySupplier;
IF OBJECT_ID('dbo.sp_LockReceipt', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_LockReceipt;
IF OBJECT_ID('dbo.sp_PostDelivery', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_PostDelivery;
IF OBJECT_ID('dbo.sp_ReviewReceipt', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ReviewReceipt;
IF OBJECT_ID('dbo.sp_SubmitReceipt', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_SubmitReceipt;
IF OBJECT_ID('dbo.sp_AuditReceipt', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_AuditReceipt;
IF OBJECT_ID('dbo.SupplierPayments', 'U') IS NOT NULL DROP TABLE dbo.SupplierPayments;
IF OBJECT_ID('dbo.CostAllocations', 'U') IS NOT NULL DROP TABLE dbo.CostAllocations;
IF OBJECT_ID('dbo.ReceiptCosts', 'U') IS NOT NULL DROP TABLE dbo.ReceiptCosts;
IF OBJECT_ID('dbo.ReceiptDeliveryLines', 'U') IS NOT NULL DROP TABLE dbo.ReceiptDeliveryLines;
IF OBJECT_ID('dbo.ReceiptDeliveries', 'U') IS NOT NULL DROP TABLE dbo.ReceiptDeliveries;
IF OBJECT_ID('dbo.AppSettings', 'U') IS NOT NULL DROP TABLE dbo.AppSettings;
IF OBJECT_ID('dbo.sp_CompleteReceipt', 'P')     IS NOT NULL DROP PROCEDURE dbo.sp_CompleteReceipt;
IF OBJECT_ID('dbo.sp_StoreSell', 'P')           IS NOT NULL DROP PROCEDURE dbo.sp_StoreSell;
IF OBJECT_ID('dbo.sp_ReceiveTransfer', 'P')     IS NOT NULL DROP PROCEDURE dbo.sp_ReceiveTransfer;
IF OBJECT_ID('dbo.sp_ShipTransfer', 'P')        IS NOT NULL DROP PROCEDURE dbo.sp_ShipTransfer;
IF OBJECT_ID('dbo.StockTransferDetails', 'U')   IS NOT NULL DROP TABLE dbo.StockTransferDetails;
IF OBJECT_ID('dbo.StockTransfers', 'U')         IS NOT NULL DROP TABLE dbo.StockTransfers;
IF OBJECT_ID('dbo.BranchStocks', 'U')           IS NOT NULL DROP TABLE dbo.BranchStocks;
IF OBJECT_ID('dbo.vw_LookbookPublic', 'V')      IS NOT NULL DROP VIEW dbo.vw_LookbookPublic;
IF OBJECT_ID('dbo.vw_ReviewAdmin', 'V')         IS NOT NULL DROP VIEW dbo.vw_ReviewAdmin;
IF OBJECT_ID('dbo.vw_VoucherDetail', 'V')       IS NOT NULL DROP VIEW dbo.vw_VoucherDetail;
IF OBJECT_ID('dbo.vw_CouponSummary', 'V')       IS NOT NULL DROP VIEW dbo.vw_CouponSummary;
IF OBJECT_ID('dbo.vw_StockReceiptSummary', 'V') IS NOT NULL DROP VIEW dbo.vw_StockReceiptSummary;
IF OBJECT_ID('dbo.vw_StockMovementDetail', 'V') IS NOT NULL DROP VIEW dbo.vw_StockMovementDetail;
IF OBJECT_ID('dbo.vw_StockOverview', 'V')       IS NOT NULL DROP VIEW dbo.vw_StockOverview;
IF OBJECT_ID('dbo.vw_OrderSummary', 'V')        IS NOT NULL DROP VIEW dbo.vw_OrderSummary;
IF OBJECT_ID('dbo.vw_CartDetail', 'V')          IS NOT NULL DROP VIEW dbo.vw_CartDetail;
IF OBJECT_ID('dbo.vw_LookbookProducts', 'V')    IS NOT NULL DROP VIEW dbo.vw_LookbookProducts;
IF OBJECT_ID('dbo.vw_LookbookDetail', 'V')      IS NOT NULL DROP VIEW dbo.vw_LookbookDetail;
IF OBJECT_ID('dbo.vw_BestSellingProducts', 'V') IS NOT NULL DROP VIEW dbo.vw_BestSellingProducts;
IF OBJECT_ID('dbo.vw_ProductCards', 'V')        IS NOT NULL DROP VIEW dbo.vw_ProductCards;
IF OBJECT_ID('dbo.sp_RefreshProductRating', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_RefreshProductRating;
IF OBJECT_ID('dbo.sp_RegisterAccount', 'P')     IS NOT NULL DROP PROCEDURE dbo.sp_RegisterAccount;
IF OBJECT_ID('dbo.HeroTickers', 'U')            IS NOT NULL DROP TABLE dbo.HeroTickers;
IF OBJECT_ID('dbo.HeroSlides', 'U')             IS NOT NULL DROP TABLE dbo.HeroSlides;
IF OBJECT_ID('dbo.MomoTransactions', 'U')       IS NOT NULL DROP TABLE dbo.MomoTransactions;
IF OBJECT_ID('dbo.MomoWallets', 'U')            IS NOT NULL DROP TABLE dbo.MomoWallets;
IF OBJECT_ID('dbo.Blogs', 'U')                  IS NOT NULL DROP TABLE dbo.Blogs;
IF OBJECT_ID('dbo.VoucherUsages', 'U')          IS NOT NULL DROP TABLE dbo.VoucherUsages;
IF OBJECT_ID('dbo.CouponUsages', 'U')           IS NOT NULL DROP TABLE dbo.CouponUsages;
IF OBJECT_ID('dbo.Vouchers', 'U')               IS NOT NULL DROP TABLE dbo.Vouchers;
IF OBJECT_ID('dbo.Coupons', 'U')                IS NOT NULL DROP TABLE dbo.Coupons;
IF OBJECT_ID('dbo.StockMovements', 'U')         IS NOT NULL DROP TABLE dbo.StockMovements;
IF OBJECT_ID('dbo.StockReceiptDetails', 'U')    IS NOT NULL DROP TABLE dbo.StockReceiptDetails;
IF OBJECT_ID('dbo.StockReceipts', 'U')          IS NOT NULL DROP TABLE dbo.StockReceipts;
IF OBJECT_ID('dbo.Suppliers', 'U')              IS NOT NULL DROP TABLE dbo.Suppliers;
IF OBJECT_ID('dbo.AuditLogs', 'U')              IS NOT NULL DROP TABLE dbo.AuditLogs;
IF OBJECT_ID('dbo.Tickets', 'U')                IS NOT NULL DROP TABLE dbo.Tickets;
IF OBJECT_ID('dbo.SitePages', 'U')              IS NOT NULL DROP TABLE dbo.SitePages;
IF OBJECT_ID('dbo.Reviews', 'U')                IS NOT NULL DROP TABLE dbo.Reviews;
IF OBJECT_ID('dbo.OrderDetails', 'U')           IS NOT NULL DROP TABLE dbo.OrderDetails;
IF OBJECT_ID('dbo.Orders', 'U')                 IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID('dbo.CartItems', 'U')              IS NOT NULL DROP TABLE dbo.CartItems;
IF OBJECT_ID('dbo.LookbookHighlights', 'U')     IS NOT NULL DROP TABLE dbo.LookbookHighlights;
IF OBJECT_ID('dbo.LookbookProducts', 'U')       IS NOT NULL DROP TABLE dbo.LookbookProducts;
IF OBJECT_ID('dbo.LookbookItems', 'U')          IS NOT NULL DROP TABLE dbo.LookbookItems;
IF OBJECT_ID('dbo.Lookbooks', 'U')              IS NOT NULL DROP TABLE dbo.Lookbooks;
IF OBJECT_ID('dbo.ProductImages', 'U')          IS NOT NULL DROP TABLE dbo.ProductImages;
IF OBJECT_ID('dbo.ProductDetails', 'U')         IS NOT NULL DROP TABLE dbo.ProductDetails;   -- kéo theo trigger trg_ProductDetails_Sku
IF OBJECT_ID('dbo.Products_BackupBadge', 'U')   IS NOT NULL DROP TABLE dbo.Products_BackupBadge;
IF OBJECT_ID('dbo.Products_BackupPrice', 'U')   IS NOT NULL DROP TABLE dbo.Products_BackupPrice;
IF OBJECT_ID('dbo.Products', 'U')               IS NOT NULL DROP TABLE dbo.Products;         -- kéo theo trigger trg_Products_Code
IF OBJECT_ID('dbo.Categories', 'U')             IS NOT NULL DROP TABLE dbo.Categories;       -- kéo theo trigger trg_Categories_SkuPrefix
IF OBJECT_ID('dbo.Accounts', 'U')               IS NOT NULL DROP TABLE dbo.Accounts;
IF OBJECT_ID('dbo.Branches', 'U')               IS NOT NULL DROP TABLE dbo.Branches;
IF OBJECT_ID('dbo.fn_SkuPrefix', 'FN')          IS NOT NULL DROP FUNCTION dbo.fn_SkuPrefix;
GO
*/

/* =====================================================
   0. BRANCHES (chi nhánh) - tạo trước Accounts vì Accounts tham chiếu tới
   ===================================================== */
IF OBJECT_ID('dbo.Branches', 'U') IS NULL
CREATE TABLE dbo.Branches (
    BranchId   INT IDENTITY(1,1) PRIMARY KEY,
    BranchName NVARCHAR(150) NOT NULL,
    Address    NVARCHAR(300) NULL,
    Phone      VARCHAR(20)   NULL,
    IsActive   BIT           NOT NULL DEFAULT 1,
    CreatedAt  DATETIME      NOT NULL DEFAULT GETDATE(),

    CONSTRAINT UQ_Branches_Name UNIQUE (BranchName)
);
GO

/* =====================================================
   1. ACCOUNTS (BOD / Admin / Kho / Center Manager / Sales / Customer)
   Role: BOD, ADMIN, WAREHOUSE, CENTER_MANAGER, SALES, CUSTOMER
   BranchId : chi nhánh (bắt buộc với CENTER_MANAGER và SALES)
   ManagerId: Center Manager đã tạo tài khoản Sales
   ===================================================== */
IF OBJECT_ID('dbo.Accounts', 'U') IS NULL
CREATE TABLE dbo.Accounts (
    AccountId  INT IDENTITY(1,1) PRIMARY KEY,
    Username   NVARCHAR(50)  NOT NULL,
    Password   NVARCHAR(255) NOT NULL,           -- BCrypt hash | ADMIN: plain text allowed
    Email      NVARCHAR(100) NOT NULL,
    Role       VARCHAR(20)   NOT NULL DEFAULT 'CUSTOMER',
    IsActive   BIT           NOT NULL DEFAULT 1, -- 1: active, 0: locked
    CreatedAt  DATETIME      NOT NULL DEFAULT GETDATE(),

    CONSTRAINT UQ_Accounts_Username UNIQUE (Username),
    CONSTRAINT UQ_Accounts_Email    UNIQUE (Email),
    CONSTRAINT CK_Accounts_Role     CHECK (Role IN ('BOD', 'ADMIN', 'WAREHOUSE', 'CENTER_MANAGER', 'SALES', 'CUSTOMER')),
    CONSTRAINT CK_Accounts_Email    CHECK (Email LIKE '%_@_%._%')
);
GO

-- Profile columns for checkout (nullable, so the current JPA entity keeps working)
IF COL_LENGTH('dbo.Accounts', 'FullName') IS NULL ALTER TABLE dbo.Accounts ADD FullName NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.Accounts', 'Phone')    IS NULL ALTER TABLE dbo.Accounts ADD Phone    VARCHAR(20)   NULL;
IF COL_LENGTH('dbo.Accounts', 'Address')  IS NULL ALTER TABLE dbo.Accounts ADD Address  NVARCHAR(300) NULL;
-- v6: chi nhánh + người quản lý (nullable nên entity cũ vẫn chạy bình thường)
IF COL_LENGTH('dbo.Accounts', 'BranchId')  IS NULL ALTER TABLE dbo.Accounts ADD BranchId  INT NULL;
IF COL_LENGTH('dbo.Accounts', 'ManagerId') IS NULL ALTER TABLE dbo.Accounts ADD ManagerId INT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_Accounts_Branch')
    ALTER TABLE dbo.Accounts ADD CONSTRAINT FK_Accounts_Branch  FOREIGN KEY (BranchId)  REFERENCES dbo.Branches(BranchId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_Accounts_Manager')
    ALTER TABLE dbo.Accounts ADD CONSTRAINT FK_Accounts_Manager FOREIGN KEY (ManagerId) REFERENCES dbo.Accounts(AccountId);
GO

-- v6: DB cũ chỉ cho ADMIN/CUSTOMER -> mở rộng danh sách role (giữ nguyên dữ liệu cũ)
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Accounts_Role' AND parent_object_id = OBJECT_ID('dbo.Accounts')
                 AND definition LIKE '%BOD%')
BEGIN
    IF EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Accounts_Role' AND parent_object_id = OBJECT_ID('dbo.Accounts'))
        ALTER TABLE dbo.Accounts DROP CONSTRAINT CK_Accounts_Role;

    ALTER TABLE dbo.Accounts ADD CONSTRAINT CK_Accounts_Role
        CHECK (Role IN ('BOD', 'ADMIN', 'WAREHOUSE', 'CENTER_MANAGER', 'SALES', 'CUSTOMER'));
END
GO

-- Center Manager và Sales bắt buộc có chi nhánh
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Accounts_BranchRequired')
    ALTER TABLE dbo.Accounts ADD CONSTRAINT CK_Accounts_BranchRequired
        CHECK (Role NOT IN ('CENTER_MANAGER', 'SALES') OR BranchId IS NOT NULL);
GO

-- Only ONE ADMIN account is allowed
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'UX_Accounts_SingleAdmin' AND object_id = OBJECT_ID('dbo.Accounts'))
    CREATE UNIQUE INDEX UX_Accounts_SingleAdmin
        ON dbo.Accounts (Role)
        WHERE Role = 'ADMIN';
GO

-- Mỗi chi nhánh chỉ có 1 Center Manager
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'UX_Accounts_OneManagerPerBranch' AND object_id = OBJECT_ID('dbo.Accounts'))
    CREATE UNIQUE INDEX UX_Accounts_OneManagerPerBranch
        ON dbo.Accounts (BranchId)
        WHERE Role = 'CENTER_MANAGER';
GO

/* =====================================================
   2. CATEGORIES
   - ParentId = NULL -> root ("Shoes")
   - ParentId = x    -> child ("Nike Jordan", "Rigorer"...)
   - v18: SkuPrefix (tiền tố mã SKU của hãng) được thêm ở mục 5b
   ===================================================== */
IF OBJECT_ID('dbo.Categories', 'U') IS NULL
CREATE TABLE dbo.Categories (
    CategoryId   INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL,
    ParentId     INT NULL,
    Description  NVARCHAR(500) NULL,
    IsActive     BIT      NOT NULL DEFAULT 1,
    CreatedAt    DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT UQ_Categories_CategoryName UNIQUE (CategoryName),
    CONSTRAINT FK_Categories_Parent FOREIGN KEY (ParentId) REFERENCES dbo.Categories(CategoryId),
    CONSTRAINT CK_Categories_NotSelfParent CHECK (ParentId IS NULL OR ParentId <> CategoryId)
);
GO

-- Old databases created before the Description column existed
IF COL_LENGTH('dbo.Categories', 'Description') IS NULL
    ALTER TABLE dbo.Categories ADD Description NVARCHAR(500) NULL;
GO

/* =====================================================
   3. PRODUCTS
   v12: chỉ còn MỘT giá: SalePrice (giá khách trả, admin chỉ nhập 1 giá).
   v18: ProductCode (mã sản phẩm) được thêm ở mục 5b
   ===================================================== */
IF OBJECT_ID('dbo.Products', 'U') IS NULL
CREATE TABLE dbo.Products (
    ProductId       INT IDENTITY(1,1) PRIMARY KEY,
    ProductName     NVARCHAR(200) NOT NULL,
    CategoryId      INT           NOT NULL,
    MainImageUrl    NVARCHAR(500) NULL,
    SalePrice       DECIMAL(18,0) NOT NULL,           -- GIÁ DUY NHẤT (v12)
    Audience        VARCHAR(10)   NOT NULL DEFAULT 'ADULT',  -- ADULT = người lớn | KIDS = trẻ em (v12)
    AvgRating       DECIMAL(2,1)  NOT NULL DEFAULT 0,  -- cập nhật bằng dbo.sp_RefreshProductRating (v13)
    ReviewCount     INT           NOT NULL DEFAULT 0,
    IsActive        BIT           NOT NULL DEFAULT 1,
    CreatedAt       DATETIME      NOT NULL DEFAULT GETDATE(),

    CONSTRAINT UQ_Products_ProductName  UNIQUE (ProductName),
    CONSTRAINT FK_Products_Categories   FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(CategoryId),
    CONSTRAINT CK_Products_Price        CHECK (SalePrice >= 0),
    CONSTRAINT CK_Products_Audience     CHECK (Audience IN ('ADULT', 'KIDS')),
    CONSTRAINT CK_Products_AvgRating    CHECK (AvgRating BETWEEN 0 AND 5),
    CONSTRAINT CK_Products_ReviewCount  CHECK (ReviewCount >= 0)
);
GO

/* ---------- v12 MIGRATION: DB cũ còn OriginalPrice / DiscountPercent -> gỡ bỏ ----------
   An toàn khi chạy lại. Giữ nguyên SalePrice. Dùng EXEC vì cột có thể không còn tồn tại. */

-- 1) Sao lưu giá cũ (1 lần)
IF COL_LENGTH('dbo.Products', 'OriginalPrice') IS NOT NULL
   AND OBJECT_ID('dbo.Products_BackupPrice', 'U') IS NULL
    EXEC(N'SELECT ProductId, OriginalPrice, SalePrice INTO dbo.Products_BackupPrice FROM dbo.Products;');
GO

-- 2) Gỡ điều kiện giá cũ (có OriginalPrice)
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE name = 'CK_Products_Price' AND parent_object_id = OBJECT_ID('dbo.Products')
             AND definition LIKE '%OriginalPrice%')
    ALTER TABLE dbo.Products DROP CONSTRAINT CK_Products_Price;
GO

-- 3) Gỡ cột tự tính trước (nó phụ thuộc OriginalPrice), rồi gỡ OriginalPrice
IF COL_LENGTH('dbo.Products', 'DiscountPercent') IS NOT NULL
    ALTER TABLE dbo.Products DROP COLUMN DiscountPercent;
GO
IF COL_LENGTH('dbo.Products', 'OriginalPrice') IS NOT NULL
    ALTER TABLE dbo.Products DROP COLUMN OriginalPrice;
GO

-- 4) Điều kiện mới: giá không âm
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Products_Price' AND parent_object_id = OBJECT_ID('dbo.Products'))
    ALTER TABLE dbo.Products ADD CONSTRAINT CK_Products_Price CHECK (SalePrice >= 0);
GO

-- 5) Cột Audience cho DB cũ: sản phẩm hiện có đều là giày người lớn (ADULT)
IF COL_LENGTH('dbo.Products', 'Audience') IS NULL
    ALTER TABLE dbo.Products ADD Audience VARCHAR(10) NOT NULL
        CONSTRAINT DF_Products_Audience DEFAULT 'ADULT';
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Products_Audience' AND parent_object_id = OBJECT_ID('dbo.Products'))
    ALTER TABLE dbo.Products ADD CONSTRAINT CK_Products_Audience CHECK (Audience IN ('ADULT', 'KIDS'));
GO

-- 6) Bỏ cột Badge (nhãn tự gõ): sao lưu nhãn cũ 1 lần rồi xóa cột
IF COL_LENGTH('dbo.Products', 'Badge') IS NOT NULL
   AND OBJECT_ID('dbo.Products_BackupBadge', 'U') IS NULL
    EXEC(N'SELECT ProductId, Badge INTO dbo.Products_BackupBadge FROM dbo.Products WHERE Badge IS NOT NULL;');
GO
IF COL_LENGTH('dbo.Products', 'Badge') IS NOT NULL
    ALTER TABLE dbo.Products DROP COLUMN Badge;
GO

/* =====================================================
   4. PRODUCT DETAILS = size variants (one row per size)
   Material + Specifications sit right under Description.
   v18: Sku (mã từng size) được thêm ở mục 5b
   ===================================================== */
IF OBJECT_ID('dbo.ProductDetails', 'U') IS NULL
CREATE TABLE dbo.ProductDetails (
    ProductDetailId INT IDENTITY(1,1) PRIMARY KEY,
    ProductId       INT           NOT NULL,
    Size            DECIMAL(3,1)  NOT NULL,          -- supports 42.5
    Description     NVARCHAR(MAX) NULL,
    Material        NVARCHAR(500) NULL,              -- chất liệu
    Specifications  NVARCHAR(MAX) NULL,              -- thông số kỹ thuật
    StockQuantity   INT           NOT NULL DEFAULT 0,
    SoldQuantity    INT           NOT NULL DEFAULT 0,
    IsActive        BIT           NOT NULL DEFAULT 1,

    CONSTRAINT FK_ProductDetails_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(ProductId) ON DELETE CASCADE,
    CONSTRAINT UQ_ProductDetails_Product_Size UNIQUE (ProductId, Size),
    CONSTRAINT CK_ProductDetails_Size  CHECK (Size > 0),
    CONSTRAINT CK_ProductDetails_Stock CHECK (StockQuantity >= 0),
    CONSTRAINT CK_ProductDetails_Sold  CHECK (SoldQuantity >= 0)
);
GO

-- Old databases that already have the table: add the 2 new columns (safe to re-run)
IF COL_LENGTH('dbo.ProductDetails', 'Material') IS NULL
    ALTER TABLE dbo.ProductDetails ADD Material NVARCHAR(500) NULL;
IF COL_LENGTH('dbo.ProductDetails', 'Specifications') IS NULL
    ALTER TABLE dbo.ProductDetails ADD Specifications NVARCHAR(MAX) NULL;
GO

/* =====================================================
   5. PRODUCT IMAGES (gallery on the detail page)
   ===================================================== */
IF OBJECT_ID('dbo.ProductImages', 'U') IS NULL
CREATE TABLE dbo.ProductImages (
    ImageId   INT IDENTITY(1,1) PRIMARY KEY,
    ProductId INT           NOT NULL,
    ImageUrl  NVARCHAR(500) NOT NULL,
    SortOrder INT           NOT NULL DEFAULT 0,

    CONSTRAINT FK_ProductImages_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(ProductId) ON DELETE CASCADE,
    CONSTRAINT UQ_ProductImages_Product_Url UNIQUE (ProductId, ImageUrl)
);
GO

/* =====================================================
   5b. MÃ SKU TỰ SINH THEO HÃNG (v18)
   - Categories.SkuPrefix  : tiền tố hãng, DB tự sinh khi thêm hãng (danh mục con):
                               Nike -> NK. Nếu đã có hãng khác dùng thì lấy 3 ký tự (Nakamura -> NKM);
                               vẫn trùng thì thêm số (NK2, NK3...). Không bao giờ trùng nhau (UNIQUE).
                             ADMIN được sửa tay tiền tố (2-6 ký tự A-Z, 0-9). Sửa tiền tố chỉ áp dụng cho
                             sản phẩm tạo SAU đó, mã đã cấp giữ nguyên (mã bất biến).
   - Products.ProductCode  : <tiền tố>-<ProductId 4 số>, vd NK-0012 (hãng chưa có tiền tố -> SP-0012)
   - ProductDetails.Sku    : <ProductCode>-<size>, vd NK-0012-42 hoặc NK-0012-42.5
   Dữ liệu cũ được điền bù 1 lần (chỉ dòng còn NULL; tiền tố đang trùng thì hãng tạo sau được đổi).
   Thêm mới thì trigger tự điền. Chạy lại nhiều lần vẫn an toàn.
   ===================================================== */
IF COL_LENGTH('dbo.Categories', 'SkuPrefix')    IS NULL ALTER TABLE dbo.Categories     ADD SkuPrefix   VARCHAR(6)  NULL;
IF COL_LENGTH('dbo.Products', 'ProductCode')    IS NULL ALTER TABLE dbo.Products       ADD ProductCode VARCHAR(30) NULL;
IF COL_LENGTH('dbo.ProductDetails', 'Sku')      IS NULL ALTER TABLE dbo.ProductDetails ADD Sku         VARCHAR(40) NULL;
GO

-- Hàm tạo tiền tố từ TỪ ĐẦU TIÊN của tên hãng: chữ cái đầu + các phụ âm kế tiếp.
-- Thứ tự thử: 2 ký tự (NK) -> 3 ký tự (NKM) -> 2 ký tự + số (NK2, NK3...).
-- @ExcludeCategoryId: bỏ qua chính hãng đang xét khi kiểm tra trùng.
CREATE OR ALTER FUNCTION dbo.fn_SkuPrefix (@Name NVARCHAR(100), @ExcludeCategoryId INT)
RETURNS VARCHAR(6)
AS
BEGIN
    DECLARE @w NVARCHAR(100) = LTRIM(RTRIM(@Name));
    DECLARE @sp INT = CHARINDEX(N' ', @w);
    IF @sp > 0 SET @w = LEFT(@w, @sp - 1);
    SET @w = UPPER(@w);

    DECLARE @r VARCHAR(3) = '', @i INT = 1, @c NCHAR(1);
    WHILE @i <= LEN(@w) AND LEN(@r) < 3
    BEGIN
        SET @c = SUBSTRING(@w, @i, 1);
        IF @c COLLATE Latin1_General_BIN LIKE '[A-Z]'
           AND (@r = '' OR @c COLLATE Latin1_General_BIN NOT LIKE '[AEIOU]')
            SET @r = @r + CAST(@c AS VARCHAR(1));
        SET @i = @i + 1;
    END;
    IF LEN(@r) < 2 RETURN NULL;

    DECLARE @ex INT = ISNULL(@ExcludeCategoryId, 0);
    DECLARE @base VARCHAR(6) = LEFT(@r, 2);
    DECLARE @cand VARCHAR(6);
    DECLARE @n INT = 2;

    IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE SkuPrefix = @base AND CategoryId <> @ex)
        RETURN @base;

    IF LEN(@r) = 3
       AND NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE SkuPrefix = @r AND CategoryId <> @ex)
        RETURN @r;

    WHILE @n < 100
    BEGIN
        SET @cand = @base + CAST(@n AS VARCHAR(2));
        IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE SkuPrefix = @cand AND CategoryId <> @ex)
            RETURN @cand;
        SET @n = @n + 1;
    END;
    RETURN NULL;
END
GO

-- 1) Danh mục cũ: điền tiền tố còn thiếu cho hãng (danh mục con) và đổi tiền tố đang TRÙNG
--    (hãng có CategoryId nhỏ hơn giữ nguyên, hãng tạo sau được đổi). Xử lý lần lượt từng hãng.
DECLARE @catId INT;
DECLARE curCat CURSOR LOCAL FAST_FORWARD FOR
    SELECT c.CategoryId
    FROM dbo.Categories c
    WHERE (c.SkuPrefix IS NULL AND c.ParentId IS NOT NULL)
       OR (c.SkuPrefix IS NOT NULL
           AND EXISTS (SELECT 1 FROM dbo.Categories d
                       WHERE d.SkuPrefix = c.SkuPrefix AND d.CategoryId < c.CategoryId))
    ORDER BY c.CategoryId;
OPEN curCat;
FETCH NEXT FROM curCat INTO @catId;
WHILE @@FETCH_STATUS = 0
BEGIN
    UPDATE dbo.Categories
    SET SkuPrefix = dbo.fn_SkuPrefix(CategoryName, CategoryId)
    WHERE CategoryId = @catId;
    FETCH NEXT FROM curCat INTO @catId;
END
CLOSE curCat;
DEALLOCATE curCat;
GO

-- Tiền tố: 2-6 ký tự chữ HOA hoặc số, không trùng giữa các hãng
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Categories_SkuPrefix' AND parent_object_id = OBJECT_ID('dbo.Categories'))
    ALTER TABLE dbo.Categories ADD CONSTRAINT CK_Categories_SkuPrefix
        CHECK (SkuPrefix IS NULL
               OR (LEN(SkuPrefix) >= 2 AND SkuPrefix COLLATE Latin1_General_BIN NOT LIKE '%[^A-Z0-9]%'));
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Categories_SkuPrefix' AND object_id = OBJECT_ID('dbo.Categories'))
    CREATE UNIQUE INDEX UX_Categories_SkuPrefix ON dbo.Categories(SkuPrefix) WHERE SkuPrefix IS NOT NULL;
GO

-- 2) Sản phẩm cũ: mã sản phẩm
UPDATE p SET ProductCode = ISNULL(c.SkuPrefix, 'SP') + '-' + RIGHT('0000' + CAST(p.ProductId AS VARCHAR(10)), 4)
FROM dbo.Products p JOIN dbo.Categories c ON c.CategoryId = p.CategoryId
WHERE p.ProductCode IS NULL;

-- 3) Size cũ: SKU (42.0 -> 42, 42.5 giữ nguyên)
UPDATE pd SET Sku = p.ProductCode + '-' +
       CASE WHEN pd.Size = FLOOR(pd.Size) THEN CAST(CAST(pd.Size AS INT) AS VARCHAR(3))
            ELSE CAST(pd.Size AS VARCHAR(5)) END
FROM dbo.ProductDetails pd JOIN dbo.Products p ON p.ProductId = pd.ProductId
WHERE pd.Sku IS NULL;
GO

-- Không trùng mã
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Products_ProductCode' AND object_id = OBJECT_ID('dbo.Products'))
    CREATE UNIQUE INDEX UX_Products_ProductCode ON dbo.Products(ProductCode) WHERE ProductCode IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_ProductDetails_Sku' AND object_id = OBJECT_ID('dbo.ProductDetails'))
    CREATE UNIQUE INDEX UX_ProductDetails_Sku ON dbo.ProductDetails(Sku) WHERE Sku IS NOT NULL;
GO

-- Từ giờ thêm mới thì DB tự điền (trigger)
-- Hãng mới: tự sinh tiền tố (xử lý từng dòng để nhiều hãng thêm cùng lúc cũng không trùng nhau)
CREATE OR ALTER TRIGGER dbo.trg_Categories_SkuPrefix ON dbo.Categories AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id INT;
    DECLARE curNew CURSOR LOCAL FAST_FORWARD FOR
        SELECT CategoryId FROM inserted WHERE SkuPrefix IS NULL AND ParentId IS NOT NULL ORDER BY CategoryId;
    OPEN curNew;
    FETCH NEXT FROM curNew INTO @id;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        UPDATE dbo.Categories
        SET SkuPrefix = dbo.fn_SkuPrefix(CategoryName, CategoryId)
        WHERE CategoryId = @id AND SkuPrefix IS NULL;
        FETCH NEXT FROM curNew INTO @id;
    END
    CLOSE curNew;
    DEALLOCATE curNew;
END
GO
-- Sản phẩm mới: mã = tiền tố hiện tại của hãng (admin đã sửa thì dùng tiền tố mới) + ProductId
CREATE OR ALTER TRIGGER dbo.trg_Products_Code ON dbo.Products AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    UPDATE p SET ProductCode = ISNULL(c.SkuPrefix, 'SP') + '-' + RIGHT('0000' + CAST(p.ProductId AS VARCHAR(10)), 4)
    FROM dbo.Products p
    JOIN inserted i   ON i.ProductId   = p.ProductId
    JOIN dbo.Categories c ON c.CategoryId = p.CategoryId
    WHERE p.ProductCode IS NULL;
END
GO
-- Size mới: SKU = mã sản phẩm + size
CREATE OR ALTER TRIGGER dbo.trg_ProductDetails_Sku ON dbo.ProductDetails AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    UPDATE pd SET Sku = p.ProductCode + '-' +
           CASE WHEN pd.Size = FLOOR(pd.Size) THEN CAST(CAST(pd.Size AS INT) AS VARCHAR(3))
                ELSE CAST(pd.Size AS VARCHAR(5)) END
    FROM dbo.ProductDetails pd
    JOIN inserted i ON i.ProductDetailId = pd.ProductDetailId
    JOIN dbo.Products p ON p.ProductId = pd.ProductId
    WHERE pd.Sku IS NULL AND p.ProductCode IS NOT NULL;
END
GO

/* =====================================================
   6. LOOKBOOK
   - Lookbooks        : one collection / outfit story (vd: Thu Đông, Mới ra mắt)
   - LookbookItems    : photos, each can be tagged with a product
   - LookbookProducts : products that belong to a collection (many-to-many)
                        One product can be in many collections, one collection
                        can have many products. Admin picks them in the form.
   (v17: nội dung mở rộng, xem mục 6b ngay bên dưới)
   ===================================================== */
IF OBJECT_ID('dbo.Lookbooks', 'U') IS NULL
CREATE TABLE dbo.Lookbooks (
    LookbookId    INT IDENTITY(1,1) PRIMARY KEY,
    Title         NVARCHAR(150)  NOT NULL,
    Description   NVARCHAR(1000) NULL,
    CoverImageUrl NVARCHAR(500)  NULL,
    SortOrder     INT      NOT NULL DEFAULT 0,
    IsActive      BIT      NOT NULL DEFAULT 1,
    CreatedAt     DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT UQ_Lookbooks_Title UNIQUE (Title)
);
GO

IF OBJECT_ID('dbo.LookbookItems', 'U') IS NULL
CREATE TABLE dbo.LookbookItems (
    LookbookItemId INT IDENTITY(1,1) PRIMARY KEY,
    LookbookId     INT           NOT NULL,
    ProductId      INT           NULL,               -- product tagged in the photo
    ImageUrl       NVARCHAR(500) NOT NULL,
    Caption        NVARCHAR(300) NULL,
    SortOrder      INT           NOT NULL DEFAULT 0,

    CONSTRAINT FK_LookbookItems_Lookbooks FOREIGN KEY (LookbookId) REFERENCES dbo.Lookbooks(LookbookId) ON DELETE CASCADE,
    CONSTRAINT FK_LookbookItems_Products  FOREIGN KEY (ProductId)  REFERENCES dbo.Products(ProductId)   ON DELETE SET NULL,
    CONSTRAINT UQ_LookbookItems_Lookbook_Image UNIQUE (LookbookId, ImageUrl)
);
GO

IF OBJECT_ID('dbo.LookbookProducts', 'U') IS NULL
CREATE TABLE dbo.LookbookProducts (
    LookbookId INT NOT NULL,
    ProductId  INT NOT NULL,
    SortOrder  INT NOT NULL DEFAULT 0,               -- smaller = shown first

    CONSTRAINT PK_LookbookProducts           PRIMARY KEY (LookbookId, ProductId),
    CONSTRAINT FK_LookbookProducts_Lookbooks FOREIGN KEY (LookbookId) REFERENCES dbo.Lookbooks(LookbookId) ON DELETE CASCADE,
    CONSTRAINT FK_LookbookProducts_Products  FOREIGN KEY (ProductId)  REFERENCES dbo.Products(ProductId)   ON DELETE CASCADE
);
GO

/* =====================================================
   6b. LOOKBOOK - NỘI DUNG BỘ SƯU TẬP (v17)
   Lookbooks thêm:
     Slug             : đường dẫn thân thiện (chữ thường không dấu, số, gạch ngang, bắt đầu bằng chữ cái)
     ShortDescription : mô tả ngắn cho danh sách + banner
     Introduction     : giới thiệu tổng quan
     Story            : câu chuyện bộ sưu tập
     BannerImageUrl   : ảnh banner trang chi tiết (trống thì dùng CoverImageUrl)
     VideoUrl         : video giới thiệu (YouTube / Vimeo / mp4), không bắt buộc
     ReleaseLabel     : mùa / thời gian phát hành, vd "Thu Đông 2026"
     IsFeatured       : nhãn "Nổi bật" ở trang danh sách
     Status           : DRAFT / PUBLISHED / ARCHIVED
     PublishAt / UnpublishAt : lịch hiển thị (NULL = không giới hạn)
     SeoTitle / SeoDescription / OgImageUrl
   LookbookItems thêm AltText (mô tả ảnh cho SEO / người khiếm thị).
   LookbookHighlights : điểm nổi bật (mỗi dòng 1 ý do admin nhập).
   ===================================================== */
IF COL_LENGTH('dbo.Lookbooks', 'Slug')             IS NULL ALTER TABLE dbo.Lookbooks ADD Slug             VARCHAR(160)   NULL;
IF COL_LENGTH('dbo.Lookbooks', 'ShortDescription') IS NULL ALTER TABLE dbo.Lookbooks ADD ShortDescription NVARCHAR(300)  NULL;
IF COL_LENGTH('dbo.Lookbooks', 'Introduction')     IS NULL ALTER TABLE dbo.Lookbooks ADD Introduction     NVARCHAR(MAX)  NULL;
IF COL_LENGTH('dbo.Lookbooks', 'Story')            IS NULL ALTER TABLE dbo.Lookbooks ADD Story            NVARCHAR(MAX)  NULL;
IF COL_LENGTH('dbo.Lookbooks', 'BannerImageUrl')   IS NULL ALTER TABLE dbo.Lookbooks ADD BannerImageUrl   NVARCHAR(500)  NULL;
IF COL_LENGTH('dbo.Lookbooks', 'VideoUrl')         IS NULL ALTER TABLE dbo.Lookbooks ADD VideoUrl         NVARCHAR(500)  NULL;
IF COL_LENGTH('dbo.Lookbooks', 'ReleaseLabel')     IS NULL ALTER TABLE dbo.Lookbooks ADD ReleaseLabel     NVARCHAR(60)   NULL;
IF COL_LENGTH('dbo.Lookbooks', 'PublishAt')        IS NULL ALTER TABLE dbo.Lookbooks ADD PublishAt        DATETIME       NULL;
IF COL_LENGTH('dbo.Lookbooks', 'UnpublishAt')      IS NULL ALTER TABLE dbo.Lookbooks ADD UnpublishAt      DATETIME       NULL;
IF COL_LENGTH('dbo.Lookbooks', 'SeoTitle')         IS NULL ALTER TABLE dbo.Lookbooks ADD SeoTitle         NVARCHAR(160)  NULL;
IF COL_LENGTH('dbo.Lookbooks', 'SeoDescription')   IS NULL ALTER TABLE dbo.Lookbooks ADD SeoDescription   NVARCHAR(320)  NULL;
IF COL_LENGTH('dbo.Lookbooks', 'OgImageUrl')       IS NULL ALTER TABLE dbo.Lookbooks ADD OgImageUrl       NVARCHAR(500)  NULL;
IF COL_LENGTH('dbo.Lookbooks', 'UpdatedAt')        IS NULL ALTER TABLE dbo.Lookbooks ADD UpdatedAt        DATETIME       NULL;
IF COL_LENGTH('dbo.Lookbooks', 'IsFeatured')       IS NULL
    ALTER TABLE dbo.Lookbooks ADD IsFeatured BIT NOT NULL CONSTRAINT DF_Lookbooks_IsFeatured DEFAULT 0;
GO

-- Status: bộ sưu tập cũ đang bật (IsActive = 1) -> PUBLISHED, đang tắt -> DRAFT. Chỉ chạy đúng 1 lần
-- (lúc cột mới được tạo) nên chạy lại script không ghi đè trạng thái admin đã chọn.
IF COL_LENGTH('dbo.Lookbooks', 'Status') IS NULL
BEGIN
    ALTER TABLE dbo.Lookbooks ADD Status VARCHAR(10) NOT NULL CONSTRAINT DF_Lookbooks_Status DEFAULT 'DRAFT';
    EXEC(N'UPDATE dbo.Lookbooks SET Status = CASE WHEN IsActive = 1 THEN ''PUBLISHED'' ELSE ''DRAFT'' END;');
END
GO

-- Slug cho dòng cũ (chỉ điền khi còn trống); admin đổi lại thành tên dễ đọc trong form
UPDATE dbo.Lookbooks SET Slug = 'bo-suu-tap-' + CAST(LookbookId AS VARCHAR(10)) WHERE Slug IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Lookbooks_Status' AND parent_object_id = OBJECT_ID('dbo.Lookbooks'))
    ALTER TABLE dbo.Lookbooks ADD CONSTRAINT CK_Lookbooks_Status
        CHECK (Status IN ('DRAFT', 'PUBLISHED', 'ARCHIVED'));
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Lookbooks_Window' AND parent_object_id = OBJECT_ID('dbo.Lookbooks'))
    ALTER TABLE dbo.Lookbooks ADD CONSTRAINT CK_Lookbooks_Window
        CHECK (PublishAt IS NULL OR UnpublishAt IS NULL OR UnpublishAt > PublishAt);
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Lookbooks_Slug' AND parent_object_id = OBJECT_ID('dbo.Lookbooks'))
    ALTER TABLE dbo.Lookbooks ADD CONSTRAINT CK_Lookbooks_Slug
        CHECK (Slug IS NULL OR Slug NOT LIKE '%[^a-z0-9-]%');
GO

-- Ảnh trong bộ sưu tập: mô tả ảnh (alt text)
IF COL_LENGTH('dbo.LookbookItems', 'AltText') IS NULL
    ALTER TABLE dbo.LookbookItems ADD AltText NVARCHAR(200) NULL;
GO

-- Điểm nổi bật
IF OBJECT_ID('dbo.LookbookHighlights', 'U') IS NULL
CREATE TABLE dbo.LookbookHighlights (
    HighlightId INT IDENTITY(1,1) PRIMARY KEY,
    LookbookId  INT           NOT NULL,
    Title       NVARCHAR(100) NOT NULL,
    Description NVARCHAR(300) NULL,
    SortOrder   INT           NOT NULL DEFAULT 0,

    CONSTRAINT FK_LookbookHighlights_Lookbook FOREIGN KEY (LookbookId)
        REFERENCES dbo.Lookbooks(LookbookId) ON DELETE CASCADE
);
GO

/* =====================================================
   7. CART  (one row = one size of a product in a customer's cart)
   ===================================================== */
IF OBJECT_ID('dbo.CartItems', 'U') IS NULL
CREATE TABLE dbo.CartItems (
    CartItemId      INT IDENTITY(1,1) PRIMARY KEY,
    AccountId       INT NOT NULL,
    ProductDetailId INT NOT NULL,
    Quantity        INT NOT NULL DEFAULT 1,
    CreatedAt       DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_CartItems_Accounts       FOREIGN KEY (AccountId)       REFERENCES dbo.Accounts(AccountId)             ON DELETE CASCADE,
    CONSTRAINT FK_CartItems_ProductDetails FOREIGN KEY (ProductDetailId) REFERENCES dbo.ProductDetails(ProductDetailId) ON DELETE CASCADE,
    CONSTRAINT UQ_CartItems_Account_Detail UNIQUE (AccountId, ProductDetailId),
    CONSTRAINT CK_CartItems_Quantity       CHECK (Quantity > 0)
);
GO

/* =====================================================
   8. ORDERS + ORDER DETAILS
   - OrderDetails keeps a SNAPSHOT of name/size/price at purchase time,
     so later price or name changes never alter old orders.
   - No cascade delete: an account/variant with orders cannot be hard-deleted
     (use IsActive = 0 instead).
   - v15: PaymentMethod = COD / BANK / MOMO
   ===================================================== */
IF OBJECT_ID('dbo.Orders', 'U') IS NULL
CREATE TABLE dbo.Orders (
    OrderId       INT IDENTITY(1,1) PRIMARY KEY,
    AccountId     INT           NOT NULL,
    ReceiverName  NVARCHAR(100) NOT NULL,
    Phone         VARCHAR(20)   NOT NULL,
    Address       NVARCHAR(300) NOT NULL,
    Note          NVARCHAR(500) NULL,
    PaymentMethod VARCHAR(20)   NOT NULL DEFAULT 'COD',
    Status        VARCHAR(20)   NOT NULL DEFAULT 'PENDING',
    TotalAmount   DECIMAL(18,0) NOT NULL DEFAULT 0,
    CreatedAt     DATETIME      NOT NULL DEFAULT GETDATE(),
    UpdatedAt     DATETIME      NULL,

    CONSTRAINT FK_Orders_Accounts  FOREIGN KEY (AccountId) REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT CK_Orders_Payment   CHECK (PaymentMethod IN ('COD', 'BANK', 'MOMO')),
    CONSTRAINT CK_Orders_Status    CHECK (Status IN ('PENDING', 'CONFIRMED', 'SHIPPING', 'COMPLETED', 'CANCELLED')),
    CONSTRAINT CK_Orders_Total     CHECK (TotalAmount >= 0)
);
GO

IF OBJECT_ID('dbo.OrderDetails', 'U') IS NULL
CREATE TABLE dbo.OrderDetails (
    OrderDetailId   INT IDENTITY(1,1) PRIMARY KEY,
    OrderId         INT           NOT NULL,
    ProductDetailId INT           NOT NULL,
    ProductName     NVARCHAR(200) NOT NULL,          -- snapshot
    Size            DECIMAL(3,1)  NOT NULL,          -- snapshot
    UnitPrice       DECIMAL(18,0) NOT NULL,          -- snapshot of SalePrice
    Quantity        INT           NOT NULL,

    CONSTRAINT FK_OrderDetails_Orders         FOREIGN KEY (OrderId)         REFERENCES dbo.Orders(OrderId) ON DELETE CASCADE,
    CONSTRAINT FK_OrderDetails_ProductDetails FOREIGN KEY (ProductDetailId) REFERENCES dbo.ProductDetails(ProductDetailId),
    CONSTRAINT CK_OrderDetails_Quantity       CHECK (Quantity > 0),
    CONSTRAINT CK_OrderDetails_UnitPrice      CHECK (UnitPrice >= 0)
);
GO

/* =====================================================
   9. REVIEWS (v14: 1 khách có thể đánh giá nhiều lần cho cùng 1 sản phẩm)
   v13: thêm IsVisible / AdminReply / RepliedAt / UpdatedAt.
   Sau mỗi lần thêm / sửa / xóa / ẩn / hiện đánh giá, app gọi
   EXEC dbo.sp_RefreshProductRating @ProductId để cập nhật
   Products.AvgRating và Products.ReviewCount (chỉ tính đánh giá IsVisible = 1).
   ===================================================== */
IF OBJECT_ID('dbo.Reviews', 'U') IS NULL
CREATE TABLE dbo.Reviews (
    ReviewId   INT IDENTITY(1,1) PRIMARY KEY,
    ProductId  INT            NOT NULL,
    AccountId  INT            NOT NULL,
    Rating     TINYINT        NOT NULL,
    Comment    NVARCHAR(1000) NULL,
    IsVisible  BIT            NOT NULL CONSTRAINT DF_Reviews_IsVisible DEFAULT 1,  -- v13: 0 = admin đã ẩn
    AdminReply NVARCHAR(1000) NULL,                                                -- v13: shop trả lời
    RepliedAt  DATETIME       NULL,                                                -- v13
    CreatedAt  DATETIME       NOT NULL DEFAULT GETDATE(),
    UpdatedAt  DATETIME       NULL,                                                -- v13: lần khách sửa gần nhất

    CONSTRAINT FK_Reviews_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(ProductId) ON DELETE CASCADE,
    CONSTRAINT FK_Reviews_Accounts FOREIGN KEY (AccountId) REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT CK_Reviews_Rating CHECK (Rating BETWEEN 1 AND 5)
);
GO

-- v13 MIGRATION: DB cũ đã có bảng Reviews -> thêm 4 cột mới (an toàn khi chạy lại, dữ liệu cũ giữ nguyên)
IF COL_LENGTH('dbo.Reviews', 'IsVisible') IS NULL
    ALTER TABLE dbo.Reviews ADD IsVisible BIT NOT NULL CONSTRAINT DF_Reviews_IsVisible DEFAULT 1;
IF COL_LENGTH('dbo.Reviews', 'AdminReply') IS NULL
    ALTER TABLE dbo.Reviews ADD AdminReply NVARCHAR(1000) NULL;
IF COL_LENGTH('dbo.Reviews', 'RepliedAt') IS NULL
    ALTER TABLE dbo.Reviews ADD RepliedAt DATETIME NULL;
IF COL_LENGTH('dbo.Reviews', 'UpdatedAt') IS NULL
    ALTER TABLE dbo.Reviews ADD UpdatedAt DATETIME NULL;
GO

-- v14 MIGRATION: DB cũ còn ràng buộc 1 khách / 1 sản phẩm / 1 đánh giá -> gỡ bỏ (dữ liệu giữ nguyên)
IF EXISTS (SELECT 1 FROM sys.key_constraints
           WHERE name = 'UQ_Reviews_Product_Account' AND parent_object_id = OBJECT_ID('dbo.Reviews'))
    ALTER TABLE dbo.Reviews DROP CONSTRAINT UQ_Reviews_Product_Account;
GO

/* =====================================================
   10. SITE PAGES (footer pages edited by admin)
   - Slug       : public URL is /pages/<slug>
   - FooterGroup: SERVICE = under the "Dịch Vụ" heading
                  POLICY  = under the "Chính Sách" heading
                  NONE    = not shown in the footer (direct link only)
   - Content    : plain text written by admin
                  ("## " = heading, "- " = bullet, blank line = new paragraph)
   ===================================================== */
IF OBJECT_ID('dbo.SitePages', 'U') IS NULL
CREATE TABLE dbo.SitePages (
    PageId      INT IDENTITY(1,1) PRIMARY KEY,
    Slug        VARCHAR(100)  NOT NULL,
    Title       NVARCHAR(200) NOT NULL,
    Content     NVARCHAR(MAX) NULL,
    FooterGroup VARCHAR(20)   NOT NULL DEFAULT 'POLICY',
    SortOrder   INT           NOT NULL DEFAULT 0,
    IsActive    BIT           NOT NULL DEFAULT 1,
    CreatedAt   DATETIME      NOT NULL DEFAULT GETDATE(),
    UpdatedAt   DATETIME      NULL,

    CONSTRAINT UQ_SitePages_Slug  UNIQUE (Slug),
    CONSTRAINT CK_SitePages_Group CHECK (FooterGroup IN ('SERVICE', 'POLICY', 'NONE'))
);
GO

/* =====================================================
   10b. TICKETS (v6) - việc vượt thẩm quyền thì gửi ticket lên BOD.
   BOD duyệt / từ chối, sau đó BOD tự thao tác bằng quyền của mình.
   ===================================================== */
IF OBJECT_ID('dbo.Tickets', 'U') IS NULL
CREATE TABLE dbo.Tickets (
    TicketId    INT IDENTITY(1,1) PRIMARY KEY,
    CreatorId   INT            NOT NULL,
    Category    VARCHAR(30)    NOT NULL DEFAULT 'OTHER',
    Title       NVARCHAR(200)  NOT NULL,
    Content     NVARCHAR(2000) NULL,
    Status      VARCHAR(20)    NOT NULL DEFAULT 'PENDING',
    BodNote     NVARCHAR(1000) NULL,
    ProcessedBy INT            NULL,
    ProcessedAt DATETIME       NULL,
    CreatedAt   DATETIME       NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Tickets_Creator   FOREIGN KEY (CreatorId)   REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT FK_Tickets_Processor FOREIGN KEY (ProcessedBy) REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT CK_Tickets_Status    CHECK (Status IN ('PENDING', 'APPROVED', 'REJECTED'))
);
GO

/* =====================================================
   10c. AUDIT LOGS (v6) - nhật ký thao tác.
   Username / Role lưu dạng snapshot để khóa tài khoản vẫn còn dấu vết.
   ===================================================== */
IF OBJECT_ID('dbo.AuditLogs', 'U') IS NULL
CREATE TABLE dbo.AuditLogs (
    LogId      BIGINT IDENTITY(1,1) PRIMARY KEY,
    AccountId  INT            NULL,
    Username   NVARCHAR(50)   NULL,
    Role       VARCHAR(20)    NULL,
    Action     VARCHAR(50)    NOT NULL,
    Target     NVARCHAR(200)  NULL,
    Detail     NVARCHAR(1000) NULL,
    CreatedAt  DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

/* =====================================================
   10d. KHO (v7) - Suppliers, StockReceipts, StockReceiptDetails, StockMovements
   Tồn kho thực tế vẫn nằm ở ProductDetails.StockQuantity.
   StockMovements là sổ cái: mỗi lần tồn kho đổi thì ghi 1 dòng.
   ===================================================== */

-- Nhà cung cấp
IF OBJECT_ID('dbo.Suppliers', 'U') IS NULL
CREATE TABLE dbo.Suppliers (
    SupplierId   INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName NVARCHAR(150) NOT NULL,
    ContactName  NVARCHAR(100) NULL,
    Phone        VARCHAR(20)   NULL,
    Email        NVARCHAR(100) NULL,
    Address      NVARCHAR(300) NULL,
    IsActive     BIT           NOT NULL DEFAULT 1,
    CreatedAt    DATETIME      NOT NULL DEFAULT GETDATE(),

    CONSTRAINT UQ_Suppliers_Name UNIQUE (SupplierName)
);
GO

-- Phiếu nhập kho. Status: DRAFT = đang soạn, COMPLETED = đã nhập (cộng tồn), CANCELLED = hủy
IF OBJECT_ID('dbo.StockReceipts', 'U') IS NULL
CREATE TABLE dbo.StockReceipts (
    ReceiptId   INT IDENTITY(1,1) PRIMARY KEY,
    ReceiptCode VARCHAR(30)    NOT NULL,              -- vd: PN-20261113-001
    SupplierId  INT            NULL,                  -- không bắt buộc chọn nhà cung cấp
    CreatedBy   INT            NOT NULL,
    Note        NVARCHAR(500)  NULL,
    Status      VARCHAR(20)    NOT NULL DEFAULT 'DRAFT',
    CreatedAt   DATETIME       NOT NULL DEFAULT GETDATE(),
    CompletedAt DATETIME       NULL,

    CONSTRAINT UQ_StockReceipts_Code     UNIQUE (ReceiptCode),
    CONSTRAINT FK_StockReceipts_Supplier FOREIGN KEY (SupplierId) REFERENCES dbo.Suppliers(SupplierId),
    CONSTRAINT FK_StockReceipts_Creator  FOREIGN KEY (CreatedBy)  REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT CK_StockReceipts_Status   CHECK (Status IN ('DRAFT', 'COMPLETED', 'CANCELLED'))
);
GO

IF OBJECT_ID('dbo.StockReceiptDetails', 'U') IS NULL
CREATE TABLE dbo.StockReceiptDetails (
    ReceiptDetailId INT IDENTITY(1,1) PRIMARY KEY,
    ReceiptId       INT           NOT NULL,
    ProductDetailId INT           NOT NULL,
    Quantity        INT           NOT NULL,
    UnitCost        DECIMAL(18,0) NOT NULL DEFAULT 0,   -- giá nhập

    CONSTRAINT FK_SRD_Receipt        FOREIGN KEY (ReceiptId)       REFERENCES dbo.StockReceipts(ReceiptId) ON DELETE CASCADE,
    CONSTRAINT FK_SRD_ProductDetail  FOREIGN KEY (ProductDetailId) REFERENCES dbo.ProductDetails(ProductDetailId),
    CONSTRAINT UQ_SRD_Receipt_Detail UNIQUE (ReceiptId, ProductDetailId),
    CONSTRAINT CK_SRD_Quantity       CHECK (Quantity > 0),
    CONSTRAINT CK_SRD_UnitCost       CHECK (UnitCost >= 0)
);
GO

-- Sổ cái biến động tồn kho.
-- MovementType: IN (nhập), OUT_SALE (bán), CANCEL_RETURN (hủy đơn trả lại), ADJUST (kiểm kê / điều chỉnh tay)
-- Quantity là số có dấu: +10 nhập, -2 bán, -3 điều chỉnh giảm...
IF OBJECT_ID('dbo.StockMovements', 'U') IS NULL
CREATE TABLE dbo.StockMovements (
    MovementId      BIGINT IDENTITY(1,1) PRIMARY KEY,
    ProductDetailId INT           NOT NULL,
    MovementType    VARCHAR(20)   NOT NULL,
    Quantity        INT           NOT NULL,
    StockBefore     INT           NOT NULL,
    StockAfter      INT           NOT NULL,
    RefType         VARCHAR(20)   NULL,                 -- RECEIPT / ORDER / MANUAL
    RefId           INT           NULL,
    Note            NVARCHAR(500) NULL,
    CreatedBy       INT           NULL,
    CreatedAt       DATETIME      NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_SM_ProductDetail FOREIGN KEY (ProductDetailId) REFERENCES dbo.ProductDetails(ProductDetailId),
    CONSTRAINT FK_SM_Creator       FOREIGN KEY (CreatedBy)       REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT CK_SM_Type          CHECK (MovementType IN ('IN', 'OUT_SALE', 'CANCEL_RETURN', 'ADJUST')),
    CONSTRAINT CK_SM_Quantity      CHECK (Quantity <> 0),
    CONSTRAINT CK_SM_After         CHECK (StockAfter >= 0)
);
GO

/* =====================================================
   10e. VOUCHER + COUPON (v8, mở rộng ở v11)
   - Coupons       : mã giảm giá CÔNG KHAI theo chiến dịch. Khách chọn ở bước thanh toán.
                     Giới hạn TỔNG lượt (UsageLimit) và lượt / tài khoản (PerAccountLimit).
   - CouponUsages  : mỗi lần coupon được dùng cho 1 đơn (để đếm lượt theo tài khoản,
                     và trả lượt lại khi đơn bị hủy).
   - Vouchers      : AccountId = NULL  -> voucher cho TẤT CẢ tài khoản (mỗi tài khoản dùng 1 lần,
                                          không giới hạn tổng, tracking ở VoucherUsages)
                     AccountId có giá trị -> voucher RIÊNG của tài khoản đó (quà sinh nhật,
                                          đền bù...), chỉ chủ tài khoản dùng, dùng 1 lần.
   - VoucherUsages : (v11) tài khoản nào đã dùng voucher dùng chung, ở đơn nào.
   - DiscountType  : PERCENT (giảm %, có thể chặn trần bằng MaxDiscount)
                     AMOUNT  (giảm số tiền cố định, VND)
   - Tới StartsAt mã tự hiện cho khách; quá ExpiresAt khách thấy "Hết hạn" (suy ra, không lưu).
   - Orders        : lưu snapshot DiscountAmount / CouponCode / VoucherCode,
                     TotalAmount vẫn là số tiền khách phải trả cuối cùng.
   - Mã (Code) chỉ gồm chữ, số, gạch ngang, gạch dưới; không phân biệt hoa thường.
     Coupons.Code và Vouchers.Code nên không trùng nhau (app kiểm tra khi tạo).
   ===================================================== */

-- Orders: thêm cột giảm giá (an toàn khi chạy lại, dữ liệu cũ mặc định 0 / NULL)
IF COL_LENGTH('dbo.Orders', 'DiscountAmount') IS NULL
    ALTER TABLE dbo.Orders ADD DiscountAmount DECIMAL(18,0) NOT NULL
        CONSTRAINT DF_Orders_DiscountAmount DEFAULT 0;
IF COL_LENGTH('dbo.Orders', 'CouponCode')  IS NULL ALTER TABLE dbo.Orders ADD CouponCode  VARCHAR(30) NULL;
IF COL_LENGTH('dbo.Orders', 'VoucherCode') IS NULL ALTER TABLE dbo.Orders ADD VoucherCode VARCHAR(30) NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Orders_Discount' AND parent_object_id = OBJECT_ID('dbo.Orders'))
    ALTER TABLE dbo.Orders ADD CONSTRAINT CK_Orders_Discount CHECK (DiscountAmount >= 0);
GO

IF OBJECT_ID('dbo.Coupons', 'U') IS NULL
CREATE TABLE dbo.Coupons (
    CouponId        INT IDENTITY(1,1) PRIMARY KEY,
    Code            VARCHAR(30)    NOT NULL,
    Title           NVARCHAR(200)  NOT NULL,
    Description     NVARCHAR(500)  NULL,
    DiscountType    VARCHAR(10)    NOT NULL,              -- PERCENT / AMOUNT
    DiscountValue   DECIMAL(18,0)  NOT NULL,              -- PERCENT: 1..100 | AMOUNT: số tiền VND
    MaxDiscount     DECIMAL(18,0)  NULL,                  -- trần giảm khi PERCENT (NULL = không chặn)
    MinOrderAmount  DECIMAL(18,0)  NOT NULL DEFAULT 0,    -- đơn tối thiểu để áp dụng
    UsageLimit      INT            NULL,                  -- tổng lượt dùng (NULL = không giới hạn)
    UsedCount       INT            NOT NULL DEFAULT 0,
    PerAccountLimit INT            NOT NULL DEFAULT 1,    -- mỗi tài khoản dùng tối đa bao nhiêu lần
    StartsAt        DATETIME       NOT NULL DEFAULT GETDATE(),
    ExpiresAt       DATETIME       NULL,                  -- NULL = không hết hạn
    IsActive        BIT            NOT NULL DEFAULT 1,
    CreatedBy       INT            NULL,
    CreatedAt       DATETIME       NOT NULL DEFAULT GETDATE(),
    UpdatedAt       DATETIME       NULL,

    CONSTRAINT UQ_Coupons_Code        UNIQUE (Code),
    CONSTRAINT FK_Coupons_Creator     FOREIGN KEY (CreatedBy) REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT CK_Coupons_Code        CHECK (Code NOT LIKE '%[^A-Za-z0-9_-]%'),
    CONSTRAINT CK_Coupons_Type        CHECK (DiscountType IN ('PERCENT', 'AMOUNT')),
    CONSTRAINT CK_Coupons_Value       CHECK ((DiscountType = 'PERCENT' AND DiscountValue BETWEEN 1 AND 100)
                                          OR (DiscountType = 'AMOUNT'  AND DiscountValue > 0)),
    CONSTRAINT CK_Coupons_MaxDiscount CHECK (MaxDiscount IS NULL OR MaxDiscount > 0),
    CONSTRAINT CK_Coupons_MinOrder    CHECK (MinOrderAmount >= 0),
    CONSTRAINT CK_Coupons_UsageLimit  CHECK (UsageLimit IS NULL OR UsageLimit > 0),
    CONSTRAINT CK_Coupons_UsedCount   CHECK (UsedCount >= 0 AND (UsageLimit IS NULL OR UsedCount <= UsageLimit)),
    CONSTRAINT CK_Coupons_PerAccount  CHECK (PerAccountLimit >= 1),
    CONSTRAINT CK_Coupons_Dates       CHECK (ExpiresAt IS NULL OR ExpiresAt > StartsAt)
);
GO

IF OBJECT_ID('dbo.CouponUsages', 'U') IS NULL
CREATE TABLE dbo.CouponUsages (
    UsageId        INT IDENTITY(1,1) PRIMARY KEY,
    CouponId       INT           NOT NULL,
    AccountId      INT           NOT NULL,
    OrderId        INT           NOT NULL,
    DiscountAmount DECIMAL(18,0) NOT NULL,                -- số tiền thực tế đã giảm
    UsedAt         DATETIME      NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_CouponUsages_Coupon  FOREIGN KEY (CouponId)  REFERENCES dbo.Coupons(CouponId),
    CONSTRAINT FK_CouponUsages_Account FOREIGN KEY (AccountId) REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT FK_CouponUsages_Order   FOREIGN KEY (OrderId)   REFERENCES dbo.Orders(OrderId) ON DELETE CASCADE,
    CONSTRAINT UQ_CouponUsages_Coupon_Order UNIQUE (CouponId, OrderId),
    CONSTRAINT CK_CouponUsages_Discount CHECK (DiscountAmount >= 0)
);
GO

-- Voucher. Status: UNUSED (chưa dùng / còn hiệu lực), USED (đã dùng - chỉ voucher RIÊNG), REVOKED (thu hồi).
-- "Hết hạn" không lưu mà suy ra từ ExpiresAt (xem vw_VoucherDetail).
-- v11: AccountId NULL = voucher cho TẤT CẢ tài khoản.
IF OBJECT_ID('dbo.Vouchers', 'U') IS NULL
CREATE TABLE dbo.Vouchers (
    VoucherId      INT IDENTITY(1,1) PRIMARY KEY,
    Code           VARCHAR(30)    NOT NULL,
    AccountId      INT            NULL,                   -- NULL = tất cả tài khoản | có giá trị = chủ voucher
    Title          NVARCHAR(200)  NOT NULL,
    Reason         NVARCHAR(300)  NULL,                   -- ghi chú nội bộ (khuyến mãi hè, quà sinh nhật, đền bù...)
    DiscountType   VARCHAR(10)    NOT NULL,
    DiscountValue  DECIMAL(18,0)  NOT NULL,
    MaxDiscount    DECIMAL(18,0)  NULL,
    MinOrderAmount DECIMAL(18,0)  NOT NULL DEFAULT 0,
    StartsAt       DATETIME       NOT NULL DEFAULT GETDATE(),
    ExpiresAt      DATETIME       NOT NULL,
    Status         VARCHAR(10)    NOT NULL DEFAULT 'UNUSED',
    UsedOrderId    INT            NULL,
    UsedAt         DATETIME       NULL,
    IssuedBy       INT            NULL,
    CreatedAt      DATETIME       NOT NULL DEFAULT GETDATE(),

    CONSTRAINT UQ_Vouchers_Code        UNIQUE (Code),
    CONSTRAINT FK_Vouchers_Account     FOREIGN KEY (AccountId)   REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT FK_Vouchers_Order       FOREIGN KEY (UsedOrderId) REFERENCES dbo.Orders(OrderId) ON DELETE SET NULL,
    CONSTRAINT FK_Vouchers_Issuer      FOREIGN KEY (IssuedBy)    REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT CK_Vouchers_Code        CHECK (Code NOT LIKE '%[^A-Za-z0-9_-]%'),
    CONSTRAINT CK_Vouchers_Type        CHECK (DiscountType IN ('PERCENT', 'AMOUNT')),
    CONSTRAINT CK_Vouchers_Value       CHECK ((DiscountType = 'PERCENT' AND DiscountValue BETWEEN 1 AND 100)
                                           OR (DiscountType = 'AMOUNT'  AND DiscountValue > 0)),
    CONSTRAINT CK_Vouchers_MaxDiscount CHECK (MaxDiscount IS NULL OR MaxDiscount > 0),
    CONSTRAINT CK_Vouchers_MinOrder    CHECK (MinOrderAmount >= 0),
    CONSTRAINT CK_Vouchers_Dates       CHECK (ExpiresAt > StartsAt),
    CONSTRAINT CK_Vouchers_Status      CHECK (Status IN ('UNUSED', 'USED', 'REVOKED'))
);
GO

-- v11: DB cũ có Vouchers.AccountId NOT NULL -> cho phép NULL (dữ liệu voucher cũ giữ nguyên).
-- Bỏ index IX_Vouchers_Account trước khi đổi cột; mục INDEXES bên dưới sẽ tạo lại.
IF EXISTS (SELECT 1 FROM sys.columns
           WHERE object_id = OBJECT_ID('dbo.Vouchers') AND name = 'AccountId' AND is_nullable = 0)
BEGIN
    IF EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_Vouchers_Account' AND object_id = OBJECT_ID('dbo.Vouchers'))
        DROP INDEX IX_Vouchers_Account ON dbo.Vouchers;

    ALTER TABLE dbo.Vouchers ALTER COLUMN AccountId INT NULL;
END
GO

-- v11: lượt dùng của voucher DÙNG CHUNG. UNIQUE (VoucherId, AccountId) => mỗi tài khoản 1 lần.
-- Hủy đơn thì app xóa dòng của đơn đó để trả lượt lại.
IF OBJECT_ID('dbo.VoucherUsages', 'U') IS NULL
CREATE TABLE dbo.VoucherUsages (
    UsageId        INT IDENTITY(1,1) PRIMARY KEY,
    VoucherId      INT           NOT NULL,
    AccountId      INT           NOT NULL,
    OrderId        INT           NOT NULL,
    DiscountAmount DECIMAL(18,0) NOT NULL DEFAULT 0,      -- số tiền thực tế đã giảm
    UsedAt         DATETIME      NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_VoucherUsages_Voucher  FOREIGN KEY (VoucherId) REFERENCES dbo.Vouchers(VoucherId),
    CONSTRAINT FK_VoucherUsages_Account  FOREIGN KEY (AccountId) REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT FK_VoucherUsages_Order    FOREIGN KEY (OrderId)   REFERENCES dbo.Orders(OrderId) ON DELETE CASCADE,
    CONSTRAINT UQ_VoucherUsages_Voucher_Account UNIQUE (VoucherId, AccountId),
    CONSTRAINT CK_VoucherUsages_Discount CHECK (DiscountAmount >= 0)
);
GO

/* =====================================================
   10f. THANH TOÁN ĐƠN HÀNG (v9)
   - PaymentStatus : UNPAID = chưa thu tiền (mặc định), PAID = admin đã xác nhận thu tiền.
   - PaidAt        : thời điểm admin bấm "Thanh toán thành công".
   - PaidBy        : tài khoản admin đã bấm.
   Quy tắc tồn kho (do app thực hiện, trong 1 transaction):
     * Đặt hàng            -> KHÔNG trừ tồn kho.
     * Admin bấm PAID      -> UPDATE ProductDetails SET StockQuantity = StockQuantity - Quantity,
                              SoldQuantity = SoldQuantity + Quantity WHERE StockQuantity >= Quantity,
                              rồi ghi StockMovements (OUT_SALE, RefType = 'ORDER', RefId = OrderId).
                              Chỉ chạy khi PaymentStatus đang là UNPAID (chống trừ kho 2 lần).
     * Hủy đơn đã PAID     -> cộng tồn kho lại, ghi StockMovements (CANCEL_RETURN).
   ===================================================== */
IF COL_LENGTH('dbo.Orders', 'PaymentStatus') IS NULL
    ALTER TABLE dbo.Orders ADD PaymentStatus VARCHAR(10) NOT NULL
        CONSTRAINT DF_Orders_PaymentStatus DEFAULT 'UNPAID';
IF COL_LENGTH('dbo.Orders', 'PaidAt') IS NULL ALTER TABLE dbo.Orders ADD PaidAt DATETIME NULL;
IF COL_LENGTH('dbo.Orders', 'PaidBy') IS NULL ALTER TABLE dbo.Orders ADD PaidBy INT      NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Orders_PaymentStatus' AND parent_object_id = OBJECT_ID('dbo.Orders'))
    ALTER TABLE dbo.Orders ADD CONSTRAINT CK_Orders_PaymentStatus
        CHECK (PaymentStatus IN ('UNPAID', 'PAID'));
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_Orders_PaidBy')
    ALTER TABLE dbo.Orders ADD CONSTRAINT FK_Orders_PaidBy
        FOREIGN KEY (PaidBy) REFERENCES dbo.Accounts(AccountId);
GO

-- Đơn cũ đã COMPLETED coi như đã thu tiền (tránh admin bấm PAID rồi trừ kho thêm lần nữa)
UPDATE dbo.Orders
SET PaymentStatus = 'PAID',
    PaidAt        = ISNULL(UpdatedAt, CreatedAt)
WHERE Status = 'COMPLETED' AND PaymentStatus = 'UNPAID';
GO

-- PAID thì bắt buộc có PaidAt (thêm sau khi đã chuẩn hóa dữ liệu cũ ở trên)
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Orders_PaidAt' AND parent_object_id = OBJECT_ID('dbo.Orders'))
    ALTER TABLE dbo.Orders ADD CONSTRAINT CK_Orders_PaidAt
        CHECK (PaymentStatus = 'UNPAID' OR PaidAt IS NOT NULL);
GO

/* =====================================================
   10g. BLOG - Bài viết (v10)
   - Slug        : đường dẫn công khai /blog/<slug> (không trùng)
   - IsPublished : 1 = hiện ra trang khách, 0 = nháp (chỉ admin thấy)
   ===================================================== */
IF OBJECT_ID('dbo.Blogs', 'U') IS NULL
CREATE TABLE dbo.Blogs (
    BlogId       INT IDENTITY(1,1) PRIMARY KEY,
    Title        NVARCHAR(200)  NOT NULL,
    Slug         VARCHAR(220)   NOT NULL,
    Summary      NVARCHAR(500)  NULL,              -- mô tả ngắn hiện ở danh sách
    Content      NVARCHAR(MAX)  NULL,
    ThumbnailUrl NVARCHAR(500)  NULL,
    Author       NVARCHAR(100)  NULL,
    IsPublished  BIT            NOT NULL DEFAULT 1,
    CreatedAt    DATETIME       NOT NULL DEFAULT GETDATE(),
    UpdatedAt    DATETIME       NULL,

    CONSTRAINT UQ_Blogs_Slug UNIQUE (Slug)
);
GO

/* =====================================================
   10h. VÍ MOMO GIẢ LẬP (v15)
   - Orders.PaymentMethod cho phép thêm 'MOMO' (COD / BANK / MOMO).
   - MomoWallets      : mỗi tài khoản 1 ví, tạo lần đầu vào trang MoMo với 100.000.000đ (100 triệu).
   - MomoTransactions : sổ giao dịch ví. Amount có dấu:
                        PAY là số âm, REFUND / TOPUP là số dương.
   ===================================================== */

-- DB cũ: CK_Orders_Payment chưa có MOMO -> gỡ ra rồi tạo lại (dữ liệu đơn cũ giữ nguyên)
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE name = 'CK_Orders_Payment' AND parent_object_id = OBJECT_ID('dbo.Orders')
             AND definition NOT LIKE '%MOMO%')
    ALTER TABLE dbo.Orders DROP CONSTRAINT CK_Orders_Payment;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Orders_Payment' AND parent_object_id = OBJECT_ID('dbo.Orders'))
    ALTER TABLE dbo.Orders ADD CONSTRAINT CK_Orders_Payment
        CHECK (PaymentMethod IN ('COD', 'BANK', 'MOMO'));
GO

-- Ví: mỗi tài khoản 1 ví, tạo lần đầu vào trang MoMo với 100.000.000đ (100 triệu)
IF OBJECT_ID('dbo.MomoWallets', 'U') IS NULL
CREATE TABLE dbo.MomoWallets (
    WalletId  INT IDENTITY(1,1) PRIMARY KEY,
    AccountId INT           NOT NULL,
    Balance   DECIMAL(18,0) NOT NULL CONSTRAINT DF_MomoWallets_Balance DEFAULT 100000000,
    CreatedAt DATETIME      NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME      NULL,

    CONSTRAINT UQ_MomoWallets_Account UNIQUE (AccountId),
    CONSTRAINT FK_MomoWallets_Account FOREIGN KEY (AccountId) REFERENCES dbo.Accounts(AccountId) ON DELETE CASCADE,
    CONSTRAINT CK_MomoWallets_Balance CHECK (Balance >= 0)
);
GO

-- Sổ giao dịch. Amount có dấu: PAY là số âm, REFUND / TOPUP là số dương
IF OBJECT_ID('dbo.MomoTransactions', 'U') IS NULL
CREATE TABLE dbo.MomoTransactions (
    TransId       BIGINT IDENTITY(1,1) PRIMARY KEY,
    WalletId      INT           NOT NULL,
    OrderId       INT           NULL,
    TransType     VARCHAR(10)   NOT NULL,              -- PAY / REFUND / TOPUP
    Amount        DECIMAL(18,0) NOT NULL,
    BalanceBefore DECIMAL(18,0) NOT NULL,
    BalanceAfter  DECIMAL(18,0) NOT NULL,
    TransCode     VARCHAR(40)   NOT NULL,              -- mã giao dịch giả, vd MM1733650000000123
    CreatedAt     DATETIME      NOT NULL DEFAULT GETDATE(),

    CONSTRAINT UQ_MomoTrans_Code   UNIQUE (TransCode),
    CONSTRAINT FK_MomoTrans_Wallet FOREIGN KEY (WalletId) REFERENCES dbo.MomoWallets(WalletId) ON DELETE CASCADE,
    CONSTRAINT FK_MomoTrans_Order  FOREIGN KEY (OrderId)  REFERENCES dbo.Orders(OrderId),
    CONSTRAINT CK_MomoTrans_Type   CHECK (TransType IN ('PAY', 'REFUND', 'TOPUP')),
    CONSTRAINT CK_MomoTrans_Amount CHECK (Amount <> 0),
    CONSTRAINT CK_MomoTrans_After  CHECK (BalanceAfter >= 0)
);
GO
-- DB cũ (đã chạy v15 bản đầu): đổi số dư mặc định của ví mới thành 100.000.000đ, nới TransCode lên 40 ký tự.
-- Ví đã tạo trước đó KHÔNG bị đổi số dư.
IF EXISTS (SELECT 1 FROM sys.default_constraints
           WHERE parent_object_id = OBJECT_ID('dbo.MomoWallets')
             AND parent_column_id = COLUMNPROPERTY(OBJECT_ID('dbo.MomoWallets'), 'Balance', 'ColumnId')
             AND definition <> '((100000000))')
BEGIN
    DECLARE @dfName SYSNAME, @sql NVARCHAR(400);
    SELECT @dfName = name FROM sys.default_constraints
    WHERE parent_object_id = OBJECT_ID('dbo.MomoWallets')
      AND parent_column_id = COLUMNPROPERTY(OBJECT_ID('dbo.MomoWallets'), 'Balance', 'ColumnId');
    SET @sql = N'ALTER TABLE dbo.MomoWallets DROP CONSTRAINT ' + QUOTENAME(@dfName);
    EXEC(@sql);
    ALTER TABLE dbo.MomoWallets ADD CONSTRAINT DF_MomoWallets_Balance DEFAULT 100000000 FOR Balance;
END
GO
IF COL_LENGTH('dbo.MomoTransactions', 'TransCode') < 40
    ALTER TABLE dbo.MomoTransactions ALTER COLUMN TransCode VARCHAR(40) NOT NULL;
GO

/* Tùy chọn: muốn các ví ĐÃ TẠO cũng có 100 triệu thì bỏ comment lệnh dưới, chạy 1 lần rồi comment lại.
   (Chỉ nâng những ví đang thấp hơn 100 triệu, không đụng ví có nhiều tiền hơn.)
UPDATE dbo.MomoWallets SET Balance = 100000000, UpdatedAt = GETDATE() WHERE Balance < 100000000;
*/
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MomoTrans_Wallet' AND object_id = OBJECT_ID('dbo.MomoTransactions'))
    CREATE INDEX IX_MomoTrans_Wallet ON dbo.MomoTransactions(WalletId, CreatedAt DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MomoTrans_Order' AND object_id = OBJECT_ID('dbo.MomoTransactions'))
    CREATE INDEX IX_MomoTrans_Order ON dbo.MomoTransactions(OrderId);
GO

/* =====================================================
   10i. BANNER TRANG CHỦ (v16)
   - HeroSlides  : các slide của slideshow đầu trang chủ (ảnh, chữ, nút, màu)
   - HeroTickers : các dòng chữ chạy ở đáy banner
   Dữ liệu mẫu chỉ được thêm khi bảng còn trống (xem mục 17).
   ===================================================== */
IF OBJECT_ID('dbo.HeroSlides', 'U') IS NULL
CREATE TABLE dbo.HeroSlides (
    SlideId     INT IDENTITY(1,1) PRIMARY KEY,
    TabLabel    NVARCHAR(40)   NOT NULL,              -- tên hiện ở thanh chọn slide (vd: Chính hãng)
    Tag         NVARCHAR(60)   NULL,                  -- nhãn nhỏ phía trên tiêu đề
    Title1      NVARCHAR(80)   NOT NULL,              -- tiêu đề dòng 1
    Title2      NVARCHAR(80)   NULL,                  -- tiêu đề dòng 2
    Subtitle    NVARCHAR(300)  NULL,                  -- đoạn mô tả
    Btn1Text    NVARCHAR(40)   NULL,
    Btn1Url     NVARCHAR(300)  NULL,                  -- /shop, /lookbooks hoặc https://...
    Btn2Text    NVARCHAR(40)   NULL,
    Btn2Url     NVARCHAR(300)  NULL,
    ImageUrl    NVARCHAR(500)  NOT NULL,              -- ảnh chính (giày đã tách nền)
    BgImageUrl  NVARCHAR(500)  NULL,                  -- ảnh nền (không bắt buộc)
    BigWord     NVARCHAR(12)   NULL,                  -- chữ khổng lồ viền rỗng phía sau giày
    BadgeText   NVARCHAR(60)   NULL,                  -- chữ chạy quanh tem tròn (trống = không hiện tem)
    ColorDark   VARCHAR(7)     NOT NULL CONSTRAINT DF_HeroSlides_C1  DEFAULT '#140A03',
    ColorLight  VARCHAR(7)     NOT NULL CONSTRAINT DF_HeroSlides_C2  DEFAULT '#40200A',
    ColorAccent VARCHAR(7)     NOT NULL CONSTRAINT DF_HeroSlides_Acc DEFAULT '#F7941D',
    ImageRotate SMALLINT       NOT NULL CONSTRAINT DF_HeroSlides_Rot DEFAULT -7,
    ImageFlip   BIT            NOT NULL CONSTRAINT DF_HeroSlides_Flip DEFAULT 0,
    SortOrder   INT            NOT NULL DEFAULT 0,
    IsActive    BIT            NOT NULL DEFAULT 1,
    CreatedAt   DATETIME       NOT NULL DEFAULT GETDATE(),
    UpdatedAt   DATETIME       NULL,

    CONSTRAINT CK_HeroSlides_C1  CHECK (ColorDark   LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
    CONSTRAINT CK_HeroSlides_C2  CHECK (ColorLight  LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
    CONSTRAINT CK_HeroSlides_Acc CHECK (ColorAccent LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
    CONSTRAINT CK_HeroSlides_Rot CHECK (ImageRotate BETWEEN -45 AND 45)
);
GO

IF OBJECT_ID('dbo.HeroTickers', 'U') IS NULL
CREATE TABLE dbo.HeroTickers (
    TickerId  INT IDENTITY(1,1) PRIMARY KEY,
    Content   NVARCHAR(120) NOT NULL,
    SortOrder INT           NOT NULL DEFAULT 0,
    IsActive  BIT           NOT NULL DEFAULT 1,
    CreatedAt DATETIME      NOT NULL DEFAULT GETDATE()
);
GO

/* =====================================================
   11. INDEXES
   ===================================================== */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Categories_ParentId' AND object_id = OBJECT_ID('dbo.Categories'))
    CREATE INDEX IX_Categories_ParentId ON dbo.Categories(ParentId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Products_CategoryId' AND object_id = OBJECT_ID('dbo.Products'))
    CREATE INDEX IX_Products_CategoryId ON dbo.Products(CategoryId) INCLUDE (IsActive);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ProductDetails_ProductId' AND object_id = OBJECT_ID('dbo.ProductDetails'))
    CREATE INDEX IX_ProductDetails_ProductId ON dbo.ProductDetails(ProductId) INCLUDE (SoldQuantity, StockQuantity);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ProductImages_ProductId' AND object_id = OBJECT_ID('dbo.ProductImages'))
    CREATE INDEX IX_ProductImages_ProductId ON dbo.ProductImages(ProductId, SortOrder);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_LookbookItems_LookbookId' AND object_id = OBJECT_ID('dbo.LookbookItems'))
    CREATE INDEX IX_LookbookItems_LookbookId ON dbo.LookbookItems(LookbookId, SortOrder);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_LookbookItems_ProductId' AND object_id = OBJECT_ID('dbo.LookbookItems'))
    CREATE INDEX IX_LookbookItems_ProductId ON dbo.LookbookItems(ProductId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_LookbookProducts_ProductId' AND object_id = OBJECT_ID('dbo.LookbookProducts'))
    CREATE INDEX IX_LookbookProducts_ProductId ON dbo.LookbookProducts(ProductId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CartItems_AccountId' AND object_id = OBJECT_ID('dbo.CartItems'))
    CREATE INDEX IX_CartItems_AccountId ON dbo.CartItems(AccountId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Orders_AccountId' AND object_id = OBJECT_ID('dbo.Orders'))
    CREATE INDEX IX_Orders_AccountId ON dbo.Orders(AccountId, CreatedAt DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Orders_Status' AND object_id = OBJECT_ID('dbo.Orders'))
    CREATE INDEX IX_Orders_Status ON dbo.Orders(Status);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_OrderDetails_OrderId' AND object_id = OBJECT_ID('dbo.OrderDetails'))
    CREATE INDEX IX_OrderDetails_OrderId ON dbo.OrderDetails(OrderId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_OrderDetails_ProductDetailId' AND object_id = OBJECT_ID('dbo.OrderDetails'))
    CREATE INDEX IX_OrderDetails_ProductDetailId ON dbo.OrderDetails(ProductDetailId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Reviews_ProductId' AND object_id = OBJECT_ID('dbo.Reviews'))
    CREATE INDEX IX_Reviews_ProductId ON dbo.Reviews(ProductId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SitePages_Footer' AND object_id = OBJECT_ID('dbo.SitePages'))
    CREATE INDEX IX_SitePages_Footer ON dbo.SitePages(FooterGroup, SortOrder) INCLUDE (Slug, Title, IsActive);
-- v6
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Accounts_Role' AND object_id = OBJECT_ID('dbo.Accounts'))
    CREATE INDEX IX_Accounts_Role ON dbo.Accounts(Role, BranchId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Tickets_Status' AND object_id = OBJECT_ID('dbo.Tickets'))
    CREATE INDEX IX_Tickets_Status ON dbo.Tickets(Status, CreatedAt DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Tickets_Creator' AND object_id = OBJECT_ID('dbo.Tickets'))
    CREATE INDEX IX_Tickets_Creator ON dbo.Tickets(CreatorId, CreatedAt DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AuditLogs_CreatedAt' AND object_id = OBJECT_ID('dbo.AuditLogs'))
    CREATE INDEX IX_AuditLogs_CreatedAt ON dbo.AuditLogs(CreatedAt DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AuditLogs_Account' AND object_id = OBJECT_ID('dbo.AuditLogs'))
    CREATE INDEX IX_AuditLogs_Account ON dbo.AuditLogs(AccountId, CreatedAt DESC);
-- v7
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_StockReceipts_Status' AND object_id = OBJECT_ID('dbo.StockReceipts'))
    CREATE INDEX IX_StockReceipts_Status ON dbo.StockReceipts(Status, CreatedAt DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SRD_ReceiptId' AND object_id = OBJECT_ID('dbo.StockReceiptDetails'))
    CREATE INDEX IX_SRD_ReceiptId ON dbo.StockReceiptDetails(ReceiptId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SM_ProductDetail' AND object_id = OBJECT_ID('dbo.StockMovements'))
    CREATE INDEX IX_SM_ProductDetail ON dbo.StockMovements(ProductDetailId, CreatedAt DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SM_CreatedAt' AND object_id = OBJECT_ID('dbo.StockMovements'))
    CREATE INDEX IX_SM_CreatedAt ON dbo.StockMovements(CreatedAt DESC);
-- v8
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Coupons_Active' AND object_id = OBJECT_ID('dbo.Coupons'))
    CREATE INDEX IX_Coupons_Active ON dbo.Coupons(IsActive, StartsAt, ExpiresAt);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CouponUsages_Coupon_Account' AND object_id = OBJECT_ID('dbo.CouponUsages'))
    CREATE INDEX IX_CouponUsages_Coupon_Account ON dbo.CouponUsages(CouponId, AccountId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CouponUsages_OrderId' AND object_id = OBJECT_ID('dbo.CouponUsages'))
    CREATE INDEX IX_CouponUsages_OrderId ON dbo.CouponUsages(OrderId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Vouchers_Account' AND object_id = OBJECT_ID('dbo.Vouchers'))
    CREATE INDEX IX_Vouchers_Account ON dbo.Vouchers(AccountId, Status, ExpiresAt);
-- v9
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Orders_Payment' AND object_id = OBJECT_ID('dbo.Orders'))
    CREATE INDEX IX_Orders_Payment ON dbo.Orders(PaymentStatus, Status, CreatedAt DESC);
-- v10
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Blogs_Published' AND object_id = OBJECT_ID('dbo.Blogs'))
    CREATE INDEX IX_Blogs_Published ON dbo.Blogs(IsPublished, CreatedAt DESC);
-- v11
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_VoucherUsages_OrderId' AND object_id = OBJECT_ID('dbo.VoucherUsages'))
    CREATE INDEX IX_VoucherUsages_OrderId ON dbo.VoucherUsages(OrderId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Vouchers_Window' AND object_id = OBJECT_ID('dbo.Vouchers'))
    CREATE INDEX IX_Vouchers_Window ON dbo.Vouchers(Status, StartsAt, ExpiresAt);
-- v13
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Reviews_Product_Visible' AND object_id = OBJECT_ID('dbo.Reviews'))
    CREATE INDEX IX_Reviews_Product_Visible ON dbo.Reviews(ProductId, IsVisible, CreatedAt DESC) INCLUDE (Rating);
-- v15 (IX_MomoTrans_Wallet / IX_MomoTrans_Order được tạo ngay sau bảng ở mục 10h)
-- v16
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_HeroSlides_Order' AND object_id = OBJECT_ID('dbo.HeroSlides'))
    CREATE INDEX IX_HeroSlides_Order ON dbo.HeroSlides(IsActive, SortOrder);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_HeroTickers_Order' AND object_id = OBJECT_ID('dbo.HeroTickers'))
    CREATE INDEX IX_HeroTickers_Order ON dbo.HeroTickers(IsActive, SortOrder);
-- v17
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Lookbooks_Slug' AND object_id = OBJECT_ID('dbo.Lookbooks'))
    CREATE UNIQUE INDEX UX_Lookbooks_Slug ON dbo.Lookbooks(Slug) WHERE Slug IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Lookbooks_Public' AND object_id = OBJECT_ID('dbo.Lookbooks'))
    CREATE INDEX IX_Lookbooks_Public ON dbo.Lookbooks(Status, IsActive, SortOrder);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_LookbookHighlights_Lookbook' AND object_id = OBJECT_ID('dbo.LookbookHighlights'))
    CREATE INDEX IX_LookbookHighlights_Lookbook ON dbo.LookbookHighlights(LookbookId, SortOrder);
GO

/* =====================================================
   12. ACCOUNTS SEED
   - ADMIN: plain-text password by design (owner-only account).
     * No admin yet            -> create with password admin123
     * Admin still has the old placeholder -> set to admin123
     * Admin already has a real password / BCrypt hash -> left untouched
   - customer01: BCrypt hash of "customer123" (for testing login/cart/order)
   TÀI KHOẢN MẪU (đăng nhập / mật khẩu), mật khẩu lưu dạng BCrypt trừ admin:
     admin / admin123        bod / bod123
     warehouse / kho123      truongkho / truongkho123
   ===================================================== */
/* DB cũ: đổi kho.tong -> warehouse, kho.truong -> truongkho (giữ nguyên AccountId, lịch sử).
   Mật khẩu chỉ đổi khi vẫn còn là mật khẩu mẫu cũ. */
UPDATE dbo.Accounts SET Username = N'warehouse'
WHERE Username = N'kho.tong' AND NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE Username = N'warehouse');
UPDATE dbo.Accounts SET Username = N'truongkho'
WHERE Username = N'kho.truong' AND NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE Username = N'truongkho');
UPDATE dbo.Accounts SET Password = N'$2a$10$6Pe9SvJPsjJcELALLU97KOQ8iganfK1ArYkJrn3VDIHpTKFgyEj2u'
WHERE Username = N'bod' AND Password = N'$2a$10$sfPbIG7CU5NynIlf14lO9OKyssWd6uRfHIYxUSP65vXqcad0g6ju6';
UPDATE dbo.Accounts SET Password = N'$2a$10$rp9jX7tYxB3GvQ/n30HiteajqgNT.t7s7BjWRz5vy5FiqK/ScbOnS'
WHERE Username = N'warehouse' AND Password = N'$2a$10$id5SIobhZuxbDiyAZcwMTO9pW4u39CILKr1NckIEcX4.khb1Lk4/K';
UPDATE dbo.Accounts SET Password = N'$2a$10$Nj7XJSifzLzDh8O9.w8d7umrJjoj2n8T8gBvI.uXAnFiKec7AIh1i'
WHERE Username = N'truongkho' AND Password = N'$2a$10$id5SIobhZuxbDiyAZcwMTO9pW4u39CILKr1NckIEcX4.khb1Lk4/K';

UPDATE dbo.Accounts SET Password = N'$2a$10$Nj7XJSifzLzDh8O9.w8d7umrJjoj2n8T8gBvI.uXAnFiKec7AIh1i'
WHERE Username = N'truongkho' AND Password = N'$2a$10$ABZNYS3YkJv5iNY4BkHhO.j25yXbUvhMqJandYL5GCIV4fPGAYhxO';

IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE Role = 'ADMIN')
    INSERT INTO dbo.Accounts (Username, Password, Email, Role)
    VALUES (N'admin', N'admin123', N'admin@polysneaker.com', 'ADMIN');
ELSE
    UPDATE dbo.Accounts
    SET Password = N'admin123'
    WHERE Role = 'ADMIN' AND Password = N'REPLACE_WITH_BCRYPT_HASH';

IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE Username = N'customer01')
    INSERT INTO dbo.Accounts (Username, Password, Email, Role, FullName, Phone, Address)
    VALUES (N'customer01',
            N'$2a$10$mZJLuKZQ51vG5h5BkmtfGuAGJ6Na.Heu8tcKC8Ptb//IL7.5NTmTC',
            N'customer01@gmail.com', 'CUSTOMER',
            N'Khách Hàng Mẫu', '0900000001', N'Thành phố Hồ Chí Minh');

IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE Username = N'bod')
    INSERT INTO dbo.Accounts (Username, Password, Email, Role, FullName)
    VALUES (N'bod',
            N'$2a$10$6Pe9SvJPsjJcELALLU97KOQ8iganfK1ArYkJrn3VDIHpTKFgyEj2u',
            N'bod@polysneaker.net.vn', 'BOD', N'Ban Giám Đốc');

IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE Username = N'warehouse')
    INSERT INTO dbo.Accounts (Username, Password, Email, Role, FullName)
    VALUES (N'warehouse',
            N'$2a$10$rp9jX7tYxB3GvQ/n30HiteajqgNT.t7s7BjWRz5vy5FiqK/ScbOnS',
            N'kho@polysneaker.net.vn', 'WAREHOUSE', N'Quản lý kho');
GO

/* Forgot the admin password? Uncomment the line below, run it ONCE, then comment it again.
UPDATE dbo.Accounts SET Password = N'admin123' WHERE Username = N'admin';
*/
GO

/* =====================================================
   13. PROCEDURES
   ===================================================== */

-- Register (the Spring app registers through AccountService; this procedure
-- is kept for manual use / testing and expects an already-hashed password)
CREATE OR ALTER PROCEDURE dbo.sp_RegisterAccount
    @Username NVARCHAR(50),
    @Password NVARCHAR(255),
    @Email    NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.Accounts WHERE Username = @Username)
        THROW 50001, N'Username already exists', 1;

    IF EXISTS (SELECT 1 FROM dbo.Accounts WHERE Email = @Email)
        THROW 50002, N'Email is already in use', 1;

    INSERT INTO dbo.Accounts (Username, Password, Email, Role)
    VALUES (@Username, @Password, @Email, 'CUSTOMER');

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS AccountId;
END
GO

-- v13: Tính lại điểm trung bình + số đánh giá của 1 sản phẩm (chỉ đếm đánh giá đang hiện)
CREATE OR ALTER PROCEDURE dbo.sp_RefreshProductRating
    @ProductId INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Products
    SET AvgRating = ISNULL((SELECT CAST(ROUND(AVG(CAST(Rating AS DECIMAL(4,2))), 1) AS DECIMAL(2,1))
                            FROM dbo.Reviews
                            WHERE ProductId = @ProductId AND IsVisible = 1), 0),
        ReviewCount = (SELECT COUNT(*) FROM dbo.Reviews
                       WHERE ProductId = @ProductId AND IsVisible = 1)
    WHERE ProductId = @ProductId;
END
GO

-- v13: Đồng bộ 1 lần cho dữ liệu hiện có (chạy lại nhiều lần vẫn an toàn)
UPDATE p
SET AvgRating = ISNULL((SELECT CAST(ROUND(AVG(CAST(r.Rating AS DECIMAL(4,2))), 1) AS DECIMAL(2,1))
                        FROM dbo.Reviews r WHERE r.ProductId = p.ProductId AND r.IsVisible = 1), 0),
    ReviewCount = (SELECT COUNT(*) FROM dbo.Reviews r WHERE r.ProductId = p.ProductId AND r.IsVisible = 1)
FROM dbo.Products p;
GO

/* =====================================================
   14. VIEWS
   ===================================================== */

-- Everything the product card needs, in one query (v12: chỉ còn SalePrice)
CREATE OR ALTER VIEW dbo.vw_ProductCards
AS
SELECT
    p.ProductId,
    p.ProductName,
    p.MainImageUrl,
    c.CategoryName,
    p.AvgRating,
    p.ReviewCount,
    p.SalePrice,
    p.Audience
FROM dbo.Products AS p
JOIN dbo.Categories AS c ON c.CategoryId = p.CategoryId
WHERE p.IsActive = 1 AND c.IsActive = 1;
GO

-- Best sellers = total SoldQuantity across all sizes
CREATE OR ALTER VIEW dbo.vw_BestSellingProducts
AS
SELECT
    p.ProductId,
    p.ProductName,
    p.MainImageUrl,
    ISNULL(SUM(pd.SoldQuantity), 0) AS TotalSold
FROM dbo.Products AS p
LEFT JOIN dbo.ProductDetails AS pd ON pd.ProductId = p.ProductId
WHERE p.IsActive = 1
GROUP BY p.ProductId, p.ProductName, p.MainImageUrl;
GO

-- Lookbook page: each photo with its tagged product (if any) (v12: chỉ còn SalePrice)
-- Lưu ý v17: view này chỉ lọc IsActive. Trang khách nên dùng vw_LookbookPublic (hoặc điều kiện công khai ở đầu file).
CREATE OR ALTER VIEW dbo.vw_LookbookDetail
AS
SELECT
    l.LookbookId,
    l.Title,
    l.Description,
    l.CoverImageUrl,
    l.SortOrder       AS LookbookSortOrder,
    li.LookbookItemId,
    li.ImageUrl,
    li.Caption,
    li.SortOrder      AS ItemSortOrder,
    p.ProductId,
    p.ProductName,
    p.SalePrice
FROM dbo.Lookbooks AS l
LEFT JOIN dbo.LookbookItems AS li ON li.LookbookId = l.LookbookId
LEFT JOIN dbo.Products      AS p  ON p.ProductId   = li.ProductId AND p.IsActive = 1
WHERE l.IsActive = 1;
GO

-- Lookbook detail page: products that belong to a collection.
-- = products admin picked for the collection (LookbookProducts)
--   + products tagged on photos of the collection (LookbookItems), no duplicates.
-- Only active products. Order by SortOrder (picked products first, then photo-tagged ones).
-- v12: chỉ còn SalePrice
CREATE OR ALTER VIEW dbo.vw_LookbookProducts
AS
SELECT
    x.LookbookId,
    p.ProductId,
    p.ProductName,
    p.MainImageUrl,
    p.SalePrice,
    p.Audience,
    p.AvgRating,
    p.ReviewCount,
    MIN(x.SortOrder) AS SortOrder
FROM (
    SELECT LookbookId, ProductId, SortOrder        FROM dbo.LookbookProducts
    UNION ALL
    SELECT LookbookId, ProductId, 1000 + SortOrder FROM dbo.LookbookItems WHERE ProductId IS NOT NULL
) AS x
JOIN dbo.Products AS p ON p.ProductId = x.ProductId AND p.IsActive = 1
GROUP BY x.LookbookId, p.ProductId, p.ProductName, p.MainImageUrl,
         p.SalePrice, p.Audience, p.AvgRating, p.ReviewCount;
GO

-- v17: bộ sưu tập đang được phép công khai cho khách
-- (đã xuất bản, bật, và nằm trong khoảng thời gian hiển thị).
CREATE OR ALTER VIEW dbo.vw_LookbookPublic
AS
SELECT
    l.LookbookId,
    l.Title,
    l.Slug,
    l.Description,
    l.ShortDescription,
    l.Introduction,
    l.Story,
    l.CoverImageUrl,
    l.BannerImageUrl,
    l.VideoUrl,
    l.ReleaseLabel,
    l.IsFeatured,
    l.SortOrder,
    l.SeoTitle,
    l.SeoDescription,
    l.OgImageUrl,
    l.CreatedAt,
    (SELECT COUNT(*) FROM dbo.LookbookItems AS li WHERE li.LookbookId = l.LookbookId) AS PhotoCount
FROM dbo.Lookbooks AS l
WHERE l.IsActive = 1
  AND l.Status = 'PUBLISHED'
  AND (l.PublishAt   IS NULL OR l.PublishAt   <= GETDATE())
  AND (l.UnpublishAt IS NULL OR l.UnpublishAt >  GETDATE());
GO

-- Cart page: items with live price, stock and line total
CREATE OR ALTER VIEW dbo.vw_CartDetail
AS
SELECT
    ci.CartItemId,
    ci.AccountId,
    ci.ProductDetailId,
    p.ProductId,
    p.ProductName,
    p.MainImageUrl,
    pd.Size,
    pd.StockQuantity,
    p.SalePrice,
    ci.Quantity,
    p.SalePrice * ci.Quantity AS LineTotal
FROM dbo.CartItems AS ci
JOIN dbo.ProductDetails AS pd ON pd.ProductDetailId = ci.ProductDetailId
JOIN dbo.Products       AS p  ON p.ProductId        = pd.ProductId;
GO

-- Order history + admin order list: one row per order with item count (v9: thêm trạng thái thanh toán)
CREATE OR ALTER VIEW dbo.vw_OrderSummary
AS
SELECT
    o.OrderId,
    o.AccountId,
    a.Username,
    o.ReceiverName,
    o.Phone,
    o.Address,
    o.Note,
    o.PaymentMethod,
    o.PaymentStatus,
    o.PaidAt,
    o.PaidBy,
    o.Status,
    o.DiscountAmount,
    o.CouponCode,
    o.VoucherCode,
    o.TotalAmount,
    o.CreatedAt,
    o.UpdatedAt,
    ISNULL(SUM(od.Quantity), 0) AS TotalItems
FROM dbo.Orders AS o
JOIN dbo.Accounts AS a ON a.AccountId = o.AccountId
LEFT JOIN dbo.OrderDetails AS od ON od.OrderId = o.OrderId
GROUP BY o.OrderId, o.AccountId, a.Username, o.ReceiverName, o.Phone, o.Address, o.Note,
         o.PaymentMethod, o.PaymentStatus, o.PaidAt, o.PaidBy, o.Status,
         o.DiscountAmount, o.CouponCode, o.VoucherCode, o.TotalAmount, o.CreatedAt, o.UpdatedAt;
GO

/* ---------- v7: views cho kho ---------- */

-- Trang tồn kho: mỗi size một dòng, kèm tên sản phẩm
CREATE OR ALTER VIEW dbo.vw_StockOverview
AS
SELECT
    pd.ProductDetailId,
    p.ProductId,
    p.ProductName,
    p.MainImageUrl,
    c.CategoryName,
    pd.Size,
    pd.StockQuantity,
    pd.SoldQuantity,
    pd.IsActive
FROM dbo.ProductDetails AS pd
JOIN dbo.Products   AS p ON p.ProductId  = pd.ProductId
JOIN dbo.Categories AS c ON c.CategoryId = p.CategoryId;
GO

-- Lịch sử biến động tồn kho, có tên người thao tác
CREATE OR ALTER VIEW dbo.vw_StockMovementDetail
AS
SELECT
    m.MovementId,
    m.ProductDetailId,
    p.ProductName,
    pd.Size,
    m.MovementType,
    m.Quantity,
    m.StockBefore,
    m.StockAfter,
    m.RefType,
    m.RefId,
    m.Note,
    m.CreatedBy,
    a.Username AS CreatedByName,
    m.CreatedAt
FROM dbo.StockMovements AS m
JOIN dbo.ProductDetails AS pd ON pd.ProductDetailId = m.ProductDetailId
JOIN dbo.Products       AS p  ON p.ProductId        = pd.ProductId
LEFT JOIN dbo.Accounts  AS a  ON a.AccountId        = m.CreatedBy;
GO

-- Danh sách phiếu nhập: tổng số lượng và tổng tiền
CREATE OR ALTER VIEW dbo.vw_StockReceiptSummary
AS
SELECT
    r.ReceiptId,
    r.ReceiptCode,
    r.SupplierId,
    s.SupplierName,
    r.CreatedBy,
    a.Username AS CreatedByName,
    r.Status,
    r.Note,
    r.CreatedAt,
    r.CompletedAt,
    ISNULL(SUM(d.Quantity), 0)              AS TotalQuantity,
    ISNULL(SUM(d.Quantity * d.UnitCost), 0) AS TotalCost
FROM dbo.StockReceipts AS r
JOIN dbo.Accounts AS a ON a.AccountId = r.CreatedBy
LEFT JOIN dbo.Suppliers AS s ON s.SupplierId = r.SupplierId
LEFT JOIN dbo.StockReceiptDetails AS d ON d.ReceiptId = r.ReceiptId
GROUP BY r.ReceiptId, r.ReceiptCode, r.SupplierId, s.SupplierName, r.CreatedBy,
         a.Username, r.Status, r.Note, r.CreatedAt, r.CompletedAt;
GO

/* ---------- v8 / v11: views cho voucher / coupon ---------- */

-- Danh sách coupon cho admin: trạng thái hiệu lực + số lượt còn lại
-- EffectiveStatus: DISABLED (tắt tay) / UPCOMING (chưa tới giờ) / EXPIRED (hết hạn)
--                  USED_UP (hết lượt) / ACTIVE (đang dùng được)
CREATE OR ALTER VIEW dbo.vw_CouponSummary
AS
SELECT
    c.CouponId,
    c.Code,
    c.Title,
    c.Description,
    c.DiscountType,
    c.DiscountValue,
    c.MaxDiscount,
    c.MinOrderAmount,
    c.UsageLimit,
    c.UsedCount,
    CASE WHEN c.UsageLimit IS NULL THEN NULL ELSE c.UsageLimit - c.UsedCount END AS RemainingUses,
    c.PerAccountLimit,
    c.StartsAt,
    c.ExpiresAt,
    c.IsActive,
    CASE
        WHEN c.IsActive = 0                                              THEN 'DISABLED'
        WHEN GETDATE() < c.StartsAt                                      THEN 'UPCOMING'
        WHEN c.ExpiresAt IS NOT NULL AND GETDATE() > c.ExpiresAt         THEN 'EXPIRED'
        WHEN c.UsageLimit IS NOT NULL AND c.UsedCount >= c.UsageLimit    THEN 'USED_UP'
        ELSE 'ACTIVE'
    END AS EffectiveStatus,
    c.CreatedBy,
    a.Username AS CreatedByName,
    c.CreatedAt,
    c.UpdatedAt
FROM dbo.Coupons AS c
LEFT JOIN dbo.Accounts AS a ON a.AccountId = c.CreatedBy;
GO

-- Voucher kèm thông tin chủ sở hữu (v11: LEFT JOIN vì voucher dùng chung không có chủ).
-- Scope: ALL (tất cả tài khoản) / ONE (riêng 1 tài khoản)
-- UsedCount: số tài khoản đã dùng (voucher dùng chung)
-- EffectiveStatus: UNUSED / USED / REVOKED / EXPIRED (UNUSED nhưng quá hạn)
CREATE OR ALTER VIEW dbo.vw_VoucherDetail
AS
SELECT
    v.VoucherId,
    v.Code,
    v.AccountId,
    CASE WHEN v.AccountId IS NULL THEN 'ALL' ELSE 'ONE' END AS Scope,
    o.Username AS OwnerUsername,
    o.FullName AS OwnerFullName,
    v.Title,
    v.Reason,
    v.DiscountType,
    v.DiscountValue,
    v.MaxDiscount,
    v.MinOrderAmount,
    v.StartsAt,
    v.ExpiresAt,
    v.Status,
    CASE WHEN v.Status = 'UNUSED' AND GETDATE() > v.ExpiresAt THEN 'EXPIRED' ELSE v.Status END AS EffectiveStatus,
    v.UsedOrderId,
    v.UsedAt,
    (SELECT COUNT(*) FROM dbo.VoucherUsages AS u WHERE u.VoucherId = v.VoucherId) AS UsedCount,
    v.IssuedBy,
    i.Username AS IssuedByName,
    v.CreatedAt
FROM dbo.Vouchers AS v
LEFT JOIN dbo.Accounts AS o ON o.AccountId = v.AccountId
LEFT JOIN dbo.Accounts AS i ON i.AccountId = v.IssuedBy;
GO

/* ---------- v13: view cho trang quản lý đánh giá ---------- */

-- Trang admin: mỗi đánh giá kèm tên sản phẩm + tài khoản
CREATE OR ALTER VIEW dbo.vw_ReviewAdmin
AS
SELECT
    r.ReviewId,
    r.ProductId,
    p.ProductName,
    p.MainImageUrl,
    r.AccountId,
    a.Username,
    r.Rating,
    r.Comment,
    r.IsVisible,
    r.AdminReply,
    r.RepliedAt,
    r.CreatedAt,
    r.UpdatedAt
FROM dbo.Reviews AS r
JOIN dbo.Products AS p ON p.ProductId = r.ProductId
JOIN dbo.Accounts AS a ON a.AccountId = r.AccountId;
GO

/* =====================================================
   15. CATALOG SEED
   Categories và Products để TRỐNG: admin tự thêm trong trang quản trị.
   (Lookbooks mẫu vẫn giữ, nhưng chưa có sản phẩm nào gắn vào.)
   v17: 2 bộ mẫu được tạo ở trạng thái PUBLISHED (kèm slug) để trang khách vẫn hiện như trước.
   ===================================================== */
IF NOT EXISTS (SELECT 1 FROM dbo.Lookbooks WHERE Title = N'Amber Street')
    INSERT INTO dbo.Lookbooks (Title, Slug, Description, CoverImageUrl, SortOrder, Status)
    VALUES (N'Amber Street', 'amber-street', N'Phối đồ đường phố với tông cam hổ phách.', N'lookbook-amber-cover.jpg', 1, 'PUBLISHED');

IF NOT EXISTS (SELECT 1 FROM dbo.Lookbooks WHERE Title = N'Daily Run')
    INSERT INTO dbo.Lookbooks (Title, Slug, Description, CoverImageUrl, SortOrder, Status)
    VALUES (N'Daily Run', 'daily-run', N'Nhẹ, êm và gọn cho những buổi chạy mỗi ngày.', N'lookbook-run-cover.jpg', 2, 'PUBLISHED');
GO

/* Ví dụ gắn sản phẩm vào bộ sưu tập (sau khi admin đã thêm sản phẩm; đổi Id cho đúng):
INSERT INTO dbo.LookbookProducts (LookbookId, ProductId, SortOrder)
SELECT l.LookbookId, p.ProductId, 1
FROM dbo.Lookbooks AS l, dbo.Products AS p
WHERE l.Title = N'Amber Street' AND p.ProductId = 1
  AND NOT EXISTS (SELECT 1 FROM dbo.LookbookProducts lp WHERE lp.LookbookId = l.LookbookId AND lp.ProductId = p.ProductId);
*/
GO

/* =====================================================
   16. SITE PAGES SEED (idempotent)
   5 sample pages matching the footer links. Admin edits the real content
   in Admin > Trang Nội Dung. A page whose content still starts with
   "Nội dung mẫu" is shown as "Chưa nhập nội dung" in the admin list.
   ===================================================== */
INSERT INTO dbo.SitePages (Slug, Title, Content, FooterGroup, SortOrder)
SELECT v.Slug, v.Title, v.Content, v.FooterGroup, v.SortOrder
FROM (VALUES
(N'warranty', N'Quy trình Bảo Hành tại cửa hàng', N'Nội dung mẫu: quản trị viên vào Admin > Trang Nội Dung để chỉnh sửa cho đúng với cửa hàng.

## Điều kiện bảo hành
- Sản phẩm mua tại PolySneaker, còn thông tin đơn hàng hoặc hóa đơn.
- Lỗi do nhà sản xuất như bong keo, đứt chỉ, hở đế trong thời gian bảo hành.

## Quy trình
- Bước 1: Mang sản phẩm đến cửa hàng hoặc gọi hotline 1900 3256.
- Bước 2: Nhân viên kiểm tra tình trạng sản phẩm.
- Bước 3: Cửa hàng xử lý và hẹn ngày nhận lại sản phẩm.', 'SERVICE', 1),

(N'terms', N'Điều khoản và điều kiện', N'Nội dung mẫu: quản trị viên vào Admin > Trang Nội Dung để chỉnh sửa cho đúng với cửa hàng.

## Quy định chung
Khi mua hàng tại PolySneaker, khách hàng đồng ý với các điều khoản dưới đây.

## Đơn hàng
- Đơn hàng chỉ được xác nhận khi cửa hàng còn đủ sản phẩm và size khách chọn.
- Cửa hàng có thể liên hệ khách để xác nhận thông tin trước khi giao.

## Giá và thanh toán
- Giá hiển thị trên website đã bao gồm VAT.
- Khách có thể thanh toán khi nhận hàng (COD) hoặc chuyển khoản.', 'POLICY', 1),

(N'privacy', N'Chính sách bảo mật', N'Nội dung mẫu: quản trị viên vào Admin > Trang Nội Dung để chỉnh sửa cho đúng với cửa hàng.

## Thông tin chúng tôi thu thập
- Họ tên, số điện thoại, địa chỉ giao hàng, email khi khách đăng ký hoặc đặt hàng.

## Mục đích sử dụng
- Xử lý đơn hàng, giao hàng và chăm sóc khách hàng.

## Cam kết
PolySneaker không bán hoặc chia sẻ thông tin cá nhân của khách cho bên thứ ba ngoài mục đích giao hàng.', 'POLICY', 2),

(N'refund-policy', N'Hoàn tiền và đổi trả', N'Nội dung mẫu: quản trị viên vào Admin > Trang Nội Dung để chỉnh sửa cho đúng với cửa hàng.

## Thời gian đổi trả
- Hỗ trợ đổi size, đổi sản phẩm trong 30 ngày kể từ ngày nhận hàng.

## Điều kiện
- Sản phẩm còn nguyên tem, hộp, chưa qua sử dụng.
- Có thông tin đơn hàng hoặc hóa đơn mua hàng.

## Hoàn tiền
Cửa hàng hoàn tiền cho khách khi sản phẩm lỗi hoặc không còn hàng để đổi.', 'POLICY', 3),

(N'shipping-policy', N'Vận chuyển và giao hàng', N'Nội dung mẫu: quản trị viên vào Admin > Trang Nội Dung để chỉnh sửa cho đúng với cửa hàng.

## Thời gian giao hàng
- Giao nhanh trong 2 giờ với một số khu vực nội thành, nhân viên sẽ báo khi xác nhận đơn.
- Các khu vực khác: thời gian giao do cửa hàng thông báo khi xác nhận đơn.

## Đóng gói
- Sản phẩm được đóng hộp 2 lớp chống va đập.

## Phí vận chuyển
Phí giao hàng được báo cho khách trước khi xác nhận đơn.', 'POLICY', 4)
) AS v(Slug, Title, Content, FooterGroup, SortOrder)
WHERE NOT EXISTS (SELECT 1 FROM dbo.SitePages sp WHERE sp.Slug = v.Slug);
GO

-- Pages created by the previous version still mention the old menu name: fix the sample text only
UPDATE dbo.SitePages
SET Content = REPLACE(Content, N'Admin > Chính Sách', N'Admin > Trang Nội Dung')
WHERE Content LIKE N'Nội dung mẫu:%';
GO

/* =====================================================
   17. HERO BANNER SEED (v16, idempotent)
   Chỉ thêm khi bảng còn trống. Nội dung giống y hệt slideshow đang chạy
   nên trang chủ không bị đổi giao diện. Sau đó admin tự sửa trong trang quản trị.
   ===================================================== */
IF NOT EXISTS (SELECT 1 FROM dbo.HeroSlides)
INSERT INTO dbo.HeroSlides
    (TabLabel, Tag, Title1, Title2, Subtitle, Btn1Text, Btn1Url, Btn2Text, Btn2Url,
     ImageUrl, BigWord, BadgeText, ColorDark, ColorLight, ColorAccent, ImageRotate, ImageFlip, SortOrder)
VALUES
(N'Bộ sưu tập mới', N'Bộ sưu tập mới về', N'Nâng niu', N'từng bước chân.',
 N'Sneaker phong cách Nhật – Hàn: thoáng khí, êm ái và đủ gọn gàng để đi từ sáng đến tối.',
 N'Khám phá bộ sưu tập', N'/shop', N'Xem LookBook', N'/lookbooks',
 N'shoe-right.png', N'KICKS', N'Giảm 200.000đ cho thành viên mới', '#140A03', '#40200A', '#F7941D', -7, 0, 1),
(N'Chính hãng', N'Chính hãng, có ủy quyền', N'Mua yên tâm,', N'đi vừa chân.',
 N'100% ủy quyền, đổi trả trong 30 ngày và giao nhanh trong 2 giờ. Chưa vừa thì đổi size tận nhà.',
 N'Chọn giày người lớn', N'/shop?audience=ADULT', NULL, NULL,
 N'shoe-right.png', N'REAL', N'Đổi trả trong 30 ngày, đổi size tận nhà', '#04121C', '#0B3A5E', '#3FC1FF', 6, 1, 2),
(N'Giày trẻ em', N'Dành cho bé', N'Bé chạy thoải mái,', N'chân không đau.',
 N'Mũi giày rộng vừa đủ, đế mềm và nhẹ. Bé lớn nhanh quá thì cứ đổi size tận nhà trong 30 ngày.',
 N'Xem giày trẻ em', N'/shop?audience=KIDS', NULL, NULL,
 N'shoe-right.png', N'MINI', N'Mũi rộng, đế mềm cho bé chạy nhảy', '#1C0806', '#5A160C', '#FF6A3D', -14, 0, 3);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.HeroTickers)
INSERT INTO dbo.HeroTickers (Content, SortOrder)
VALUES (N'100% chính hãng', 1), (N'Đổi trả 30 ngày', 2), (N'Giao nhanh 2 giờ', 3), (N'Mã POLYKICKS200 giảm 200.000đ', 4);
GO

/* =====================================================================
   v19: BÁN HÀNG TẠI CỬA HÀNG (POS)
   Đơn cũ mặc định là ONLINE. khach.le là tài khoản khóa, đại diện khách vãng lai.
   ===================================================================== */
/* 1. Đơn hàng: kênh bán, chi nhánh, nhân viên bán, tiền khách đưa */
IF COL_LENGTH('dbo.Orders', 'SaleChannel') IS NULL
    ALTER TABLE dbo.Orders ADD SaleChannel VARCHAR(10) NOT NULL
        CONSTRAINT DF_Orders_SaleChannel DEFAULT 'ONLINE';
IF COL_LENGTH('dbo.Orders', 'BranchId')     IS NULL ALTER TABLE dbo.Orders ADD BranchId     INT NULL;
IF COL_LENGTH('dbo.Orders', 'SalesId')      IS NULL ALTER TABLE dbo.Orders ADD SalesId      INT NULL;
IF COL_LENGTH('dbo.Orders', 'CashReceived') IS NULL ALTER TABLE dbo.Orders ADD CashReceived DECIMAL(18,0) NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_Orders_Branch')
    ALTER TABLE dbo.Orders ADD CONSTRAINT FK_Orders_Branch
        FOREIGN KEY (BranchId) REFERENCES dbo.Branches(BranchId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_Orders_Sales')
    ALTER TABLE dbo.Orders ADD CONSTRAINT FK_Orders_Sales
        FOREIGN KEY (SalesId) REFERENCES dbo.Accounts(AccountId);
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Orders_SaleChannel')
    ALTER TABLE dbo.Orders ADD CONSTRAINT CK_Orders_SaleChannel
        CHECK (SaleChannel IN ('ONLINE', 'STORE'));
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Orders_StoreInfo')
    ALTER TABLE dbo.Orders ADD CONSTRAINT CK_Orders_StoreInfo
        CHECK (SaleChannel = 'ONLINE' OR (BranchId IS NOT NULL AND SalesId IS NOT NULL));
GO

/* 2. Thêm phương thức CASH (tiền mặt) */
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE name = 'CK_Orders_Payment' AND parent_object_id = OBJECT_ID('dbo.Orders')
             AND definition NOT LIKE '%CASH%')
    ALTER TABLE dbo.Orders DROP CONSTRAINT CK_Orders_Payment;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_Orders_Payment' AND parent_object_id = OBJECT_ID('dbo.Orders'))
    ALTER TABLE dbo.Orders ADD CONSTRAINT CK_Orders_Payment
        CHECK (PaymentMethod IN ('COD', 'BANK', 'MOMO', 'CASH'));
GO

/* 3. Tài khoản đại diện cho khách vãng lai (bị khóa, không đăng nhập được).
      Tên + SĐT thật của khách lưu ở Orders.ReceiverName / Phone. */
IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE Username = N'khach.le')
    INSERT INTO dbo.Accounts (Username, Password, Email, Role, FullName, IsActive)
    VALUES (N'khach.le', N'!NOLOGIN', N'khachle@polysneaker.local', 'CUSTOMER', N'Khách lẻ', 0);
GO

/* 4. Cần ít nhất 1 chi nhánh để tạo tài khoản SALES */
IF NOT EXISTS (SELECT 1 FROM dbo.Branches)
    INSERT INTO dbo.Branches (BranchName) VALUES (N'Cửa hàng chính');
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_Orders_Channel' AND object_id = OBJECT_ID('dbo.Orders'))
    CREATE INDEX IX_Orders_Channel ON dbo.Orders(SaleChannel, BranchId, CreatedAt DESC);
GO

GO

/* =====================================================================
   v20: KHO THEO CHI NHÁNH + CHUYỂN KHO
   ===================================================================== */
IF OBJECT_ID('dbo.BranchStocks', 'U') IS NULL
CREATE TABLE dbo.BranchStocks (
    BranchStockId   INT IDENTITY(1,1) PRIMARY KEY,
    BranchId        INT NOT NULL,
    ProductDetailId INT NOT NULL,
    Quantity        INT NOT NULL DEFAULT 0,

    CONSTRAINT FK_BranchStocks_Branch FOREIGN KEY (BranchId)        REFERENCES dbo.Branches(BranchId),
    CONSTRAINT FK_BranchStocks_Detail FOREIGN KEY (ProductDetailId) REFERENCES dbo.ProductDetails(ProductDetailId),
    CONSTRAINT UQ_BranchStocks        UNIQUE (BranchId, ProductDetailId),
    CONSTRAINT CK_BranchStocks_Qty    CHECK (Quantity >= 0)
);
GO

IF OBJECT_ID('dbo.StockTransfers', 'U') IS NULL
CREATE TABLE dbo.StockTransfers (
    TransferId INT IDENTITY(1,1) PRIMARY KEY,
    BranchId   INT           NOT NULL,          -- chi nhánh nhận
    Status     VARCHAR(10)   NOT NULL DEFAULT 'DRAFT',
    Note       NVARCHAR(500) NULL,
    CreatedBy  INT           NOT NULL,
    CreatedAt  DATETIME      NOT NULL DEFAULT GETDATE(),
    ShippedBy  INT           NULL,
    ShippedAt  DATETIME      NULL,
    ReceivedBy INT           NULL,
    ReceivedAt DATETIME      NULL,

    CONSTRAINT FK_Transfers_Branch   FOREIGN KEY (BranchId)   REFERENCES dbo.Branches(BranchId),
    CONSTRAINT FK_Transfers_Creator  FOREIGN KEY (CreatedBy)  REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT FK_Transfers_Shipper  FOREIGN KEY (ShippedBy)  REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT FK_Transfers_Receiver FOREIGN KEY (ReceivedBy) REFERENCES dbo.Accounts(AccountId),
    CONSTRAINT CK_Transfers_Status   CHECK (Status IN ('DRAFT', 'IN_TRANSIT', 'RECEIVED', 'CANCELLED'))
);
GO

/* Đã lỡ chạy bản v20 cũ (SHIPPING) thì đổi sang IN_TRANSIT */
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE name = 'CK_Transfers_Status' AND definition LIKE '%SHIPPING%')
BEGIN
    ALTER TABLE dbo.StockTransfers DROP CONSTRAINT CK_Transfers_Status;
    UPDATE dbo.StockTransfers SET Status = 'IN_TRANSIT' WHERE Status = 'SHIPPING';
    ALTER TABLE dbo.StockTransfers ADD CONSTRAINT CK_Transfers_Status
        CHECK (Status IN ('DRAFT', 'IN_TRANSIT', 'RECEIVED', 'CANCELLED'));
END
GO

IF OBJECT_ID('dbo.StockTransferDetails', 'U') IS NULL
CREATE TABLE dbo.StockTransferDetails (
    TransferDetailId INT IDENTITY(1,1) PRIMARY KEY,
    TransferId       INT NOT NULL,
    ProductDetailId  INT NOT NULL,
    Quantity         INT NOT NULL,

    CONSTRAINT FK_STD_Transfer FOREIGN KEY (TransferId)      REFERENCES dbo.StockTransfers(TransferId) ON DELETE CASCADE,
    CONSTRAINT FK_STD_Detail   FOREIGN KEY (ProductDetailId) REFERENCES dbo.ProductDetails(ProductDetailId),
    CONSTRAINT UQ_STD          UNIQUE (TransferId, ProductDetailId),
    CONSTRAINT CK_STD_Qty      CHECK (Quantity > 0)
);
GO

/* Sổ kho: BranchId NULL = kho tổng */
IF COL_LENGTH('dbo.StockMovements', 'BranchId') IS NULL
    ALTER TABLE dbo.StockMovements ADD BranchId INT NULL
        CONSTRAINT FK_SM_Branch FOREIGN KEY REFERENCES dbo.Branches(BranchId);
GO
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE name = 'CK_SM_Type' AND parent_object_id = OBJECT_ID('dbo.StockMovements')
             AND definition NOT LIKE '%TRANSFER%')
    ALTER TABLE dbo.StockMovements DROP CONSTRAINT CK_SM_Type;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_SM_Type' AND parent_object_id = OBJECT_ID('dbo.StockMovements'))
    ALTER TABLE dbo.StockMovements ADD CONSTRAINT CK_SM_Type
        CHECK (MovementType IN ('IN', 'OUT_SALE', 'CANCEL_RETURN', 'ADJUST', 'TRANSFER_OUT', 'TRANSFER_IN'));
GO

/* Kho xuất hàng: trừ kho tổng */
CREATE OR ALTER PROCEDURE dbo.sp_ShipTransfer @TransferId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRAN;

    UPDATE dbo.StockTransfers SET Status = 'IN_TRANSIT', ShippedBy = @StaffId, ShippedAt = GETDATE()
    WHERE TransferId = @TransferId AND Status = 'DRAFT';
    IF @@ROWCOUNT = 0 THROW 50010, N'Phiếu không ở trạng thái DRAFT', 1;

    DECLARE @lines INT = (SELECT COUNT(*) FROM dbo.StockTransferDetails WHERE TransferId = @TransferId);
    IF @lines = 0 THROW 50011, N'Phiếu chưa có sản phẩm', 1;

    DECLARE @log TABLE (ProductDetailId INT, Qty INT, Before INT, After INT);
    UPDATE pd SET StockQuantity = pd.StockQuantity - d.Quantity
    OUTPUT inserted.ProductDetailId, d.Quantity, deleted.StockQuantity, inserted.StockQuantity INTO @log
    FROM dbo.ProductDetails pd
    JOIN dbo.StockTransferDetails d ON d.ProductDetailId = pd.ProductDetailId
    WHERE d.TransferId = @TransferId AND pd.StockQuantity >= d.Quantity;
    IF @@ROWCOUNT <> @lines THROW 50012, N'Kho tổng không đủ hàng', 1;

    INSERT INTO dbo.StockMovements (ProductDetailId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, CreatedBy)
    SELECT ProductDetailId, 'TRANSFER_OUT', -Qty, Before, After, 'TRANSFER', @TransferId, @StaffId FROM @log;

    COMMIT;
END
GO

/* Chi nhánh nhận hàng: cộng tồn chi nhánh */
CREATE OR ALTER PROCEDURE dbo.sp_ReceiveTransfer @TransferId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRAN;

    UPDATE dbo.StockTransfers SET Status = 'RECEIVED', ReceivedBy = @StaffId, ReceivedAt = GETDATE()
    WHERE TransferId = @TransferId AND Status = 'IN_TRANSIT';
    IF @@ROWCOUNT = 0 THROW 50013, N'Phiếu không ở trạng thái IN_TRANSIT', 1;

    DECLARE @branch INT = (SELECT BranchId FROM dbo.StockTransfers WHERE TransferId = @TransferId);

    INSERT INTO dbo.BranchStocks (BranchId, ProductDetailId, Quantity)
    SELECT @branch, d.ProductDetailId, 0
    FROM dbo.StockTransferDetails d
    WHERE d.TransferId = @TransferId
      AND NOT EXISTS (SELECT 1 FROM dbo.BranchStocks b WITH (UPDLOCK, HOLDLOCK)
                      WHERE b.BranchId = @branch AND b.ProductDetailId = d.ProductDetailId);

    DECLARE @log TABLE (ProductDetailId INT, Qty INT, Before INT, After INT);
    UPDATE b SET Quantity = b.Quantity + d.Quantity
    OUTPUT inserted.ProductDetailId, d.Quantity, deleted.Quantity, inserted.Quantity INTO @log
    FROM dbo.BranchStocks b
    JOIN dbo.StockTransferDetails d ON d.ProductDetailId = b.ProductDetailId
    WHERE d.TransferId = @TransferId AND b.BranchId = @branch;

    INSERT INTO dbo.StockMovements (ProductDetailId, BranchId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, CreatedBy)
    SELECT ProductDetailId, @branch, 'TRANSFER_IN', Qty, Before, After, 'TRANSFER', @TransferId, @StaffId FROM @log;

    COMMIT;
END
GO

/* Bán tại quầy: trừ tồn chi nhánh (gọi cho từng dòng hàng, trong transaction tạo đơn) */
CREATE OR ALTER PROCEDURE dbo.sp_StoreSell
    @BranchId INT, @ProductDetailId INT, @Quantity INT, @OrderId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Quantity <= 0 THROW 50014, N'Số lượng phải lớn hơn 0', 1;
    BEGIN TRAN;

    DECLARE @log TABLE (Before INT, After INT);
    UPDATE dbo.BranchStocks SET Quantity = Quantity - @Quantity
    OUTPUT deleted.Quantity, inserted.Quantity INTO @log
    WHERE BranchId = @BranchId AND ProductDetailId = @ProductDetailId AND Quantity >= @Quantity;
    IF @@ROWCOUNT = 0 THROW 50015, N'Chi nhánh không đủ hàng', 1;

    UPDATE dbo.ProductDetails SET SoldQuantity = SoldQuantity + @Quantity
    WHERE ProductDetailId = @ProductDetailId;

    INSERT INTO dbo.StockMovements (ProductDetailId, BranchId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, CreatedBy)
    SELECT @ProductDetailId, @BranchId, 'OUT_SALE', -@Quantity, Before, After, 'ORDER', @OrderId, @StaffId FROM @log;

    COMMIT;
END
GO

/* Lịch sử kho: thêm chi nhánh */
CREATE OR ALTER VIEW dbo.vw_StockMovementDetail
AS
SELECT m.MovementId, m.ProductDetailId, p.ProductName, pd.Size, m.MovementType, m.Quantity,
       m.StockBefore, m.StockAfter, m.RefType, m.RefId, m.Note, m.CreatedBy,
       a.Username AS CreatedByName, m.CreatedAt,
       m.BranchId, ISNULL(b.BranchName, N'Kho tổng') AS BranchName
FROM dbo.StockMovements m
JOIN dbo.ProductDetails pd ON pd.ProductDetailId = m.ProductDetailId
JOIN dbo.Products p        ON p.ProductId = pd.ProductId
LEFT JOIN dbo.Accounts a   ON a.AccountId = m.CreatedBy
LEFT JOIN dbo.Branches b   ON b.BranchId = m.BranchId;
GO

/* =====================================================================
   v21: NHẬP HÀNG THEO ĐỢT / SẢN XUẤT TẠI SHOP + GIÁ VỐN
   ===================================================================== */
IF COL_LENGTH('dbo.StockReceipts', 'ReceiptType') IS NULL
    ALTER TABLE dbo.StockReceipts ADD ReceiptType VARCHAR(12) NOT NULL
        CONSTRAINT DF_Receipts_Type DEFAULT 'PURCHASE'
        CONSTRAINT CK_Receipts_Type CHECK (ReceiptType IN ('PURCHASE', 'PRODUCTION'));
IF COL_LENGTH('dbo.StockReceipts', 'BranchId') IS NULL    -- NULL = nhập vào kho tổng
    ALTER TABLE dbo.StockReceipts ADD BranchId INT NULL
        CONSTRAINT FK_Receipts_Branch FOREIGN KEY REFERENCES dbo.Branches(BranchId);
IF COL_LENGTH('dbo.ProductDetails', 'AvgCost') IS NULL
    ALTER TABLE dbo.ProductDetails ADD AvgCost DECIMAL(18,0) NULL;
IF COL_LENGTH('dbo.OrderDetails', 'CostPrice') IS NULL
    ALTER TABLE dbo.OrderDetails ADD CostPrice DECIMAL(18,0) NULL;
GO

/* Hoàn tất phiếu: tính giá vốn, cộng tồn, ghi sổ kho */
CREATE OR ALTER PROCEDURE dbo.sp_CompleteReceipt @ReceiptId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRAN;

    UPDATE dbo.StockReceipts SET Status = 'COMPLETED', CompletedAt = GETDATE()
    WHERE ReceiptId = @ReceiptId AND Status = 'DRAFT';
    IF @@ROWCOUNT = 0 THROW 50020, N'Phiếu không ở trạng thái DRAFT', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.StockReceiptDetails WHERE ReceiptId = @ReceiptId)
        THROW 50021, N'Phiếu chưa có sản phẩm', 1;
    IF EXISTS (SELECT 1 FROM dbo.StockReceiptDetails WHERE ReceiptId = @ReceiptId AND UnitCost <= 0)
        THROW 50022, N'Giá nhập / giá thành phải lớn hơn 0', 1;

    DECLARE @branch INT = (SELECT BranchId FROM dbo.StockReceipts WHERE ReceiptId = @ReceiptId);

    /* Giá vốn mới = (tồn cũ x giá cũ + nhập mới x giá mới) / tổng.
       Tồn cũ = kho tổng + các chi nhánh + hàng đang chuyển. */
    UPDATE pd SET AvgCost =
        CASE WHEN pd.AvgCost IS NULL OR s.Qty = 0 THEN d.UnitCost
             ELSE ROUND((s.Qty * pd.AvgCost + d.Quantity * d.UnitCost) / (s.Qty + d.Quantity), 0) END
    FROM dbo.ProductDetails pd
    JOIN dbo.StockReceiptDetails d ON d.ProductDetailId = pd.ProductDetailId AND d.ReceiptId = @ReceiptId
    CROSS APPLY (SELECT pd.StockQuantity
        + ISNULL((SELECT SUM(b.Quantity) FROM dbo.BranchStocks b WHERE b.ProductDetailId = pd.ProductDetailId), 0)
        + ISNULL((SELECT SUM(td.Quantity) FROM dbo.StockTransferDetails td
                  JOIN dbo.StockTransfers t ON t.TransferId = td.TransferId
                  WHERE t.Status = 'IN_TRANSIT' AND td.ProductDetailId = pd.ProductDetailId), 0) AS Qty) s;

    DECLARE @log TABLE (ProductDetailId INT, Qty INT, Before INT, After INT);

    IF @branch IS NULL
        UPDATE pd SET StockQuantity = pd.StockQuantity + d.Quantity
        OUTPUT inserted.ProductDetailId, d.Quantity, deleted.StockQuantity, inserted.StockQuantity INTO @log
        FROM dbo.ProductDetails pd
        JOIN dbo.StockReceiptDetails d ON d.ProductDetailId = pd.ProductDetailId
        WHERE d.ReceiptId = @ReceiptId;
    ELSE
    BEGIN
        INSERT INTO dbo.BranchStocks (BranchId, ProductDetailId, Quantity)
        SELECT @branch, d.ProductDetailId, 0
        FROM dbo.StockReceiptDetails d
        WHERE d.ReceiptId = @ReceiptId
          AND NOT EXISTS (SELECT 1 FROM dbo.BranchStocks b WITH (UPDLOCK, HOLDLOCK)
                          WHERE b.BranchId = @branch AND b.ProductDetailId = d.ProductDetailId);

        UPDATE b SET Quantity = b.Quantity + d.Quantity
        OUTPUT inserted.ProductDetailId, d.Quantity, deleted.Quantity, inserted.Quantity INTO @log
        FROM dbo.BranchStocks b
        JOIN dbo.StockReceiptDetails d ON d.ProductDetailId = b.ProductDetailId
        WHERE d.ReceiptId = @ReceiptId AND b.BranchId = @branch;
    END

    INSERT INTO dbo.StockMovements (ProductDetailId, BranchId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, CreatedBy)
    SELECT ProductDetailId, @branch, 'IN', Qty, Before, After, 'RECEIPT', @ReceiptId, @StaffId FROM @log;

    COMMIT;
END
GO

/* Chụp giá vốn vào đơn lúc tạo (online lẫn tại quầy), Java không cần sửa */
CREATE OR ALTER TRIGGER dbo.trg_OrderDetails_Cost ON dbo.OrderDetails AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    UPDATE od SET CostPrice = pd.AvgCost
    FROM dbo.OrderDetails od
    JOIN inserted i ON i.OrderDetailId = od.OrderDetailId
    JOIN dbo.ProductDetails pd ON pd.ProductDetailId = od.ProductDetailId
    WHERE od.CostPrice IS NULL;
END
GO

/* =====================================================================
   v22: DUYỆT PHIẾU NHẬP + MUA TỐI THIỂU 50 ĐÔI + NHẬN NHIỀU LẦN
   ===================================================================== */
/* 1. Role WAREHOUSE_MANAGER */
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Accounts_Role' AND definition NOT LIKE '%WAREHOUSE_MANAGER%')
    ALTER TABLE dbo.Accounts DROP CONSTRAINT CK_Accounts_Role;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Accounts_Role')
    ALTER TABLE dbo.Accounts ADD CONSTRAINT CK_Accounts_Role CHECK (Role IN
        ('BOD', 'ADMIN', 'WAREHOUSE', 'WAREHOUSE_MANAGER', 'CENTER_MANAGER', 'SALES', 'CUSTOMER'));
GO
IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE Username = N'truongkho')
    INSERT INTO dbo.Accounts (Username, Password, Email, Role, FullName)
    SELECT N'truongkho', N'$2a$10$Nj7XJSifzLzDh8O9.w8d7umrJjoj2n8T8gBvI.uXAnFiKec7AIh1i', N'truongkho@polysneaker.local', 'WAREHOUSE_MANAGER', N'Trưởng kho'
    FROM dbo.Accounts WHERE Username = N'warehouse';
GO

/* 2. Cấu hình */
IF OBJECT_ID('dbo.AppSettings', 'U') IS NULL
    CREATE TABLE dbo.AppSettings (SettingKey VARCHAR(50) PRIMARY KEY, SettingValue INT NOT NULL);
IF NOT EXISTS (SELECT 1 FROM dbo.AppSettings WHERE SettingKey = 'MinPurchaseQty')
    INSERT INTO dbo.AppSettings VALUES ('MinPurchaseQty', 50);
GO

/* 3. Trạng thái phiếu + người duyệt */
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_StockReceipts_Status' AND definition NOT LIKE '%PENDING%')
    ALTER TABLE dbo.StockReceipts DROP CONSTRAINT CK_StockReceipts_Status;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_StockReceipts_Status')
    ALTER TABLE dbo.StockReceipts ADD CONSTRAINT CK_StockReceipts_Status
        CHECK (Status IN ('DRAFT', 'PENDING', 'APPROVED', 'COMPLETED', 'REJECTED', 'CANCELLED'));
IF COL_LENGTH('dbo.StockReceipts', 'ApprovedBy') IS NULL
    ALTER TABLE dbo.StockReceipts ADD ApprovedBy INT NULL
        CONSTRAINT FK_Receipts_Approver FOREIGN KEY REFERENCES dbo.Accounts(AccountId);
IF COL_LENGTH('dbo.StockReceipts', 'ApprovedAt') IS NULL ALTER TABLE dbo.StockReceipts ADD ApprovedAt DATETIME NULL;
IF COL_LENGTH('dbo.StockReceipts', 'ReviewNote') IS NULL ALTER TABLE dbo.StockReceipts ADD ReviewNote NVARCHAR(500) NULL;
GO

/* 4. Các lần nhận hàng */
IF OBJECT_ID('dbo.ReceiptDeliveries', 'U') IS NULL
CREATE TABLE dbo.ReceiptDeliveries (
    DeliveryId  INT IDENTITY(1,1) PRIMARY KEY,
    ReceiptId   INT           NOT NULL REFERENCES dbo.StockReceipts(ReceiptId),
    Status      VARCHAR(10)   NOT NULL DEFAULT 'PENDING' CHECK (Status IN ('PENDING', 'POSTED', 'CANCELLED')),
    Note        NVARCHAR(500) NULL,
    ReceivedBy  INT           NOT NULL REFERENCES dbo.Accounts(AccountId),
    ReceivedAt  DATETIME      NOT NULL DEFAULT GETDATE(),
    ConfirmedBy INT           NULL REFERENCES dbo.Accounts(AccountId),
    ConfirmedAt DATETIME      NULL
);
IF OBJECT_ID('dbo.ReceiptDeliveryLines', 'U') IS NULL
CREATE TABLE dbo.ReceiptDeliveryLines (
    DeliveryId      INT NOT NULL REFERENCES dbo.ReceiptDeliveries(DeliveryId),
    ProductDetailId INT NOT NULL REFERENCES dbo.ProductDetails(ProductDetailId),
    GoodQty         INT NOT NULL CHECK (GoodQty >= 0),
    DefectQty       INT NOT NULL CHECK (DefectQty >= 0),
    PRIMARY KEY (DeliveryId, ProductDetailId)
);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Delivery_OnePending')
    CREATE UNIQUE INDEX UX_Delivery_OnePending ON dbo.ReceiptDeliveries(ReceiptId) WHERE Status = 'PENDING';
GO

/* Bỏ đường hoàn tất cũ (không qua duyệt) */
DROP PROCEDURE IF EXISTS dbo.sp_CompleteReceipt;
GO

CREATE OR ALTER PROCEDURE dbo.sp_AuditReceipt @StaffId INT, @Action VARCHAR(50), @ReceiptId INT, @Detail NVARCHAR(1000) = NULL
AS
    INSERT INTO dbo.AuditLogs (AccountId, Username, Role, Action, Target, Detail)
    SELECT AccountId, Username, Role, @Action, CONCAT(N'StockReceipt #', @ReceiptId), @Detail
    FROM dbo.Accounts WHERE AccountId = @StaffId;
GO

CREATE OR ALTER PROCEDURE dbo.sp_SubmitReceipt @ReceiptId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    UPDATE dbo.StockReceipts SET Status = 'PENDING'
    WHERE ReceiptId = @ReceiptId AND Status = 'DRAFT' AND CreatedBy = @StaffId;
    IF @@ROWCOUNT = 0 THROW 50030, N'Chỉ người lập mới gửi duyệt được phiếu nháp', 1;

    DECLARE @min INT = (SELECT SettingValue FROM dbo.AppSettings WHERE SettingKey = 'MinPurchaseQty');
    IF EXISTS (SELECT 1 FROM dbo.StockReceipts WHERE ReceiptId = @ReceiptId AND ReceiptType = 'PURCHASE')
       AND (SELECT ISNULL(SUM(Quantity), 0) FROM dbo.StockReceiptDetails WHERE ReceiptId = @ReceiptId) < @min
    BEGIN
        DECLARE @msg NVARCHAR(200) = CONCAT(N'Đợt mua phải đủ tối thiểu ', @min, N' đôi');
        THROW 50031, @msg, 1;
    END
    EXEC dbo.sp_AuditReceipt @StaffId, 'RECEIPT_SUBMIT', @ReceiptId;
    COMMIT;
END
GO

/* @Decision: APPROVED | DRAFT (trả về sửa) | REJECTED */
CREATE OR ALTER PROCEDURE dbo.sp_ReviewReceipt @ReceiptId INT, @StaffId INT, @Decision VARCHAR(10), @Note NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = 'WAREHOUSE_MANAGER' AND IsActive = 1)
        THROW 50032, N'Bạn không có quyền duyệt', 1;
    IF @Decision NOT IN ('APPROVED', 'DRAFT', 'REJECTED') THROW 50033, N'Quyết định không hợp lệ', 1;
    IF @Decision <> 'APPROVED' AND ISNULL(LTRIM(@Note), N'') = N'' THROW 50034, N'Phải ghi lý do', 1;
    BEGIN TRAN;
    UPDATE dbo.StockReceipts
    SET Status = @Decision, ReviewNote = @Note,
        ApprovedBy = CASE WHEN @Decision = 'APPROVED' THEN @StaffId END,
        ApprovedAt = CASE WHEN @Decision = 'APPROVED' THEN GETDATE() END
    WHERE ReceiptId = @ReceiptId AND Status = 'PENDING' AND CreatedBy <> @StaffId;
    IF @@ROWCOUNT = 0 THROW 50035, N'Phiếu không chờ duyệt, hoặc bạn là người lập phiếu', 1;
    EXEC dbo.sp_AuditReceipt @StaffId, 'RECEIPT_REVIEW', @ReceiptId, @Decision;
    COMMIT;
END
GO

/* Quản lý xác nhận 1 lần nhận: cộng tồn đúng 1 lần, chỉ hàng đạt */
CREATE OR ALTER PROCEDURE dbo.sp_PostDelivery @DeliveryId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = 'WAREHOUSE_MANAGER' AND IsActive = 1)
        THROW 50036, N'Bạn không có quyền xác nhận nhập', 1;
    DECLARE @r INT = (SELECT ReceiptId FROM dbo.ReceiptDeliveries WHERE DeliveryId = @DeliveryId);
    BEGIN TRAN;
    UPDATE dbo.StockReceipts SET Status = Status WHERE ReceiptId = @r AND Status = 'APPROVED';
    IF @@ROWCOUNT = 0 THROW 50037, N'Đợt nhập không ở trạng thái đã duyệt', 1;
    UPDATE dbo.ReceiptDeliveries SET Status = 'POSTED', ConfirmedBy = @StaffId, ConfirmedAt = GETDATE()
    WHERE DeliveryId = @DeliveryId AND Status = 'PENDING' AND ReceivedBy <> @StaffId;
    IF @@ROWCOUNT = 0 THROW 50038, N'Đã xác nhận rồi, hoặc bạn là người kiểm nhận', 1;

    DECLARE @left TABLE (ProductDetailId INT, Remaining INT);
    INSERT INTO @left
    SELECT d.ProductDetailId, d.Quantity - ISNULL((SELECT SUM(l.GoodQty) FROM dbo.ReceiptDeliveryLines l
            JOIN dbo.ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId
            WHERE x.ReceiptId = @r AND x.Status = 'POSTED' AND l.ProductDetailId = d.ProductDetailId), 0)
    FROM dbo.StockReceiptDetails d WHERE d.ReceiptId = @r;
    IF EXISTS (SELECT 1 FROM @left WHERE Remaining < 0) THROW 50039, N'Nhận vượt số lượng đặt', 1;

    /* Giá vốn bình quân: tính trước khi cộng tồn */
    UPDATE pd SET AvgCost = CASE WHEN pd.AvgCost IS NULL OR s.Qty = 0 THEN d.UnitCost
        ELSE ROUND((s.Qty * pd.AvgCost + l.GoodQty * d.UnitCost) / (s.Qty + l.GoodQty), 0) END
    FROM dbo.ProductDetails pd
    JOIN dbo.ReceiptDeliveryLines l ON l.ProductDetailId = pd.ProductDetailId AND l.DeliveryId = @DeliveryId
    JOIN dbo.StockReceiptDetails d ON d.ProductDetailId = pd.ProductDetailId AND d.ReceiptId = @r
    CROSS APPLY (SELECT pd.StockQuantity
        + ISNULL((SELECT SUM(b.Quantity) FROM dbo.BranchStocks b WHERE b.ProductDetailId = pd.ProductDetailId), 0)
        + ISNULL((SELECT SUM(td.Quantity) FROM dbo.StockTransferDetails td
                  JOIN dbo.StockTransfers t ON t.TransferId = td.TransferId
                  WHERE t.Status = 'IN_TRANSIT' AND td.ProductDetailId = pd.ProductDetailId), 0) AS Qty) s
    WHERE l.GoodQty > 0;

    DECLARE @log TABLE (ProductDetailId INT, Qty INT, Before INT, After INT);
    UPDATE pd SET StockQuantity = pd.StockQuantity + l.GoodQty
    OUTPUT inserted.ProductDetailId, l.GoodQty, deleted.StockQuantity, inserted.StockQuantity INTO @log
    FROM dbo.ProductDetails pd
    JOIN dbo.ReceiptDeliveryLines l ON l.ProductDetailId = pd.ProductDetailId
    WHERE l.DeliveryId = @DeliveryId AND l.GoodQty > 0;

    INSERT INTO dbo.StockMovements (ProductDetailId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, Note, CreatedBy)
    SELECT ProductDetailId, 'IN', Qty, Before, After, 'RECEIPT', @r, CONCAT(N'Lần nhận #', @DeliveryId), @StaffId FROM @log;

    IF NOT EXISTS (SELECT 1 FROM @left WHERE Remaining > 0)
        UPDATE dbo.StockReceipts SET Status = 'COMPLETED', CompletedAt = GETDATE() WHERE ReceiptId = @r;
    EXEC dbo.sp_AuditReceipt @StaffId, 'DELIVERY_POST', @r;
    COMMIT;
END
GO

/* Đóng đợt giao thiếu (hoặc hủy nếu chưa nhận đôi nào) */
CREATE OR ALTER PROCEDURE dbo.sp_CloseReceipt @ReceiptId INT, @StaffId INT, @Note NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = 'WAREHOUSE_MANAGER' AND IsActive = 1)
        THROW 50040, N'Bạn không có quyền đóng đợt', 1;
    IF ISNULL(LTRIM(@Note), N'') = N'' THROW 50041, N'Phải ghi lý do', 1;
    BEGIN TRAN;
    DECLARE @got BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.ReceiptDeliveries WHERE ReceiptId = @ReceiptId AND Status = 'POSTED') THEN 1 ELSE 0 END;
    UPDATE dbo.StockReceipts
    SET Status = CASE WHEN @got = 1 THEN 'COMPLETED' ELSE 'CANCELLED' END,
        CompletedAt = GETDATE(), ReviewNote = @Note
    WHERE ReceiptId = @ReceiptId AND Status = 'APPROVED'
      AND NOT EXISTS (SELECT 1 FROM dbo.ReceiptDeliveries WHERE ReceiptId = @ReceiptId AND Status = 'PENDING');
    IF @@ROWCOUNT = 0 THROW 50042, N'Đợt chưa duyệt hoặc còn lần nhận chờ xác nhận', 1;
    EXEC dbo.sp_AuditReceipt @StaffId, 'RECEIPT_CLOSE', @ReceiptId, @Note;
    COMMIT;
END
GO

/* =====================================================================
   v23: CHỐT NGHIỆP VỤ GIAI ĐOẠN 1 (hạn mức duyệt, chi phí, khóa đợt, công nợ)
   ===================================================================== */
IF NOT EXISTS (SELECT 1 FROM dbo.AppSettings WHERE SettingKey = 'ApprovalLimit')
    INSERT INTO dbo.AppSettings VALUES ('ApprovalLimit', 50000000);
IF COL_LENGTH('dbo.StockReceipts', 'PayableAmount') IS NULL ALTER TABLE dbo.StockReceipts ADD PayableAmount DECIMAL(18,0) NULL;
IF COL_LENGTH('dbo.StockReceipts', 'DueDate') IS NULL ALTER TABLE dbo.StockReceipts ADD DueDate DATE NULL;

IF OBJECT_ID('dbo.ReceiptCosts', 'U') IS NULL
CREATE TABLE dbo.ReceiptCosts (
    CostId         INT IDENTITY(1,1) PRIMARY KEY,
    ReceiptId      INT           NOT NULL REFERENCES dbo.StockReceipts(ReceiptId),
    CostName       NVARCHAR(150) NOT NULL,
    Amount         DECIMAL(18,0) NOT NULL CHECK (Amount > 0),
    PaidToSupplier BIT           NOT NULL DEFAULT 0,   -- 1 = cộng vào nợ nhà cung cấp
    DocumentRef    NVARCHAR(100) NULL,
    CreatedBy      INT           NOT NULL REFERENCES dbo.Accounts(AccountId),
    CreatedAt      DATETIME      NOT NULL DEFAULT GETDATE()
);
IF OBJECT_ID('dbo.CostAllocations', 'U') IS NULL
CREATE TABLE dbo.CostAllocations (
    ReceiptId       INT NOT NULL REFERENCES dbo.StockReceipts(ReceiptId),
    ProductDetailId INT NOT NULL REFERENCES dbo.ProductDetails(ProductDetailId),
    ReceivedQty     INT NOT NULL,
    GoodsValue      DECIMAL(18,0) NOT NULL,
    Allocated       DECIMAL(18,0) NOT NULL,
    AvgBefore       DECIMAL(18,0) NOT NULL,
    AvgAfter        DECIMAL(18,0) NOT NULL,
    Unabsorbed      DECIMAL(18,0) NOT NULL,            -- phần chi phí của số đã bán trước khi khóa
    CreatedAt       DATETIME NOT NULL DEFAULT GETDATE(),
    PRIMARY KEY (ReceiptId, ProductDetailId)
);
IF OBJECT_ID('dbo.SupplierPayments', 'U') IS NULL
CREATE TABLE dbo.SupplierPayments (
    PaymentId   INT IDENTITY(1,1) PRIMARY KEY,
    ReceiptId   INT           NOT NULL REFERENCES dbo.StockReceipts(ReceiptId),
    Amount      DECIMAL(18,0) NOT NULL CHECK (Amount > 0),
    DocumentRef NVARCHAR(100) NOT NULL,
    ConfirmedBy INT           NOT NULL REFERENCES dbo.Accounts(AccountId),
    PaidAt      DATETIME      NOT NULL DEFAULT GETDATE(),
    UNIQUE (ReceiptId, DocumentRef)                    -- chống ghi 1 chứng từ 2 lần
);
GO

CREATE OR ALTER PROCEDURE dbo.sp_ReviewReceipt @ReceiptId INT, @StaffId INT, @Decision VARCHAR(10), @Note NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF @Decision NOT IN ('APPROVED', 'DRAFT', 'REJECTED') THROW 50033, N'Quyết định không hợp lệ', 1;
    IF @Decision <> 'APPROVED' AND ISNULL(LTRIM(@Note), N'') = N'' THROW 50034, N'Phải ghi lý do', 1;
    DECLARE @total DECIMAL(18,0) = (SELECT ISNULL(SUM(Quantity * UnitCost), 0) FROM dbo.StockReceiptDetails WHERE ReceiptId = @ReceiptId);
    DECLARE @need VARCHAR(20) = CASE WHEN @total >= (SELECT SettingValue FROM dbo.AppSettings WHERE SettingKey = 'ApprovalLimit')
                                     THEN 'BOD' ELSE 'WAREHOUSE_MANAGER' END;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = @need AND IsActive = 1)
        THROW 50032, N'Phiếu này không thuộc hạn mức duyệt của bạn', 1;
    BEGIN TRAN;
    UPDATE dbo.StockReceipts
    SET Status = @Decision, ReviewNote = @Note,
        ApprovedBy = CASE WHEN @Decision = 'APPROVED' THEN @StaffId END,
        ApprovedAt = CASE WHEN @Decision = 'APPROVED' THEN GETDATE() END
    WHERE ReceiptId = @ReceiptId AND Status = 'PENDING' AND CreatedBy <> @StaffId;
    IF @@ROWCOUNT = 0 THROW 50035, N'Phiếu không chờ duyệt, hoặc bạn là người lập phiếu', 1;
    EXEC dbo.sp_AuditReceipt @StaffId, 'RECEIPT_REVIEW', @ReceiptId, @Decision;
    COMMIT;
END
GO

/* Quản lý xác nhận 1 lần nhận: cộng tồn đúng 1 lần, chỉ hàng đạt */
CREATE OR ALTER PROCEDURE dbo.sp_PostDelivery @DeliveryId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = 'WAREHOUSE_MANAGER' AND IsActive = 1)
        THROW 50036, N'Bạn không có quyền xác nhận nhập', 1;
    DECLARE @r INT = (SELECT ReceiptId FROM dbo.ReceiptDeliveries WHERE DeliveryId = @DeliveryId);
    BEGIN TRAN;
    UPDATE dbo.StockReceipts SET Status = Status WHERE ReceiptId = @r AND Status = 'APPROVED';
    IF @@ROWCOUNT = 0 THROW 50037, N'Đợt nhập không ở trạng thái đã duyệt', 1;
    UPDATE dbo.ReceiptDeliveries SET Status = 'POSTED', ConfirmedBy = @StaffId, ConfirmedAt = GETDATE()
    WHERE DeliveryId = @DeliveryId AND Status = 'PENDING' AND ReceivedBy <> @StaffId;
    IF @@ROWCOUNT = 0 THROW 50038, N'Đã xác nhận rồi, hoặc bạn là người kiểm nhận', 1;

    DECLARE @left TABLE (ProductDetailId INT, Remaining INT);
    INSERT INTO @left
    SELECT d.ProductDetailId, d.Quantity - ISNULL((SELECT SUM(l.GoodQty) FROM dbo.ReceiptDeliveryLines l
            JOIN dbo.ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId
            WHERE x.ReceiptId = @r AND x.Status = 'POSTED' AND l.ProductDetailId = d.ProductDetailId), 0)
    FROM dbo.StockReceiptDetails d WHERE d.ReceiptId = @r;
    IF EXISTS (SELECT 1 FROM @left WHERE Remaining < 0) THROW 50039, N'Nhận vượt số lượng đặt', 1;

    /* Giá vốn bình quân: tính trước khi cộng tồn */
    UPDATE pd SET AvgCost = CASE WHEN pd.AvgCost IS NULL OR s.Qty = 0 THEN d.UnitCost
        ELSE ROUND((s.Qty * pd.AvgCost + l.GoodQty * d.UnitCost) / (s.Qty + l.GoodQty), 0) END
    FROM dbo.ProductDetails pd
    JOIN dbo.ReceiptDeliveryLines l ON l.ProductDetailId = pd.ProductDetailId AND l.DeliveryId = @DeliveryId
    JOIN dbo.StockReceiptDetails d ON d.ProductDetailId = pd.ProductDetailId AND d.ReceiptId = @r
    CROSS APPLY (SELECT pd.StockQuantity
        + ISNULL((SELECT SUM(b.Quantity) FROM dbo.BranchStocks b WHERE b.ProductDetailId = pd.ProductDetailId), 0)
        + ISNULL((SELECT SUM(td.Quantity) FROM dbo.StockTransferDetails td
                  JOIN dbo.StockTransfers t ON t.TransferId = td.TransferId
                  WHERE t.Status = 'IN_TRANSIT' AND td.ProductDetailId = pd.ProductDetailId), 0) AS Qty) s
    WHERE l.GoodQty > 0;

    DECLARE @log TABLE (ProductDetailId INT, Qty INT, Before INT, After INT);
    UPDATE pd SET StockQuantity = pd.StockQuantity + l.GoodQty
    OUTPUT inserted.ProductDetailId, l.GoodQty, deleted.StockQuantity, inserted.StockQuantity INTO @log
    FROM dbo.ProductDetails pd
    JOIN dbo.ReceiptDeliveryLines l ON l.ProductDetailId = pd.ProductDetailId
    WHERE l.DeliveryId = @DeliveryId AND l.GoodQty > 0;

    INSERT INTO dbo.StockMovements (ProductDetailId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, Note, CreatedBy)
    SELECT ProductDetailId, 'IN', Qty, Before, After, 'RECEIPT', @r, CONCAT(N'Lần nhận #', @DeliveryId), @StaffId FROM @log;

    EXEC dbo.sp_AuditReceipt @StaffId, 'DELIVERY_POST', @r;
    COMMIT;
END
GO

DROP PROCEDURE IF EXISTS dbo.sp_CloseReceipt;
GO

/* Khóa đợt: xử lý chênh lệch, phân bổ chi phí, xác định công nợ. Chưa nhận đôi nào thì hủy đợt. */
CREATE OR ALTER PROCEDURE dbo.sp_LockReceipt @ReceiptId INT, @StaffId INT, @Note NVARCHAR(500), @DueDate DATE
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    UPDATE dbo.StockReceipts SET Status = Status WHERE ReceiptId = @ReceiptId AND Status = 'APPROVED';
    IF @@ROWCOUNT = 0 THROW 50050, N'Đợt không ở trạng thái đã duyệt', 1;
    IF EXISTS (SELECT 1 FROM dbo.ReceiptDeliveries WHERE ReceiptId = @ReceiptId AND Status = 'PENDING')
        THROW 50051, N'Còn lần nhận chờ xác nhận', 1;

    DECLARE @line TABLE (ProductDetailId INT PRIMARY KEY, Ordered INT, Rec INT, Value DECIMAL(18,0), Alloc DECIMAL(18,0));
    INSERT INTO @line
    SELECT d.ProductDetailId, d.Quantity, g.Rec, g.Rec * d.UnitCost, 0
    FROM dbo.StockReceiptDetails d
    CROSS APPLY (SELECT ISNULL(SUM(l.GoodQty), 0) AS Rec FROM dbo.ReceiptDeliveryLines l
                 JOIN dbo.ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId
                 WHERE x.ReceiptId = d.ReceiptId AND x.Status = 'POSTED' AND l.ProductDetailId = d.ProductDetailId) g
    WHERE d.ReceiptId = @ReceiptId;

    DECLARE @value DECIMAL(18,0) = (SELECT SUM(Value) FROM @line);
    DECLARE @cost DECIMAL(18,0) = ISNULL((SELECT SUM(Amount) FROM dbo.ReceiptCosts WHERE ReceiptId = @ReceiptId), 0);
    DECLARE @short BIT = CASE WHEN EXISTS (SELECT 1 FROM @line WHERE Rec < Ordered) THEN 1 ELSE 0 END;
    DECLARE @defect BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.ReceiptDeliveryLines l JOIN dbo.ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId
                               WHERE x.ReceiptId = @ReceiptId AND x.Status = 'POSTED' AND l.DefectQty > 0) THEN 1 ELSE 0 END;

    /* Duyệt đóng thiếu theo đúng hạn mức của đợt; đủ hàng thì quản lý kho khóa */
    DECLARE @ordered DECIMAL(18,0) = (SELECT SUM(Quantity * UnitCost) FROM dbo.StockReceiptDetails WHERE ReceiptId = @ReceiptId);
    DECLARE @need VARCHAR(20) = CASE WHEN @short = 1 AND @ordered >= (SELECT SettingValue FROM dbo.AppSettings WHERE SettingKey = 'ApprovalLimit')
                                     THEN 'BOD' ELSE 'WAREHOUSE_MANAGER' END;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = @need AND IsActive = 1)
        THROW 50052, N'Bạn không có quyền khóa đợt này', 1;
    IF (@short = 1 OR @defect = 1) AND ISNULL(LTRIM(@Note), N'') = N''
        THROW 50053, N'Có hàng thiếu hoặc lỗi, phải ghi cách xử lý', 1;

    IF @value = 0
    BEGIN
        UPDATE dbo.StockReceipts SET Status = 'CANCELLED', ReviewNote = @Note WHERE ReceiptId = @ReceiptId;
    END
    ELSE
    BEGIN
        UPDATE @line SET Alloc = ROUND(CAST(@cost AS DECIMAL(28,6)) * Value / @value, 0);
        UPDATE @line SET Alloc = Alloc + @cost - (SELECT SUM(Alloc) FROM @line)   -- phần làm tròn
        WHERE ProductDetailId = (SELECT TOP 1 ProductDetailId FROM @line ORDER BY Value DESC, ProductDetailId);

        INSERT INTO dbo.CostAllocations (ReceiptId, ProductDetailId, ReceivedQty, GoodsValue, Allocated, AvgBefore, AvgAfter, Unabsorbed)
        SELECT @ReceiptId, l.ProductDetailId, l.Rec, l.Value, l.Alloc, pd.AvgCost,
               CASE WHEN s.Qty = 0 THEN pd.AvgCost
                    ELSE ROUND(pd.AvgCost + CAST(l.Alloc AS DECIMAL(28,6)) * k.Kept / l.Rec / s.Qty, 0) END,
               l.Alloc - ROUND(CAST(l.Alloc AS DECIMAL(28,6)) * k.Kept / l.Rec, 0)
        FROM @line l
        JOIN dbo.ProductDetails pd WITH (UPDLOCK) ON pd.ProductDetailId = l.ProductDetailId
        CROSS APPLY (SELECT pd.StockQuantity
            + ISNULL((SELECT SUM(b.Quantity) FROM dbo.BranchStocks b WHERE b.ProductDetailId = pd.ProductDetailId), 0)
            + ISNULL((SELECT SUM(td.Quantity) FROM dbo.StockTransferDetails td JOIN dbo.StockTransfers t ON t.TransferId = td.TransferId
                      WHERE t.Status = 'IN_TRANSIT' AND td.ProductDetailId = pd.ProductDetailId), 0) AS Qty) s
        CROSS APPLY (SELECT CASE WHEN s.Qty < l.Rec THEN s.Qty ELSE l.Rec END AS Kept) k
        WHERE l.Rec > 0;

        UPDATE pd SET AvgCost = a.AvgAfter
        FROM dbo.ProductDetails pd JOIN dbo.CostAllocations a ON a.ProductDetailId = pd.ProductDetailId
        WHERE a.ReceiptId = @ReceiptId;

        UPDATE dbo.StockReceipts
        SET Status = 'COMPLETED', CompletedAt = GETDATE(), ReviewNote = @Note, DueDate = @DueDate,
            PayableAmount = CASE WHEN ReceiptType = 'PRODUCTION' THEN 0 ELSE @value
                + ISNULL((SELECT SUM(Amount) FROM dbo.ReceiptCosts WHERE ReceiptId = @ReceiptId AND PaidToSupplier = 1), 0) END
        WHERE ReceiptId = @ReceiptId;
    END
    EXEC dbo.sp_AuditReceipt @StaffId, 'RECEIPT_LOCK', @ReceiptId, @Note;
    COMMIT;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_PaySupplier @ReceiptId INT, @StaffId INT, @Amount DECIMAL(18,0), @DocumentRef NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = 'BOD' AND IsActive = 1)
        THROW 50060, N'Chỉ BOD được xác nhận thanh toán', 1;
    IF ISNULL(LTRIM(@DocumentRef), N'') = N'' OR ISNULL(@Amount, 0) <= 0 THROW 50061, N'Nhập số tiền và số chứng từ', 1;
    BEGIN TRAN;
    DECLARE @left DECIMAL(18,0) =
        (SELECT PayableAmount FROM dbo.StockReceipts WITH (UPDLOCK, HOLDLOCK) WHERE ReceiptId = @ReceiptId AND Status = 'COMPLETED')
        - ISNULL((SELECT SUM(Amount) FROM dbo.SupplierPayments WHERE ReceiptId = @ReceiptId), 0);
    IF @left IS NULL OR @Amount > @left THROW 50062, N'Đợt chưa khóa hoặc số tiền vượt công nợ còn lại', 1;
    INSERT INTO dbo.SupplierPayments (ReceiptId, Amount, DocumentRef, ConfirmedBy) VALUES (@ReceiptId, @Amount, @DocumentRef, @StaffId);
    EXEC dbo.sp_AuditReceipt @StaffId, 'SUPPLIER_PAY', @ReceiptId, @DocumentRef;
    COMMIT;
END
GO

/* Đợt đã khóa: không sửa/xóa trực tiếp */
CREATE OR ALTER TRIGGER dbo.trg_Receipt_Lock ON dbo.StockReceipts AFTER UPDATE, DELETE AS
    IF EXISTS (SELECT 1 FROM deleted WHERE Status = 'COMPLETED') THROW 50070, N'Đợt đã khóa', 1;
GO
CREATE OR ALTER TRIGGER dbo.trg_ReceiptLines_Lock ON dbo.StockReceiptDetails AFTER INSERT, UPDATE, DELETE AS
    IF EXISTS (SELECT 1 FROM (SELECT ReceiptId FROM inserted UNION SELECT ReceiptId FROM deleted) c
               JOIN dbo.StockReceipts r ON r.ReceiptId = c.ReceiptId WHERE r.Status = 'COMPLETED')
        THROW 50070, N'Đợt đã khóa', 1;
GO
CREATE OR ALTER TRIGGER dbo.trg_ReceiptCosts_Lock ON dbo.ReceiptCosts AFTER INSERT, UPDATE, DELETE AS
    IF EXISTS (SELECT 1 FROM (SELECT ReceiptId FROM inserted UNION SELECT ReceiptId FROM deleted) c
               JOIN dbo.StockReceipts r ON r.ReceiptId = c.ReceiptId WHERE r.Status = 'COMPLETED')
        THROW 50070, N'Đợt đã khóa', 1;
GO
CREATE OR ALTER TRIGGER dbo.trg_ReceiptDeliveries_Lock ON dbo.ReceiptDeliveries AFTER INSERT, UPDATE, DELETE AS
    IF EXISTS (SELECT 1 FROM (SELECT ReceiptId FROM inserted UNION SELECT ReceiptId FROM deleted) c
               JOIN dbo.StockReceipts r ON r.ReceiptId = c.ReceiptId WHERE r.Status = 'COMPLETED')
        THROW 50070, N'Đợt đã khóa', 1;
GO

/* =====================================================================
   v24: CHỨNG TỪ ĐIỀU CHỈNH SAU KHI KHÓA ĐỢT
   ===================================================================== */
IF OBJECT_ID('dbo.ReceiptAdjustments', 'U') IS NULL
CREATE TABLE dbo.ReceiptAdjustments (
    AdjustId        INT IDENTITY(1,1) PRIMARY KEY,
    ReceiptId       INT           NOT NULL REFERENCES dbo.StockReceipts(ReceiptId),
    AdjustType      VARCHAR(10)   NOT NULL CHECK (AdjustType IN ('STOCK', 'DEBT')),
    ProductDetailId INT           NULL REFERENCES dbo.ProductDetails(ProductDetailId),
    Quantity        INT           NULL,
    Amount          DECIMAL(18,0) NULL,
    Reason          NVARCHAR(500) NOT NULL,
    Status          VARCHAR(10)   NOT NULL DEFAULT 'PENDING' CHECK (Status IN ('PENDING', 'APPROVED', 'REJECTED')),
    CreatedBy       INT           NOT NULL REFERENCES dbo.Accounts(AccountId),
    CreatedAt       DATETIME      NOT NULL DEFAULT GETDATE(),
    ReviewedBy      INT           NULL REFERENCES dbo.Accounts(AccountId),
    ReviewedAt      DATETIME      NULL,
    CHECK ((AdjustType = 'STOCK' AND ProductDetailId IS NOT NULL AND Quantity IS NOT NULL AND Quantity <> 0)
        OR (AdjustType = 'DEBT' AND Amount IS NOT NULL AND Amount <> 0))
);
GO
CREATE OR ALTER VIEW dbo.vw_ReceiptDebt AS
SELECT r.ReceiptId, r.SupplierId, r.DueDate,
       r.PayableAmount + ISNULL((SELECT SUM(a.Amount) FROM dbo.ReceiptAdjustments a
            WHERE a.ReceiptId = r.ReceiptId AND a.AdjustType = 'DEBT' AND a.Status = 'APPROVED'), 0) AS Payable,
       ISNULL((SELECT SUM(p.Amount) FROM dbo.SupplierPayments p WHERE p.ReceiptId = r.ReceiptId), 0) AS Paid
FROM dbo.StockReceipts r
WHERE r.Status = 'COMPLETED' AND r.PayableAmount IS NOT NULL;
GO
CREATE OR ALTER PROCEDURE dbo.sp_ReviewAdjustment @AdjustId INT, @StaffId INT, @Approve BIT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    DECLARE @r INT, @type VARCHAR(10), @pd INT, @qty INT, @amount DECIMAL(18,0), @creator INT;
    SELECT @r = ReceiptId, @type = AdjustType, @pd = ProductDetailId, @qty = Quantity, @amount = Amount, @creator = CreatedBy
    FROM dbo.ReceiptAdjustments WITH (UPDLOCK) WHERE AdjustId = @AdjustId AND Status = 'PENDING';
    IF @r IS NULL THROW 50080, N'Chứng từ đã được xử lý', 1;
    IF @creator = @StaffId THROW 50081, N'Người lập không tự duyệt', 1;

    DECLARE @value DECIMAL(18,0) = CASE WHEN @type = 'DEBT' THEN ABS(@amount)
        ELSE ABS(@qty) * ISNULL((SELECT AvgCost FROM dbo.ProductDetails WHERE ProductDetailId = @pd), 0) END;
    DECLARE @need VARCHAR(20) = CASE WHEN @value >= (SELECT SettingValue FROM dbo.AppSettings WHERE SettingKey = 'ApprovalLimit')
                                     THEN 'BOD' ELSE 'WAREHOUSE_MANAGER' END;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = @need AND IsActive = 1)
        THROW 50082, N'Chứng từ này không thuộc hạn mức duyệt của bạn', 1;

    UPDATE dbo.ReceiptAdjustments
    SET Status = CASE WHEN @Approve = 1 THEN 'APPROVED' ELSE 'REJECTED' END, ReviewedBy = @StaffId, ReviewedAt = GETDATE()
    WHERE AdjustId = @AdjustId;

    IF @Approve = 1 AND @type = 'STOCK'
    BEGIN
        DECLARE @log TABLE (Before INT, After INT);
        UPDATE dbo.ProductDetails SET StockQuantity = StockQuantity + @qty
        OUTPUT deleted.StockQuantity, inserted.StockQuantity INTO @log
        WHERE ProductDetailId = @pd AND StockQuantity + @qty >= 0;
        IF @@ROWCOUNT = 0 THROW 50083, N'Kho tổng không đủ để giảm', 1;
        INSERT INTO dbo.StockMovements (ProductDetailId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, Note, CreatedBy)
        SELECT @pd, 'ADJUST', @qty, Before, After, 'RECEIPT', @r, CONCAT(N'Điều chỉnh #', @AdjustId), @StaffId FROM @log;
    END
    IF @Approve = 1 AND @type = 'DEBT'
       AND EXISTS (SELECT 1 FROM dbo.vw_ReceiptDebt WHERE ReceiptId = @r AND Payable < Paid)
        THROW 50084, N'Công nợ sau điều chỉnh thấp hơn số đã trả', 1;

    DECLARE @detail NVARCHAR(200) = CONCAT(N'Điều chỉnh #', @AdjustId, N' ', @type, N' qty=', @qty, N' amount=', @amount, N' duyệt=', @Approve);
    EXEC dbo.sp_AuditReceipt @StaffId, 'ADJUST_REVIEW', @r, @detail;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_PaySupplier @ReceiptId INT, @StaffId INT, @Amount DECIMAL(18,0), @DocumentRef NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = 'BOD' AND IsActive = 1)
        THROW 50060, N'Chỉ BOD được xác nhận thanh toán', 1;
    IF ISNULL(LTRIM(@DocumentRef), N'') = N'' OR ISNULL(@Amount, 0) <= 0 THROW 50061, N'Nhập số tiền và số chứng từ', 1;
    BEGIN TRAN;
    UPDATE dbo.AppSettings SET SettingValue = SettingValue WHERE SettingKey = 'ApprovalLimit';   -- xếp hàng các lần trả
    DECLARE @left DECIMAL(18,0) = (SELECT Payable - Paid FROM dbo.vw_ReceiptDebt WHERE ReceiptId = @ReceiptId);
    IF @left IS NULL OR @Amount > @left THROW 50062, N'Đợt chưa khóa hoặc số tiền vượt công nợ còn lại', 1;
    INSERT INTO dbo.SupplierPayments (ReceiptId, Amount, DocumentRef, ConfirmedBy) VALUES (@ReceiptId, @Amount, @DocumentRef, @StaffId);
    EXEC dbo.sp_AuditReceipt @StaffId, 'SUPPLIER_PAY', @ReceiptId, @DocumentRef;
    COMMIT;
END
GO

/* =====================================================================
   v25: mỗi chi nhánh 1 quản lý ĐANG HOẠT ĐỘNG (khóa người cũ thì tạo được người mới)
   ===================================================================== */
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Accounts_OneManagerPerBranch')
    DROP INDEX UX_Accounts_OneManagerPerBranch ON dbo.Accounts;
CREATE UNIQUE INDEX UX_Accounts_OneManagerPerBranch
    ON dbo.Accounts (BranchId) WHERE Role = 'CENTER_MANAGER' AND IsActive = 1;
GO

/* =====================================================================
   v26: BOD can thiệp được mọi bước duyệt ở mọi hạn mức
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.sp_ReviewReceipt @ReceiptId INT, @StaffId INT, @Decision VARCHAR(10), @Note NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF @Decision NOT IN ('APPROVED', 'DRAFT', 'REJECTED') THROW 50033, N'Quyết định không hợp lệ', 1;
    IF @Decision <> 'APPROVED' AND ISNULL(LTRIM(@Note), N'') = N'' THROW 50034, N'Phải ghi lý do', 1;
    DECLARE @total DECIMAL(18,0) = (SELECT ISNULL(SUM(Quantity * UnitCost), 0) FROM dbo.StockReceiptDetails WHERE ReceiptId = @ReceiptId);
    DECLARE @need VARCHAR(20) = CASE WHEN @total >= (SELECT SettingValue FROM dbo.AppSettings WHERE SettingKey = 'ApprovalLimit')
                                     THEN 'BOD' ELSE 'WAREHOUSE_MANAGER' END;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role IN (@need, 'BOD') AND IsActive = 1)
        THROW 50032, N'Phiếu này không thuộc hạn mức duyệt của bạn', 1;
    BEGIN TRAN;
    UPDATE dbo.StockReceipts
    SET Status = @Decision, ReviewNote = @Note,
        ApprovedBy = CASE WHEN @Decision = 'APPROVED' THEN @StaffId END,
        ApprovedAt = CASE WHEN @Decision = 'APPROVED' THEN GETDATE() END
    WHERE ReceiptId = @ReceiptId AND Status = 'PENDING' AND CreatedBy <> @StaffId;
    IF @@ROWCOUNT = 0 THROW 50035, N'Phiếu không chờ duyệt, hoặc bạn là người lập phiếu', 1;
    EXEC dbo.sp_AuditReceipt @StaffId, 'RECEIPT_REVIEW', @ReceiptId, @Decision;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_PostDelivery @DeliveryId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role IN ('WAREHOUSE_MANAGER', 'BOD') AND IsActive = 1)
        THROW 50036, N'Bạn không có quyền xác nhận nhập', 1;
    DECLARE @r INT = (SELECT ReceiptId FROM dbo.ReceiptDeliveries WHERE DeliveryId = @DeliveryId);
    BEGIN TRAN;
    UPDATE dbo.StockReceipts SET Status = Status WHERE ReceiptId = @r AND Status = 'APPROVED';
    IF @@ROWCOUNT = 0 THROW 50037, N'Đợt nhập không ở trạng thái đã duyệt', 1;
    UPDATE dbo.ReceiptDeliveries SET Status = 'POSTED', ConfirmedBy = @StaffId, ConfirmedAt = GETDATE()
    WHERE DeliveryId = @DeliveryId AND Status = 'PENDING' AND ReceivedBy <> @StaffId;
    IF @@ROWCOUNT = 0 THROW 50038, N'Đã xác nhận rồi, hoặc bạn là người kiểm nhận', 1;

    DECLARE @left TABLE (ProductDetailId INT, Remaining INT);
    INSERT INTO @left
    SELECT d.ProductDetailId, d.Quantity - ISNULL((SELECT SUM(l.GoodQty) FROM dbo.ReceiptDeliveryLines l
            JOIN dbo.ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId
            WHERE x.ReceiptId = @r AND x.Status = 'POSTED' AND l.ProductDetailId = d.ProductDetailId), 0)
    FROM dbo.StockReceiptDetails d WHERE d.ReceiptId = @r;
    IF EXISTS (SELECT 1 FROM @left WHERE Remaining < 0) THROW 50039, N'Nhận vượt số lượng đặt', 1;

    /* Giá vốn bình quân: tính trước khi cộng tồn */
    UPDATE pd SET AvgCost = CASE WHEN pd.AvgCost IS NULL OR s.Qty = 0 THEN d.UnitCost
        ELSE ROUND((s.Qty * pd.AvgCost + l.GoodQty * d.UnitCost) / (s.Qty + l.GoodQty), 0) END
    FROM dbo.ProductDetails pd
    JOIN dbo.ReceiptDeliveryLines l ON l.ProductDetailId = pd.ProductDetailId AND l.DeliveryId = @DeliveryId
    JOIN dbo.StockReceiptDetails d ON d.ProductDetailId = pd.ProductDetailId AND d.ReceiptId = @r
    CROSS APPLY (SELECT pd.StockQuantity
        + ISNULL((SELECT SUM(b.Quantity) FROM dbo.BranchStocks b WHERE b.ProductDetailId = pd.ProductDetailId), 0)
        + ISNULL((SELECT SUM(td.Quantity) FROM dbo.StockTransferDetails td
                  JOIN dbo.StockTransfers t ON t.TransferId = td.TransferId
                  WHERE t.Status = 'IN_TRANSIT' AND td.ProductDetailId = pd.ProductDetailId), 0) AS Qty) s
    WHERE l.GoodQty > 0;

    DECLARE @log TABLE (ProductDetailId INT, Qty INT, Before INT, After INT);
    UPDATE pd SET StockQuantity = pd.StockQuantity + l.GoodQty
    OUTPUT inserted.ProductDetailId, l.GoodQty, deleted.StockQuantity, inserted.StockQuantity INTO @log
    FROM dbo.ProductDetails pd
    JOIN dbo.ReceiptDeliveryLines l ON l.ProductDetailId = pd.ProductDetailId
    WHERE l.DeliveryId = @DeliveryId AND l.GoodQty > 0;

    INSERT INTO dbo.StockMovements (ProductDetailId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, Note, CreatedBy)
    SELECT ProductDetailId, 'IN', Qty, Before, After, 'RECEIPT', @r, CONCAT(N'Lần nhận #', @DeliveryId), @StaffId FROM @log;

    EXEC dbo.sp_AuditReceipt @StaffId, 'DELIVERY_POST', @r;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_LockReceipt @ReceiptId INT, @StaffId INT, @Note NVARCHAR(500), @DueDate DATE
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    UPDATE dbo.StockReceipts SET Status = Status WHERE ReceiptId = @ReceiptId AND Status = 'APPROVED';
    IF @@ROWCOUNT = 0 THROW 50050, N'Đợt không ở trạng thái đã duyệt', 1;
    IF EXISTS (SELECT 1 FROM dbo.ReceiptDeliveries WHERE ReceiptId = @ReceiptId AND Status = 'PENDING')
        THROW 50051, N'Còn lần nhận chờ xác nhận', 1;

    DECLARE @line TABLE (ProductDetailId INT PRIMARY KEY, Ordered INT, Rec INT, Value DECIMAL(18,0), Alloc DECIMAL(18,0));
    INSERT INTO @line
    SELECT d.ProductDetailId, d.Quantity, g.Rec, g.Rec * d.UnitCost, 0
    FROM dbo.StockReceiptDetails d
    CROSS APPLY (SELECT ISNULL(SUM(l.GoodQty), 0) AS Rec FROM dbo.ReceiptDeliveryLines l
                 JOIN dbo.ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId
                 WHERE x.ReceiptId = d.ReceiptId AND x.Status = 'POSTED' AND l.ProductDetailId = d.ProductDetailId) g
    WHERE d.ReceiptId = @ReceiptId;

    DECLARE @value DECIMAL(18,0) = (SELECT SUM(Value) FROM @line);
    DECLARE @cost DECIMAL(18,0) = ISNULL((SELECT SUM(Amount) FROM dbo.ReceiptCosts WHERE ReceiptId = @ReceiptId), 0);
    DECLARE @short BIT = CASE WHEN EXISTS (SELECT 1 FROM @line WHERE Rec < Ordered) THEN 1 ELSE 0 END;
    DECLARE @defect BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.ReceiptDeliveryLines l JOIN dbo.ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId
                               WHERE x.ReceiptId = @ReceiptId AND x.Status = 'POSTED' AND l.DefectQty > 0) THEN 1 ELSE 0 END;

    /* Duyệt đóng thiếu theo đúng hạn mức của đợt; đủ hàng thì quản lý kho khóa */
    DECLARE @ordered DECIMAL(18,0) = (SELECT SUM(Quantity * UnitCost) FROM dbo.StockReceiptDetails WHERE ReceiptId = @ReceiptId);
    DECLARE @need VARCHAR(20) = CASE WHEN @short = 1 AND @ordered >= (SELECT SettingValue FROM dbo.AppSettings WHERE SettingKey = 'ApprovalLimit')
                                     THEN 'BOD' ELSE 'WAREHOUSE_MANAGER' END;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role IN (@need, 'BOD') AND IsActive = 1)
        THROW 50052, N'Bạn không có quyền khóa đợt này', 1;
    IF (@short = 1 OR @defect = 1) AND ISNULL(LTRIM(@Note), N'') = N''
        THROW 50053, N'Có hàng thiếu hoặc lỗi, phải ghi cách xử lý', 1;

    IF @value = 0
    BEGIN
        UPDATE dbo.StockReceipts SET Status = 'CANCELLED', ReviewNote = @Note WHERE ReceiptId = @ReceiptId;
    END
    ELSE
    BEGIN
        UPDATE @line SET Alloc = ROUND(CAST(@cost AS DECIMAL(28,6)) * Value / @value, 0);
        UPDATE @line SET Alloc = Alloc + @cost - (SELECT SUM(Alloc) FROM @line)   -- phần làm tròn
        WHERE ProductDetailId = (SELECT TOP 1 ProductDetailId FROM @line ORDER BY Value DESC, ProductDetailId);

        INSERT INTO dbo.CostAllocations (ReceiptId, ProductDetailId, ReceivedQty, GoodsValue, Allocated, AvgBefore, AvgAfter, Unabsorbed)
        SELECT @ReceiptId, l.ProductDetailId, l.Rec, l.Value, l.Alloc, pd.AvgCost,
               CASE WHEN s.Qty = 0 THEN pd.AvgCost
                    ELSE ROUND(pd.AvgCost + CAST(l.Alloc AS DECIMAL(28,6)) * k.Kept / l.Rec / s.Qty, 0) END,
               l.Alloc - ROUND(CAST(l.Alloc AS DECIMAL(28,6)) * k.Kept / l.Rec, 0)
        FROM @line l
        JOIN dbo.ProductDetails pd WITH (UPDLOCK) ON pd.ProductDetailId = l.ProductDetailId
        CROSS APPLY (SELECT pd.StockQuantity
            + ISNULL((SELECT SUM(b.Quantity) FROM dbo.BranchStocks b WHERE b.ProductDetailId = pd.ProductDetailId), 0)
            + ISNULL((SELECT SUM(td.Quantity) FROM dbo.StockTransferDetails td JOIN dbo.StockTransfers t ON t.TransferId = td.TransferId
                      WHERE t.Status = 'IN_TRANSIT' AND td.ProductDetailId = pd.ProductDetailId), 0) AS Qty) s
        CROSS APPLY (SELECT CASE WHEN s.Qty < l.Rec THEN s.Qty ELSE l.Rec END AS Kept) k
        WHERE l.Rec > 0;

        UPDATE pd SET AvgCost = a.AvgAfter
        FROM dbo.ProductDetails pd JOIN dbo.CostAllocations a ON a.ProductDetailId = pd.ProductDetailId
        WHERE a.ReceiptId = @ReceiptId;

        UPDATE dbo.StockReceipts
        SET Status = 'COMPLETED', CompletedAt = GETDATE(), ReviewNote = @Note, DueDate = @DueDate,
            PayableAmount = CASE WHEN ReceiptType = 'PRODUCTION' THEN 0 ELSE @value
                + ISNULL((SELECT SUM(Amount) FROM dbo.ReceiptCosts WHERE ReceiptId = @ReceiptId AND PaidToSupplier = 1), 0) END
        WHERE ReceiptId = @ReceiptId;
    END
    EXEC dbo.sp_AuditReceipt @StaffId, 'RECEIPT_LOCK', @ReceiptId, @Note;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_ReviewAdjustment @AdjustId INT, @StaffId INT, @Approve BIT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    DECLARE @r INT, @type VARCHAR(10), @pd INT, @qty INT, @amount DECIMAL(18,0), @creator INT;
    SELECT @r = ReceiptId, @type = AdjustType, @pd = ProductDetailId, @qty = Quantity, @amount = Amount, @creator = CreatedBy
    FROM dbo.ReceiptAdjustments WITH (UPDLOCK) WHERE AdjustId = @AdjustId AND Status = 'PENDING';
    IF @r IS NULL THROW 50080, N'Chứng từ đã được xử lý', 1;
    IF @creator = @StaffId THROW 50081, N'Người lập không tự duyệt', 1;

    DECLARE @value DECIMAL(18,0) = CASE WHEN @type = 'DEBT' THEN ABS(@amount)
        ELSE ABS(@qty) * ISNULL((SELECT AvgCost FROM dbo.ProductDetails WHERE ProductDetailId = @pd), 0) END;
    DECLARE @need VARCHAR(20) = CASE WHEN @value >= (SELECT SettingValue FROM dbo.AppSettings WHERE SettingKey = 'ApprovalLimit')
                                     THEN 'BOD' ELSE 'WAREHOUSE_MANAGER' END;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role IN (@need, 'BOD') AND IsActive = 1)
        THROW 50082, N'Chứng từ này không thuộc hạn mức duyệt của bạn', 1;

    UPDATE dbo.ReceiptAdjustments
    SET Status = CASE WHEN @Approve = 1 THEN 'APPROVED' ELSE 'REJECTED' END, ReviewedBy = @StaffId, ReviewedAt = GETDATE()
    WHERE AdjustId = @AdjustId;

    IF @Approve = 1 AND @type = 'STOCK'
    BEGIN
        DECLARE @log TABLE (Before INT, After INT);
        UPDATE dbo.ProductDetails SET StockQuantity = StockQuantity + @qty
        OUTPUT deleted.StockQuantity, inserted.StockQuantity INTO @log
        WHERE ProductDetailId = @pd AND StockQuantity + @qty >= 0;
        IF @@ROWCOUNT = 0 THROW 50083, N'Kho tổng không đủ để giảm', 1;
        INSERT INTO dbo.StockMovements (ProductDetailId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, Note, CreatedBy)
        SELECT @pd, 'ADJUST', @qty, Before, After, 'RECEIPT', @r, CONCAT(N'Điều chỉnh #', @AdjustId), @StaffId FROM @log;
    END
    IF @Approve = 1 AND @type = 'DEBT'
       AND EXISTS (SELECT 1 FROM dbo.vw_ReceiptDebt WHERE ReceiptId = @r AND Payable < Paid)
        THROW 50084, N'Công nợ sau điều chỉnh thấp hơn số đã trả', 1;

    DECLARE @detail NVARCHAR(200) = CONCAT(N'Điều chỉnh #', @AdjustId, N' ', @type, N' qty=', @qty, N' amount=', @amount, N' duyệt=', @Approve);
    EXEC dbo.sp_AuditReceipt @StaffId, 'ADJUST_REVIEW', @r, @detail;
    COMMIT;
END
GO

/* =====================================================================
   v27: CẤP HÀNG CHO CHI NHÁNH
   REQUESTED -> APPROVED (giữ hàng) -> IN_TRANSIT -> RECEIVED. Có thể REJECTED / CANCELLED.
   Quantity = số được duyệt (lúc mới xin = số xin).
   ===================================================================== */
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Transfers_Status' AND definition NOT LIKE '%REQUESTED%')
    ALTER TABLE dbo.StockTransfers DROP CONSTRAINT CK_Transfers_Status;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Transfers_Status')
    ALTER TABLE dbo.StockTransfers ADD CONSTRAINT CK_Transfers_Status
        CHECK (Status IN ('DRAFT', 'REQUESTED', 'APPROVED', 'IN_TRANSIT', 'RECEIVED', 'REJECTED', 'CANCELLED'));
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_STD_Qty' AND definition LIKE '%>(0)%')
BEGIN
    ALTER TABLE dbo.StockTransferDetails DROP CONSTRAINT CK_STD_Qty;
    ALTER TABLE dbo.StockTransferDetails ADD CONSTRAINT CK_STD_Qty CHECK (Quantity >= 0);
END
IF COL_LENGTH('dbo.StockTransferDetails', 'RequestedQty') IS NULL ALTER TABLE dbo.StockTransferDetails ADD RequestedQty INT NULL;
IF COL_LENGTH('dbo.StockTransferDetails', 'ReceivedQty')  IS NULL ALTER TABLE dbo.StockTransferDetails ADD ReceivedQty INT NULL;
IF COL_LENGTH('dbo.StockTransferDetails', 'DamagedQty')   IS NULL ALTER TABLE dbo.StockTransferDetails ADD DamagedQty INT NULL;
IF COL_LENGTH('dbo.StockTransfers', 'ReplyNote')   IS NULL ALTER TABLE dbo.StockTransfers ADD ReplyNote NVARCHAR(500) NULL;
IF COL_LENGTH('dbo.StockTransfers', 'ReceiveNote') IS NULL ALTER TABLE dbo.StockTransfers ADD ReceiveNote NVARCHAR(500) NULL;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ReviewSupply @TransferId INT, @StaffId INT, @Approve BIT, @Note NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role IN ('WAREHOUSE_MANAGER', 'BOD') AND IsActive = 1)
        THROW 50100, N'Bạn không có quyền duyệt cấp hàng', 1;
    BEGIN TRAN;
    UPDATE dbo.StockTransfers SET Status = CASE WHEN @Approve = 1 THEN 'APPROVED' ELSE 'REJECTED' END, ReplyNote = @Note
    WHERE TransferId = @TransferId AND Status = 'REQUESTED';
    IF @@ROWCOUNT = 0 THROW 50101, N'Yêu cầu đã được xử lý', 1;

    IF @Approve = 0 AND ISNULL(LTRIM(@Note), N'') = N'' THROW 50102, N'Phải ghi lý do từ chối', 1;
    IF @Approve = 1
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.StockTransferDetails WHERE TransferId = @TransferId AND Quantity > RequestedQty)
            THROW 50103, N'Không duyệt quá số xin', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.StockTransferDetails WHERE TransferId = @TransferId AND Quantity > 0)
            THROW 50104, N'Không duyệt đôi nào thì hãy bấm Từ chối', 1;
        IF EXISTS (SELECT 1 FROM dbo.StockTransferDetails WHERE TransferId = @TransferId AND Quantity < RequestedQty)
           AND ISNULL(LTRIM(@Note), N'') = N''
            THROW 50105, N'Duyệt một phần phải ghi lý do', 1;

        /* khóa dòng tồn để 2 người duyệt cùng lúc không giữ trùng */
        UPDATE pd SET StockQuantity = pd.StockQuantity FROM dbo.ProductDetails pd
        JOIN dbo.StockTransferDetails d ON d.ProductDetailId = pd.ProductDetailId WHERE d.TransferId = @TransferId;

        IF EXISTS (SELECT 1 FROM dbo.StockTransferDetails d
                   JOIN dbo.ProductDetails pd ON pd.ProductDetailId = d.ProductDetailId
                   WHERE d.TransferId = @TransferId AND pd.StockQuantity <
                       (SELECT SUM(x.Quantity) FROM dbo.StockTransferDetails x
                        JOIN dbo.StockTransfers t ON t.TransferId = x.TransferId
                        WHERE t.Status = 'APPROVED' AND x.ProductDetailId = d.ProductDetailId))
            THROW 50106, N'Kho không đủ hàng khả dụng (đã trừ phần đang giữ)', 1;
    END
    INSERT INTO dbo.AuditLogs (AccountId, Username, Role, Action, Target, Detail)
    SELECT AccountId, Username, Role, 'SUPPLY_REVIEW', CONCAT(N'Transfer #', @TransferId), @Note
    FROM dbo.Accounts WHERE AccountId = @StaffId;
    COMMIT;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_ShipTransfer @TransferId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = 'WAREHOUSE' AND IsActive = 1)
        THROW 50107, N'Chỉ nhân viên kho được xuất hàng', 1;
    BEGIN TRAN;
    UPDATE dbo.StockTransfers SET Status = 'IN_TRANSIT', ShippedBy = @StaffId, ShippedAt = GETDATE()
    WHERE TransferId = @TransferId AND Status = 'APPROVED';
    IF @@ROWCOUNT = 0 THROW 50010, N'Phiếu chưa được duyệt hoặc đã xuất', 1;

    DECLARE @lines INT = (SELECT COUNT(*) FROM dbo.StockTransferDetails WHERE TransferId = @TransferId AND Quantity > 0);
    DECLARE @log TABLE (ProductDetailId INT, Qty INT, Before INT, After INT);
    UPDATE pd SET StockQuantity = pd.StockQuantity - d.Quantity
    OUTPUT inserted.ProductDetailId, d.Quantity, deleted.StockQuantity, inserted.StockQuantity INTO @log
    FROM dbo.ProductDetails pd
    JOIN dbo.StockTransferDetails d ON d.ProductDetailId = pd.ProductDetailId
    WHERE d.TransferId = @TransferId AND d.Quantity > 0 AND pd.StockQuantity >= d.Quantity;
    IF @@ROWCOUNT <> @lines THROW 50012, N'Kho tổng không đủ hàng', 1;

    INSERT INTO dbo.StockMovements (ProductDetailId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, CreatedBy)
    SELECT ProductDetailId, 'TRANSFER_OUT', -Qty, Before, After, 'TRANSFER', @TransferId, @StaffId FROM @log;
    COMMIT;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_ReceiveTransfer @TransferId INT, @StaffId INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @branch INT = (SELECT BranchId FROM dbo.Accounts WHERE AccountId = @StaffId AND Role = 'CENTER_MANAGER' AND IsActive = 1);
    IF @branch IS NULL THROW 50108, N'Chỉ quản lý chi nhánh được nhận hàng', 1;
    BEGIN TRAN;
    UPDATE dbo.StockTransfers SET Status = 'RECEIVED', ReceivedBy = @StaffId, ReceivedAt = GETDATE()
    WHERE TransferId = @TransferId AND BranchId = @branch AND Status = 'IN_TRANSIT';
    IF @@ROWCOUNT = 0 THROW 50013, N'Phiếu không chờ nhận ở chi nhánh bạn', 1;

    IF EXISTS (SELECT 1 FROM dbo.StockTransferDetails WHERE TransferId = @TransferId
               AND (ISNULL(ReceivedQty, -1) < 0 OR ISNULL(DamagedQty, -1) < 0 OR ReceivedQty + DamagedQty > Quantity))
        THROW 50109, N'Số đạt + hỏng không được vượt số đã xuất', 1;
    IF EXISTS (SELECT 1 FROM dbo.StockTransferDetails WHERE TransferId = @TransferId AND ReceivedQty < Quantity)
       AND EXISTS (SELECT 1 FROM dbo.StockTransfers WHERE TransferId = @TransferId AND ISNULL(LTRIM(ReceiveNote), N'') = N'')
        THROW 50110, N'Có hàng thiếu hoặc hỏng, phải ghi chú', 1;

    INSERT INTO dbo.BranchStocks (BranchId, ProductDetailId, Quantity)
    SELECT @branch, d.ProductDetailId, 0 FROM dbo.StockTransferDetails d
    WHERE d.TransferId = @TransferId AND d.ReceivedQty > 0
      AND NOT EXISTS (SELECT 1 FROM dbo.BranchStocks b WITH (UPDLOCK, HOLDLOCK)
                      WHERE b.BranchId = @branch AND b.ProductDetailId = d.ProductDetailId);

    DECLARE @log TABLE (ProductDetailId INT, Qty INT, Before INT, After INT);
    UPDATE b SET Quantity = b.Quantity + d.ReceivedQty
    OUTPUT inserted.ProductDetailId, d.ReceivedQty, deleted.Quantity, inserted.Quantity INTO @log
    FROM dbo.BranchStocks b JOIN dbo.StockTransferDetails d ON d.ProductDetailId = b.ProductDetailId
    WHERE d.TransferId = @TransferId AND b.BranchId = @branch AND d.ReceivedQty > 0;

    INSERT INTO dbo.StockMovements (ProductDetailId, BranchId, MovementType, Quantity, StockBefore, StockAfter, RefType, RefId, CreatedBy)
    SELECT ProductDetailId, @branch, 'TRANSFER_IN', Qty, Before, After, 'TRANSFER', @TransferId, @StaffId FROM @log;
    COMMIT;
END
GO

/* =====================================================================
   v28: CHẶN LẤY MẤT HÀNG ĐANG GIỮ
   Phiếu cấp hàng APPROVED = đang giữ; không trừ kho tổng thấp hơn số đang giữ.
   ===================================================================== */
CREATE OR ALTER TRIGGER dbo.trg_ProductDetails_Hold ON dbo.ProductDetails AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(StockQuantity) AND EXISTS (
        SELECT 1 FROM inserted i
        JOIN deleted d ON d.ProductDetailId = i.ProductDetailId
        CROSS APPLY (SELECT SUM(x.Quantity) AS Held
                     FROM dbo.StockTransferDetails x
                     JOIN dbo.StockTransfers t ON t.TransferId = x.TransferId
                     WHERE t.Status = 'APPROVED' AND x.ProductDetailId = i.ProductDetailId) h
        WHERE i.StockQuantity < d.StockQuantity AND i.StockQuantity < h.Held)
        THROW 50120, N'Không đủ hàng: số còn lại đang được giữ để cấp cho chi nhánh', 1;
END
GO

/* =====================================================================
   v29: ỨNG VIÊN  PENDING -> APPROVED -> CREATED, hoặc REJECTED
   ===================================================================== */
IF OBJECT_ID('dbo.JobApplications', 'U') IS NULL
CREATE TABLE dbo.JobApplications (
    ApplicationId INT IDENTITY(1,1) PRIMARY KEY,
    Email         NVARCHAR(100) NOT NULL,
    Note          NVARCHAR(500) NOT NULL,
    Status        VARCHAR(10)   NOT NULL DEFAULT 'PENDING',
    ReviewedBy    INT           NULL REFERENCES dbo.Accounts(AccountId),
    ReviewedAt    DATETIME      NULL,
    AccountId     INT           NULL REFERENCES dbo.Accounts(AccountId),  -- tài khoản đã tạo
    CreatedAt     DATETIME      NOT NULL DEFAULT GETDATE()
);
GO
-- bỏ ràng buộc trạng thái cũ (thiếu CREATED) rồi tạo lại
DECLARE @ck SYSNAME = (SELECT name FROM sys.check_constraints
    WHERE parent_object_id = OBJECT_ID('dbo.JobApplications') AND definition LIKE '%PENDING%');
IF @ck IS NOT NULL EXEC('ALTER TABLE dbo.JobApplications DROP CONSTRAINT ' + @ck);
ALTER TABLE dbo.JobApplications ADD CONSTRAINT CK_JobApplications_Status
    CHECK (Status IN ('PENDING', 'APPROVED', 'CREATED', 'REJECTED'));
GO
-- mỗi email chỉ có 1 đơn đang xử lý
DROP INDEX IF EXISTS UX_JobApplications_Pending ON dbo.JobApplications;
CREATE UNIQUE INDEX UX_JobApplications_Pending
    ON dbo.JobApplications(Email) WHERE Status IN ('PENDING', 'APPROVED');
GO
IF COL_LENGTH('dbo.Accounts', 'MustChangePassword') IS NULL
    ALTER TABLE dbo.Accounts ADD MustChangePassword BIT NOT NULL
        CONSTRAINT DF_Accounts_MustChange DEFAULT 0;
GO

/* =====================================================================
   BỔ SUNG: cột email công ty (mỗi email công ty chỉ thuộc 1 tài khoản)
   ===================================================================== */
IF COL_LENGTH('dbo.Accounts', 'CompanyEmail') IS NULL
    ALTER TABLE dbo.Accounts ADD CompanyEmail NVARCHAR(100) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'UX_Accounts_CompanyEmail' AND object_id = OBJECT_ID('dbo.Accounts'))
    CREATE UNIQUE INDEX UX_Accounts_CompanyEmail
        ON dbo.Accounts (CompanyEmail) WHERE CompanyEmail IS NOT NULL;
GO

/* =====================================================================
   NHẬP THỬ 50 đôi AD-0001-42, giá nhập 900.000 (dữ liệu test)
   Đi đúng quy trình: lập -> gửi duyệt -> duyệt -> kiểm nhận -> xác nhận -> khóa đợt.
   - Đợt mua tối thiểu 50 đôi (AppSettings.MinPurchaseQty).
   - Chỉ chạy khi SKU AD-0001-42 đã tồn tại và chưa có phiếu PN-TEST-001.
   - Chạy lại file không bị cộng tồn lần 2.
   ===================================================================== */
SET XACT_ABORT ON;
DECLARE @staff INT = (SELECT AccountId FROM dbo.Accounts WHERE Username = N'warehouse');
DECLARE @boss  INT = (SELECT AccountId FROM dbo.Accounts WHERE Username = N'truongkho');
DECLARE @size  INT = (SELECT ProductDetailId FROM dbo.ProductDetails WHERE Sku = 'AD-0001-42');

IF EXISTS (SELECT 1 FROM dbo.StockReceipts WHERE ReceiptCode = 'PN-TEST-001')
    PRINT N'Bỏ qua nhập thử: phiếu PN-TEST-001 đã có.';
ELSE IF @size IS NULL
    PRINT N'Bỏ qua nhập thử: chưa có SKU AD-0001-42. Thêm sản phẩm rồi chạy lại đoạn này.';
ELSE
BEGIN
    BEGIN TRAN;

    INSERT INTO dbo.StockReceipts (ReceiptCode, CreatedBy, Note)
    VALUES ('PN-TEST-001', @staff, N'Nhập thử');
    DECLARE @receipt INT = SCOPE_IDENTITY();

    INSERT INTO dbo.StockReceiptDetails (ReceiptId, ProductDetailId, Quantity, UnitCost)
    VALUES (@receipt, @size, 50, 900000);

    EXEC dbo.sp_SubmitReceipt @receipt, @staff;
    EXEC dbo.sp_ReviewReceipt @receipt, @boss, 'APPROVED', NULL;

    INSERT INTO dbo.ReceiptDeliveries (ReceiptId, ReceivedBy) VALUES (@receipt, @staff);
    DECLARE @delivery INT = SCOPE_IDENTITY();
    INSERT INTO dbo.ReceiptDeliveryLines (DeliveryId, ProductDetailId, GoodQty, DefectQty)
    VALUES (@delivery, @size, 50, 0);

    EXEC dbo.sp_PostDelivery @delivery, @boss;
    EXEC dbo.sp_LockReceipt @receipt, @boss, NULL, NULL;

    COMMIT;
END
SET XACT_ABORT OFF;
GO

/* =====================================================
   18. VERIFICATION QUERIES
   (the Password column is not selected on purpose)
   ===================================================== */
SELECT 'Accounts' AS TableName, COUNT(*) AS TotalRows FROM dbo.Accounts
UNION ALL SELECT 'Branches',            COUNT(*) FROM dbo.Branches
UNION ALL SELECT 'Categories',          COUNT(*) FROM dbo.Categories
UNION ALL SELECT 'Products',            COUNT(*) FROM dbo.Products
UNION ALL SELECT 'ProductDetails',      COUNT(*) FROM dbo.ProductDetails
UNION ALL SELECT 'ProductImages',       COUNT(*) FROM dbo.ProductImages
UNION ALL SELECT 'Lookbooks',           COUNT(*) FROM dbo.Lookbooks
UNION ALL SELECT 'LookbookItems',       COUNT(*) FROM dbo.LookbookItems
UNION ALL SELECT 'LookbookProducts',    COUNT(*) FROM dbo.LookbookProducts
UNION ALL SELECT 'LookbookHighlights',  COUNT(*) FROM dbo.LookbookHighlights
UNION ALL SELECT 'CartItems',           COUNT(*) FROM dbo.CartItems
UNION ALL SELECT 'Orders',              COUNT(*) FROM dbo.Orders
UNION ALL SELECT 'OrderDetails',        COUNT(*) FROM dbo.OrderDetails
UNION ALL SELECT 'Reviews',             COUNT(*) FROM dbo.Reviews
UNION ALL SELECT 'SitePages',           COUNT(*) FROM dbo.SitePages
UNION ALL SELECT 'Tickets',             COUNT(*) FROM dbo.Tickets
UNION ALL SELECT 'AuditLogs',           COUNT(*) FROM dbo.AuditLogs
UNION ALL SELECT 'Suppliers',           COUNT(*) FROM dbo.Suppliers
UNION ALL SELECT 'StockReceipts',       COUNT(*) FROM dbo.StockReceipts
UNION ALL SELECT 'StockReceiptDetails', COUNT(*) FROM dbo.StockReceiptDetails
UNION ALL SELECT 'StockMovements',      COUNT(*) FROM dbo.StockMovements
UNION ALL SELECT 'Coupons',             COUNT(*) FROM dbo.Coupons
UNION ALL SELECT 'CouponUsages',        COUNT(*) FROM dbo.CouponUsages
UNION ALL SELECT 'Vouchers',            COUNT(*) FROM dbo.Vouchers
UNION ALL SELECT 'VoucherUsages',       COUNT(*) FROM dbo.VoucherUsages
UNION ALL SELECT 'Blogs',               COUNT(*) FROM dbo.Blogs
UNION ALL SELECT 'MomoWallets',         COUNT(*) FROM dbo.MomoWallets
UNION ALL SELECT 'MomoTransactions',    COUNT(*) FROM dbo.MomoTransactions
UNION ALL SELECT 'HeroSlides',          COUNT(*) FROM dbo.HeroSlides
UNION ALL SELECT 'HeroTickers',         COUNT(*) FROM dbo.HeroTickers
UNION ALL SELECT 'BranchStocks',        COUNT(*) FROM dbo.BranchStocks
UNION ALL SELECT 'StockTransfers',      COUNT(*) FROM dbo.StockTransfers
UNION ALL SELECT 'StockTransferDetails',COUNT(*) FROM dbo.StockTransferDetails
UNION ALL SELECT 'AppSettings', COUNT(*) FROM dbo.AppSettings
UNION ALL SELECT 'ReceiptDeliveries', COUNT(*) FROM dbo.ReceiptDeliveries
UNION ALL SELECT 'ReceiptDeliveryLines', COUNT(*) FROM dbo.ReceiptDeliveryLines
UNION ALL SELECT 'ReceiptCosts', COUNT(*) FROM dbo.ReceiptCosts
UNION ALL SELECT 'CostAllocations', COUNT(*) FROM dbo.CostAllocations
UNION ALL SELECT 'SupplierPayments', COUNT(*) FROM dbo.SupplierPayments
UNION ALL SELECT 'ReceiptAdjustments', COUNT(*) FROM dbo.ReceiptAdjustments
UNION ALL SELECT 'JobApplications', COUNT(*) FROM dbo.JobApplications;

SELECT * FROM dbo.vw_ProductCards;
SELECT TOP 5 * FROM dbo.vw_BestSellingProducts ORDER BY TotalSold DESC;
SELECT * FROM dbo.vw_LookbookDetail ORDER BY LookbookSortOrder, ItemSortOrder;
SELECT * FROM dbo.vw_LookbookProducts ORDER BY LookbookId, SortOrder, ProductId;
SELECT LookbookId, Title, Slug, Status, IsActive, IsFeatured, PublishAt, UnpublishAt FROM dbo.Lookbooks ORDER BY SortOrder;
SELECT * FROM dbo.vw_LookbookPublic ORDER BY SortOrder;
SELECT * FROM dbo.LookbookHighlights ORDER BY LookbookId, SortOrder;
SELECT CategoryId, CategoryName, ParentId, SkuPrefix FROM dbo.Categories ORDER BY CategoryId;
SELECT ProductId, ProductName, ProductCode FROM dbo.Products ORDER BY ProductId;
SELECT ProductDetailId, ProductId, Size, Sku, StockQuantity FROM dbo.ProductDetails ORDER BY ProductId, Size;
SELECT * FROM dbo.vw_StockOverview ORDER BY ProductName, Size;
SELECT * FROM dbo.vw_StockReceiptSummary ORDER BY CreatedAt DESC;
SELECT TOP 50 * FROM dbo.vw_StockMovementDetail ORDER BY CreatedAt DESC;
SELECT * FROM dbo.vw_CouponSummary ORDER BY CreatedAt DESC;
SELECT * FROM dbo.vw_VoucherDetail ORDER BY CreatedAt DESC;
SELECT TOP 50 OrderId, Username, Status, PaymentMethod, PaymentStatus, PaidAt, TotalAmount, CreatedAt FROM dbo.vw_OrderSummary ORDER BY CreatedAt DESC;
SELECT TOP 50 * FROM dbo.vw_ReviewAdmin ORDER BY CreatedAt DESC;
SELECT TOP 50 * FROM dbo.MomoTransactions ORDER BY CreatedAt DESC;
SELECT BlogId, Title, Slug, IsPublished, CreatedAt FROM dbo.Blogs ORDER BY CreatedAt DESC;
SELECT AccountId, Username, Email, Role, BranchId, ManagerId, IsActive, CreatedAt FROM dbo.Accounts ORDER BY AccountId;
SELECT PageId, Slug, Title, FooterGroup, SortOrder, IsActive FROM dbo.SitePages ORDER BY FooterGroup DESC, SortOrder;
SELECT * FROM dbo.HeroSlides ORDER BY SortOrder;
SELECT * FROM dbo.HeroTickers ORDER BY SortOrder;
GO
SELECT CategoryId, CategoryName, ParentId, SkuPrefix FROM dbo.Categories;
SELECT ProductId, ProductName, ProductCode FROM dbo.Products;
SELECT ProductDetailId, Size, Sku FROM dbo.ProductDetails;
GO

/* =====================================================================
   KIỂM TRA CÁC BẢN ĐÃ CHẠY (chỉ đọc, không sửa dữ liệu)
   ===================================================================== */
USE Poly_Sneaker;
SELECT v.Ban, CASE WHEN v.Ok IS NULL THEN N'CHƯA chạy' ELSE N'Đã chạy' END AS TrangThai
FROM (VALUES
  ('v19', CAST(COL_LENGTH('dbo.Orders', 'SaleChannel') AS INT)),
  ('v20', OBJECT_ID('dbo.BranchStocks')),
  ('v21', CAST(COL_LENGTH('dbo.ProductDetails', 'AvgCost') AS INT)),
  ('v22', OBJECT_ID('dbo.ReceiptDeliveries')),
  ('v23', OBJECT_ID('dbo.SupplierPayments')),
  ('v24', OBJECT_ID('dbo.ReceiptAdjustments')),
  ('v25', (SELECT 1 FROM sys.indexes WHERE name = 'UX_Accounts_OneManagerPerBranch' AND filter_definition LIKE '%IsActive%')),
  ('v26', (SELECT 1 WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.sp_PostDelivery')) LIKE '%''BOD''%')),
  ('v27', CAST(COL_LENGTH('dbo.StockTransferDetails', 'RequestedQty') AS INT)),
  ('v28', OBJECT_ID('dbo.trg_ProductDetails_Hold')),
  ('v29', OBJECT_ID('dbo.CK_JobApplications_Status'))
) AS v(Ban, Ok);
GO