package controller;

import dal.UserDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private static final int ROLE_ADMIN = 1;
    private static final int ROLE_STAFF = 3;

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        System.out.println("===== LOGIN GET =====");
        System.out.println("SESSION = " + session);

        if (session != null) {
            User u = (User) session.getAttribute("user");
            System.out.println("SESSION USER = " + (u == null ? "null" : u.getUserName()));
            System.out.println("SESSION ROLE = " + (u == null ? "null" : u.getRoleID()));

            if (u != null) {
                redirectByRole(req, resp, u);
                return;
            }
        }

        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String usernameOrEmail = trim(req.getParameter("usernameOrEmail"));
        String password = req.getParameter("password");

        System.out.println("===== LOGIN POST =====");
        System.out.println("usernameOrEmail = " + usernameOrEmail);

        if (usernameOrEmail.isEmpty() || password == null || password.isEmpty()) {
            System.out.println("LOGIN FAIL: empty input");
            error(req, resp, "Vui lòng nhập tài khoản và mật khẩu.");
            return;
        }

        try {
            User user = userDAO.login(usernameOrEmail, password);

            if (user == null) {
                System.out.println("LOGIN FAIL: wrong username/email or password");
                error(req, resp, "Tài khoản hoặc mật khẩu không đúng.");
                return;
            }

            // KHÔNG chặn đăng nhập nữa, dù tài khoản bị khóa/banned
            System.out.println("LOGIN SUCCESS");
            System.out.println("UserName = " + user.getUserName());
            System.out.println("RoleID   = " + user.getRoleID());
            System.out.println("BANNED   = " + user.isBanned());

            HttpSession oldSession = req.getSession(false);
            String redirectUrl = null;

            if (oldSession != null) {
                redirectUrl = (String) oldSession.getAttribute("redirectAfterLogin");
                System.out.println("OLD SESSION ID = " + oldSession.getId());
                System.out.println("REDIRECT AFTER LOGIN = " + redirectUrl);
                oldSession.invalidate();
            }

            HttpSession newSession = req.getSession(true);
            newSession.setAttribute("user", user);
            newSession.setMaxInactiveInterval(30 * 60);

            // Nếu tài khoản bị khóa thì chỉ lưu cảnh báo, không chặn đăng nhập
            if (user.isBanned()) {
                newSession.setAttribute("warning",
                        "Tài khoản của bạn đang bị khóa chức năng mua hàng và nhận voucher.");
            } else {
                newSession.removeAttribute("warning");
            }

            System.out.println("NEW SESSION ID = " + newSession.getId());
            User sessionUser = (User) newSession.getAttribute("user");
            System.out.println("SESSION USER AFTER LOGIN = " + (sessionUser == null ? "null" : sessionUser.getUserName()));
            System.out.println("SESSION ROLE AFTER LOGIN = " + (sessionUser == null ? "null" : sessionUser.getRoleID()));

            String ctx = req.getContextPath();

            if (redirectUrl != null && !redirectUrl.isBlank()) {

                // Chuẩn hóa route cũ
                redirectUrl = redirectUrl.replace(ctx + "/admin-product", ctx + "/admin-control");
                redirectUrl = redirectUrl.replace("/admin-product", "/admin-control");

                System.out.println("NORMALIZED REDIRECT URL = " + redirectUrl);

                if (redirectUrl.equals(ctx + "/landing.jsp")
                        || redirectUrl.endsWith("/landing.jsp")
                        || redirectUrl.equals(ctx + "/")) {
                    resp.sendRedirect(ctx + "/landing");
                    return;
                }

                boolean goAdminArea = redirectUrl.equals(ctx + "/admin-control")
                        || redirectUrl.equals(ctx + "/category")
                        || redirectUrl.equals(ctx + "/inventory")
                        || redirectUrl.equals(ctx + "/order")
                        || redirectUrl.equals(ctx + "/shipment")
                        || redirectUrl.startsWith(ctx + "/admin/");

                boolean goStaffArea = redirectUrl.equals(ctx + "/staff")
                        || redirectUrl.startsWith(ctx + "/staff/");

                if (goAdminArea && user.getRoleID() != ROLE_ADMIN) {
                    resp.sendRedirect(ctx + "/error.jsp");
                    return;
                }

                if (goStaffArea && user.getRoleID() != ROLE_ADMIN && user.getRoleID() != ROLE_STAFF) {
                    resp.sendRedirect(ctx + "/error.jsp");
                    return;
                }

                resp.sendRedirect(redirectUrl);
                return;
            }

            redirectByRole(req, resp, user);

        } catch (Exception e) {
            e.printStackTrace();
            error(req, resp, "Đã xảy ra lỗi khi đăng nhập. Vui lòng thử lại.");
        }
    }

    private void redirectByRole(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {
        String ctx = req.getContextPath();

        if (user.getRoleID() == ROLE_ADMIN) {
            resp.sendRedirect(ctx + "/admin-control");
        } else if (user.getRoleID() == ROLE_STAFF) {
            resp.sendRedirect(ctx + "/staff");
        } else {
            resp.sendRedirect(ctx + "/landing");
        }
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private void error(HttpServletRequest req, HttpServletResponse resp, String msg)
            throws ServletException, IOException {
        req.setAttribute("error", msg);
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }
}