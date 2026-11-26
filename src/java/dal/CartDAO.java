package dal;

import model.CartItemView;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartDAO extends DBContext {

    // ===============================
    // GET OR CREATE CART
    // ===============================
    public int getOrCreateCartId(int userId) throws Exception {
        String find = "SELECT TOP 1 cartID FROM Cart WHERE userID=? ORDER BY cartID DESC";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(find)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("cartID");
            }
        }

        String insert = "INSERT INTO Cart(userID, createDate) VALUES(?, GETDATE())";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(insert, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }

        return -1;
    }

    // ===============================
    // BUY NOW SUPPORT: UNSELECT ALL
    // ===============================
    public void unselectAll(int cartId) throws Exception {
        String sql = "UPDATE CartItem SET isSelected=0, updatedAt=GETDATE() WHERE cartID=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.executeUpdate();
        }
    }

    // ===============================
    // DEFAULT VARIANT
    // ===============================
    public int getDefaultVariantId(int productId) throws Exception {
        String sql = """
            SELECT TOP 1 variantID
            FROM ProductVariants
            WHERE productID=? AND status=1
            ORDER BY variantID ASC
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("variantID");
            }
        }

        return 0;
    }

    // ===============================
    // GET SNAPSHOT PRICE
    // ===============================
   public double getSnapshotPrice(int productId, int variantId) throws Exception {
    String sql = """
        SELECT price AS finalPrice
        FROM ProductVariants
        WHERE variantID=? AND productID=? AND status=1
    """;

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setInt(1, variantId);
        ps.setInt(2, productId);
        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble("finalPrice");
        }
    }

    return 0;
}
    // =========================================================
    // NORMALIZE VARIANT
    // =========================================================
    public int normalizeVariantId(int productId, Integer variantId) throws Exception {
        if (variantId != null && variantId > 0) return variantId;

        int def = getDefaultVariantId(productId);
        if (def <= 0) {
            throw new RuntimeException("Sản phẩm chưa có biến thể mặc định.");
        }
        return def;
    }

    // ===============================
    // GET AVAILABLE STOCK
    // ===============================
    public int getAvailableStock(int productId, int variantId) throws Exception {
        int vid = normalizeVariantId(productId, variantId);

        String sql = """
            SELECT stock
            FROM ProductVariants
            WHERE productID = ? AND variantID = ? AND status = 1
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productId);
            ps.setInt(2, vid);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("stock");
            }
        }

        return 0;
    }

    // =========================================================
    // ADD TO CART - SAFE
    // =========================================================
    public void addToCart(int cartId, int productId, int variantId, int qty) throws Exception {
        if (qty <= 0) qty = 1;

        int vid = normalizeVariantId(productId, variantId);
        double price = getSnapshotPrice(productId, vid);

        addToCart(cartId, productId, vid, qty, price);
    }

    // =========================================================
    // ADD TO CART - COMPAT
    // =========================================================
    public void addToCart(int cartId, int productId, int variantId, int qty, double price) throws Exception {
        if (qty <= 0) qty = 1;

        int vid = normalizeVariantId(productId, variantId);

        double safePrice = getSnapshotPrice(productId, vid);
        if (safePrice > 0) price = safePrice;

        int stock = getAvailableStock(productId, vid);

        String check = "SELECT quantity FROM CartItem WHERE cartID=? AND productID=? AND variantID=?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(check)) {

            ps.setInt(1, cartId);
            ps.setInt(2, productId);
            ps.setInt(3, vid);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int currentQty = rs.getInt("quantity");
                    int newQty = currentQty + qty;

                    if (newQty > stock) {
                        throw new RuntimeException("Số lượng thêm vào giỏ vượt quá tồn kho. Còn lại: " + stock);
                    }

                    String update = """
                        UPDATE CartItem
                        SET quantity = ?,
                            unitPriceSnapshot = ?,
                            isSelected = 1,
                            updatedAt = GETDATE()
                        WHERE cartID=? AND productID=? AND variantID=?
                    """;

                    try (PreparedStatement ups = con.prepareStatement(update)) {
                        ups.setInt(1, newQty);
                        ups.setDouble(2, price);
                        ups.setInt(3, cartId);
                        ups.setInt(4, productId);
                        ups.setInt(5, vid);
                        ups.executeUpdate();
                    }
                } else {
                    if (qty > stock) {
                        throw new RuntimeException("Số lượng thêm vào giỏ vượt quá tồn kho. Còn lại: " + stock);
                    }

                    String insert = """
                        INSERT INTO CartItem(cartID, productID, variantID, quantity, unitPriceSnapshot, isSelected, updatedAt)
                        VALUES(?,?,?,?,?,1,GETDATE())
                    """;

                    try (PreparedStatement ins = con.prepareStatement(insert)) {
                        ins.setInt(1, cartId);
                        ins.setInt(2, productId);
                        ins.setInt(3, vid);
                        ins.setInt(4, qty);
                        ins.setDouble(5, price);
                        ins.executeUpdate();
                    }
                }
            }
        }
    }

    // ===============================
    // FORCE SELECT ITEM
    // ===============================
    public void selectItem(int cartId, int productId, int variantId) throws Exception {
        int vid = normalizeVariantId(productId, variantId);

        String sql = """
            UPDATE CartItem
            SET isSelected=1, updatedAt=GETDATE()
            WHERE cartID=? AND productID=? AND variantID=?
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.setInt(2, productId);
            ps.setInt(3, vid);
            ps.executeUpdate();
        }
    }

    // ===============================
    // GET CART ITEMS
    // ===============================
    public List<CartItemView> getCartItems(int cartId) throws Exception {
        List<CartItemView> list = new ArrayList<>();

        String sql = """
            SELECT ci.productID, ci.variantID, p.productName, p.image,
                   v.flavor, ci.unitPriceSnapshot, ci.quantity, ci.isSelected
            FROM CartItem ci
            JOIN Products p ON ci.productID = p.productID
            LEFT JOIN ProductVariants v ON ci.variantID = v.variantID
            WHERE ci.cartID = ?
            ORDER BY
                COALESCE(ci.updatedAt, '1900-01-01') DESC,
                ci.cartItemID DESC
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CartItemView it = new CartItemView();
                    it.setProductID(rs.getInt("productID"));

                    Integer vid = (Integer) rs.getObject("variantID");
                    it.setVariantID(vid != null ? vid : 0);

                    it.setProductName(rs.getNString("productName"));
                    it.setImage(rs.getString("image"));

                    String flavor = rs.getNString("flavor");
                    it.setFlavor(flavor != null ? flavor : "Mặc định");

                    it.setUnitPrice(rs.getDouble("unitPriceSnapshot"));
                    it.setQuantity(rs.getInt("quantity"));
                    it.setSelected(rs.getBoolean("isSelected"));
                    list.add(it);
                }
            }
        }

        return list;
    }

    // ===============================
    // UPDATE CHECKBOX
    // ===============================
    public void updateSelection(int cartId, int productId, int variantId, boolean isSelected) throws Exception {
        int vid = normalizeVariantId(productId, variantId);

        String sql = """
            UPDATE CartItem
            SET isSelected=?, updatedAt=GETDATE()
            WHERE cartID=? AND productID=? AND variantID=?
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBoolean(1, isSelected);
            ps.setInt(2, cartId);
            ps.setInt(3, productId);
            ps.setInt(4, vid);
            ps.executeUpdate();
        }
    }

    // ===============================
    // UPDATE QUANTITY
    // ===============================
    public void updateQuantity(int cartId, int productId, int variantId, int quantity) throws Exception {
        if (quantity < 1) quantity = 1;

        int vid = normalizeVariantId(productId, variantId);
        int stock = getAvailableStock(productId, vid);

        if (quantity > stock) {
            throw new RuntimeException("Số lượng vượt quá tồn kho. Còn lại: " + stock);
        }

        String sql = """
            UPDATE CartItem
            SET quantity=?, updatedAt=GETDATE()
            WHERE cartID=? AND productID=? AND variantID=?
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, cartId);
            ps.setInt(3, productId);
            ps.setInt(4, vid);
            ps.executeUpdate();
        }
    }

    // ===============================
    // REMOVE ITEM
    // ===============================
    public void removeItem(int cartId, int productId, int variantId) throws Exception {
        int vid = normalizeVariantId(productId, variantId);

        String sql = """
            DELETE FROM CartItem
            WHERE cartID=? AND productID=? AND variantID=?
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.setInt(2, productId);
            ps.setInt(3, vid);
            ps.executeUpdate();
        }
    }

    // ===============================
    // CLEAR CART
    // ===============================
    public void clearCart(int cartId) throws Exception {
        String sql = "DELETE FROM CartItem WHERE cartID=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.executeUpdate();
        }
    }

    // ===============================
    // REMOVE SELECTED ITEMS
    // ===============================
    public void removeSelectedItems(int cartId) throws Exception {
        String sql = "DELETE FROM CartItem WHERE cartID=? AND isSelected=1";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.executeUpdate();
        }
    }

    // ===============================
    // GET SELECTED ITEMS
    // ===============================
    public List<CartItemView> getSelectedItems(int cartId) throws Exception {
        List<CartItemView> list = new ArrayList<>();

        String sql = """
            SELECT ci.productID, ci.variantID, p.productName, p.image, v.flavor,
                   ci.unitPriceSnapshot, ci.quantity, ci.isSelected
            FROM CartItem ci
            JOIN Products p ON ci.productID = p.productID
            LEFT JOIN ProductVariants v ON ci.variantID = v.variantID
            WHERE ci.cartID = ? AND ci.isSelected = 1
            ORDER BY
                COALESCE(ci.updatedAt, '1900-01-01') DESC,
                ci.cartItemID DESC
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CartItemView it = new CartItemView();
                    it.setProductID(rs.getInt("productID"));

                    Integer vid = (Integer) rs.getObject("variantID");
                    it.setVariantID(vid != null ? vid : 0);

                    it.setProductName(rs.getNString("productName"));
                    it.setImage(rs.getString("image"));

                    String flavor = rs.getNString("flavor");
                    it.setFlavor(flavor != null ? flavor : "Mặc định");

                    it.setUnitPrice(rs.getDouble("unitPriceSnapshot"));
                    it.setQuantity(rs.getInt("quantity"));
                    it.setSelected(rs.getBoolean("isSelected"));
                    list.add(it);
                }
            }
        }

        return list;
    }

    // ===============================
    // BUILD BUY NOW ITEM
    // ===============================
    public CartItemView buildBuyNowItem(int productId, int variantId, int qty) throws Exception {
        if (qty < 1) qty = 1;

        int vid = normalizeVariantId(productId, variantId);
        int stock = getAvailableStock(productId, vid);

        if (qty > stock) {
            throw new RuntimeException("Số lượng mua vượt quá tồn kho. Còn lại: " + stock);
        }

        double price = getSnapshotPrice(productId, vid);

        String sql = """
            SELECT p.productID, p.productName, p.image, v.flavor
            FROM Products p
            LEFT JOIN ProductVariants v
                ON v.variantID = ? AND v.productID = p.productID
            WHERE p.productID = ?
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, vid);
            ps.setInt(2, productId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    CartItemView it = new CartItemView();
                    it.setProductID(rs.getInt("productID"));
                    it.setVariantID(vid);
                    it.setProductName(rs.getNString("productName"));
                    it.setImage(rs.getString("image"));

                    String flavor = rs.getNString("flavor");
                    it.setFlavor(flavor != null ? flavor : "Mặc định");

                    it.setUnitPrice(price);
                    it.setQuantity(qty);
                    it.setSelected(true);
                    return it;
                }
            }
        }

        return null;
    }

    // ===============================
    // CLAMP CART TO STOCK
    // ===============================
    public void clampCartToStock(int cartId) throws Exception {
        String sql = """
            SELECT ci.productID, ci.variantID, ci.quantity
            FROM CartItem ci
            WHERE ci.cartID = ?
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int productId = rs.getInt("productID");
                    int variantId = rs.getInt("variantID");
                    int qty = rs.getInt("quantity");

                    int stock = getAvailableStock(productId, variantId);

                    if (stock <= 0) {
                        removeItem(cartId, productId, variantId);
                    } else if (qty > stock) {
                        updateQuantity(cartId, productId, variantId, stock);
                    }
                }
            }
        }
    }
}