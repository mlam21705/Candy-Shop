package controller;

import dal.CartDAO;
import model.CartItemView;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

@WebServlet("/cart")
public class CartServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);

        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            int cartId = cartDAO.getOrCreateCartId(user.getUserID());

            // Đồng bộ giỏ với tồn kho hiện tại
            cartDAO.clampCartToStock(cartId);

            List<CartItemView> items = cartDAO.getCartItems(cartId);

            double total = 0;
            if (items != null) {
                for (CartItemView i : items) {
                    if (i.isSelected()) {
                        total += i.getLineTotal();
                    }
                }
            }

            req.setAttribute("cartItems", items);
            req.setAttribute("selectedTotal", total);

            String error = req.getParameter("error");
            if (error != null && !error.isBlank()) {
                req.setAttribute("error", error);
            }

            req.getRequestDispatcher("/cart.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/landing");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);

        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            int cartId = cartDAO.getOrCreateCartId(user.getUserID());
            String action = req.getParameter("action");

            if ("add".equals(action)) {
                int pid = parseInt(req.getParameter("pid"), 0);
                int vid = parseInt(req.getParameter("variantId"), 0);
                int qty = Math.max(1, parseInt(req.getParameter("qty"), 1));

                if (pid > 0) {
                    try {
                        cartDAO.addToCart(cartId, pid, vid, qty);
                    } catch (RuntimeException e) {
                        String msg = safeMessage(e.getMessage(), "Không thể thêm sản phẩm vào giỏ.");
                        resp.sendRedirect(req.getContextPath() + "/cart?error="
                                + URLEncoder.encode(msg, StandardCharsets.UTF_8));
                        return;
                    }
                }

                resp.sendRedirect(req.getContextPath() + "/cart");
                return;
            }

            if ("buyNow".equals(action)) {
                int pid = parseInt(req.getParameter("pid"), 0);
                int vid = parseInt(req.getParameter("variantId"), 0);
                int qty = Math.max(1, parseInt(req.getParameter("qty"), 1));

                if (pid <= 0) {
                    resp.sendRedirect(req.getContextPath() + "/products");
                    return;
                }

                try {
                    int normalizedVariantId = cartDAO.normalizeVariantId(pid, vid);
                    cartDAO.buildBuyNowItem(pid, normalizedVariantId, qty);

                    session.setAttribute("buyNowProductId", pid);
                    session.setAttribute("buyNowVariantId", normalizedVariantId);
                    session.setAttribute("buyNowQty", qty);

                    resp.sendRedirect(req.getContextPath() + "/checkout");
                    return;

                } catch (RuntimeException e) {
                    String msg = safeMessage(e.getMessage(), "Không thể mua ngay sản phẩm này.");
                    resp.sendRedirect(req.getContextPath() + "/cart?error="
                            + URLEncoder.encode(msg, StandardCharsets.UTF_8));
                    return;
                }
            }

            String remove = req.getParameter("remove");
            if (remove != null && !remove.isBlank()) {
                String[] parts = remove.split("_");
                if (parts.length == 2) {
                    int pid = parseInt(parts[0], 0);
                    int vid = parseInt(parts[1], 0);

                    if (pid > 0) {
                        cartDAO.removeItem(cartId, pid, vid);
                    }
                }

                resp.sendRedirect(req.getContextPath() + "/cart");
                return;
            }

            List<CartItemView> items = cartDAO.getCartItems(cartId);

            if (items != null) {
                for (CartItemView item : items) {
                    String qtyStr = req.getParameter("qty_" + item.getProductID() + "_" + item.getVariantID());
                    if (qtyStr != null && !qtyStr.isBlank()) {
                        int q = Math.max(1, parseInt(qtyStr, 1));
                        try {
                            cartDAO.updateQuantity(cartId, item.getProductID(), item.getVariantID(), q);
                        } catch (RuntimeException e) {
                            String msg = safeMessage(e.getMessage(), "Không thể cập nhật số lượng.");
                            resp.sendRedirect(req.getContextPath() + "/cart?error="
                                    + URLEncoder.encode(msg, StandardCharsets.UTF_8));
                            return;
                        }
                    }
                }
            }

            cartDAO.unselectAll(cartId);

            String[] selectedItems = req.getParameterValues("selectedItems");
            if (selectedItems != null) {
                for (String s : selectedItems) {
                    if (s == null || s.isBlank()) continue;

                    String[] parts = s.split("_");
                    if (parts.length != 2) continue;

                    int pid = parseInt(parts[0], 0);
                    int vid = parseInt(parts[1], 0);

                    if (pid > 0) {
                        cartDAO.updateSelection(cartId, pid, vid, true);
                    }
                }
            }

            if ("1".equals(req.getParameter("goCheckout"))) {
                resp.sendRedirect(req.getContextPath() + "/checkout");
            } else {
                resp.sendRedirect(req.getContextPath() + "/cart");
            }

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/cart");
        }
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return def;
        }
    }

    private String safeMessage(String msg, String fallback) {
        return (msg == null || msg.isBlank()) ? fallback : msg;
    }
}