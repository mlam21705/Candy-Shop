package dal;

import model.Product;
import model.Variant;

import java.sql.*;
import java.util.*;

public class ProductDAO extends DBContext {

    private static final int PAGE_SIZE = 10;

    public int getPageSize() {
        return PAGE_SIZE;
    }

    private static final String PRODUCT_SELECT_WITH_STATS =
            "SELECT " +
            "    p.productID, p.productName, p.description, p.image, " +
            "    p.createDate, p.status, p.isDeleted, p.categoryID, " +
            "    ISNULL(vp.minPrice, 0) AS price, " +
            "    ISNULL(vp.minPrice, 0) AS minPrice, " +
            "    ISNULL(vp.maxPrice, 0) AS maxPrice, " +
            "    ISNULL(rv.avgRating, 0) AS avgRating, " +
            "    ISNULL(rv.reviewCount, 0) AS reviewCount, " +
            "    ISNULL(sd.soldCount, 0) AS soldCount " +
            "FROM Products p " +
            "LEFT JOIN ( " +
            "    SELECT pv.productID, " +
            "           MIN(pv.price) AS minPrice, " +
            "           MAX(pv.price) AS maxPrice " +
            "    FROM ProductVariants pv " +
            "    WHERE pv.status = 1 " +
            "    GROUP BY pv.productID " +
            ") vp ON p.productID = vp.productID " +
            "LEFT JOIN ( " +
            "    SELECT r.productID, " +
            "           AVG(CAST(r.rating AS FLOAT)) AS avgRating, " +
            "           COUNT(*) AS reviewCount " +
            "    FROM Review r " +
            "    GROUP BY r.productID " +
            ") rv ON p.productID = rv.productID " +
            "LEFT JOIN ( " +
            "    SELECT od.productID, " +
            "           SUM(od.quantity) AS soldCount " +
            "    FROM OrderDetail od " +
            "    JOIN Orders o ON od.orderID = o.orderID " +
            "    WHERE o.status IN ('Delivered', 'Completed') " +
            "    GROUP BY od.productID " +
            ") sd ON p.productID = sd.productID ";

    public int countAll() {
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "SELECT COUNT(*) FROM Products WHERE isDeleted=0");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public int countSearch(String keyword) {
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "SELECT COUNT(*) FROM Products WHERE productName LIKE ? AND isDeleted=0")) {
            ps.setString(1, "%" + keyword + "%");
            ResultSet rs = ps.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public List<Product> getByPage(int page) {
        List<Product> list = new ArrayList<>();
        String sql = PRODUCT_SELECT_WITH_STATS +
                "WHERE p.isDeleted=0 " +
                "ORDER BY p.productID DESC " +
                "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, (page - 1) * PAGE_SIZE);
            ps.setInt(2, PAGE_SIZE);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapFull(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Product> getAll() {
        List<Product> list = new ArrayList<>();
        String sql = PRODUCT_SELECT_WITH_STATS +
                "WHERE p.isDeleted=0 " +
                "ORDER BY p.productID";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapFull(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Product> searchByPage(String keyword, int page) {
        List<Product> list = new ArrayList<>();
        String sql = PRODUCT_SELECT_WITH_STATS +
                "WHERE p.productName LIKE ? AND p.isDeleted=0 " +
                "ORDER BY p.productID DESC " +
                "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword + "%");
            ps.setInt(2, (page - 1) * PAGE_SIZE);
            ps.setInt(3, PAGE_SIZE);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapFull(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Product> search(String keyword) {
        List<Product> list = new ArrayList<>();
        String sql = PRODUCT_SELECT_WITH_STATS +
                "WHERE p.productName LIKE ? AND p.isDeleted=0 " +
                "ORDER BY p.productID DESC";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword + "%");

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapFull(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public Product getById(int id) {
        String sql = PRODUCT_SELECT_WITH_STATS +
                "WHERE p.productID=? AND p.isDeleted=0 AND p.status=1";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapFull(rs);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public Product getByIdAdmin(int id) {
        String sql = PRODUCT_SELECT_WITH_STATS +
                "WHERE p.productID=? AND p.isDeleted=0";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapFull(rs);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Product> filter(Integer cid, Double min, Double max, String q, String sort) {
        List<Product> list = new ArrayList<>();

        StringBuilder sql = new StringBuilder(PRODUCT_SELECT_WITH_STATS +
                "WHERE p.isDeleted=0 AND p.status=1 ");
        List<Object> params = new ArrayList<>();

        if (cid != null) {
            sql.append(" AND p.categoryID=? ");
            params.add(cid);
        }
        if (min != null) {
            sql.append(" AND ISNULL(vp.minPrice, 0) >= ? ");
            params.add(min);
        }
        if (max != null) {
            sql.append(" AND ISNULL(vp.minPrice, 0) <= ? ");
            params.add(max);
        }
        if (q != null && !q.trim().isEmpty()) {
            sql.append(" AND p.productName LIKE ? ");
            params.add("%" + q.trim() + "%");
        }

        if (sort == null || sort.isBlank() || "relevant".equalsIgnoreCase(sort)) {
            sql.append(" ORDER BY p.productID DESC ");
        } else if ("best_selling".equalsIgnoreCase(sort) || "bestseller".equalsIgnoreCase(sort)) {
            sql.append(" ORDER BY soldCount DESC, p.productID DESC ");
        } else if ("newest".equalsIgnoreCase(sort)) {
            sql.append(" ORDER BY p.createDate DESC, p.productID DESC ");
        } else if ("price_asc".equalsIgnoreCase(sort)) {
            sql.append(" ORDER BY ISNULL(vp.minPrice, 0) ASC, p.productID DESC ");
        } else if ("price_desc".equalsIgnoreCase(sort)) {
            sql.append(" ORDER BY ISNULL(vp.minPrice, 0) DESC, p.productID DESC ");
        } else {
            sql.append(" ORDER BY p.productID DESC ");
        }

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapFull(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ADMIN: chỉ thêm product cơ bản, giá/cost chuyển sang variant
    public void insert(String name, int categoryID) {
        String sql = "INSERT INTO Products(productName, categoryID, isDeleted, status) VALUES(?,?,0,1)";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setInt(2, categoryID);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ADMIN: update product cơ bản, giá/cost chuyển sang variant
    public void update(int id, String name, int categoryID) {
        String sql = "UPDATE Products SET productName=?, categoryID=? WHERE productID=?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setInt(2, categoryID);
            ps.setInt(3, id);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void delete(int id) {
        String sql = "UPDATE Products SET isDeleted=1 WHERE productID=?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ============================================================
    //  VARIANTS
    // ============================================================
    public List<Variant> getVariantsByProductId(int productId) {
        List<Variant> list = new ArrayList<>();
        String sql = "SELECT variantID, productID, flavor, price, costPrice, stock, getDate, status " +
                     "FROM ProductVariants WHERE productID=? AND status=1 ORDER BY variantID";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productId);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapVariant(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public Variant getVariantById(int variantId) {
        String sql = "SELECT variantID, productID, flavor, price, costPrice, stock, getDate, status " +
                     "FROM ProductVariants WHERE variantID=? AND status=1";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, variantId);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapVariant(rs);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // ============================================================
    //  IMAGES
    // ============================================================
    public List<String> getImagesByProductId(int productId) {
        List<String> imgs = new ArrayList<>();
        String sql = "SELECT imageUrl FROM ProductImages WHERE productID=? AND variantID IS NULL ORDER BY isMain DESC, imageID";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productId);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                imgs.add(rs.getString("imageUrl"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return imgs;
    }

    public List<String> getAllDisplayImagesByProductId(int productId) {
        List<String> imgs = new ArrayList<>();
        String sql = """
            SELECT DISTINCT imageUrl
            FROM ProductImages
            WHERE productID=?
              AND imageUrl IS NOT NULL
              AND LTRIM(RTRIM(imageUrl)) <> ''
            ORDER BY imageUrl
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productId);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                String img = rs.getString("imageUrl");
                if (img != null && !img.isBlank()) {
                    imgs.add(img);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return imgs;
    }

    public List<String> getImagesByVariantId(int variantId) {
        List<String> imgs = new ArrayList<>();
        String sql = "SELECT imageUrl FROM ProductImages WHERE variantID=? ORDER BY isMain DESC, imageID";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, variantId);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                imgs.add(rs.getString("imageUrl"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return imgs;
    }

    public String getMainImageByVariantId(int variantId) {
        String sql = "SELECT TOP 1 imageUrl FROM ProductImages WHERE variantID=? ORDER BY isMain DESC, imageID";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, variantId);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getString("imageUrl");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public String getProductMainImageByProductId(int productId) {
        String sql = "SELECT image FROM Products WHERE productID=?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productId);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getString("image");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // ============================================================
    //  TOP 5 SẢN PHẨM BÁN CHẠY
    // ============================================================
    public List<Product> getTop5BestSellerProducts() {
        List<Product> list = new ArrayList<>();

        String sql =
                "SELECT TOP 5 " +
                "    p.productID, p.productName, p.description, p.image, " +
                "    p.createDate, p.status, p.isDeleted, p.categoryID, " +
                "    ISNULL(vp.minPrice, 0) AS price, " +
                "    ISNULL(vp.minPrice, 0) AS minPrice, " +
                "    ISNULL(vp.maxPrice, 0) AS maxPrice, " +
                "    ISNULL(rv.avgRating, 0) AS avgRating, " +
                "    ISNULL(rv.reviewCount, 0) AS reviewCount, " +
                "    ISNULL(SUM(od.quantity), 0) AS soldCount " +
                "FROM Products p " +
                "LEFT JOIN ( " +
                "    SELECT pv.productID, MIN(pv.price) AS minPrice, MAX(pv.price) AS maxPrice " +
                "    FROM ProductVariants pv " +
                "    WHERE pv.status = 1 " +
                "    GROUP BY pv.productID " +
                ") vp ON p.productID = vp.productID " +
                "LEFT JOIN ( " +
                "    SELECT productID, AVG(CAST(rating AS FLOAT)) AS avgRating, COUNT(*) AS reviewCount " +
                "    FROM Review " +
                "    GROUP BY productID " +
                ") rv ON p.productID = rv.productID " +
                "JOIN OrderDetail od ON p.productID = od.productID " +
                "JOIN Orders o ON o.orderID = od.orderID " +
                "WHERE p.isDeleted = 0 " +
                "  AND p.status = 1 " +
                "  AND o.status IN ('Delivered', 'Completed') " +
                "GROUP BY " +
                "    p.productID, p.productName, p.description, p.image, " +
                "    p.createDate, p.status, p.isDeleted, p.categoryID, " +
                "    vp.minPrice, vp.maxPrice, rv.avgRating, rv.reviewCount " +
                "ORDER BY soldCount DESC, p.productID DESC";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapFull(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ============================================================
    //  MAPPERS
    // ============================================================
    private Product mapFull(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setProductID(rs.getInt("productID"));
        p.setProductName(rs.getString("productName"));
        p.setDescription(rs.getString("description"));
        p.setPrice(rs.getDouble("price"));
        p.setImage(rs.getString("image"));
        p.setCategoryID(rs.getInt("categoryID"));

        try {
            p.setCreateDate(rs.getTimestamp("createDate"));
        } catch (Exception ignored) {
        }

        try {
            p.setStatus(rs.getBoolean("status"));
        } catch (Exception ignored) {
        }

        try {
            p.setDeleted(rs.getBoolean("isDeleted"));
        } catch (Exception ignored) {
        }

        try {
            p.setAvgRating(rs.getDouble("avgRating"));
        } catch (Exception ignored) {
        }

        try {
            p.setReviewCount(rs.getInt("reviewCount"));
        } catch (Exception ignored) {
        }

        try {
            p.setSoldCount(rs.getInt("soldCount"));
        } catch (Exception ignored) {
        }

        // chỉ map nếu Product.java có các field này
        try {
            p.setMinPrice(rs.getDouble("minPrice"));
        } catch (Exception ignored) {
        }

        try {
            p.setMaxPrice(rs.getDouble("maxPrice"));
        } catch (Exception ignored) {
        }

        return p;
    }

    private Variant mapVariant(ResultSet rs) throws SQLException {
        Variant v = new Variant();
        v.setVariantID(rs.getInt("variantID"));
        v.setProductID(rs.getInt("productID"));
        v.setFlavor(rs.getString("flavor"));
        v.setPrice(rs.getDouble("price"));

        try {
            v.setCostPrice(rs.getDouble("costPrice"));
        } catch (Exception ignored) {
        }

        v.setStock(rs.getInt("stock"));

        try {
            v.setGetDate(rs.getTimestamp("getDate"));
        } catch (Exception ignored) {
        }

        v.setStatus(rs.getBoolean("status"));
        return v;
    }

    public List<Product> getTop8NewestProducts() {
        List<Product> list = new ArrayList<>();
        String sql = PRODUCT_SELECT_WITH_STATS +
                "WHERE p.isDeleted=0 AND p.status=1 " +
                "ORDER BY p.createDate DESC, p.productID DESC " +
                "OFFSET 0 ROWS FETCH NEXT 8 ROWS ONLY";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapFull(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Product> getTop8BestSellerProducts() {
        List<Product> list = new ArrayList<>();
        String sql = PRODUCT_SELECT_WITH_STATS +
                "WHERE p.isDeleted=0 AND p.status=1 " +
                "ORDER BY soldCount DESC, p.productID DESC " +
                "OFFSET 0 ROWS FETCH NEXT 8 ROWS ONLY";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapFull(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
    public List<Product> searchProducts(String keyword, Integer categoryId, Double minPrice, Double maxPrice) {
    List<Product> list = new ArrayList<>();

    StringBuilder sql = new StringBuilder(PRODUCT_SELECT_WITH_STATS +
            "WHERE p.status = 1 AND p.isDeleted = 0 ");

    List<Object> params = new ArrayList<>();

    if (keyword != null && !keyword.trim().isEmpty()) {
        sql.append(" AND p.productName LIKE ? ");
        params.add("%" + keyword.trim() + "%");
    }

    if (categoryId != null && categoryId > 0) {
        sql.append(" AND p.categoryID = ? ");
        params.add(categoryId);
    }

    if (minPrice != null) {
        sql.append(" AND ISNULL(vp.minPrice, 0) >= ? ");
        params.add(minPrice);
    }

    if (maxPrice != null) {
        sql.append(" AND ISNULL(vp.minPrice, 0) <= ? ");
        params.add(maxPrice);
    }

    sql.append(" ORDER BY p.createDate DESC, p.productID DESC ");

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql.toString())) {

        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }

        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            list.add(mapFull(rs));
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    return list;
}
    public List<Product> suggestProducts(String keyword, int limit) {
    List<Product> list = new ArrayList<>();

    String sql = """
        SELECT TOP (?) 
            p.productID, p.productName, p.description, p.image,
            p.createDate, p.status, p.isDeleted, p.categoryID,
            ISNULL(vp.minPrice, 0) AS price,
            ISNULL(vp.minPrice, 0) AS minPrice,
            ISNULL(vp.maxPrice, 0) AS maxPrice,
            0 AS avgRating,
            0 AS reviewCount,
            0 AS soldCount
        FROM Products p
        LEFT JOIN (
            SELECT pv.productID,
                   MIN(pv.price) AS minPrice,
                   MAX(pv.price) AS maxPrice
            FROM ProductVariants pv
            WHERE pv.status = 1
            GROUP BY pv.productID
        ) vp ON p.productID = vp.productID
        WHERE p.status = 1
          AND p.isDeleted = 0
          AND p.productName LIKE ?
        ORDER BY p.productName ASC, p.productID DESC
    """;

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setInt(1, limit);
        ps.setString(2, "%" + keyword.trim() + "%");

        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            list.add(mapFull(rs));
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    return list;
}
}