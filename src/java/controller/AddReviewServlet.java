package controller;

import dal.ReviewDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;

import java.io.IOException;

@WebServlet("/add-review")
public class AddReviewServlet extends HttpServlet {

    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/products");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            // hỗ trợ cả 2 kiểu tên param
            int orderId = parseInt(req.getParameter("orderId"), 0);

            int productId = parseInt(req.getParameter("productId"), 0);
            if (productId <= 0) {
                productId = parseInt(req.getParameter("productID"), 0);
            }

            int rating = parseInt(req.getParameter("rating"), 0);
            String comment = req.getParameter("comment");
            if (comment == null) comment = "";
            comment = comment.trim();

            if (productId <= 0) {
                resp.sendRedirect(req.getContextPath() + "/products");
                return;
            }

            if (rating < 1 || rating > 5) {
                resp.sendRedirect(req.getContextPath() + "/product?id=" + productId + "&reviewError=1");
                return;
            }

            // Nếu có orderId -> review theo đơn hàng cụ thể
            if (orderId > 0) {
                if (!reviewDAO.canReviewProductInOrder(user.getUserID(), orderId, productId)) {
                    resp.sendRedirect(req.getContextPath()
                            + "/order-detail?orderId=" + orderId + "&notAllowedReview=1");
                    return;
                }

                if (reviewDAO.hasUserReviewed(user.getUserID(), orderId, productId)) {
                    resp.sendRedirect(req.getContextPath()
                            + "/order-detail?orderId=" + orderId + "&reviewExists=1");
                    return;
                }

                reviewDAO.addReview(user.getUserID(), orderId, productId, rating, comment);

                resp.sendRedirect(req.getContextPath()
                        + "/order-detail?orderId=" + orderId + "&reviewSuccess=1");
                return;
            }

            // Nếu không có orderId -> review từ trang product detail
            if (!reviewDAO.hasUserPurchasedProduct(user.getUserID(), productId)) {
                resp.sendRedirect(req.getContextPath()
                        + "/product?id=" + productId + "&notPurchased=1");
                return;
            }

            if (reviewDAO.hasUserReviewed(user.getUserID(), productId)) {
                resp.sendRedirect(req.getContextPath()
                        + "/product?id=" + productId + "&reviewExists=1");
                return;
            }

            reviewDAO.addReview(user.getUserID(), 0, productId, rating, comment);

            resp.sendRedirect(req.getContextPath()
                    + "/product?id=" + productId + "&reviewSuccess=1");

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/products");
        }
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return def;
        }
    }
}