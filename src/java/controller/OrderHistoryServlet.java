package controller;

import dal.OrderDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/orders")
public class OrderHistoryServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String status = req.getParameter("status");
        String keyword = req.getParameter("keyword");

        if (status == null || status.isBlank()) {
            status = "all";
        }
        if (keyword == null) {
            keyword = "";
        }
        keyword = keyword.trim();

        try {
            List<Map<String, Object>> orders =
                    orderDAO.getOrdersByUserAndSearch(user.getUserID(), status, keyword);

            for (Map<String, Object> order : orders) {
                int orderId = (Integer) order.get("orderID");
                order.put("items", orderDAO.getOrderItemsForList(orderId, user.getUserID()));
            }

            req.setAttribute("orders", orders);
            req.setAttribute("selectedStatus", status);
            req.setAttribute("keyword", keyword);

            req.getRequestDispatcher("/orders.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/landing");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        if (action == null) {
            resp.sendRedirect(req.getContextPath() + "/orders");
            return;
        }

        try {
            if ("cancel".equals(action)) {
                int orderId = Integer.parseInt(req.getParameter("orderId"));
                orderDAO.cancelOrder(orderId, user.getUserID());
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        resp.sendRedirect(req.getContextPath() + "/orders");
    }
}