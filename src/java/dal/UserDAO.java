package dal;

import model.User;
import java.sql.*;
import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;

/**
 * UserDAO hợp nhất Admin + User side.
 * Sử dụng cột isBanned (từ User side).
 * Admin side dùng: banUser(int), unbanUser(int), updateRole(int,int), getUsersByPage(int)
 */
public class UserDAO extends DBContext {

    private static final int PAGE_SIZE = 10;

    // ============================================================
    //  HASH & VALIDATE
    // ============================================================

    public static String hashPassword(String raw) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] bytes = md.digest(raw.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) sb.append(String.format("%02x", b));
            return sb.toString();
        } catch (Exception e) { throw new RuntimeException("Hash error", e); }
    }

    public static boolean isValidEmail(String email) {
        return email != null && email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    }

    // ============================================================
    //  CHECK EXISTS
    // ============================================================

    public boolean isUsernameExists(String username) throws Exception {
        String sql = "SELECT 1 FROM Users WHERE userName=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username.trim());
            return ps.executeQuery().next();
        }
    }

    public boolean isEmailExists(String email) throws Exception {
        String sql = "SELECT 1 FROM Users WHERE email=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            return ps.executeQuery().next();
        }
    }

    // ============================================================
    //  REGISTER
    // ============================================================

    public void register(String fullName, String username, String email, String password)
            throws Exception {
        String sql = "INSERT INTO Users(fullName, userName, email, password, roleID, isBanned, bombCount) VALUES(?,?,?,?,?,?,?)";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setNString(1, fullName.trim());
            ps.setString(2, username.trim());
            ps.setString(3, email.trim().toLowerCase());
            ps.setString(4, hashPassword(password));
            ps.setInt(5, 2);        // Customer
            ps.setBoolean(6, false);
            ps.setInt(7, 0);
            ps.executeUpdate();
        }
    }

    // ============================================================
    //  LOGIN
    // ============================================================

    public User login(String usernameOrEmail, String password) throws Exception {
        String hashed = hashPassword(password);
        String sql = "SELECT userID, fullName, userName, email, phone, address, roleID, isBanned, bombCount, banReason, bannedAt " +
                     "FROM Users WHERE (userName=? OR email=?) AND password=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, usernameOrEmail.trim());
            ps.setString(2, usernameOrEmail.trim().toLowerCase());
            ps.setString(3, hashed);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapUser(rs);
        }
        return null;
    }

    // ============================================================
    //  GET BY ID
    // ============================================================

    public User getById(int userId) throws Exception {
        String sql = "SELECT userID, fullName, userName, email, phone, address, roleID, isBanned, bombCount, banReason, bannedAt " +
                     "FROM Users WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapUser(rs);
        }
        return null;
    }

    // ============================================================
    //  ADMIN: LIST WITH PAGINATION
    // ============================================================

    public int countUsers() throws Exception {
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM Users");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public java.util.List<User> getUsersByPage(int page) throws Exception {
        java.util.List<User> list = new java.util.ArrayList<>();
        String sql = """
            SELECT userID, fullName, userName, email, phone, address,
                   roleID, isBanned, bombCount, banReason, bannedAt
            FROM Users
            ORDER BY userID
            OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
            """;
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, (page - 1) * PAGE_SIZE);
            ps.setInt(2, PAGE_SIZE);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapUser(rs));
        }
        return list;
    }

    // ============================================================
    //  ADMIN: ROLE UPDATE / BAN / UNBAN
    // ============================================================

    public void updateRole(int uid, int rid) throws Exception {
        String sql = "UPDATE Users SET roleID=? WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, rid); ps.setInt(2, uid); ps.executeUpdate();
        }
    }

    public void banUser(int uid) throws Exception {
        String sql = "UPDATE Users SET isBanned=1 WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, uid); ps.executeUpdate();
        }
    }

    public void banUser(int userID, String reason) throws Exception {
        String sql = "UPDATE Users SET isBanned=1, banReason=?, bannedAt=GETDATE() WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setNString(1, reason); ps.setInt(2, userID); ps.executeUpdate();
        }
    }

    public void unbanUser(int uid) throws Exception {
        String sql = "UPDATE Users SET isBanned=0, bombCount=0, banReason=NULL, bannedAt=NULL WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, uid); ps.executeUpdate();
        }
    }

    // ============================================================
    //  PROFILE UPDATE / CHANGE PASSWORD
    // ============================================================

    public void updateProfile(int userId, String fullName, String phone) throws Exception {
        String sql = "UPDATE Users SET fullName=?, phone=? WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setNString(1, fullName.trim());
            ps.setString(2, phone != null ? phone.trim() : null);
            ps.setInt(3, userId);
            ps.executeUpdate();
        }
    }

    public boolean changePassword(int userId, String oldPassword, String newPassword) throws Exception {
        String checkSql = "SELECT 1 FROM Users WHERE userID=? AND password=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(checkSql)) {
            ps.setInt(1, userId); ps.setString(2, hashPassword(oldPassword));
            if (!ps.executeQuery().next()) return false;
        }
        String updateSql = "UPDATE Users SET password=? WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(updateSql)) {
            ps.setString(1, hashPassword(newPassword)); ps.setInt(2, userId); ps.executeUpdate();
        }
        return true;
    }

    // ============================================================
    //  BOMB SYSTEM
    // ============================================================

    public boolean isUserBanned(int userID) throws Exception {
        String sql = "SELECT isBanned FROM Users WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userID);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getBoolean("isBanned");
        }
        return false;
    }

    public int getBombCount(int userID) throws Exception {
        String sql = "SELECT bombCount FROM Users WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userID);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt("bombCount");
        }
        return 0;
    }

    public void increaseBombCount(int userID) throws Exception {
        String sql = "UPDATE Users SET bombCount=ISNULL(bombCount,0)+1 WHERE userID=?";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userID); ps.executeUpdate();
        }
    }

    public void handleBombOrder(int userID, int orderID) throws Exception {
        increaseBombCount(userID);
        addViolation(userID, orderID, "BomHang", "Khách bom hàng");
        if (getBombCount(userID) >= 3) banUser(userID, "Bom hàng 3 lần");
    }

    public void addViolation(int userID, Integer orderID, String violationType, String note) throws Exception {
        String sql = "INSERT INTO UserViolation(userID, orderID, violationType, note) VALUES(?,?,?,?)";
        try (Connection con = getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userID);
            if (orderID == null) ps.setNull(2, Types.INTEGER); else ps.setInt(2, orderID);
            ps.setNString(3, violationType); ps.setNString(4, note);
            ps.executeUpdate();
        }
    }

    public int getPageSize() { return PAGE_SIZE; }

    // ============================================================
    //  MAPPER
    // ============================================================

    private User mapUser(ResultSet rs) throws Exception {
        User u = new User(
            rs.getInt("userID"),
            rs.getNString("fullName"),
            rs.getString("userName"),
            rs.getString("email"),
            rs.getString("phone"),
            rs.getString("address")
        );
        try { u.setRoleID(rs.getInt("roleID")); } catch (Exception ignored) {}
        u.setBanned(rs.getBoolean("isBanned"));
        u.setBombCount(rs.getInt("bombCount"));
        u.setBanReason(rs.getString("banReason"));
        u.setBannedAt(rs.getTimestamp("bannedAt"));
        return u;
    }
}
