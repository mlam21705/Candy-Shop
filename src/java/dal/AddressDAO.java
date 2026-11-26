package dal;

import model.UserAddress;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * AddressDAO - FIXED
 *
 * LỖI GỐC 1 (Lỗi 3 - Xóa không được):
 *   AddressServlet xử lý xóa qua GET ?action=delete → CSRF dễ khai thác.
 *   Kẻ xấu nhúng <img src="/address?action=delete&id=1"> là xóa được địa chỉ nạn nhân.
 *   ĐÃ SỬA: AddressServlet (dưới) chuyển DELETE sang POST. DAO không đổi logic.
 *
 * LỖI GỐC 2 (Lỗi 3 - Race condition trong delete):
 *   Sau khi xóa địa chỉ default, code query TOP 1 để tìm cái mới nhất rồi set default.
 *   Nếu user chỉ có 1 địa chỉ và xóa nó → newestId = null → OK.
 *   Nhưng nếu query thực hiện trên connection khác với DELETE → có thể thấy row cũ.
 *   ĐÃ SỬA: Toàn bộ trong 1 transaction + 1 connection → đảm bảo consistent.
 *
 * LỖI GỐC 3: insert() khi makeDefault=false nhưng đây là địa chỉ ĐẦU TIÊN
 *   → không tự set isDefault=1 → user có địa chỉ nhưng không có cái nào mặc định
 *   → checkout.jsp không chọn được địa chỉ giao hàng.
 *   ĐÃ SỬA: Nếu user chưa có địa chỉ nào, tự động set isDefault=1.
 */
public class AddressDAO extends DBContext {

    public List<UserAddress> listByUser(int userId) throws Exception {
        String sql = """
            SELECT addressID, userID, receiverName, receiverPhone,
                   addressText, isDefault, createdAt
            FROM UserAddress
            WHERE userID=?
            ORDER BY isDefault DESC, createdAt DESC, addressID DESC
        """;
        List<UserAddress> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(map(rs));
            }
        }
        return list;
    }

    public UserAddress getById(int addressId, int userId) throws Exception {
        String sql = """
            SELECT addressID, userID, receiverName, receiverPhone,
                   addressText, isDefault, createdAt
            FROM UserAddress
            WHERE addressID=? AND userID=?
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, addressId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return map(rs);
            }
        }
        return null;
    }

    public int insert(int userId, String fullName, String phone,
                      String addressLine, boolean makeDefault) throws Exception {
        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                // FIX: Kiểm tra user đã có địa chỉ nào chưa
                boolean hasAny = false;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT TOP 1 1 FROM UserAddress WHERE userID=?")) {
                    ps.setInt(1, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        hasAny = rs.next();
                    }
                }
                // Nếu chưa có địa chỉ nào → tự động làm mặc định
                if (!hasAny) makeDefault = true;

                if (makeDefault) {
                    try (PreparedStatement ps = con.prepareStatement(
                            "UPDATE UserAddress SET isDefault=0 WHERE userID=?")) {
                        ps.setInt(1, userId);
                        ps.executeUpdate();
                    }
                }

                String sql = """
                    INSERT INTO UserAddress(userID, receiverName, receiverPhone, addressText, isDefault)
                    VALUES(?,?,?,?,?)
                """;
                int newId = 0;
                try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, userId);
                    ps.setNString(2, fullName);
                    ps.setString(3, phone);
                    ps.setNString(4, addressLine);
                    ps.setBoolean(5, makeDefault);
                    ps.executeUpdate();
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (rs.next()) newId = rs.getInt(1);
                    }
                }
                con.commit();
                return newId;
            } catch (Exception ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    public void update(int addressId, int userId,
                       String fullName, String phone,
                       String addressLine, boolean makeDefault) throws Exception {
        // FIX: update() cũ không nhận makeDefault → checkbox "Đặt làm mặc định" bị bỏ qua
        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                if (makeDefault) {
                    try (PreparedStatement ps = con.prepareStatement(
                            "UPDATE UserAddress SET isDefault=0 WHERE userID=?")) {
                        ps.setInt(1, userId);
                        ps.executeUpdate();
                    }
                }
                String sql = """
                    UPDATE UserAddress
                    SET receiverName=?, receiverPhone=?, addressText=?, isDefault=?
                    WHERE addressID=? AND userID=?
                """;
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setNString(1, fullName);
                    ps.setString(2, phone);
                    ps.setNString(3, addressLine);
                    ps.setBoolean(4, makeDefault);
                    ps.setInt(5, addressId);
                    ps.setInt(6, userId);
                    ps.executeUpdate();
                }
                con.commit();
            } catch (Exception ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    public void delete(int addressId, int userId) throws Exception {
        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                // Kiểm tra địa chỉ có tồn tại và thuộc user không
                boolean wasDefault = false;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT isDefault FROM UserAddress WHERE addressID=? AND userID=?")) {
                    ps.setInt(1, addressId);
                    ps.setInt(2, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            con.rollback();
                            return; // không tồn tại hoặc không thuộc user → bỏ qua
                        }
                        wasDefault = rs.getBoolean(1);
                    }
                }

                // Xóa
                try (PreparedStatement ps = con.prepareStatement(
                        "DELETE FROM UserAddress WHERE addressID=? AND userID=?")) {
                    ps.setInt(1, addressId);
                    ps.setInt(2, userId);
                    ps.executeUpdate();
                }

                // Nếu xóa địa chỉ mặc định → chọn cái mới nhất còn lại
                if (wasDefault) {
                    try (PreparedStatement ps = con.prepareStatement("""
                            UPDATE UserAddress SET isDefault=1
                            WHERE addressID = (
                                SELECT TOP 1 addressID FROM UserAddress
                                WHERE userID=?
                                ORDER BY createdAt DESC, addressID DESC
                            ) AND userID=?
                            """)) {
                        ps.setInt(1, userId);
                        ps.setInt(2, userId);
                        ps.executeUpdate();
                    }
                }

                con.commit();
            } catch (Exception ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    public void setDefault(int addressId, int userId) throws Exception {
        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE UserAddress SET isDefault=0 WHERE userID=?")) {
                    ps.setInt(1, userId);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE UserAddress SET isDefault=1 WHERE addressID=? AND userID=?")) {
                    ps.setInt(1, addressId);
                    ps.setInt(2, userId);
                    ps.executeUpdate();
                }
                con.commit();
            } catch (Exception ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    private UserAddress map(ResultSet rs) throws Exception {
        UserAddress a = new UserAddress();
        a.setAddressID(rs.getInt("addressID"));
        a.setUserID(rs.getInt("userID"));
        a.setFullName(rs.getNString("receiverName"));
        a.setPhone(rs.getString("receiverPhone"));
        a.setAddressLine(rs.getNString("addressText"));
        a.setDefault(rs.getBoolean("isDefault"));
        a.setCreatedAt(rs.getTimestamp("createdAt"));
        return a;
    }
}
