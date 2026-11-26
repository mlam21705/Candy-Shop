package controller;

import dal.AddressDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;
import model.UserAddress;

import java.io.IOException;

/**
 * AddressFormServlet - FIXED
 *
 * LỖI GỐC (Lỗi 2 + Lỗi 4 - Thêm/sửa không lưu đúng):
 *   update() gọi addressDAO.update(id, userId, fullName, phone, addressLine)
 *   rồi gọi riêng addressDAO.setDefault() nếu makeDefault=true.
 *   Hai thao tác này KHÔNG cùng transaction → có thể update thành công
 *   nhưng setDefault fail → dữ liệu không nhất quán.
 *
 *   ĐÃ SỬA: Gộp makeDefault vào update() một lần duy nhất (AddressDAO.update() mới nhận 6 tham số).
 *
 * LỖI GỐC 2: Khi validation lỗi, redirect về address-form không giữ lại
 *   giá trị đã nhập → user phải điền lại từ đầu.
 *   ĐÃ SỬA: forward thay vì redirect để giữ attribute.
 */
@WebServlet("/address-form")
public class AddressFormServlet extends HttpServlet {

    private final AddressDAO addressDAO = new AddressDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute("user");

        String mode = req.getParameter("mode");
        if (mode == null) mode = "add";

        try {
            if ("edit".equals(mode)) {
                String idRaw = req.getParameter("id");
                if (idRaw == null || idRaw.isBlank()) {
                    resp.sendRedirect(req.getContextPath() + "/address");
                    return;
                }
                int id = Integer.parseInt(idRaw);
                UserAddress a = addressDAO.getById(id, user.getUserID());
                if (a == null) {
                    resp.sendRedirect(req.getContextPath() + "/address");
                    return;
                }
                req.setAttribute("addr", a);
            }
            req.setAttribute("mode", mode);
            req.getRequestDispatcher("/address-form.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/address");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute("user");

        String mode = req.getParameter("mode");
        if (mode == null) mode = "add";

        String fullName    = trim(req.getParameter("fullName"));
        String phoneRaw    = trim(req.getParameter("phone"));
        String addressLine = trim(req.getParameter("addressLine"));
        boolean makeDefault = "1".equals(req.getParameter("makeDefault"));

        // --- Validate ---
        if (fullName.isBlank() || addressLine.isBlank()) {
            req.setAttribute("error", "Vui lòng nhập đầy đủ họ tên và địa chỉ.");
            req.setAttribute("mode", mode);
            // FIX: forward để giữ lại giá trị đã nhập
            if ("edit".equals(mode)) {
                try {
                    int id = Integer.parseInt(req.getParameter("id"));
                    UserAddress a = addressDAO.getById(id, user.getUserID());
                    req.setAttribute("addr", a);
                } catch (Exception ignored) {}
            }
            req.getRequestDispatcher("/address-form.jsp").forward(req, resp);
            return;
        }

        String phone = phoneRaw.replaceAll("[^0-9]", "");
        if (phone.isBlank() || phone.length() < 9) {
            req.setAttribute("error", "Số điện thoại không hợp lệ (ít nhất 9 chữ số).");
            req.setAttribute("mode", mode);
            if ("edit".equals(mode)) {
                try {
                    int id = Integer.parseInt(req.getParameter("id"));
                    UserAddress a = addressDAO.getById(id, user.getUserID());
                    req.setAttribute("addr", a);
                } catch (Exception ignored) {}
            }
            req.getRequestDispatcher("/address-form.jsp").forward(req, resp);
            return;
        }

        try {
            if ("add".equals(mode)) {
                addressDAO.insert(user.getUserID(), fullName, phone, addressLine, makeDefault);
                session.setAttribute("successAddress", "Đã thêm địa chỉ mới.");
            } else {
                int id = Integer.parseInt(req.getParameter("id"));
                // FIX: gộp makeDefault vào update() dùng 1 transaction
                addressDAO.update(id, user.getUserID(), fullName, phone, addressLine, makeDefault);
                session.setAttribute("successAddress", "Đã cập nhật địa chỉ.");
            }
            resp.sendRedirect(req.getContextPath() + "/address");

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorAddress", "Có lỗi xảy ra, vui lòng thử lại.");
            resp.sendRedirect(req.getContextPath() + "/address");
        }
    }

    private String trim(String s) { return s == null ? "" : s.trim(); }
}
