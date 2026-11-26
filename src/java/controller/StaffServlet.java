package controller;

import dal.OrderDAO;
import dal.ShipmentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Order;
import model.Shipment;
import model.User;

import java.io.IOException;
import java.util.List;

/**
 * StaffServlet — Servlet dành riêng cho nhân viên (roleID = 3).
 * Staff chỉ được:
 *   1. Xem danh sách đơn hàng
 *   2. Cập nhật trạng thái đơn (Processing → Shipped → Delivered)
 *   3. Xem & cập nhật thông tin vận chuyển (Shipment)
 */
@WebServlet(name = "StaffServlet", urlPatterns = {"/staff"})
public class StaffServlet extends HttpServlet {

    private OrderDAO    orderDAO;
    private ShipmentDAO shipmentDAO;

    @Override
    public void init() {
        orderDAO    = new OrderDAO();
        shipmentDAO = new ShipmentDAO();
    }

    // ════════════════════════════════════════════════════════
    //  KIỂM TRA QUYỀN STAFF
    // ════════════════════════════════════════════════════════

    private boolean isStaffOrAdmin(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        User u = (User) req.getSession().getAttribute("user");
        if (u == null || (u.getRoleID() != 3 && u.getRoleID() != 1)) {
            res.sendRedirect(req.getContextPath() + "/admin/error.jsp");
            return false;
        }
        return true;
    }

    // ════════════════════════════════════════════════════════
    //  GET
    // ════════════════════════════════════════════════════════

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // if (!isStaffOrAdmin(request, response)) return;

        String action = request.getParameter("action");
        if (action == null) action = "orders";
        String ctx = request.getContextPath();

        try {
            switch (action) {

                // ── Danh sách đơn hàng cần xử lý ──────────
                case "orders": {
                    int page       = parsePage(request);
                    int total      = orderDAO.countAll();
                    int totalPages = (int) Math.ceil((double) total / orderDAO.getPageSize());
                    request.setAttribute("orders",     orderDAO.getByPage(page));
                    request.setAttribute("page",       page);
                    request.setAttribute("totalPages", totalPages);
                    request.getRequestDispatcher("/admin/staff-orders.jsp").forward(request, response);
                    break;
                }

                // ── Danh sách vận chuyển ───────────────────
                case "shipments": {
                    int page       = parsePage(request);
                    int total      = shipmentDAO.countAll();
                    int totalPages = (int) Math.ceil((double) total / shipmentDAO.getPageSize());
                    request.setAttribute("shipments",   shipmentDAO.getByPage(page));
                    request.setAttribute("page",        page);
                    request.setAttribute("totalPages",  totalPages);
                    request.getRequestDispatcher("/admin/shipment.jsp").forward(request, response);
                    break;
                }

                // ── Form sửa thông tin vận chuyển ─────────
                case "editShipment": {
                    int id = Integer.parseInt(request.getParameter("id"));
                    Shipment s = shipmentDAO.getById(id);
                    if (s == null) {
                        setMsg(request, "Không tìm thấy thông tin vận chuyển!");
                        response.sendRedirect(ctx + "/staff?action=shipments");
                        return;
                    }
                    request.setAttribute("shipment", s);
                    request.getRequestDispatcher("/admin/shipment-edit.jsp").forward(request, response);
                    break;
                }

                default:
                    response.sendRedirect(ctx + "/staff?action=orders");
                    break;
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi: " + e.getMessage());
            request.getRequestDispatcher("/admin/staff-orders.jsp").forward(request, response);
        }
    }

    // ════════════════════════════════════════════════════════
    //  POST
    // ════════════════════════════════════════════════════════

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // if (!isStaffOrAdmin(request, response)) return;

        request.setCharacterEncoding("UTF-8");
        String ctx    = request.getContextPath();
        String action = request.getParameter("action");

        try {
            if ("updateStatus".equals(action)) {
                // ── Staff chỉ được chuyển trạng thái trong phạm vi ──
                int    orderID   = Integer.parseInt(request.getParameter("id"));
                String newStatus = request.getParameter("status");

                // Chỉ cho phép các trạng thái staff được xử lý
                if (!isAllowedStatus(newStatus)) {
                    setMsg(request, "Trạng thái không hợp lệ cho nhân viên!");
                    response.sendRedirect(ctx + "/staff?action=orders");
                    return;
                }
                orderDAO.updateStatus(orderID, newStatus);
                setMsg(request, "Đã cập nhật đơn hàng #" + orderID + " → " + newStatus);
                response.sendRedirect(ctx + "/staff?action=orders");

            } else if ("updateShipment".equals(action)) {
                // ── Cập nhật thông tin vận chuyển ──────────
                Shipment s = new Shipment();
                s.setShipmentID(Integer.parseInt(request.getParameter("shipmentID")));
                s.setOrderID(Integer.parseInt(request.getParameter("orderID")));
                s.setTrackingNo(request.getParameter("trackingNo"));
                s.setCarrierName(request.getParameter("carrierName"));
                s.setReceiverName(request.getParameter("receiverName"));
                s.setReceiverPhone(request.getParameter("receiverPhone"));
                s.setAddressText(request.getParameter("addressText"));
                s.setStatus(request.getParameter("status"));
                shipmentDAO.update(s);
                setMsg(request, "Đã cập nhật thông tin vận chuyển!");
                response.sendRedirect(ctx + "/staff?action=shipments");

            } else {
                response.sendRedirect(ctx + "/staff?action=orders");
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi: " + e.getMessage());
            doGet(request, response);
        }
    }

    // ════════════════════════════════════════════════════════
    //  TIỆN ÍCH
    // ════════════════════════════════════════════════════════

    /** Staff chỉ được chuyển sang các trạng thái này */
    private boolean isAllowedStatus(String status) {
        return status != null && switch (status) {
            case "Processing", "Approved", "Shipped", "Delivered", "Completed" -> true;
            default -> false;
        };
    }

    private int parsePage(HttpServletRequest req) {
        try { return Math.max(1, Integer.parseInt(req.getParameter("page"))); }
        catch (Exception e) { return 1; }
    }

    private void setMsg(HttpServletRequest req, String msg) {
        req.getSession().setAttribute("msg", msg);
    }
}
