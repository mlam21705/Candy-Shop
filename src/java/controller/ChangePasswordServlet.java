package controller;

import dal.UserDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * ChangePasswordServlet - THÊM MỚI (thiếu hoàn toàn trong project gốc)
 *
 * Account.jsp có link "Đổi mật khẩu" → /change-password
 * nhưng không có Servlet nào xử lý → 404.
 *
 * Servlet này xử lý form đổi mật khẩu:
 * - Verify mật khẩu cũ
 * - Validate mật khẩu mới (độ dài, confirm)
 * - Hash và lưu vào DB
 */
@WebServlet("/change-password")
public class ChangePasswordServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        req.getRequestDispatcher("change-password.jsp").forward(req, resp);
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

        String oldPassword  = req.getParameter("oldPassword");
        String newPassword  = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        // Validate rỗng
        if (isBlank(oldPassword) || isBlank(newPassword) || isBlank(confirmPassword)) {
            session.setAttribute("errorPassword", "Vui lòng nhập đầy đủ thông tin.");
            resp.sendRedirect(req.getContextPath() + "/change-password");
            return;
        }

        // Validate độ dài
        if (newPassword.length() < 6) {
            session.setAttribute("errorPassword", "Mật khẩu mới phải có ít nhất 6 ký tự.");
            resp.sendRedirect(req.getContextPath() + "/change-password");
            return;
        }

        // Confirm match
        if (!newPassword.equals(confirmPassword)) {
            session.setAttribute("errorPassword", "Xác nhận mật khẩu mới không khớp.");
            resp.sendRedirect(req.getContextPath() + "/change-password");
            return;
        }

        // Không cho đổi sang mật khẩu giống cũ
        if (oldPassword.equals(newPassword)) {
            session.setAttribute("errorPassword", "Mật khẩu mới phải khác mật khẩu cũ.");
            resp.sendRedirect(req.getContextPath() + "/change-password");
            return;
        }

        try {
            boolean ok = userDAO.changePassword(user.getUserID(), oldPassword, newPassword);
            if (ok) {
                session.setAttribute("successPassword", "Đổi mật khẩu thành công!");
            } else {
                session.setAttribute("errorPassword", "Mật khẩu cũ không đúng.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorPassword", "Có lỗi xảy ra, vui lòng thử lại.");
        }

        resp.sendRedirect(req.getContextPath() + "/change-password");
    }

    private boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }
}
