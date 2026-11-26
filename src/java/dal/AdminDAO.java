package dal;

import model.*;
import java.sql.*;
import java.util.*;

public class AdminDAO extends DBContext {

    private static final int PAGE_SIZE = 10;

    // ────────────────────────────────────────────────────────────
    //  HELPER
    // ────────────────────────────────────────────────────────────
    private boolean hasColumn(String tableName, String columnName) throws Exception {
        String sql = """
            SELECT 1
            FROM INFORMATION_SCHEMA.COLUMNS
            WHERE TABLE_NAME = ? AND COLUMN_NAME = ?
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, tableName);
            ps.setString(2, columnName);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    // ────────────────────────────────────────────────────────────
    //  DASHBOARD
    // ────────────────────────────────────────────────────────────
    public double getTotalRevenue() throws Exception {
        String sql = """
            SELECT ISNULL(SUM(od.lineTotal), 0)
            FROM Orders o
            JOIN OrderDetail od ON od.orderID = o.orderID
            WHERE o.status = 'Completed'
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0;
        }
    }

    public double getTotalCost() throws Exception {
        String sql = """
            SELECT ISNULL(SUM(od.quantity * ISNULL(pv.costPrice, 0)), 0)
            FROM Orders o
            JOIN OrderDetail od ON od.orderID = o.orderID
            JOIN ProductVariants pv ON pv.variantID = od.variantID
            WHERE o.status = 'Completed'
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0;
        }
    }

    public double getTotalProfit() throws Exception {
        String sql = """
            SELECT ISNULL(SUM(od.lineTotal - od.quantity * ISNULL(pv.costPrice, 0)), 0)
            FROM Orders o
            JOIN OrderDetail od ON od.orderID = o.orderID
            JOIN ProductVariants pv ON pv.variantID = od.variantID
            WHERE o.status = 'Completed'
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0;
        }
    }

    public double getTotalLoss() throws Exception {
        boolean hasAdminLoss = hasColumn("Orders", "adminLoss");
        String sql = hasAdminLoss
                ? "SELECT ISNULL(SUM(adminLoss),0) FROM Orders WHERE status='Bomb'"
                : "SELECT 0";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0;
        }
    }

    public Map<String, Integer> getTopSellingProducts() throws Exception {
        Map<String, Integer> map = new LinkedHashMap<>();
        String sql = """
            SELECT TOP 5 p.productName, SUM(od.quantity) AS total
            FROM OrderDetail od
            JOIN Products p ON od.productID = p.productID
            JOIN Orders o ON od.orderID = o.orderID
            WHERE o.status = 'Completed'
            GROUP BY p.productName
            ORDER BY total DESC
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getString(1), rs.getInt(2));
            }
        }
        return map;
    }

    public Map<String, Double> getRevenueByMonth() throws Exception {
        Map<String, Double> map = new LinkedHashMap<>();
        String sql = """
            SELECT FORMAT(o.orderDate,'yyyy-MM') AS month,
                   ISNULL(SUM(od.lineTotal), 0) AS revenue
            FROM Orders o
            JOIN OrderDetail od ON od.orderID = o.orderID
            WHERE o.status='Completed'
              AND o.orderDate >= DATEADD(MONTH,-11,DATEFROMPARTS(YEAR(GETDATE()),MONTH(GETDATE()),1))
            GROUP BY FORMAT(o.orderDate,'yyyy-MM')
            ORDER BY month
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getString("month"), rs.getDouble("revenue"));
            }
        }
        return map;
    }

    public Map<String, Double> getCostByMonth() throws Exception {
        Map<String, Double> map = new LinkedHashMap<>();
        String sql = """
            SELECT FORMAT(o.orderDate,'yyyy-MM') AS month,
                   ISNULL(SUM(od.quantity * ISNULL(pv.costPrice, 0)), 0) AS cost
            FROM Orders o
            JOIN OrderDetail od ON od.orderID = o.orderID
            JOIN ProductVariants pv ON pv.variantID = od.variantID
            WHERE o.status='Completed'
              AND o.orderDate >= DATEADD(MONTH,-11,DATEFROMPARTS(YEAR(GETDATE()),MONTH(GETDATE()),1))
            GROUP BY FORMAT(o.orderDate,'yyyy-MM')
            ORDER BY month
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getString("month"), rs.getDouble("cost"));
            }
        }
        return map;
    }

    public Map<String, Double> getProfitByMonth() throws Exception {
        Map<String, Double> map = new LinkedHashMap<>();
        String sql = """
            SELECT FORMAT(o.orderDate,'yyyy-MM') AS month,
                   ISNULL(SUM(od.lineTotal - od.quantity * ISNULL(pv.costPrice, 0)), 0) AS profit
            FROM Orders o
            JOIN OrderDetail od ON od.orderID = o.orderID
            JOIN ProductVariants pv ON pv.variantID = od.variantID
            WHERE o.status='Completed'
              AND o.orderDate >= DATEADD(MONTH,-11,DATEFROMPARTS(YEAR(GETDATE()),MONTH(GETDATE()),1))
            GROUP BY FORMAT(o.orderDate,'yyyy-MM')
            ORDER BY month
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getString("month"), rs.getDouble("profit"));
            }
        }
        return map;
    }

    // ────────────────────────────────────────────────────────────
    //  PRODUCT MANAGEMENT
    // ────────────────────────────────────────────────────────────
    public List<Product> getProductsByPage(int page) throws Exception {
        List<Product> list = new ArrayList<>();
        String sql = """
            SELECT
                p.productID,
                p.productName,
                p.categoryID,
                p.image,
                p.status
            FROM Products p
            WHERE p.isDeleted = 0
            ORDER BY p.productID DESC
            OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, (page - 1) * PAGE_SIZE);
            ps.setInt(2, PAGE_SIZE);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Product p = new Product();
                    p.setProductID(rs.getInt("productID"));
                    p.setProductName(rs.getString("productName"));
                    p.setCategoryID(rs.getInt("categoryID"));
                    p.setImage(rs.getString("image"));
                    p.setStatus(rs.getBoolean("status"));
                    list.add(p);
                }
            }
        }
        return list;
    }

    public List<Product> searchProducts(String keyword, int page) throws Exception {
        List<Product> list = new ArrayList<>();
        String sql = """
            SELECT
                p.productID,
                p.productName,
                p.categoryID,
                p.image,
                p.status
            FROM Products p
            WHERE p.isDeleted = 0
              AND p.productName LIKE ?
            ORDER BY p.productID DESC
            OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword + "%");
            ps.setInt(2, (page - 1) * PAGE_SIZE);
            ps.setInt(3, PAGE_SIZE);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Product p = new Product();
                    p.setProductID(rs.getInt("productID"));
                    p.setProductName(rs.getString("productName"));
                    p.setCategoryID(rs.getInt("categoryID"));
                    p.setImage(rs.getString("image"));
                    p.setStatus(rs.getBoolean("status"));
                    list.add(p);
                }
            }
        }
        return list;
    }

    public int countProducts() throws Exception {
        String sql = "SELECT COUNT(*) FROM Products WHERE isDeleted = 0";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public int countSearchProducts(String keyword) throws Exception {
        String sql = """
            SELECT COUNT(*)
            FROM Products
            WHERE isDeleted = 0
              AND productName LIKE ?
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword + "%");
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public void softDeleteProduct(int productID) throws Exception {
        String sql = "UPDATE Products SET isDeleted = 1 WHERE productID = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productID);
            ps.executeUpdate();
        }
    }

    public List<Category> getAllCategories() throws Exception {
    List<Category> list = new ArrayList<>();
    String sql = """
        SELECT categoryID, categoryName, status
        FROM Category
        WHERE status = 1
        ORDER BY categoryID DESC
        """;

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql);
         ResultSet rs = ps.executeQuery()) {

        while (rs.next()) {
            Category c = new Category();
            c.setCategoryID(rs.getInt("categoryID"));
            c.setCategoryName(rs.getString("categoryName"));
            c.setStatus(rs.getBoolean("status"));
            list.add(c);
        }
    }

    return list;
}

   public void updateProduct(Product p) throws Exception {
    String sql = """
        UPDATE Products
        SET productName = ?, description = ?, categoryID = ?, status = ?, image = ?
        WHERE productID = ?
    """;
    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, p.getProductName());
        ps.setString(2, p.getDescription());
        ps.setInt(3, p.getCategoryID());
        ps.setBoolean(4, p.isStatus());
        ps.setString(5, p.getImage());
        ps.setInt(6, p.getProductID());
        ps.executeUpdate();
    }
}
   public int insertProductReturnId(Product p) throws Exception {
    String sql = """
        INSERT INTO Products(productName, description, image, createDate, status, isDeleted, categoryID)
        OUTPUT INSERTED.productID
        VALUES (?, ?, NULL, GETDATE(), ?, 0, ?)
    """;
    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, p.getProductName());
        ps.setString(2, p.getDescription());
        ps.setBoolean(3, p.isStatus());
        ps.setInt(4, p.getCategoryID());

        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        }
    }
    return -1;
}

public void updateProductImage(int productID, String imagePath) throws Exception {
    String sql = "UPDATE Products SET image = ? WHERE productID = ?";
    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, imagePath);
        ps.setInt(2, productID);
        ps.executeUpdate();
    }
}


public void insertCategory(String categoryName) throws Exception {
    String sql = """
        INSERT INTO Category(categoryName, status)
        VALUES(?, 1)
        """;

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setString(1, categoryName);
        ps.executeUpdate();
    }
}

public Category getCategoryById(int id) throws Exception {
    String sql = """
        SELECT categoryID, categoryName, status
        FROM Category
        WHERE categoryID = ?
        """;

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setInt(1, id);

        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                Category c = new Category();
                c.setCategoryID(rs.getInt("categoryID"));
                c.setCategoryName(rs.getString("categoryName"));
                c.setStatus(rs.getBoolean("status"));
                return c;
            }
        }
    }

    return null;
}


public void deleteCategory(int id) throws Exception {
    String sql = """
        UPDATE Category
        SET status = 0
        WHERE categoryID = ?
        """;

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setInt(1, id);
        ps.executeUpdate();
    }
}


public void updateCategory(int id, String categoryName) throws Exception {
    String sql = """
        UPDATE Category
        SET categoryName = ?
        WHERE categoryID = ?
        """;

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setString(1, categoryName);
        ps.setInt(2, id);
        ps.executeUpdate();
    }
}


    // ────────────────────────────────────────────────────────────
    //  VOUCHER
    // ────────────────────────────────────────────────────────────
    public void insertVoucher(Voucher v) throws Exception {
        String sql = "INSERT INTO Voucher(code,discountAmount,minOrderValue,quantity,startDate,endDate,status) VALUES(?,?,?,?,?,?,?)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, v.getCode());
            ps.setDouble(2, v.getDiscountAmount());
            ps.setDouble(3, v.getMinOrderValue());
            ps.setInt(4, v.getQuantity());
            ps.setTimestamp(5, v.getStartDate());
            ps.setTimestamp(6, v.getEndDate());
            ps.setBoolean(7, v.isStatus());
            ps.executeUpdate();
        }
    }

    public List<Voucher> getAllVouchers() throws Exception {
        List<Voucher> list = new ArrayList<>();
        String sql = "SELECT * FROM Voucher ORDER BY voucherID DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Voucher v = new Voucher();
                v.setVoucherID(rs.getInt("voucherID"));
                v.setCode(rs.getString("code"));
                v.setDiscountAmount(rs.getDouble("discountAmount"));
                v.setMinOrderValue(rs.getDouble("minOrderValue"));
                v.setQuantity(rs.getInt("quantity"));
                v.setStartDate(rs.getTimestamp("startDate"));
                v.setEndDate(rs.getTimestamp("endDate"));
                v.setStatus(rs.getBoolean("status"));
                list.add(v);
            }
        }
        return list;
    }

    // ────────────────────────────────────────────────────────────
    //  USER MANAGEMENT
    // ────────────────────────────────────────────────────────────
    public int countUsers() throws Exception {
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM Users");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public List<User> getUsersByPage(int page) throws Exception {
        return new UserDAO().getUsersByPage(page);
    }

    public List<User> getAllUsers() throws Exception {
        List<User> list = new ArrayList<>();
        String sql = """
            SELECT userID, fullName, userName, email, phone, address,
                   roleID, isBanned, bombCount, banReason, bannedAt
            FROM Users
            ORDER BY userID
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapUser(rs));
            }
        }
        return list;
    }

    private User mapUser(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserID(rs.getInt("userID"));
        u.setFullName(rs.getNString("fullName"));
        u.setUserName(rs.getString("userName"));
        u.setEmail(rs.getString("email"));
        u.setPhone(rs.getString("phone"));
        u.setAddress(rs.getString("address"));
        u.setRoleID(rs.getInt("roleID"));
        u.setBanned(rs.getBoolean("isBanned"));
        u.setBombCount(rs.getInt("bombCount"));
        u.setBanReason(rs.getString("banReason"));
        try {
            u.setBannedAt(rs.getTimestamp("bannedAt"));
        } catch (Exception ignored) {
        }
        return u;
    }

    public void updateRole(int uid, int rid) throws Exception {
        new UserDAO().updateRole(uid, rid);
    }

    public void banUser(int uid) throws Exception {
        new UserDAO().banUser(uid);
    }

    public void unbanUser(int uid) throws Exception {
        new UserDAO().unbanUser(uid);
    }

    // ────────────────────────────────────────────────────────────
    //  REVIEW MANAGEMENT
    // ────────────────────────────────────────────────────────────
    public int countReviews() throws Exception {
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM Review");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public List<Review> getReviewsByPage(int page) throws Exception {
        List<Review> list = new ArrayList<>();
        String sql = """
            SELECT r.*, u.fullName, p.productName
            FROM Review r
            LEFT JOIN Users u ON r.userID = u.userID
            LEFT JOIN Products p ON r.productID = p.productID
            ORDER BY r.createTime DESC
            OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, (page - 1) * PAGE_SIZE);
            ps.setInt(2, PAGE_SIZE);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReview(rs));
                }
            }
        }
        return list;
    }

    private Review mapReview(ResultSet rs) throws SQLException {
        Review r = new Review(
                rs.getInt("reviewID"),
                rs.getInt("userID"),
                rs.getInt("productID"),
                rs.getInt("rating"),
                rs.getString("comment"),
                rs.getTimestamp("createTime"),
                rs.getString("adminReply"),
                rs.getTimestamp("replyTime")
        );
        try {
            r.setFullName(rs.getNString("fullName"));
        } catch (Exception ignored) {
        }
        return r;
    }

    public void replyReview(int reviewID, String reply) throws Exception {
        String sql = "UPDATE Review SET adminReply=?, replyTime=GETDATE() WHERE reviewID=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, reply);
            ps.setInt(2, reviewID);
            ps.executeUpdate();
        }
    }

    public void clearReply(int reviewID) throws Exception {
        String sql = "UPDATE Review SET adminReply=NULL, replyTime=NULL WHERE reviewID=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, reviewID);
            ps.executeUpdate();
        }
    }

    public void deleteReview(int reviewID) throws Exception {
        String sql = "DELETE FROM Review WHERE reviewID=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, reviewID);
            ps.executeUpdate();
        }
    }

    public int getPageSize() {
        return PAGE_SIZE;
    }

    // ────────────────────────────────────────────────────────────
    //  PRODUCT / VARIANT
    // ────────────────────────────────────────────────────────────
    public Product getProductById(int productID) throws Exception {
        String sql = """
            SELECT productID, productName, description, image, createDate, status, isDeleted, categoryID
            FROM Products
            WHERE productID = ? AND isDeleted = 0
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Product p = new Product();
                    p.setProductID(rs.getInt("productID"));
                    p.setProductName(rs.getString("productName"));
                    p.setDescription(rs.getString("description"));
                    p.setImage(rs.getString("image"));
                    p.setCreateDate(rs.getTimestamp("createDate"));
                    p.setStatus(rs.getBoolean("status"));
                    p.setDeleted(rs.getBoolean("isDeleted"));
                    p.setCategoryID(rs.getInt("categoryID"));
                    return p;
                }
            }
        }
        return null;
    }

    public List<Variant> getVariantsByProduct(int productID) throws Exception {
        List<Variant> list = new ArrayList<>();
        String sql = """
            SELECT
                v.variantID,
                v.productID,
                v.flavor,
                v.price,
                v.costPrice,
                v.stock,
                v.getDate,
                v.status,
                pi.imageUrl
            FROM ProductVariants v
            LEFT JOIN ProductImages pi
                ON pi.variantID = v.variantID
               AND pi.isMain = 1
            WHERE v.productID = ?
            ORDER BY v.variantID DESC
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productID);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Variant v = new Variant();
                    v.setVariantID(rs.getInt("variantID"));
                    v.setProductID(rs.getInt("productID"));
                    v.setFlavor(rs.getString("flavor"));
                    v.setPrice(rs.getDouble("price"));
                    v.setCostPrice(rs.getDouble("costPrice"));
                    v.setStock(rs.getInt("stock"));
                    v.setGetDate(rs.getTimestamp("getDate"));
                    v.setStatus(rs.getBoolean("status"));

                    try {
                        String imageUrl = rs.getString("imageUrl");
                        if (imageUrl != null) {
                            imageUrl = imageUrl.trim().replace("\\", "/");
                        }
                        v.setImageUrl(imageUrl);
                    } catch (Exception ignored) {
                    }

                    list.add(v);
                }
            }
        }
        return list;
    }

    public int insertVariantReturnId(Variant v) throws Exception {
        String sql = """
            INSERT INTO ProductVariants(productID, flavor, price, costPrice, stock, getDate, status)
            OUTPUT INSERTED.variantID
            VALUES (?, ?, ?, ?, ?, ?, ?)
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, v.getProductID());
            ps.setString(2, v.getFlavor());
            ps.setDouble(3, v.getPrice());
            ps.setDouble(4, v.getCostPrice());
            ps.setInt(5, v.getStock());
            ps.setTimestamp(6, v.getGetDate());
            ps.setBoolean(7, v.isStatus());

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return -1;
    }

    public void insertVariant(Variant v) throws Exception {
        String sql = """
            INSERT INTO ProductVariants(productID, flavor, price, costPrice, stock, getDate, status)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, v.getProductID());
            ps.setString(2, v.getFlavor());
            ps.setDouble(3, v.getPrice());
            ps.setDouble(4, v.getCostPrice());
            ps.setInt(5, v.getStock());
            ps.setTimestamp(6, v.getGetDate());
            ps.setBoolean(7, v.isStatus());
            ps.executeUpdate();
        }
    }

    public Variant getVariantById(int variantID) throws Exception {
        String sql = """
            SELECT
                v.variantID,
                v.productID,
                v.flavor,
                v.price,
                v.costPrice,
                v.stock,
                v.getDate,
                v.status,
                pi.imageUrl
            FROM ProductVariants v
            LEFT JOIN ProductImages pi
                ON pi.variantID = v.variantID
               AND pi.isMain = 1
            WHERE v.variantID = ?
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, variantID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Variant v = new Variant();
                    v.setVariantID(rs.getInt("variantID"));
                    v.setProductID(rs.getInt("productID"));
                    v.setFlavor(rs.getString("flavor"));
                    v.setPrice(rs.getDouble("price"));
                    v.setCostPrice(rs.getDouble("costPrice"));
                    v.setStock(rs.getInt("stock"));
                    v.setGetDate(rs.getTimestamp("getDate"));
                    v.setStatus(rs.getBoolean("status"));

                    try {
                        String imageUrl = rs.getString("imageUrl");
                        if (imageUrl != null) {
                            imageUrl = imageUrl.trim().replace("\\", "/");
                        }
                        v.setImageUrl(imageUrl);
                    } catch (Exception ignored) {
                    }

                    return v;
                }
            }
        }
        return null;
    }

    public void updateVariant(Variant v) throws Exception {
        String sql = """
            UPDATE ProductVariants
            SET flavor = ?, price = ?, costPrice = ?, stock = ?, getDate = ?, status = ?
            WHERE variantID = ?
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, v.getFlavor());
            ps.setDouble(2, v.getPrice());
            ps.setDouble(3, v.getCostPrice());
            ps.setInt(4, v.getStock());
            ps.setTimestamp(5, v.getGetDate());
            ps.setBoolean(6, v.isStatus());
            ps.setInt(7, v.getVariantID());
            ps.executeUpdate();
        }
    }

    public void insertVariantImage(int productID, int variantID, String imageUrl, boolean isMain) throws Exception {
        String sql = """
            INSERT INTO ProductImages(productID, imageUrl, isMain, variantID)
            VALUES (?, ?, ?, ?)
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productID);
            ps.setString(2, imageUrl);
            ps.setBoolean(3, isMain);
            ps.setInt(4, variantID);
            ps.executeUpdate();
        }
    }

    public void upsertVariantImage(int productID, int variantID, String imageUrl, boolean isMain) throws Exception {
        String checkSql = "SELECT TOP 1 imageID FROM ProductImages WHERE variantID = ?";
        String updateSql = """
            UPDATE ProductImages
            SET imageUrl = ?, isMain = ?, productID = ?
            WHERE variantID = ?
        """;
        String insertSql = """
            INSERT INTO ProductImages(productID, imageUrl, isMain, variantID)
            VALUES (?, ?, ?, ?)
        """;

        try (Connection con = getConnection();
             PreparedStatement checkPs = con.prepareStatement(checkSql)) {

            checkPs.setInt(1, variantID);

            try (ResultSet rs = checkPs.executeQuery()) {
                if (rs.next()) {
                    try (PreparedStatement updatePs = con.prepareStatement(updateSql)) {
                        updatePs.setString(1, imageUrl);
                        updatePs.setBoolean(2, isMain);
                        updatePs.setInt(3, productID);
                        updatePs.setInt(4, variantID);
                        updatePs.executeUpdate();
                    }
                } else {
                    try (PreparedStatement insertPs = con.prepareStatement(insertSql)) {
                        insertPs.setInt(1, productID);
                        insertPs.setString(2, imageUrl);
                        insertPs.setBoolean(3, isMain);
                        insertPs.setInt(4, variantID);
                        insertPs.executeUpdate();
                    }
                }
            }
        }
    }

    public void deleteVariant(int variantID) throws Exception {
        String deleteImageSql = "DELETE FROM ProductImages WHERE variantID = ?";
        String deleteVariantSql = "DELETE FROM ProductVariants WHERE variantID = ?";

        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                try (PreparedStatement ps1 = con.prepareStatement(deleteImageSql)) {
                    ps1.setInt(1, variantID);
                    ps1.executeUpdate();
                }

                try (PreparedStatement ps2 = con.prepareStatement(deleteVariantSql)) {
                    ps2.setInt(1, variantID);
                    ps2.executeUpdate();
                }

                con.commit();
            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }
}