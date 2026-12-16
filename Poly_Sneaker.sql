/* =====================================================================
   POLY_SNEAKER - FULL DATABASE SCRIPT v16 (SQL Server 2016 SP1+)
   - Safe to re-run: tables are created only if missing, so existing
     accounts / products / orders / pages are NEVER dropped.
   - Seed data is idempotent (no duplicates when run again).
   - Wipe everything: uncomment the RESET block right below first.
   - Run in SSMS, or sqlcmd with -I (needed for the filtered index).

   v3: added dbo.SitePages (footer pages edited by admin: Dịch Vụ / Chính Sách)
   v4: ProductDetails has new columns Material + Specifications (under Description);
       Categories and Products are no longer seeded (start EMPTY).
   v5: added dbo.LookbookProducts (Bộ sưu tập <-> Sản phẩm, nhiều-nhiều) and
       dbo.vw_LookbookProducts.
   v6: PHÂN QUYỀN NỘI BỘ (chỉ THÊM, không đổi chức năng cũ)
       - Role mở rộng: BOD, ADMIN, WAREHOUSE, CENTER_MANAGER, SALES, CUSTOMER
       - Thêm dbo.Branches, Accounts.BranchId / ManagerId
       - Thêm dbo.Tickets (gửi BOD duyệt) và dbo.AuditLogs (nhật ký thao tác)
       - Seed BOD + Kho dùng chung theo ca
   v7: KHO (WAREHOUSE) - chỉ THÊM, không đổi chức năng cũ
       - Thêm dbo.Suppliers (nhà cung cấp)
       - Thêm dbo.StockReceipts + dbo.StockReceiptDetails (phiếu nhập kho)
       - Thêm dbo.StockMovements (sổ cái biến động tồn kho)
       - Thêm view: vw_StockOverview, vw_StockMovementDetail, vw_StockReceiptSummary
       - Tồn kho vẫn là ProductDetails.StockQuantity (không đổi)

   v8: VOUCHER + COUPON - chỉ THÊM, không đổi chức năng cũ
       - dbo.Coupons       : mã giảm giá công khai, ai cũng dùng được (có giới hạn TỔNG lượt)
       - dbo.CouponUsages  : lịch sử mỗi lần dùng coupon (theo tài khoản + đơn hàng)
       - dbo.Vouchers      : voucher (xem v11: dùng chung cho tất cả tài khoản hoặc riêng 1 tài khoản)
       - Orders thêm 3 cột: DiscountAmount, CouponCode, VoucherCode (snapshot, mặc định 0/NULL)
       - View: vw_CouponSummary, vw_VoucherDetail

   v9: THANH TOÁN ĐƠN HÀNG - chỉ THÊM, không đổi chức năng cũ
       - Orders thêm 3 cột: PaymentStatus (UNPAID / PAID), PaidAt, PaidBy
       - Quy tắc: khách đặt hàng -> PaymentStatus = UNPAID, CHƯA trừ tồn kho.
         Khi khách đã trả tiền, admin bấm "Thanh toán thành công" -> PaymentStatus = PAID,
         lúc đó mới trừ ProductDetails.StockQuantity theo số lượng khách đặt
         (và ghi 1 dòng StockMovements loại OUT_SALE cho mỗi size).
       - Hủy đơn đã PAID thì cộng tồn kho lại (StockMovements loại CANCEL_RETURN).
       - Đơn cũ đã COMPLETED được đánh dấu PAID để không bị trừ kho lần nữa.
       - vw_OrderSummary thêm PaymentStatus, PaidAt, Note, DiscountAmount, CouponCode, VoucherCode.

   v10: BLOG (Bài viết) - chỉ THÊM, không đổi chức năng cũ
       - dbo.Blogs : bài viết do admin đăng, khách xem ở /blog/<slug>
       - IsPublished = 0 là bản nháp (chỉ admin thấy)

   v11: VOUCHER DÙNG CHUNG CHO TẤT CẢ TÀI KHOẢN - chỉ THÊM, dữ liệu cũ giữ nguyên
       - Vouchers.AccountId cho phép NULL:
           NULL     = voucher cho TẤT CẢ tài khoản (mỗi tài khoản dùng 1 lần)
           có giá trị = voucher riêng của tài khoản đó (như cũ, dùng 1 lần)
       - Thêm dbo.VoucherUsages: ghi tài khoản nào đã dùng voucher dùng chung, ở đơn nào
         (UNIQUE VoucherId + AccountId => mỗi tài khoản 1 lần; hủy đơn thì xóa dòng để trả lượt).
       - vw_VoucherDetail đổi JOIN thành LEFT JOIN (voucher dùng chung không có chủ) + thêm cột Scope.
       - Coupon = khuyến mãi theo chiến dịch (giới hạn TỔNG lượt toàn shop).
         Voucher = ưu đãi mỗi tài khoản 1 lần, không giới hạn tổng.
         Cả hai: tới StartsAt tự hiện cho khách, quá ExpiresAt tự hiện "Hết hạn".

   v12: GOM VỀ 1 GIÁ DUY NHẤT (theo yêu cầu khách hàng)
       - Products: BỎ cột OriginalPrice (giá gốc) và DiscountPercent (% giảm tự tính).
         SalePrice giữ nguyên tên, nay là GIÁ DUY NHẤT của sản phẩm.
       - CK_Products_Price chỉ còn: SalePrice >= 0.
       - Viết lại 3 view đang dùng 2 cột trên: vw_ProductCards, vw_LookbookDetail, vw_LookbookProducts.
       - DB cũ: tự migrate khi chạy script (giữ nguyên SalePrice). Giá gốc cũ được sao lưu
         vào bảng dbo.Products_BackupPrice (ProductId, OriginalPrice, SalePrice) trước khi xóa cột.
       - Code Java/JSP phải bỏ originalPrice / discountPercent (xem ghi chú cuối file).
       - Products thêm cột Audience: ADULT = giày người lớn (mặc định, sản phẩm cũ đều là ADULT)
                                     KIDS  = giày trẻ em. Danh mục vẫn theo hãng (Nike Jordan...),
         Audience chỉ phân biệt bản người lớn / bản Kids của cùng một hãng.
         (Tên sản phẩm vẫn không được trùng: bản Kids nên có chữ "Kids" trong tên.)
       - Products BỎ cột Badge (nhãn tự gõ). Nhãn "Bán chạy" / "Được yêu thích" nay do code tự tính
         từ ProductDetails.SoldQuantity (đơn đã thanh toán) và Products.AvgRating / ReviewCount.
         Nhãn cũ được sao lưu vào dbo.Products_BackupBadge trước khi xóa cột.

   v13: QUẢN LÝ ĐÁNH GIÁ SẢN PHẨM - chỉ THÊM, dữ liệu cũ giữ nguyên
       - Reviews thêm 4 cột:
           IsVisible  : 1 = hiện, 0 = admin đã ẩn (đánh giá bị ẩn KHÔNG tính vào điểm trung bình)
           AdminReply : shop trả lời đánh giá
           RepliedAt  : thời điểm shop trả lời
           UpdatedAt  : lần khách sửa đánh giá gần nhất
       - Thêm dbo.sp_RefreshProductRating(@ProductId): tính lại Products.AvgRating + ReviewCount
         (chỉ đếm đánh giá đang hiện). App gọi sau mỗi lần thêm / sửa / xóa / ẩn / hiện đánh giá.
       - Thêm view dbo.vw_ReviewAdmin (trang admin: đánh giá kèm tên sản phẩm + tài khoản).
       - Thêm index IX_Reviews_Product_Visible.
       - Script tự đồng bộ lại AvgRating / ReviewCount cho dữ liệu hiện có (chạy lại nhiều lần vẫn an toàn).

   v14: CHO PHÉP 1 TÀI KHOẢN ĐÁNH GIÁ NHIỀU LẦN CHO CÙNG 1 SẢN PHẨM - chỉ BỎ ràng buộc, dữ liệu cũ giữ nguyên
       - Bỏ UNIQUE (ProductId, AccountId) trên dbo.Reviews (UQ_Reviews_Product_Account).
         Khách muốn đánh giá bao nhiêu lần cũng được, mỗi lần là 1 dòng riêng với CreatedAt riêng.
       - sp_RefreshProductRating không đổi: mỗi đánh giá đang hiện (IsVisible = 1) đều được tính vào điểm trung bình.
       - Admin vẫn có thể ẩn đánh giá bất kỳ (IsVisible = 0) nếu bị spam.
       - Code Java: bỏ kiểm tra "đã đánh giá rồi" (xem ghi chú cuối file).

   v15: VÍ MOMO GIẢ LẬP - chỉ THÊM, dữ liệu cũ giữ nguyên
       - Orders.PaymentMethod cho phép thêm 'MOMO' (COD / BANK / MOMO).
       - Thêm dbo.MomoWallets: mỗi tài khoản 1 ví, tạo lần đầu vào trang MoMo với 100.000.000đ (100 triệu).
       - Thêm dbo.MomoTransactions: sổ giao dịch ví (PAY / REFUND / TOPUP), Amount có dấu
         (PAY là số âm, REFUND / TOPUP là số dương), mỗi giao dịch có mã giả TransCode.
       - TransCode dài tối đa 40 ký tự (DB cũ tự nới từ 30 lên 40); số dư mặc định của ví mới là 100.000.000đ
         (DB cũ tự đổi mặc định; ví đã tạo trước đó giữ nguyên số dư, xem lệnh UPDATE tùy chọn ở mục 10h).
       - Xóa tài khoản thì ví bị xóa theo (ON DELETE CASCADE); đơn hàng thì KHÔNG cascade.
       - Code Java: xem ghi chú v15 cuối file.

   v16: QUẢN LÝ BANNER TRANG CHỦ - chỉ THÊM, dữ liệu cũ giữ nguyên
       - Thêm dbo.HeroSlides : các slide của slideshow đầu trang chủ (ảnh, chữ, nút, màu)
       - Thêm dbo.HeroTickers: các dòng chữ chạy ở đáy banner
       - Dữ liệu mẫu chỉ được thêm khi bảng còn trống (3 slide + 4 dòng chữ chạy),
         nội dung giống y hệt slideshow đang chạy nên trang chủ không bị đổi giao diện.
       - Xem mục 10i và 17.

   Default logins after running:
     admin       / admin123      (plain text on purpose, owner-only account)
     customer01  / customer123   (BCrypt hash)
     bod         / Bod@PolySneaker2026   (BCrypt hash)  <- ĐỔI MẬT KHẨU khi dùng thật
     kho.tong    / Kho@PolySneaker2026   (BCrypt hash)  <- ĐỔI MẬT KHẨU khi dùng thật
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
IF OBJECT_ID('dbo.LookbookProducts', 'U')       IS NOT NULL DROP TABLE dbo.LookbookProducts;
IF OBJECT_ID('dbo.LookbookItems', 'U')          IS NOT NULL DROP TABLE dbo.LookbookItems;
IF OBJECT_ID('dbo.Lookbooks', 'U')              IS NOT NULL DROP TABLE dbo.Lookbooks;
IF OBJECT_ID('dbo.ProductImages', 'U')          IS NOT NULL DROP TABLE dbo.ProductImages;
IF OBJECT_ID('dbo.ProductDetails', 'U')         IS NOT NULL DROP TABLE dbo.ProductDetails;
IF OBJECT_ID('dbo.Products_BackupBadge', 'U')   IS NOT NULL DROP TABLE dbo.Products_BackupBadge;
IF OBJECT_ID('dbo.Products_BackupPrice', 'U')   IS NOT NULL DROP TABLE dbo.Products_BackupPrice;
IF OBJECT_ID('dbo.Products', 'U')               IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID('dbo.Categories', 'U')             IS NOT NULL DROP TABLE dbo.Categories;
IF OBJECT_ID('dbo.Accounts', 'U')               IS NOT NULL DROP TABLE dbo.Accounts;
IF OBJECT_ID('dbo.Branches', 'U')               IS NOT NULL DROP TABLE dbo.Branches;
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
   6. LOOKBOOK
   - Lookbooks        : one collection / outfit story (vd: Thu Đông, Mới ra mắt)
   - LookbookItems    : photos, each can be tagged with a product
   - LookbookProducts : products that belong to a collection (many-to-many)
                        One product can be in many collections, one collection
                        can have many products. Admin picks them in the form.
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
GO

/* =====================================================
   12. ACCOUNTS SEED
   - ADMIN: plain-text password by design (owner-only account).
     * No admin yet            -> create with password admin123
     * Admin still has the old placeholder -> set to admin123
     * Admin already has a real password / BCrypt hash -> left untouched
   - customer01: BCrypt hash of "customer123" (for testing login/cart/order)
   - bod / kho (v6): BCrypt hash of "Bod@PolySneaker2026" / "Kho@PolySneaker2026"
     (kho là tài khoản dùng chung theo ca; BOD cấp quyền sử dụng)
   ===================================================== */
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
            N'$2a$10$sfPbIG7CU5NynIlf14lO9OKyssWd6uRfHIYxUSP65vXqcad0g6ju6',
            N'bod@polysneaker.net.vn', 'BOD', N'Ban Giám Đốc');

IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE Username = N'kho.tong')
    INSERT INTO dbo.Accounts (Username, Password, Email, Role, FullName)
    VALUES (N'kho.tong',
            N'$2a$10$id5SIobhZuxbDiyAZcwMTO9pW4u39CILKr1NckIEcX4.khb1Lk4/K',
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
   ===================================================== */
IF NOT EXISTS (SELECT 1 FROM dbo.Lookbooks WHERE Title = N'Amber Street')
    INSERT INTO dbo.Lookbooks (Title, Description, CoverImageUrl, SortOrder)
    VALUES (N'Amber Street', N'Phối đồ đường phố với tông cam hổ phách.', N'lookbook-amber-cover.jpg', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Lookbooks WHERE Title = N'Daily Run')
    INSERT INTO dbo.Lookbooks (Title, Description, CoverImageUrl, SortOrder)
    VALUES (N'Daily Run', N'Nhẹ, êm và gọn cho những buổi chạy mỗi ngày.', N'lookbook-run-cover.jpg', 2);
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
UNION ALL SELECT 'HeroTickers',         COUNT(*) FROM dbo.HeroTickers;

SELECT * FROM dbo.vw_ProductCards;
SELECT TOP 5 * FROM dbo.vw_BestSellingProducts ORDER BY TotalSold DESC;
SELECT * FROM dbo.vw_LookbookDetail ORDER BY LookbookSortOrder, ItemSortOrder;
SELECT * FROM dbo.vw_LookbookProducts ORDER BY LookbookId, SortOrder, ProductId;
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

/* =====================================================
   GHI CHÚ v12 - CODE PHẢI SỬA THEO (Java / JSP)
   - Entity Product: xóa field originalPrice và discountPercent, giữ salePrice.
   - ProductForm / DTO: xóa originalPrice. Form chỉ gửi salePrice.
   - ProductService: bỏ kiểm tra "giá bán phải <= giá gốc" nếu có.
   - JSP có hiện giá gạch ngang / "-30%": bỏ ${p.originalPrice}, ${p.discountPercent}
     (trang chủ, shop, chi tiết sản phẩm, bộ sưu tập, admin products).
   - Nếu ở trang quản trị đã dùng ô ẩn originalPrice (bản tạm), có thể xóa ô ẩn + đoạn JS đồng bộ.
   - Cột mới Audience (ADULT / KIDS): thêm field audience vào Product, ProductForm; form sản phẩm có ô
     "Đối tượng"; trang /shop có bộ lọc ?audience=KIDS; header có mục "Giày trẻ em".
   - Badge tự động: bỏ field badge khỏi Product, ProductForm; bỏ ô "Nhãn" ở product-form.jsp.
     Product.getBadge() trả về nhãn tính từ số đã bán + điểm đánh giá nên ${p.badge} trong JSP vẫn dùng được.

   GHI CHÚ v13 - CODE PHẢI SỬA THEO (Java / JSP)
   - Entity Review: thêm isVisible (boolean), adminReply (String), repliedAt, updatedAt (LocalDateTime).
   - Trang chi tiết sản phẩm: chỉ liệt kê đánh giá có IsVisible = 1; hiện AdminReply (nếu có) dưới mỗi đánh giá.
   - Khách sửa đánh giá: cập nhật Rating / Comment và gán UpdatedAt = GETDATE().
   - Sau mỗi lần thêm / sửa / xóa / ẩn / hiện đánh giá: gọi EXEC dbo.sp_RefreshProductRating @ProductId
     (ví dụ JPA: @Procedure / EntityManager.createNativeQuery). Thay cho việc tự tính AvgRating trong Java.
   - Trang admin "Đánh giá": đọc từ dbo.vw_ReviewAdmin; nút Ẩn / Hiện (đổi IsVisible), ô Trả lời (ghi AdminReply + RepliedAt).

   GHI CHÚ v14 - CODE PHẢI SỬA THEO (Java / JSP)
   - ReviewService: bỏ đoạn kiểm tra "tài khoản đã đánh giá sản phẩm này chưa" (existsByProductIdAndAccountId...);
     mỗi lần khách gửi form là INSERT 1 dòng Reviews mới.
   - Entity Review: nếu có @UniqueConstraint(columnNames = {"productId","accountId"}) thì xóa đi.
   - Repository: bỏ / không dùng findByProductIdAndAccountId trả về 1 kết quả (sẽ lỗi khi có nhiều dòng).
   - Trang chi tiết sản phẩm: hiện danh sách ORDER BY CreatedAt DESC, mỗi đánh giá kèm ngày giờ (CreatedAt).

   GHI CHÚ v15 - CODE PHẢI SỬA THEO (Java / JSP)
   - Entity MomoWallet (WalletId, AccountId, Balance, CreatedAt, UpdatedAt) và
     MomoTransaction (TransId, WalletId, OrderId, TransType, Amount, BalanceBefore, BalanceAfter,
     TransCode, CreatedAt) + 2 repository tương ứng.
   - Lần đầu khách vào trang MoMo: nếu chưa có ví thì INSERT ví mới (Balance mặc định 100000000 = 100 triệu).
   - Thanh toán bằng MoMo (nên làm trong 1 @Transactional): kiểm tra Balance >= TotalAmount,
     trừ Balance, ghi MomoTransactions (TransType = 'PAY', Amount là số ÂM), đặt Orders.PaymentMethod = 'MOMO'.
   - Hủy đơn đã thanh toán MoMo: cộng Balance lại, ghi MomoTransactions (TransType = 'REFUND', Amount là số DƯƠNG).
   - TransCode: mã giả, vd "MM" + thời gian + số ngẫu nhiên (ví dụ MM1733650000000123, tối đa 40 ký tự); cột UNIQUE nên nếu 2 giao dịch
     cùng giây thì thêm hậu tố ngẫu nhiên để khỏi trùng.
   - Form đặt hàng (checkout.jsp) thêm lựa chọn "Ví MoMo"; ProductService / OrderService chấp nhận PaymentMethod = MOMO.
   - Luồng kho (v9) giữ nguyên: đơn MoMo vẫn chỉ trừ tồn kho khi PaymentStatus chuyển sang PAID.

   GHI CHÚ v16 - CODE PHẢI SỬA THEO (Java / JSP)
   - Entity HeroSlide (slideId, tabLabel, tag, title1, title2, subtitle, btn1Text, btn1Url, btn2Text, btn2Url,
     imageUrl, bgImageUrl, bigWord, badgeText, colorDark, colorLight, colorAccent, imageRotate, imageFlip,
     sortOrder, isActive, createdAt, updatedAt) và HeroTicker (tickerId, content, sortOrder, isActive, createdAt)
     + 2 repository tương ứng.
   - Trang chủ: đọc slide bằng WHERE IsActive = 1 ORDER BY SortOrder, dòng chữ chạy cũng vậy
     (thay cho nội dung đang viết cứng trong home.jsp). Nếu 2 bảng rỗng thì nên có bản dự phòng để banner không trống.
   - Trang admin "Banner": thêm / sửa / xóa / bật tắt / đổi thứ tự slide và dòng chữ chạy.
     Màu nhập dạng #RRGGBB (DB có CHECK), góc xoay ImageRotate trong khoảng -45..45.
   ===================================================== */