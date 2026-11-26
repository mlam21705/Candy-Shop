package controller;

import dal.CartDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/buy-now")
public class BuyNowServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Chặn user bị khóa
        if (user.isLocked()) {
            session.setAttribute("error", "Tài khoản của bạn đang bị khóa nên không thể mua hàng.");
            resp.sendRedirect(req.getContextPath() + "/product?id="
                    + req.getParameter("productId"));
            return;
        }

        try {
            int productId = Integer.parseInt(req.getParameter("productId"));

            int variantId = 0;
            String vRaw = req.getParameter("variantId");
            if (vRaw != null && !vRaw.isBlank()) {
                variantId = Integer.parseInt(vRaw);
            }

            int qty = 1;
            String qRaw = req.getParameter("qty");
            if (qRaw != null && !qRaw.isBlank()) {
                qty = Integer.parseInt(qRaw);
            }

            if (qty <= 0) qty = 1;

            // normalize + check stock trước khi chuyển sang checkout
            int normalizedVariantId = cartDAO.normalizeVariantId(productId, variantId);
            cartDAO.buildBuyNowItem(productId, normalizedVariantId, qty);

            session.setAttribute("buyNowProductId", productId);
            session.setAttribute("buyNowVariantId", normalizedVariantId);
            session.setAttribute("buyNowQty", qty);

            resp.sendRedirect(req.getContextPath() + "/checkout");

        } catch (RuntimeException e) {
            e.printStackTrace();

            String msg = e.getMessage();
            if (msg == null || msg.isBlank()) {
                msg = "Không thể mua ngay sản phẩm này.";
            }

            resp.sendRedirect(req.getContextPath() + "/product?id="
                    + req.getParameter("productId")
                    + "&error=" + URLEncoder.encode(msg, StandardCharsets.UTF_8));

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/products");
        }
    }
}