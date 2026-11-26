package controller;

import dal.OrderDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/order-detail")
public class OrderDetailServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String orderIdRaw = req.getParameter("orderId");

        if (orderIdRaw == null || orderIdRaw.isBlank()) {
            resp.sendRedirect(req.getContextPath() + "/orders");
            return;
        }

        try {
            int orderId = Integer.parseInt(orderIdRaw);

            req.setAttribute("summary",
                    orderDAO.getOrderSummary(orderId, user.getUserID()));

            req.setAttribute("items",
                    orderDAO.getOrderItems(orderId, user.getUserID()));

            req.setAttribute("shipment",
                    orderDAO.getShipment(orderId, user.getUserID()));

            req.setAttribute("payment",
                    orderDAO.getPayment(orderId, user.getUserID()));

            req.getRequestDispatcher("order-detail.jsp")
                    .forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/orders");
        }
    }
}