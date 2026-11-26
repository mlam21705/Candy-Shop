package controller;

import dal.OrderDAO;
import model.User;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.List;
import java.util.Map;

@WebServlet("/order-success")
public class OrderSuccessServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    // ====== CONFIG BANK (MB Bank - 1 tài khoản cố định) ======
    private static final String BANK_CODE = "MB";             // MB Bank
    private static final String BANK_ACC  = "0967629020";    // số tài khoản nhận tiền
    private static final String BANK_NAME = "DANG ICH DUNG";      // <-- đổi thành TÊN CHỦ TÀI KHOẢN THẬT

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login"); return; }

        String orderIdRaw = req.getParameter("orderId");
        if (orderIdRaw == null) { resp.sendRedirect("home"); return; }

        try {
            int orderId = Integer.parseInt(orderIdRaw);

            // 1) Order summary (Orders)
            Map<String, Object> order = orderDAO.getOrderSummary(orderId, user.getUserID());
            if (order == null) { resp.sendRedirect("home"); return; }

            // 2) Items (OrderDetail + Products + Variants)
            List<Map<String, Object>> items = orderDAO.getOrderItems(orderId, user.getUserID());

            // 3) Shipment
            Map<String, Object> ship = orderDAO.getShipment(orderId, user.getUserID());

            // 4) Payment
            Map<String, Object> pay = orderDAO.getPayment(orderId, user.getUserID());

            req.setAttribute("order", order);
            req.setAttribute("items", items);
            req.setAttribute("ship", ship);
            req.setAttribute("pay", pay);

            // ===== QR: nếu method = BANK_TRANSFER -> tạo QR (đúng tiền + đúng nội dung) =====
            String method = (pay == null) ? null : String.valueOf(pay.get("method"));
            if (method != null && method.equalsIgnoreCase("BANK_TRANSFER")) {

                Object totalObj = order.get("totalAmount");
                Object codeObj  = order.get("orderCode");

                long total = 0;
                if (totalObj instanceof Number) {
                    total = ((Number) totalObj).longValue();
                } else if (totalObj != null) {
                    total = (long) Double.parseDouble(totalObj.toString());
                }

                String orderCode = (codeObj == null || codeObj.toString().isBlank())
                        ? ("BK" + orderId)
                        : codeObj.toString();

                String qrUrl =
                        "https://img.vietqr.io/image/" + BANK_CODE + "-" + BANK_ACC + "-compact2.png"
                                + "?amount=" + total
                                + "&addInfo=" + URLEncoder.encode(orderCode, "UTF-8")
                                + "&accountName=" + URLEncoder.encode(BANK_NAME, "UTF-8");

                req.setAttribute("qrUrl", qrUrl);
                req.setAttribute("orderCodeText", orderCode);
                req.setAttribute("totalAmountText", total);

                // (optional) để JSP show thêm thông tin bank/stk/tên
                req.setAttribute("bankCode", BANK_CODE);
                req.setAttribute("bankAcc", BANK_ACC);
                req.setAttribute("bankName", BANK_NAME);
            }
            // ==============================================================================

            req.getRequestDispatcher("order-success.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect("home");
        }
    }
}