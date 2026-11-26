package dal;

import model.CartItemView;
import model.Order;
import model.OrderItemView;

import java.sql.*;
import java.util.*;

public class OrderDAO extends DBContext {

    private static final int PAGE_SIZE = 10;

    public int getPageSize() {
        return PAGE_SIZE;
    }

    public int countAll() {
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM Orders");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public List<Order> getByPage(int page) {
        List<Order> list = new ArrayList<>();
        String sql = """
            SELECT o.orderID,
                   ISNULL(u.fullName, N'Khách vãng lai') AS customerName,
                   o.orderDate, o.status,
                   ISNULL(o.totalAmount, 0) AS totalAmount,
                   ISNULL(o.shippingFee, 0) AS shippingFee,
                   ISNULL(o.adminLoss, 0) AS adminLoss,
                   o.userID
            FROM Orders o
            LEFT JOIN Users u ON o.userID = u.userID
            ORDER BY o.orderDate DESC
            OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, (page - 1) * PAGE_SIZE);
            ps.setInt(2, PAGE_SIZE);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapOrder(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Order> getAll() {
        List<Order> list = new ArrayList<>();
        String sql = """
            SELECT o.orderID,
                   ISNULL(u.fullName, N'Khách vãng lai') AS customerName,
                   o.orderDate, o.status,
                   ISNULL(o.totalAmount, 0) AS totalAmount,
                   ISNULL(o.shippingFee, 0) AS shippingFee,
                   ISNULL(o.adminLoss, 0) AS adminLoss,
                   o.userID
            FROM Orders o
            LEFT JOIN Users u ON o.userID = u.userID
            ORDER BY o.orderDate DESC
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapOrder(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Thêm hàm này để khớp với AdminServlet
    public List<Order> getAllOrders() {
        return getAll();
    }

    public Order getById(int id) {
        String sql = "SELECT orderID, userID, status, totalAmount, shippingFee, adminLoss FROM Orders WHERE orderID=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Order o = new Order();
                    o.setOrderID(rs.getInt("orderID"));
                    o.setUserID(rs.getInt("userID"));
                    o.setStatus(rs.getString("status"));
                    o.setTotalAmount(rs.getDouble("totalAmount"));
                    o.setShippingFee(rs.getDouble("shippingFee"));
                    try {
                        o.setAdminLoss(rs.getDouble("adminLoss"));
                    } catch (Exception ignored) {
                    }
                    return o;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    private Order mapOrder(ResultSet rs) throws SQLException {
        Order o = new Order(
                rs.getInt("orderID"),
                rs.getString("customerName"),
                rs.getDate("orderDate"),
                rs.getString("status"),
                rs.getDouble("totalAmount"),
                rs.getDouble("shippingFee"),
                rs.getDouble("adminLoss")
        );
        o.setUserID(rs.getInt("userID"));
        return o;
    }

    public void updateStatus(int id, String status) {
        String sqlGetOldStatus = "SELECT userID, status FROM Orders WHERE orderID=?";
        String sqlOrder = "UPDATE Orders SET status=? WHERE orderID=?";
        String sqlShipment = "UPDATE Shipment SET status=? WHERE orderID=?";
        String sqlPayment = "UPDATE Payment SET status=?, paidTime=? WHERE orderID=?";

        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                Integer userId = null;
                String oldStatus = null;

                try (PreparedStatement ps = con.prepareStatement(sqlGetOldStatus)) {
                    ps.setInt(1, id);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            userId = rs.getInt("userID");
                            oldStatus = rs.getString("status");
                        }
                    }
                }

                String shipmentStatus = null;
                String paymentStatus = null;
                Timestamp paidTime = null;

                if (status != null) {
                    String st = status.trim().toLowerCase();
                    if (st.equals("processing") || st.equals("confirmed")) {
                        shipmentStatus = "Confirmed";
                    } else if (st.equals("shipped")) {
                        shipmentStatus = "Shipping";
                    } else if (st.equals("delivered")) {
                        shipmentStatus = "Delivered";
                    } else if (st.equals("completed")) {
                        shipmentStatus = "Delivered";
                        paymentStatus = "Paid";
                        paidTime = new Timestamp(System.currentTimeMillis());
                    } else if (st.equals("cancelled")) {
                        shipmentStatus = "Cancelled";
                        paymentStatus = "Cancelled";
                    }
                }

                if (status != null
                        && "cancelled".equalsIgnoreCase(status.trim())
                        && oldStatus != null
                        && !"Cancelled".equalsIgnoreCase(oldStatus)
                        && !"Completed".equalsIgnoreCase(oldStatus)
                        && !"Bomb".equalsIgnoreCase(oldStatus)) {
                    restoreStock(con, id);
                }

                try (PreparedStatement ps = con.prepareStatement(sqlOrder)) {
                    ps.setString(1, status);
                    ps.setInt(2, id);
                    ps.executeUpdate();
                }

                if (shipmentStatus != null) {
                    try (PreparedStatement ps = con.prepareStatement(sqlShipment)) {
                        ps.setString(1, shipmentStatus);
                        ps.setInt(2, id);
                        ps.executeUpdate();
                    }
                }

                if (paymentStatus != null) {
                    try (PreparedStatement ps = con.prepareStatement(sqlPayment)) {
                        ps.setString(1, paymentStatus);
                        ps.setTimestamp(2, paidTime);
                        ps.setInt(3, id);
                        ps.executeUpdate();
                    }
                }

                con.commit();

                if (userId != null) {
                    addNotification(userId, "Đơn hàng #" + id + " đã chuyển sang: " + status);
                }
            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public boolean cancelOrder(int id) {
        String checkSql = "SELECT userID, status FROM Orders WHERE orderID=?";
        String updateSql = "UPDATE Orders SET status='Cancelled' WHERE orderID=?";

        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                Integer userId = null;
                String currentStatus = null;

                try (PreparedStatement ps = con.prepareStatement(checkSql)) {
                    ps.setInt(1, id);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            userId = rs.getInt("userID");
                            currentStatus = rs.getString("status");
                        }
                    }
                }

                if (userId == null || currentStatus == null || !"Pending".equalsIgnoreCase(currentStatus)) {
                    con.rollback();
                    return false;
                }

                restoreStock(con, id);

                try (PreparedStatement ps = con.prepareStatement(updateSql)) {
                    ps.setInt(1, id);
                    ps.executeUpdate();
                }

                con.commit();
                addNotification(userId, "Đơn hàng #" + id + " đã bị hủy.");
                return true;
            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public void markBomb(int orderID, int userID) {
    markBombOnce(orderID, userID);
}

    public void addNotification(int userID, String message) {
        String sql = "INSERT INTO Notifications(userID,message,createdDate) VALUES(?,?,GETDATE())";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userID);
            ps.setString(2, message);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public List<Map<String, Object>> getOrdersByUser(int userId) throws Exception {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = """
            SELECT o.orderID, o.orderCode, o.orderDate, o.totalAmount, o.status,
                   p.method AS paymentMethod
            FROM Orders o
            LEFT JOIN Payment p ON o.orderID = p.orderID
            WHERE o.userID = ?
            ORDER BY o.orderDate DESC
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("orderID", rs.getInt("orderID"));
                    m.put("orderCode", rs.getString("orderCode"));
                    m.put("orderDate", rs.getTimestamp("orderDate"));
                    m.put("totalAmount", rs.getDouble("totalAmount"));
                    m.put("status", rs.getNString("status"));
                    m.put("paymentMethod", rs.getNString("paymentMethod"));
                    list.add(m);
                }
            }
        }
        return list;
    }

    public void cancelOrder(int orderId, int userId) throws Exception {
        String check = "SELECT status FROM Orders WHERE orderID=? AND userID=?";

        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                String status = null;

                try (PreparedStatement ps = con.prepareStatement(check)) {
                    ps.setInt(1, orderId);
                    ps.setInt(2, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            status = rs.getNString("status");
                        }
                    }
                }

                if (status == null || !"Pending".equalsIgnoreCase(status)) {
                    con.rollback();
                    return;
                }

                restoreStock(con, orderId);

                for (String sql : new String[]{
                        "UPDATE Orders SET status=N'Cancelled' WHERE orderID=? AND userID=?",
                        "UPDATE Shipment SET status=N'Cancelled' WHERE orderID=?",
                        "UPDATE Payment SET status=N'Cancelled' WHERE orderID=?"
                }) {
                    try (PreparedStatement ps = con.prepareStatement(sql)) {
                        ps.setInt(1, orderId);
                        if (sql.contains("userID")) {
                            ps.setInt(2, userId);
                        }
                        ps.executeUpdate();
                    }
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

    public Map<String, Object> getOrderSummary(int orderId, int userId) throws Exception {
        String sql = "SELECT orderID, orderCode, orderDate, subTotal, shippingFee, totalAmount, status, voucherID " +
                     "FROM Orders WHERE orderID=? AND userID=?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("orderID", rs.getInt("orderID"));
                    m.put("orderCode", rs.getString("orderCode"));
                    m.put("orderDate", rs.getTimestamp("orderDate"));
                    m.put("subTotal", rs.getDouble("subTotal"));
                    m.put("shippingFee", rs.getDouble("shippingFee"));
                    m.put("totalAmount", rs.getDouble("totalAmount"));
                    m.put("status", rs.getNString("status"));
                    m.put("voucherID", rs.getObject("voucherID"));
                    return m;
                }
            }
        }
        return null;
    }

    public List<Map<String, Object>> getOrderItems(int orderId, int userId) throws Exception {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = """
            SELECT od.productID, od.variantID, od.unitPriceSnapshot, od.quantity, od.lineTotal,
                   p.productName, p.image, v.flavor
            FROM OrderDetail od
            JOIN Orders o ON od.orderID = o.orderID
            JOIN Products p ON od.productID = p.productID
            LEFT JOIN ProductVariants v ON od.variantID = v.variantID
            WHERE od.orderID = ? AND o.userID = ?
            ORDER BY od.orderDetailID
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("productID", rs.getInt("productID"));
                    m.put("variantID", rs.getObject("variantID"));
                    m.put("productName", rs.getNString("productName"));
                    m.put("image", rs.getString("image"));
                    m.put("flavor", rs.getNString("flavor") != null ? rs.getNString("flavor") : "Mặc định");
                    m.put("unitPrice", rs.getDouble("unitPriceSnapshot"));
                    m.put("quantity", rs.getInt("quantity"));
                    m.put("lineTotal", rs.getDouble("lineTotal"));
                    list.add(m);
                }
            }
        }
        return list;
    }

    public Map<String, Object> getShipment(int orderId, int userId) throws Exception {
        String sql = "SELECT s.receiverName, s.receiverPhone, s.addressText, s.status " +
                     "FROM Shipment s JOIN Orders o ON s.orderID=o.orderID WHERE s.orderID=? AND o.userID=?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("receiverName", rs.getNString("receiverName"));
                    m.put("receiverPhone", rs.getString("receiverPhone"));
                    m.put("addressText", rs.getNString("addressText"));
                    m.put("status", rs.getNString("status"));
                    return m;
                }
            }
        }
        return null;
    }

    public Map<String, Object> getPayment(int orderId, int userId) throws Exception {
        String sql = "SELECT p.method, p.status FROM Payment p JOIN Orders o ON p.orderID=o.orderID " +
                     "WHERE p.orderID=? AND o.userID=?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("method", rs.getNString("method"));
                    m.put("status", rs.getNString("status"));
                    return m;
                }
            }
        }
        return null;
    }

    public int createOrderFull(int userId, List<CartItemView> selectedItems,
                           double subTotal, double shippingFee, double totalAmount,
                           Integer voucherId, String status, String paymentMethod,
                           String receiverName, String receiverPhone, String addressText) throws Exception {
    if (selectedItems == null || selectedItems.isEmpty()) {
        throw new RuntimeException("Không có sản phẩm nào được chọn.");
    }

    String sqlOrder = "INSERT INTO Orders(userID,orderDate,subTotal,shippingFee,totalAmount,status,voucherID,orderCode) " +
                      "VALUES(?,GETDATE(),?,?,?,?,?,?)";

    String sqlDetail = "INSERT INTO OrderDetail(orderID,productID,variantID,unitPriceSnapshot,quantity,lineTotal) " +
                       "VALUES(?,?,?,?,?,?)";

    String sqlShipment = """
        INSERT INTO Shipment(orderID,trackingNo,carrierName,receiverName,receiverPhone,addressText,status,shipTime)
        VALUES(?,?,?,?,?,?,?,GETDATE())
        """;

    String sqlPayment = "INSERT INTO Payment(orderID,method,transactionID,paidTime,status) VALUES(?,?,NULL,NULL,?)";

    String sqlDeductVariantStock = """
        UPDATE ProductVariants
        SET stock = stock - ?
        WHERE variantID = ?
          AND stock >= ?
        """;

    try (Connection con = getConnection()) {
        con.setAutoCommit(false);
        try {
            String orderCode = "OD" + System.currentTimeMillis();
            int orderId;

            try (PreparedStatement psVariantStock = con.prepareStatement(sqlDeductVariantStock)) {
                for (CartItemView i : selectedItems) {
                    int quantity = i.getQuantity();
                    int variantId = i.getVariantID();
                    int productId = i.getProductID();

                    if (variantId <= 0) {
                        throw new RuntimeException("Sản phẩm #" + productId + " chưa có biến thể hợp lệ để đặt hàng.");
                    }

                    psVariantStock.setInt(1, quantity);
                    psVariantStock.setInt(2, variantId);
                    psVariantStock.setInt(3, quantity);

                    int updated = psVariantStock.executeUpdate();
                    if (updated == 0) {
                        throw new RuntimeException("Sản phẩm không đủ số lượng trong kho.");
                    }
                }
            }

            try (PreparedStatement ps = con.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, userId);
                ps.setDouble(2, subTotal);
                ps.setDouble(3, shippingFee);
                ps.setDouble(4, totalAmount);
                ps.setString(5, status);

                if (voucherId == null) {
                    ps.setNull(6, Types.INTEGER);
                } else {
                    ps.setInt(6, voucherId);
                }

                ps.setString(7, orderCode);
                ps.executeUpdate();

                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (!rs.next()) {
                        throw new RuntimeException("Không lấy được orderID.");
                    }
                    orderId = rs.getInt(1);
                }
            }

            try (PreparedStatement ps = con.prepareStatement(sqlDetail)) {
                for (CartItemView i : selectedItems) {
                    int vid = i.getVariantID();
                    if (vid <= 0) {
                        throw new RuntimeException("Sản phẩm không có variant hợp lệ.");
                    }

                    ps.setInt(1, orderId);
                    ps.setInt(2, i.getProductID());
                    ps.setInt(3, vid);
                    ps.setDouble(4, i.getUnitPrice());
                    ps.setInt(5, i.getQuantity());
                    ps.setDouble(6, i.getLineTotal());
                    ps.addBatch();
                }
                ps.executeBatch();
            }

            // TẠO SHIPMENT ĐẦY ĐỦ NGAY TỪ ĐÂY
            String trackingNo = "TRK" + String.format("%05d", orderId);
            String carrierName = controller.CheckoutServlet.DEFAULT_CARRIER;
            if (carrierName == null || carrierName.trim().isEmpty()) {
                carrierName = "Giao Hàng Tiết Kiệm";
            }

            try (PreparedStatement ps = con.prepareStatement(sqlShipment)) {
                ps.setInt(1, orderId);
                ps.setString(2, trackingNo);
                ps.setNString(3, carrierName);
                ps.setNString(4, receiverName);
                ps.setString(5, receiverPhone);
                ps.setNString(6, addressText);
                ps.setNString(7, "Preparing");
                ps.executeUpdate();
            }

            String payStatus = "COD".equalsIgnoreCase(paymentMethod) ? "Unpaid" : "Pending";
            try (PreparedStatement ps = con.prepareStatement(sqlPayment)) {
                ps.setInt(1, orderId);
                ps.setNString(2, paymentMethod);
                ps.setNString(3, payStatus);
                ps.executeUpdate();
            }

            con.commit();
            return orderId;

        } catch (Exception e) {
            con.rollback();
            throw e;
        } finally {
            con.setAutoCommit(true);
        }
    }
}

    public void updateOrderCode(int orderId, String code) throws Exception {
        String sql = "UPDATE Orders SET orderCode=? WHERE orderID=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, code);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
    }

    private void restoreStock(Connection con, int orderId) throws Exception {
        String sql = """
            SELECT productID, variantID, quantity
            FROM OrderDetail
            WHERE orderID = ?
            """;

        String sqlRestoreVariant = """
            UPDATE ProductVariants
            SET stock = stock + ?
            WHERE variantID = ?
            """;

        try (PreparedStatement psGet = con.prepareStatement(sql);
             PreparedStatement psVariant = con.prepareStatement(sqlRestoreVariant)) {
            psGet.setInt(1, orderId);
            try (ResultSet rs = psGet.executeQuery()) {
                while (rs.next()) {
                    int quantity = rs.getInt("quantity");
                    Object variantObj = rs.getObject("variantID");
                    if (variantObj != null) {
                        int variantId = rs.getInt("variantID");
                        psVariant.setInt(1, quantity);
                        psVariant.setInt(2, variantId);
                        psVariant.executeUpdate();
                    }
                }
            }
        }
    }

    public List<Map<String, Object>> getOrdersByUserAndSearch(int userId, String status, String keyword) throws Exception {
        List<Map<String, Object>> list = new ArrayList<>();

        StringBuilder sql = new StringBuilder("""
            SELECT DISTINCT
                   o.orderID,
                   o.orderCode,
                   o.orderDate,
                   o.totalAmount,
                   o.status,
                   p.method AS paymentMethod
            FROM Orders o
            LEFT JOIN Payment p ON o.orderID = p.orderID
            LEFT JOIN OrderDetail od ON o.orderID = od.orderID
            LEFT JOIN Products pr ON od.productID = pr.productID
            WHERE o.userID = ?
        """);

        List<Object> params = new ArrayList<>();
        params.add(userId);

        if (status != null && !status.isBlank() && !"all".equalsIgnoreCase(status)) {
            sql.append(" AND ");
            appendStatusCondition(sql, status);
        }

        if (keyword != null && !keyword.isBlank()) {
            sql.append("""
                 AND (
                        REPLACE(o.orderCode, '#', '') LIKE ?
                        OR pr.productName LIKE ?
                     )
            """);

            String rawKeyword = keyword.trim();
            String orderKeyword = "%" + rawKeyword.replace("#", "") + "%";
            String productKeyword = "%" + rawKeyword + "%";
            params.add(orderKeyword);
            params.add(productKeyword);
        }

        sql.append(" ORDER BY o.orderDate DESC");

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("orderID", rs.getInt("orderID"));
                    m.put("orderCode", rs.getString("orderCode"));
                    m.put("orderDate", rs.getTimestamp("orderDate"));
                    m.put("totalAmount", rs.getDouble("totalAmount"));
                    m.put("status", rs.getNString("status"));
                    m.put("paymentMethod", rs.getNString("paymentMethod"));
                    list.add(m);
                }
            }
        }

        return list;
    }

    private void appendStatusCondition(StringBuilder sql, String status) {
        String st = status.trim().toLowerCase();
        switch (st) {
            case "pending":
                sql.append(" LOWER(LTRIM(RTRIM(o.status))) = 'pending' ");
                break;
            case "processing":
                sql.append(" LOWER(LTRIM(RTRIM(o.status))) IN ('processing', 'approved', 'confirmed') ");
                break;
            case "shipping":
                sql.append(" LOWER(LTRIM(RTRIM(o.status))) = 'shipped' ");
                break;
            case "delivered":
                sql.append(" LOWER(LTRIM(RTRIM(o.status))) IN ('delivered', 'completed') ");
                break;
            case "cancelled":
                sql.append(" LOWER(LTRIM(RTRIM(o.status))) IN ('cancelled', 'bomb') ");
                break;
            default:
                sql.append(" 1 = 1 ");
                break;
        }
    }

    public List<OrderItemView> getOrderItems(int orderId) {
        List<OrderItemView> list = new ArrayList<>();
        String sql =
            "SELECT p.productName, p.image, pv.flavor, od.quantity, od.unitPriceSnapshot, " +
            "       od.lineTotal AS subtotal " +
            "FROM OrderDetail od " +
            "JOIN Products p ON od.productID = p.productID " +
            "LEFT JOIN ProductVariants pv ON od.variantID = pv.variantID " +
            "WHERE od.orderID = ? " +
            "ORDER BY od.orderDetailID";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItemView item = new OrderItemView();
                    item.setProductName(rs.getString("productName"));
                    item.setImage(rs.getString("image"));
                    item.setFlavor(rs.getString("flavor"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setPrice(rs.getDouble("unitPriceSnapshot"));
                    item.setSubtotal(rs.getDouble("subtotal"));
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Map<String, Object>> getOrderItemsForList(int orderId, int userId) throws Exception {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = """
            SELECT od.productID,
                   od.variantID,
                   od.unitPriceSnapshot,
                   od.quantity,
                   od.lineTotal,
                   p.productName,
                   p.image,
                   pv.flavor
            FROM OrderDetail od
            JOIN Orders o ON od.orderID = o.orderID
            JOIN Products p ON od.productID = p.productID
            LEFT JOIN ProductVariants pv ON od.variantID = pv.variantID
            WHERE od.orderID = ? AND o.userID = ?
            ORDER BY od.orderDetailID
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("productID", rs.getInt("productID"));
                    m.put("variantID", rs.getObject("variantID"));
                    m.put("productName", rs.getNString("productName"));
                    m.put("image", rs.getString("image"));
                    m.put("flavor", rs.getNString("flavor") != null ? rs.getNString("flavor") : "Mặc định");
                    m.put("unitPrice", rs.getDouble("unitPriceSnapshot"));
                    m.put("quantity", rs.getInt("quantity"));
                    m.put("lineTotal", rs.getDouble("lineTotal"));
                    list.add(m);
                }
            }
        }
        return list;
    }
    public boolean canMarkBomb(int orderID) {
    String sql = "SELECT status FROM Orders WHERE orderID = ?";
    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setInt(1, orderID);
        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String status = rs.getString("status");
                return status != null
                        && !"Bomb".equalsIgnoreCase(status.trim())
                        && !"Completed".equalsIgnoreCase(status.trim())
                        && !"Cancelled".equalsIgnoreCase(status.trim());
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
    return false;
}

public boolean markBombOnce(int orderID, int userID) {
    String checkSql = "SELECT status FROM Orders WHERE orderID = ?";
    try (Connection con = getConnection()) {
        con.setAutoCommit(false);
        try {
            String currentStatus = null;

            try (PreparedStatement ps = con.prepareStatement(checkSql)) {
                ps.setInt(1, orderID);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        currentStatus = rs.getString("status");
                    } else {
                        con.rollback();
                        return false;
                    }
                }
            }

            if (currentStatus == null) {
                con.rollback();
                return false;
            }

            String st = currentStatus.trim();

            if ("Bomb".equalsIgnoreCase(st)
                    || "Completed".equalsIgnoreCase(st)
                    || "Cancelled".equalsIgnoreCase(st)) {
                con.rollback();
                return false;
            }

            restoreStock(con, orderID);

            try (PreparedStatement ps1 = con.prepareStatement(
                    "UPDATE Orders SET status='Bomb', adminLoss=shippingFee WHERE orderID=?")) {
                ps1.setInt(1, orderID);
                ps1.executeUpdate();
            }

            try (PreparedStatement ps2 = con.prepareStatement(
                    "UPDATE Shipment SET status='Cancelled' WHERE orderID=?")) {
                ps2.setInt(1, orderID);
                ps2.executeUpdate();
            }

            try (PreparedStatement ps3 = con.prepareStatement(
                    "UPDATE Payment SET status='Cancelled' WHERE orderID=?")) {
                ps3.setInt(1, orderID);
                ps3.executeUpdate();
            }

            try (PreparedStatement ps4 = con.prepareStatement(
                    "UPDATE Users SET bombCount = bombCount + 1 WHERE userID=?")) {
                ps4.setInt(1, userID);
                ps4.executeUpdate();
            }

            try (PreparedStatement ps5 = con.prepareStatement(
                    "UPDATE Users SET isBanned=1 WHERE bombCount>=3 AND userID=?")) {
                ps5.setInt(1, userID);
                ps5.executeUpdate();
            }

            con.commit();
            addNotification(userID, "Bạn đã bom hàng. Vi phạm 3 lần sẽ bị khóa tài khoản.");
            return true;

        } catch (Exception e) {
            con.rollback();
            throw e;
        } finally {
            con.setAutoCommit(true);
        }
    } catch (Exception e) {
        e.printStackTrace();
        return false;
    }
}
}