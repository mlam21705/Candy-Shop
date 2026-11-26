package controller;

import dal.AddressDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;
import model.UserAddress;

import java.io.IOException;
import java.util.List;

/**
 * AddressServlet - FIXED
 *
 * LỖI GỐC (CSRF - Lỗi 3):
 *   Xóa địa chỉ qua GET ?action=delete&id=X
 *   → Kẻ xấu nhúng <img src="/address?action=delete&id=1"> vào trang khác
 *   → Khi nạn nhân mở trang đó, browser gửi GET tự động → địa chỉ bị xóa.
 *   ĐÃ SỬA: Chuyển DELETE sang POST, dùng hidden input action=delete.
 *   JSP address.jsp cũng được cập nhật thành <form method="post">.
 */
@WebServlet("/address")
public class AddressServlet extends HttpServlet {

    private final AddressDAO addressDAO = new AddressDAO();

    private User requireLogin(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null) { resp.sendRedirect(req.getContextPath() + "/login"); return null; }
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/login"); return null; }
        return user;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = requireLogin(req, resp);
        if (user == null) return;

        try {
            List<UserAddress> list = addressDAO.listByUser(user.getUserID());
            req.setAttribute("addresses", list);
            req.getRequestDispatcher("/address.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Load address failed", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        User user = requireLogin(req, resp);
        if (user == null) return;

        HttpSession session = req.getSession();
        String action = req.getParameter("action");
        if (action == null) action = "";

        try {
            int id = Integer.parseInt(req.getParameter("id"));

            switch (action) {
                case "delete":
                    // FIX: chuyển từ GET sang POST để tránh CSRF
                    addressDAO.delete(id, user.getUserID());
                    session.setAttribute("successAddress", "Đã xoá địa chỉ.");
                    break;

                case "setDefault":
                    addressDAO.setDefault(id, user.getUserID());
                    session.setAttribute("successAddress", "Đã thiết lập địa chỉ mặc định.");
                    break;

                default:
                    // action không hợp lệ → chỉ redirect
                    break;
            }
        } catch (NumberFormatException e) {
            session.setAttribute("errorAddress", "ID địa chỉ không hợp lệ.");
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorAddress", "Có lỗi xảy ra, vui lòng thử lại.");
        }

        resp.sendRedirect(req.getContextPath() + "/address");
    }
}
