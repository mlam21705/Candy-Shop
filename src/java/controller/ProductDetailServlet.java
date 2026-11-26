package controller;

import dal.CartDAO;
import dal.ProductDAO;
import dal.ReviewDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Product;
import model.Review;
import model.User;
import model.Variant;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/product")
public class ProductDetailServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final CartDAO cartDAO = new CartDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        int id = parseInt(req.getParameter("id"), 0);

        if (id <= 0) {
            resp.sendRedirect(req.getContextPath() + "/products");
            return;
        }

        try {
            Product p = productDAO.getById(id);
            if (p == null) {
                resp.sendRedirect(req.getContextPath() + "/products");
                return;
            }

            List<Variant> variants = productDAO.getVariantsByProductId(id);
            if (variants == null) {
                variants = new ArrayList<>();
            }

            int totalStock = 0;
            for (Variant v : variants) {
                totalStock += v.getStock();
            }

            List<String> allImages = productDAO.getAllDisplayImagesByProductId(id);
            if (allImages == null) {
                allImages = new ArrayList<>();
            }

            Map<Integer, String> variantMainImages = new HashMap<>();
            Map<String, Integer> imageVariantMap = new HashMap<>();

            for (Variant v : variants) {
                String img = productDAO.getMainImageByVariantId(v.getVariantID());
                if (img != null && !img.isBlank()) {
                    variantMainImages.put(v.getVariantID(), img);
                    imageVariantMap.put(img, v.getVariantID());
                }
            }

            List<Review> reviews = reviewDAO.getReviewsByProduct(id);
            double avgRating = reviewDAO.getAverageRating(id);
            avgRating = Math.round(avgRating * 100.0) / 100.0;
            int reviewCount = reviewDAO.countReviews(id);

            HttpSession session = req.getSession(false);
            User user = (session != null) ? (User) session.getAttribute("user") : null;

            boolean canReview = false;
            boolean hasReviewed = false;

            if (user != null) {
                canReview = reviewDAO.hasUserPurchasedProduct(user.getUserID(), id);
                hasReviewed = reviewDAO.hasUserReviewed(user.getUserID(), id);
            }

            req.setAttribute("p", p);
            req.setAttribute("variants", variants);
            req.setAttribute("totalStock", totalStock);
            req.setAttribute("allImages", allImages);
            req.setAttribute("variantMainImages", variantMainImages);
            req.setAttribute("imageVariantMap", imageVariantMap);
            req.setAttribute("reviews", reviews);
            req.setAttribute("avgRating", avgRating);
            req.setAttribute("reviewCount", reviewCount);
            req.setAttribute("canReview", canReview);
            req.setAttribute("hasReviewed", hasReviewed);

            req.getRequestDispatcher("/product-detail.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/products");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        int productId = parseInt(req.getParameter("id"), 0);

        if (user == null) {
            session.setAttribute("redirectAfterLogin",
                    req.getContextPath() + "/product?id=" + productId);
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int variantId = parseInt(req.getParameter("variantId"), 0);
        int qty = parseInt(req.getParameter("qty"), 1);
        String action = req.getParameter("action");

        if (qty < 1) {
            qty = 1;
        }

        if (action == null || action.isBlank()) {
            action = "add";
        }

        try {
            Product p = productDAO.getById(productId);
            if (p == null) {
                resp.sendRedirect(req.getContextPath() + "/products");
                return;
            }

            List<Variant> variants = productDAO.getVariantsByProductId(productId);
            boolean hasVariants = variants != null && !variants.isEmpty();

            if (hasVariants && variantId <= 0) {
                resp.sendRedirect(req.getContextPath() + "/product?id=" + productId);
                return;
            }

            int availableStock = 0;

            if (hasVariants) {
                Variant selectedVariant = null;

                for (Variant v : variants) {
                    if (v.getVariantID() == variantId) {
                        selectedVariant = v;
                        break;
                    }
                }

                if (selectedVariant == null) {
                    resp.sendRedirect(req.getContextPath() + "/product?id=" + productId);
                    return;
                }

                availableStock = selectedVariant.getStock();

                if (availableStock <= 0) {
                    resp.sendRedirect(req.getContextPath() + "/product?id=" + productId);
                    return;
                }

                if (qty > availableStock) {
                    qty = availableStock;
                }
            }

            // Thêm vào giỏ vẫn cho phép
            if ("add".equalsIgnoreCase(action)) {
                int cartId = cartDAO.getOrCreateCartId(user.getUserID());
                cartDAO.addToCart(cartId, productId, variantId, qty);
                resp.sendRedirect(req.getContextPath() + "/cart");
                return;
            }

            // Chỉ chặn mua ngay / mua hàng với tài khoản bị khóa
            if ("buy".equalsIgnoreCase(action) || "buyNow".equalsIgnoreCase(action)) {
                if (user.isLocked()) {
                    session.setAttribute("error",
                            "Tài khoản của bạn đang bị khóa nên không thể mua hàng.");
                    resp.sendRedirect(req.getContextPath() + "/product?id=" + productId);
                    return;
                }

                session.setAttribute("buyNowProductId", productId);
                session.setAttribute("buyNowVariantId", variantId);
                session.setAttribute("buyNowQty", qty);
                resp.sendRedirect(req.getContextPath() + "/checkout");
                return;
            }

            resp.sendRedirect(req.getContextPath() + "/product?id=" + productId);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/product?id=" + productId);
        }
    }

    private int parseInt(String s, int def) {
        try {
            if (s == null || s.trim().isEmpty()) {
                return def;
            }
            return Integer.parseInt(s.trim());
        } catch (Exception e) {
            return def;
        }
    }
}