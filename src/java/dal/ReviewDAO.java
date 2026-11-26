package dal;

import model.Review;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReviewDAO extends DBContext {

    // Lấy danh sách review theo sản phẩm
    public List<Review> getReviewsByProduct(int productID) throws Exception {
        List<Review> list = new ArrayList<>();

        String sql = "SELECT r.reviewID, r.userID, r.productID, r.rating, r.comment, r.createTime, "
                   + "u.fullName, u.userName "
                   + "FROM Review r "
                   + "JOIN Users u ON r.userID = u.userID "
                   + "WHERE r.productID = ? "
                   + "ORDER BY r.createTime DESC";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productID);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewID(rs.getInt("reviewID"));
                    r.setUserID(rs.getInt("userID"));
                    r.setProductID(rs.getInt("productID"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getNString("comment"));
                    r.setCreateTime(rs.getTimestamp("createTime"));
                    r.setFullName(rs.getNString("fullName"));
                    r.setUserName(rs.getString("userName"));
                    list.add(r);
                }
            }
        }

        return list;
    }

    // Tính điểm trung bình
    public double getAverageRating(int productID) throws Exception {
        String sql = "SELECT AVG(CAST(rating AS FLOAT)) AS avgRating FROM Review WHERE productID = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productID);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("avgRating");
                }
            }
        }

        return 0;
    }

    // Đếm số review
    public int countReviews(int productID) throws Exception {
        String sql = "SELECT COUNT(*) AS total FROM Review WHERE productID = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productID);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("total");
                }
            }
        }

        return 0;
    }

    // Kiểm tra user đã review sản phẩm này chưa
    public boolean hasUserReviewed(int userID, int productID) throws Exception {
        String sql = "SELECT 1 FROM Review WHERE userID = ? AND productID = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userID);
            ps.setInt(2, productID);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    // Chỉ cho review nếu user thực sự đã mua sản phẩm trong đúng order
    // và đơn đó đã Delivered hoặc Completed
    public boolean canReviewProductInOrder(int userID, int orderID, int productID) throws Exception {
        String sql = "SELECT 1 "
                   + "FROM Orders o "
                   + "JOIN OrderDetail od ON o.orderID = od.orderID "
                   + "WHERE o.userID = ? "
                   + "AND o.orderID = ? "
                   + "AND od.productID = ? "
                   + "AND o.status IN ('Delivered', 'Completed')";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userID);
            ps.setInt(2, orderID);
            ps.setInt(3, productID);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    // Giữ lại nếu chỗ khác trong project đang dùng
    public boolean hasUserPurchasedProduct(int userID, int productID) throws Exception {
        String sql = "SELECT 1 "
                   + "FROM Orders o "
                   + "JOIN OrderDetail od ON o.orderID = od.orderID "
                   + "WHERE o.userID = ? "
                   + "AND od.productID = ? "
                   + "AND o.status IN ('Delivered', 'Completed')";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userID);
            ps.setInt(2, productID);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    // Thêm review
    public void addReview(int userID, int orderID, int productID, int rating, String comment) throws Exception {

    String sql = "INSERT INTO Review(userID, orderID, productID, rating, comment, createTime) "
               + "VALUES(?,?,?,?,?,GETDATE())";

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setInt(1, userID);
        ps.setInt(2, orderID);
        ps.setInt(3, productID);
        ps.setInt(4, rating);
        ps.setNString(5, comment);

        ps.executeUpdate();
    }
}
    // Kiểm tra user đã review sản phẩm này trong đơn hàng này chưa
public boolean hasUserReviewed(int userID, int orderID, int productID) throws Exception {

    String sql = "SELECT 1 FROM Review WHERE userID=? AND orderID=? AND productID=?";

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setInt(1, userID);
        ps.setInt(2, orderID);
        ps.setInt(3, productID);

        ResultSet rs = ps.executeQuery();
        return rs.next();
    }
}
}