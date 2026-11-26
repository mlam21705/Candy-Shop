package dal;

import model.Shipment;
import java.sql.*;
import java.util.*;

public class ShipmentDAO extends DBContext {

    private static final int PAGE_SIZE = 10;

    public int getPageSize() {
        return PAGE_SIZE;
    }

    // ════════════════════════════════════════════════════════
    // COUNT
    // ════════════════════════════════════════════════════════
    public int countAll() {
        String sql = "SELECT COUNT(*) FROM Shipment";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // ════════════════════════════════════════════════════════
    // GET BY PAGE
    // ════════════════════════════════════════════════════════
    public List<Shipment> getByPage(int page) {
        List<Shipment> list = new ArrayList<>();
        String sql = """
            SELECT s.*,
                   ISNULL(CAST(o.orderCode AS NVARCHAR(50)), CAST(s.orderID AS NVARCHAR(50))) AS orderCode,
                   ISNULL(u.fullName, N'Khách vãng lai') AS customerName
            FROM Shipment s
            LEFT JOIN Orders o ON s.orderID = o.orderID
            LEFT JOIN Users u ON o.userID = u.userID
            ORDER BY s.shipmentID DESC
            OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, (page - 1) * PAGE_SIZE);
            ps.setInt(2, PAGE_SIZE);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(map(rs));
                }
            }

            System.out.println("[ShipmentDAO] getByPage(" + page + ") -> " + list.size() + " rows");

        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ════════════════════════════════════════════════════════
    // GET ALL
    // ════════════════════════════════════════════════════════
    public List<Shipment> getAll() {
        List<Shipment> list = new ArrayList<>();
        String sql = """
            SELECT s.*,
                   ISNULL(CAST(o.orderCode AS NVARCHAR(50)), CAST(s.orderID AS NVARCHAR(50))) AS orderCode,
                   ISNULL(u.fullName, N'Khách vãng lai') AS customerName
            FROM Shipment s
            LEFT JOIN Orders o ON s.orderID = o.orderID
            LEFT JOIN Users u ON o.userID = u.userID
            ORDER BY s.shipmentID DESC
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(map(rs));
            }

            System.out.println("[ShipmentDAO] getAll() -> " + list.size() + " rows");

        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ════════════════════════════════════════════════════════
    // GET BY ID
    // ════════════════════════════════════════════════════════
    public Shipment getById(int id) {
        String sql = """
            SELECT s.*,
                   ISNULL(CAST(o.orderCode AS NVARCHAR(50)), CAST(s.orderID AS NVARCHAR(50))) AS orderCode,
                   ISNULL(u.fullName, N'Khách vãng lai') AS customerName
            FROM Shipment s
            LEFT JOIN Orders o ON s.orderID = o.orderID
            LEFT JOIN Users u ON o.userID = u.userID
            WHERE s.shipmentID = ?
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return map(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // ════════════════════════════════════════════════════════
    // GET BY ORDER ID
    // ════════════════════════════════════════════════════════
    public Shipment getByOrderId(int orderID) {
        String sql = """
            SELECT s.*,
                   ISNULL(CAST(o.orderCode AS NVARCHAR(50)), CAST(s.orderID AS NVARCHAR(50))) AS orderCode,
                   ISNULL(u.fullName, N'Khách vãng lai') AS customerName
            FROM Shipment s
            LEFT JOIN Orders o ON s.orderID = o.orderID
            LEFT JOIN Users u ON o.userID = u.userID
            WHERE s.orderID = ?
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderID);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return map(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // ════════════════════════════════════════════════════════
    // INSERT
    // ════════════════════════════════════════════════════════
   public void insert(Shipment s) {
    String finalTrackingNo = (s.getTrackingNo() == null || s.getTrackingNo().isBlank())
            ? "TRK" + String.format("%05d", s.getOrderID())
            : s.getTrackingNo().trim();

    String finalCarrierName = (s.getCarrierName() == null || s.getCarrierName().isBlank())
            ? "Giao Hàng Tiết Kiệm"
            : s.getCarrierName().trim();

    String finalReceiverName = (s.getReceiverName() == null) ? "" : s.getReceiverName().trim();
    String finalReceiverPhone = (s.getReceiverPhone() == null) ? "" : s.getReceiverPhone().trim();
    String finalAddressText = (s.getAddressText() == null) ? "" : s.getAddressText().trim();
    String finalStatus = (s.getStatus() == null || s.getStatus().isBlank())
            ? "Preparing"
            : s.getStatus().trim();

    String sql = """
        INSERT INTO Shipment
            (orderID, trackingNo, carrierName, shipTime,
             receiverName, receiverPhone, addressText, status)
        VALUES (?,?,?,GETDATE(),?,?,?,?)
        """;

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setInt(1, s.getOrderID());
        ps.setString(2, finalTrackingNo);
        ps.setString(3, finalCarrierName);
        ps.setString(4, finalReceiverName);
        ps.setString(5, finalReceiverPhone);
        ps.setString(6, finalAddressText);
        ps.setString(7, finalStatus);

        System.out.println("[ShipmentDAO] INSERT shipment:"
                + " orderID=" + s.getOrderID()
                + ", trackingNo=" + finalTrackingNo
                + ", carrierName=" + finalCarrierName
                + ", receiverName=" + finalReceiverName
                + ", receiverPhone=" + finalReceiverPhone
                + ", addressText=" + finalAddressText
                + ", status=" + finalStatus);

        ps.executeUpdate();

        syncOrderStatus(s.getOrderID(), finalStatus);

    } catch (Exception e) {
        e.printStackTrace();
    }
}
    // ════════════════════════════════════════════════════════
    // UPDATE
    // ════════════════════════════════════════════════════════
    public void update(Shipment s) {
        String sql = """
            UPDATE Shipment SET
                trackingNo    = ?,
                carrierName   = ?,
                receiverName  = ?,
                receiverPhone = ?,
                addressText   = ?,
                status        = ?,
                deliverTime   = CASE WHEN ? = 'Delivered' THEN GETDATE() ELSE deliverTime END
            WHERE shipmentID = ?
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, s.getTrackingNo());
            ps.setString(2, s.getCarrierName());
            ps.setString(3, s.getReceiverName());
            ps.setString(4, s.getReceiverPhone());
            ps.setString(5, s.getAddressText());
            ps.setString(6, s.getStatus());
            ps.setString(7, s.getStatus());
            ps.setInt(8, s.getShipmentID());
            ps.executeUpdate();

            syncOrderStatus(s.getOrderID(), s.getStatus());

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ════════════════════════════════════════════════════════
    // SYNC ORDER STATUS
    // ════════════════════════════════════════════════════════
    private void syncOrderStatus(int orderID, String shipStatus) {
        if (shipStatus == null) return;

        String orderStatus = switch (shipStatus) {
            case "Shipping" -> "Shipped";
            case "Delivered" -> "Completed";
            case "Failed" -> "Cancelled";
            default -> null;
        };

        if (orderStatus == null) return;

        String sql = "UPDATE Orders SET status = ? WHERE orderID = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, orderStatus);
            ps.setInt(2, orderID);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ════════════════════════════════════════════════════════
    // MAP
    // ════════════════════════════════════════════════════════
    private Shipment map(ResultSet rs) throws SQLException {
        Shipment s = new Shipment();
        s.setShipmentID(rs.getInt("shipmentID"));
        s.setOrderID(rs.getInt("orderID"));
        s.setTrackingNo(rs.getString("trackingNo"));
        s.setCarrierName(rs.getString("carrierName"));
        s.setShipTime(rs.getTimestamp("shipTime"));
        s.setDeliverTime(rs.getTimestamp("deliverTime"));
        s.setReceiverName(rs.getString("receiverName"));
        s.setReceiverPhone(rs.getString("receiverPhone"));
        s.setAddressText(rs.getString("addressText"));
        s.setStatus(rs.getString("status"));

        try {
            s.setOrderCode(rs.getString("orderCode"));
        } catch (Exception ignored) {
        }

        try {
            s.setCustomerName(rs.getString("customerName"));
        } catch (Exception ignored) {
        }

        return s;
    }
}