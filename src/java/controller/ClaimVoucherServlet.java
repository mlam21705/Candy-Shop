package controller;

import dal.VoucherDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;

import java.io.IOException;

@WebServlet("/claim-voucher")
public class ClaimVoucherServlet extends HttpServlet {

    private final VoucherDAO voucherDAO = new VoucherDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Chặn user bị khóa
        if (user.isLocked()) {
            session.setAttribute("errorMessage",
                    "Tài khoản của bạn đang bị khóa nên không thể lấy voucher.");
            resp.sendRedirect(req.getContextPath() + "/landing");
            return;
        }

        try {
            int voucherId = Integer.parseInt(req.getParameter("voucherId"));
            voucherDAO.claimVoucher(user.getUserID(), voucherId);
            session.setAttribute("successMessage", "Lấy voucher thành công!");
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "Không thể lấy voucher.");
        }

        resp.sendRedirect(req.getContextPath() + "/landing");
    }
}