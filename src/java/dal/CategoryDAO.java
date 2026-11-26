package dal;

import java.sql.*;
import java.util.*;
import model.Category;

/**
 * CategoryDAO hợp nhất:
 * - getAll()        → tất cả category (Admin dùng)
 * - getAllActive()   → category đang hoạt động (User side dùng)
 * - getByPage()     → phân trang (Admin)
 * - insert/delete   → CRUD (Admin)
 */
public class CategoryDAO extends DBContext {

    private static final int PAGE_SIZE = 10;

    public int getPageSize() { return PAGE_SIZE; }

    public int countAll() {
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM Category");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) { e.printStackTrace(); return 0; }
    }

    /** Tất cả category không lọc status - dùng cho Admin */
    public List<Category> getAll() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT categoryID, categoryName, status FROM Category ORDER BY categoryID";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(map(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    /** Chỉ category đang hoạt động - dùng cho User side */
    public List<Category> getAllActive() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT categoryID, categoryName, status FROM Category WHERE status=1 ORDER BY categoryName";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(map(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public List<Category> getByPage(int page) {
        List<Category> list = new ArrayList<>();
        String sql = """
            SELECT categoryID, categoryName, status FROM Category
            ORDER BY categoryID
            OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
            """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, (page - 1) * PAGE_SIZE);
            ps.setInt(2, PAGE_SIZE);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(map(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public void insert(String name) {
        String sql = "INSERT INTO Category(categoryName, status) VALUES(?, 1)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }

    public void delete(int id) {
        String sql = "DELETE FROM Category WHERE categoryID=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }

    private Category map(ResultSet rs) throws SQLException {
        Category c = new Category();
        c.setCategoryID(rs.getInt("categoryID"));
        c.setCategoryName(rs.getString("categoryName"));
        try { c.setStatus(rs.getBoolean("status")); } catch (Exception ignored) {}
        return c;
    }
}
