package controller;

import dal.ShipmentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Shipment;
import model.User;

import java.io.IOException;

@WebServlet(name = "ShipmentServlet", urlPatterns = {"/shipment"})
public class ShipmentServlet extends HttpServlet {

    private ShipmentDAO shipmentDAO;

    @Override
    public void init() {
        shipmentDAO = new ShipmentDAO();
    }

    // ════════════════════════════════════════════════════════
    //  KIỂM TRA QUYỀN: Admin (1) hoặc Staff (3)
    // ════════════════════════════════════════════════════════

    private boolean hasAccess(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        User u = (User) req.getSession().getAttribute("user");
        if (u == null || (u.getRoleID() != 1 && u.getRoleID() != 3)) {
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

        // if (!hasAccess(request, response)) return;

        String action = request.getParameter("action");
        if (action == null) action = "list";
        String ctx = request.getContextPath();

        try {
            switch (action) {

                case "edit": {
                    int id = Integer.parseInt(request.getParameter("id"));
                    Shipment s = shipmentDAO.getById(id);
                    if (s == null) {
                        setMsg(request, "Không tìm thấy thông tin vận chuyển!");
                        response.sendRedirect(ctx + "/shipment");
                        return;
                    }
                    request.setAttribute("shipment", s);
                    request.getRequestDispatcher("/admin/shipment-edit.jsp").forward(request, response);
                    break;
                }

                default: {
                    int page       = parsePage(request);
                    int total      = shipmentDAO.countAll();
                    int totalPages = (int) Math.ceil((double) total / shipmentDAO.getPageSize());

                    request.setAttribute("shipments",   shipmentDAO.getByPage(page));
                    request.setAttribute("page",        page);
                    request.setAttribute("totalPages",  totalPages);
                    request.getRequestDispatcher("/admin/shipment.jsp").forward(request, response);
                    break;
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi: " + e.getMessage());
            request.getRequestDispatcher("/admin/shipment.jsp").forward(request, response);
        }
    }

    // ════════════════════════════════════════════════════════
    //  POST
    // ════════════════════════════════════════════════════════

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // if (!hasAccess(request, response)) return;

        request.setCharacterEncoding("UTF-8");
        String ctx    = request.getContextPath();
        String action = request.getParameter("action");

        try {
            if ("update".equals(action)) {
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
                setMsg(request, "Cập nhật thông tin vận chuyển thành công!");

            } else if ("insert".equals(action)) {
                // ── Tạo mới vận chuyển ─────────────────────
                Shipment s = new Shipment();
                s.setOrderID(Integer.parseInt(request.getParameter("orderID")));
                s.setTrackingNo(request.getParameter("trackingNo"));
                s.setCarrierName(request.getParameter("carrierName"));
                s.setReceiverName(request.getParameter("receiverName"));
                s.setReceiverPhone(request.getParameter("receiverPhone"));
                s.setAddressText(request.getParameter("addressText"));
                s.setStatus("Preparing");
                shipmentDAO.insert(s);
                setMsg(request, "Đã tạo thông tin vận chuyển!");
            }

            response.sendRedirect(ctx + "/shipment");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi lưu thông tin vận chuyển: " + e.getMessage());
            request.getRequestDispatcher("/admin/shipment.jsp").forward(request, response);
        }
    }

    // ════════════════════════════════════════════════════════
    //  TIỆN ÍCH
    // ════════════════════════════════════════════════════════

    private int parsePage(HttpServletRequest req) {
        try { return Math.max(1, Integer.parseInt(req.getParameter("page"))); }
        catch (Exception e) { return 1; }
    }

    private void setMsg(HttpServletRequest req, String msg) {
        req.getSession().setAttribute("msg", msg);
    }
}
