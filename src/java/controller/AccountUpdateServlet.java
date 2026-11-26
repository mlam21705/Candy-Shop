package controller;

import dal.UserDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/account-update")
public class AccountUpdateServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            String fullName = req.getParameter("fullName");
            String phoneRaw = req.getParameter("phone");

            if (fullName == null) fullName = "";
            fullName = fullName.trim();

            if (phoneRaw == null) phoneRaw = "";
            phoneRaw = phoneRaw.trim();

            if (fullName.isBlank()) {
                session.setAttribute("errorProfile", "Họ và tên không được để trống.");
                resp.sendRedirect(req.getContextPath() + "/account");
                return;
            }

            String phone = phoneRaw.replaceAll("[^0-9]", "");
            if (!phone.isBlank() && phone.length() < 9) {
                session.setAttribute("errorProfile", "Số điện thoại không hợp lệ.");
                resp.sendRedirect(req.getContextPath() + "/account");
                return;
            }

            userDAO.updateProfile(user.getUserID(), fullName, phone);

            // reload session user
            User fresh = userDAO.getById(user.getUserID());
            if (fresh != null) session.setAttribute("user", fresh);

            session.setAttribute("successProfile", "Cập nhật hồ sơ thành công!");
            resp.sendRedirect(req.getContextPath() + "/account");

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorProfile", "Có lỗi xảy ra, vui lòng thử lại.");
            resp.sendRedirect(req.getContextPath() + "/account");
        }
    }
}