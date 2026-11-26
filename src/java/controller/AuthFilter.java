package controller;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import model.User;
import java.io.IOException;

@WebFilter("/*")
public class AuthFilter implements Filter {

    private static final int ROLE_ADMIN = 1;
    private static final int ROLE_STAFF = 3;

    private boolean isStaticPath(String path) {
        return path.startsWith("/assets/")
                || path.startsWith("/css/")
                || path.startsWith("/js/")
                || path.startsWith("/images/")
                || path.startsWith("/img/")
                || path.startsWith("/fonts/")
                || path.startsWith("/uploads/");
    }

    private boolean isPublicPath(String path) {
        if (isStaticPath(path)) return true;

        return path.equals("")
                || path.equals("/")
                || path.equals("/index")
                || path.equals("/index.html")
                || path.equals("/landing")
                || path.equals("/landing.jsp")
                || path.equals("/home")
                || path.equals("/login")
                || path.equals("/register")
                || path.equals("/logout")
                || path.equals("/forgot-password")
                || path.equals("/reset-password")
                || path.equals("/products")
                || path.equals("/product")
                || path.equals("/product-detail")
                || path.equals("/cart")
                || path.equals("/favicon.ico")
                || path.equals("/error.jsp")
                || path.equals("/admin/error.jsp");
    }

    // Chỉ ADMIN được vào
    private boolean isAdminOnlyPath(String path) {
        return path.equals("/admin-control")
                || path.equals("/category")
                || path.equals("/user")
                || path.equals("/users")
                || path.equals("/voucher-management")
                || path.equals("/review-management")
                || path.startsWith("/admin/");
    }

    // STAFF và ADMIN đều được vào
    private boolean isStaffOrAdminPath(String path) {
        return path.equals("/inventory")
                || path.equals("/order")
                || path.equals("/shipment")
                || path.startsWith("/inventory/")
                || path.startsWith("/order/")
                || path.startsWith("/shipment/")
                || path.equals("/staff")
                || path.startsWith("/staff/");
    }

    private boolean isCustomerSitePath(String path) {
        return path.equals("")
                || path.equals("/")
                || path.equals("/index")
                || path.equals("/index.html")
                || path.equals("/landing")
                || path.equals("/landing.jsp")
                || path.equals("/home")
                || path.equals("/products")
                || path.equals("/product")
                || path.equals("/product-detail")
                || path.equals("/cart")
                || path.equals("/checkout")
                || path.equals("/add-to-cart")
                || path.equals("/remove-cart")
                || path.equals("/update-cart")
                || path.equals("/buy-now")
                || path.equals("/showVoucher")
                || path.equals("/voucher")
                || path.equals("/claim-voucher")
                || path.equals("/claimVoucher")
                || path.equals("/my-orders")
                || path.equals("/order-detail")
                || path.equals("/review");
    }

    private boolean isLockedPurchaseOrVoucherPath(String path) {
        return path.equals("/checkout")
                || path.equals("/buy-now")
                || path.equals("/showVoucher")
                || path.equals("/voucher")
                || path.equals("/claim-voucher")
                || path.equals("/claimVoucher");
    }

    private boolean isAdmin(User user) {
        return user != null && user.getRoleID() == ROLE_ADMIN;
    }

    private boolean isStaff(User user) {
        return user != null && user.getRoleID() == ROLE_STAFF;
    }

    private boolean isStaffOrAdmin(User user) {
        return user != null
                && (user.getRoleID() == ROLE_ADMIN || user.getRoleID() == ROLE_STAFF);
    }

    private void redirectToLogin(HttpServletRequest req, HttpServletResponse resp, String path)
            throws IOException {
        String ctx = req.getContextPath();
        String qs = req.getQueryString();

        if ("/admin-product".equals(path)) {
            path = "/admin-control";
        }

        String full = ctx + path + (qs != null ? "?" + qs : "");
        HttpSession session = req.getSession(true);
        session.setAttribute("redirectAfterLogin", full);

        System.out.println("========== REDIRECT TO LOGIN ==========");
        System.out.println("SAVE redirectAfterLogin = " + full);
        System.out.println("SESSION ID = " + session.getId());
        System.out.println("=======================================");

        resp.sendRedirect(ctx + "/login");
    }

    private void redirectNoPermission(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String ctx = req.getContextPath();
        resp.sendRedirect(ctx + "/error.jsp");
    }

    private void redirectAdminToDashboard(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String ctx = req.getContextPath();
        resp.sendRedirect(ctx + "/admin-control?action=viewStats");
    }

    private void redirectStaffToDefaultPage(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String ctx = req.getContextPath();
        resp.sendRedirect(ctx + "/inventory");
    }

    private void redirectLockedUser(HttpServletRequest req, HttpServletResponse resp, String path)
            throws IOException {
        String ctx = req.getContextPath();
        HttpSession session = req.getSession();

        if (path.equals("/checkout") || path.equals("/buy-now")) {
            session.setAttribute("error", "Tài khoản của bạn đang bị khóa nên không thể mua hàng.");
            resp.sendRedirect(ctx + "/cart");
            return;
        }

        if (path.equals("/showVoucher")
                || path.equals("/voucher")
                || path.equals("/claim-voucher")
                || path.equals("/claimVoucher")) {
            session.setAttribute("error", "Tài khoản của bạn đang bị khóa nên không thể nhận hoặc sử dụng voucher.");
            resp.sendRedirect(ctx + "/landing");
            return;
        }

        resp.sendRedirect(ctx + "/landing");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String ctx = req.getContextPath();
        String uri = req.getRequestURI();
        String path = uri.startsWith(ctx) ? uri.substring(ctx.length()) : uri;

        if (path.contains("..")) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid path");
            return;
        }

        if ("/admin-product".equals(path)) {
            resp.sendRedirect(ctx + "/admin-control");
            return;
        }

        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");

        System.out.println("========== AUTH FILTER ==========");
        System.out.println("URI        : " + uri);
        System.out.println("PATH       : " + path);
        System.out.println("SESSION    : " + session);
        System.out.println("SESSION ID : " + (session == null ? "null" : session.getId()));
        System.out.println("USER       : " + (user == null ? "null" : user.getUserName()));
        System.out.println("ROLE       : " + (user == null ? "null" : user.getRoleID()));
        System.out.println("BANNED     : " + (user == null ? "null" : user.isBanned()));
        System.out.println("=================================");

        // Admin không được vào khu user
        if (isAdmin(user) && isCustomerSitePath(path)) {
            redirectAdminToDashboard(req, resp);
            return;
        }

        // Public path
        if (isPublicPath(path)) {
            chain.doFilter(request, response);
            return;
        }

        // Chưa login
        if (user == null) {
            redirectToLogin(req, resp, path);
            return;
        }

        // User bị khóa: chỉ chặn mua hàng / voucher
        if (user.isLocked() && isLockedPurchaseOrVoucherPath(path)) {
            redirectLockedUser(req, resp, path);
            return;
        }

        // STAFF không được vào khu customer
        if (isStaff(user) && isCustomerSitePath(path)) {
            redirectStaffToDefaultPage(req, resp);
            return;
        }

        // Chặn admin-only
        if (isAdminOnlyPath(path) && !isAdmin(user)) {
            redirectNoPermission(req, resp);
            return;
        }

        // Chặn khu staff/admin
        if (isStaffOrAdminPath(path) && !isStaffOrAdmin(user)) {
            redirectNoPermission(req, resp);
            return;
        }

        chain.doFilter(request, response);
    }
}