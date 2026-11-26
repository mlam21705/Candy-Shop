package controller;

import dal.OrderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Order;
import model.User;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "OrderServlet", urlPatterns = {"/order"})
public class OrderServlet extends HttpServlet {

    private OrderDAO orderDAO;

    @Override
    public void init() { orderDAO = new OrderDAO(); }

    private boolean hasAccess(HttpServletRequest req, HttpServletResponse res) throws IOException {
        User u = (User) req.getSession().getAttribute("user");  // FIX: loginUser → user
        if (u == null || (u.getRoleID() != 1 && u.getRoleID() != 3)) {
            res.sendRedirect(req.getContextPath() + "/admin/error.jsp");
            return false;
        }
        return true;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!hasAccess(request, response)) return;

        try {
            int page       = parsePage(request);
            int total      = orderDAO.countAll();
            int totalPages = (int) Math.ceil((double) total / orderDAO.getPageSize());
            List<Order> list = orderDAO.getByPage(page);
            request.setAttribute("orders",     list);
            request.setAttribute("page",       page);
            request.setAttribute("totalPages", totalPages);
            request.getRequestDispatcher("/admin/order.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Không thể tải danh sách đơn hàng");
            request.getRequestDispatcher("/admin/order.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!hasAccess(request, response)) return;

        String ctx = request.getContextPath();
        try {
            String action  = request.getParameter("action");
            String idParam = request.getParameter("id");
            if (idParam == null) throw new Exception("Thiếu ID đơn hàng");
            int orderID = Integer.parseInt(idParam);

            if ("bomb".equals(action)) {
                String userIdParam = request.getParameter("userID");
                if (userIdParam == null) throw new Exception("Thiếu userID");
                orderDAO.markBomb(orderID, Integer.parseInt(userIdParam));
                request.getSession().setAttribute("successMsg", "Đã đánh dấu đơn #" + orderID + " là BOM HÀNG!");

            } else if ("cancel".equals(action)) {
                boolean ok = orderDAO.cancelOrder(orderID);
                request.getSession().setAttribute("successMsg",
                    ok ? "Đã hủy đơn hàng #" + orderID
                       : "Không thể hủy đơn này (chỉ hủy Pending)");

            } else {
                String status = request.getParameter("status");
                if (status == null) throw new Exception("Thiếu trạng thái");
                orderDAO.updateStatus(orderID, status);
                request.getSession().setAttribute("successMsg", "Cập nhật đơn #" + orderID + " → " + status);
            }

            response.sendRedirect(ctx + "/order");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Lỗi: " + e.getMessage());
            doGet(request, response);
        }
    }

    private int parsePage(HttpServletRequest req) {
        try { return Math.max(1, Integer.parseInt(req.getParameter("page"))); }
        catch (Exception e) { return 1; }
    }
}
