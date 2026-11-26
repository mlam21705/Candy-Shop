package dal;

import model.Voucher;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class VoucherDAO extends DBContext {

    public List<Voucher> getVouchersByUser(int userId) throws Exception {
        List<Voucher> list = new ArrayList<>();

        String sql = """
            SELECT v.voucherID, v.code, v.discountAmount, v.minOrderValue
            FROM Voucher v
            JOIN UserVoucher uv ON v.voucherID = uv.voucherID
            WHERE uv.userID = ?
              AND uv.qty > 0
              AND v.status = 1
              AND GETDATE() BETWEEN v.startDate AND v.endDate
            ORDER BY v.discountAmount DESC, v.voucherID DESC
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapVoucher(rs));
                }
            }
        }

        return list;
    }

    public Voucher getValidVoucherForUser(int userId, String code, double subtotal) throws Exception {
        if (code == null || code.isBlank()) return null;

        String normalizedCode = code.trim().toUpperCase();

        String sql = """
            SELECT TOP 1 v.voucherID, v.code, v.discountAmount, v.minOrderValue
            FROM Voucher v
            JOIN UserVoucher uv ON v.voucherID = uv.voucherID
            WHERE uv.userID = ?
              AND UPPER(LTRIM(RTRIM(v.code))) = ?
              AND uv.qty > 0
              AND v.status = 1
              AND GETDATE() BETWEEN v.startDate AND v.endDate
              AND v.minOrderValue <= ?
            ORDER BY v.discountAmount DESC, v.voucherID DESC
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setString(2, normalizedCode);
            ps.setDouble(3, subtotal);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapVoucher(rs);
                }
            }
        }

        return null;
    }

    public void consumeVoucher(int userId, int voucherId) throws Exception {
        String sql = """
            UPDATE UserVoucher
            SET qty = qty - 1
            WHERE userID = ? AND voucherID = ? AND qty > 0
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setInt(2, voucherId);

            int rows = ps.executeUpdate();
            if (rows == 0) {
                throw new RuntimeException("Voucher đã hết lượt sử dụng.");
            }
        }
    }

    public List<Voucher> getActiveVouchers() throws Exception {
        List<Voucher> list = new ArrayList<>();

        String sql = """
            SELECT voucherID, code, discountAmount, minOrderValue, quantity, startDate, endDate, status
            FROM Voucher
            WHERE status = 1
              AND quantity > 0
              AND GETDATE() BETWEEN startDate AND endDate
            ORDER BY discountAmount DESC, voucherID DESC
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapVoucherFull(rs));
            }
        }

        return list;
    }

    public List<Voucher> getLandingVouchers() throws Exception {
        List<Voucher> list = new ArrayList<>();

        String sql = """
            SELECT TOP 6 voucherID, code, discountAmount, minOrderValue, quantity, startDate, endDate, status
            FROM Voucher
            WHERE status = 1
              AND GETDATE() BETWEEN startDate AND endDate
              AND quantity > 0
            ORDER BY discountAmount DESC, voucherID DESC
        """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapVoucherFull(rs));
            }
        }

        return list;
    }

    public boolean userHasVoucher(int userId, int voucherId) throws Exception {
        String sql = "SELECT 1 FROM UserVoucher WHERE userID = ? AND voucherID = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setInt(2, voucherId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean claimVoucher(int userId, int voucherId) throws Exception {
        String validSql = """
            SELECT 1
            FROM Voucher
            WHERE voucherID = ?
              AND status = 1
              AND quantity > 0
              AND GETDATE() BETWEEN startDate AND endDate
        """;

        String checkSql = """
            SELECT 1
            FROM UserVoucher
            WHERE userID = ? AND voucherID = ?
        """;

        String insertSql = """
            INSERT INTO UserVoucher(userID, voucherID, qty)
            VALUES(?, ?, 1)
        """;

        String reduceVoucherQtySql = """
            UPDATE Voucher
            SET quantity = quantity - 1
            WHERE voucherID = ? AND quantity > 0
        """;

        try (Connection con = getConnection()) {
            con.setAutoCommit(false);

            try {
                try (PreparedStatement ps = con.prepareStatement(validSql)) {
                    ps.setInt(1, voucherId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            con.rollback();
                            return false;
                        }
                    }
                }

                try (PreparedStatement ps = con.prepareStatement(checkSql)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, voucherId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            con.rollback();
                            return false;
                        }
                    }
                }

                try (PreparedStatement ps = con.prepareStatement(insertSql)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, voucherId);
                    ps.executeUpdate();
                }

                try (PreparedStatement ps = con.prepareStatement(reduceVoucherQtySql)) {
                    ps.setInt(1, voucherId);
                    int rows = ps.executeUpdate();
                    if (rows == 0) {
                        con.rollback();
                        return false;
                    }
                }

                con.commit();
                return true;

            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    private Voucher mapVoucher(ResultSet rs) throws SQLException {
        Voucher v = new Voucher();
        v.setVoucherID(rs.getInt("voucherID"));
        v.setCode(rs.getString("code"));
        v.setDiscountAmount(rs.getDouble("discountAmount"));
        v.setMinOrderValue(rs.getDouble("minOrderValue"));
        return v;
    }

    private Voucher mapVoucherFull(ResultSet rs) throws SQLException {
        Voucher v = new Voucher();
        v.setVoucherID(rs.getInt("voucherID"));
        v.setCode(rs.getString("code"));
        v.setDiscountAmount(rs.getDouble("discountAmount"));
        v.setMinOrderValue(rs.getDouble("minOrderValue"));
        v.setQuantity(rs.getInt("quantity"));
        v.setStartDate(rs.getTimestamp("startDate"));
        v.setEndDate(rs.getTimestamp("endDate"));
        v.setStatus(rs.getBoolean("status"));
        return v;
    }
}