package controller;

import dal.UserDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * RegisterServlet - FIXED VERSION
 *
 * LỖI GỐC 1: Không validate định dạng email.
 * LỖI GỐC 2: Không kiểm tra độ mạnh mật khẩu (password="1" vẫn register được).
 * LỖI GỐC 3: In stack trace ra response khi lỗi (lộ thông tin nội bộ):
 *   request.setAttribute("error", "ERR: " + e.getMessage());
 * LỖI GỐC 4: Không setCharacterEncoding trước khi đọc parameter.
 * LỖI GỐC 5: Không giới hạn độ dài username/password (SQLi buffer overflow risk).
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final int MAX_LENGTH = 100;
    private static final int MIN_PASSWORD_LENGTH = 6;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // FIX: set encoding trước khi đọc parameter
        req.setCharacterEncoding("UTF-8");

        String fullName = trim(req.getParameter("fullName"));
        String userName = trim(req.getParameter("userName"));
        String email    = trim(req.getParameter("email"));
        String password = req.getParameter("password");
        String confirm  = req.getParameter("confirm");

        // --- Validate rỗng ---
        if (fullName.isEmpty() || userName.isEmpty() || email.isEmpty()
                || password == null || password.isEmpty()) {
            error(req, resp, "Vui lòng nhập đầy đủ thông tin.");
            return;
        }

        // --- Validate độ dài (chống buffer dài bất thường) ---
        if (fullName.length() > MAX_LENGTH || userName.length() > MAX_LENGTH
                || email.length() > MAX_LENGTH) {
            error(req, resp, "Thông tin nhập vào quá dài.");
            return;
        }

        // --- FIX: Validate email format ---
        if (!UserDAO.isValidEmail(email)) {
            error(req, resp, "Email không hợp lệ.");
            return;
        }

        // --- FIX: Validate password length ---
        if (password.length() < MIN_PASSWORD_LENGTH) {
            error(req, resp, "Mật khẩu phải có ít nhất " + MIN_PASSWORD_LENGTH + " ký tự.");
            return;
        }

        // --- Confirm password ---
        if (!password.equals(confirm)) {
            error(req, resp, "Mật khẩu xác nhận không khớp.");
            return;
        }

        // --- Validate username (chỉ chứa chữ, số, dấu _ hoặc .) ---
        if (!userName.matches("^[a-zA-Z0-9_.]{3,50}$")) {
            error(req, resp, "Username chỉ được chứa chữ cái, số, dấu _ hoặc . (3-50 ký tự).");
            return;
        }

        try {
            UserDAO dao = new UserDAO();

            if (dao.isUsernameExists(userName)) {
                error(req, resp, "Username đã tồn tại, vui lòng chọn tên khác.");
                return;
            }

            if (dao.isEmailExists(email)) {
                error(req, resp, "Email này đã được đăng ký.");
                return;
            }

            dao.register(fullName, userName, email, password);
            resp.sendRedirect(req.getContextPath() + "/login?registered=1");

        } catch (Exception e) {
            // FIX: KHÔNG lộ e.getMessage() ra ngoài
            e.printStackTrace(); // log phía server
            error(req, resp, "Có lỗi xảy ra, vui lòng thử lại sau.");
        }
    }

    private void error(HttpServletRequest req, HttpServletResponse resp, String msg)
            throws ServletException, IOException {
        req.setAttribute("error", msg);
        req.getRequestDispatcher("register.jsp").forward(req, resp);
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
