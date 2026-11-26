package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * LogoutServlet - FIXED VERSION
 *
 * LỖI GỐC: Chưa xem code gốc, nhưng pattern phổ biến là chỉ remove attribute
 *   session.removeAttribute("user") mà không invalidate toàn bộ session.
 *   → Session vẫn tồn tại, có thể bị tấn công.
 *
 * ĐÃ SỬA: invalidate() toàn bộ session + xóa cookie JSESSIONID.
 */
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        logout(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        logout(req, resp);
    }

    private void logout(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        // Invalidate toàn bộ session
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }

        // FIX: Xóa cookie JSESSIONID để browser không gửi lại
        Cookie[] cookies = req.getCookies();
        if (cookies != null) {
            for (Cookie cookie : cookies) {
                if ("JSESSIONID".equals(cookie.getName())) {
                    cookie.setValue("");
                    cookie.setPath(req.getContextPath().isEmpty() ? "/" : req.getContextPath());
                    cookie.setMaxAge(0); // expire ngay
                    resp.addCookie(cookie);
                }
            }
        }

        // No-cache để browser không lưu trang đã login
        resp.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        resp.setHeader("Pragma", "no-cache");

        resp.sendRedirect(req.getContextPath() + "/login");
    }
}
