package controller;

import dal.InventoryDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.InventorySummary;
import model.VariantStockView;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

@WebServlet("/inventory")
public class InventoryServlet extends HttpServlet {

    private final InventoryDAO inventoryDAO = new InventoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if (action == null || action.isBlank()) {
            action = "list";
        }

        try {
            switch (action) {
                case "detail":
                    showDetail(req, resp);
                    break;
                case "sync":
                    inventoryDAO.syncInventoryFromVariants();
                    resp.sendRedirect(req.getContextPath() + "/inventory?action=list");
                    break;
                case "list":
                default:
                    showList(req, resp);
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMessage", e.getMessage());
            req.getRequestDispatcher("/admin/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if (action == null) action = "";

        try {
            switch (action) {
                case "updateStock":
                    updateStock(req, resp);
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/inventory?action=list");
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMessage", e.getMessage());
            req.getRequestDispatcher("/admin/error.jsp").forward(req, resp);
        }
    }

    private void showList(HttpServletRequest req, HttpServletResponse resp)
            throws Exception, ServletException, IOException {

        List<InventorySummary> inventoryList = inventoryDAO.getInventorySummary();
        req.setAttribute("inventoryList", inventoryList);
        req.getRequestDispatcher("/admin/inventory-list.jsp").forward(req, resp);
    }

    private void showDetail(HttpServletRequest req, HttpServletResponse resp)
            throws Exception, ServletException, IOException {

        int productID = parseInt(req.getParameter("productID"), 0);
        if (productID <= 0) {
            resp.sendRedirect(req.getContextPath() + "/inventory?action=list");
            return;
        }

        String productName = inventoryDAO.getProductNameById(productID);
        List<VariantStockView> variantList = inventoryDAO.getVariantStockByProduct(productID);

        req.setAttribute("productID", productID);
        req.setAttribute("productName", productName);
        req.setAttribute("variantList", variantList);
        req.getRequestDispatcher("/admin/inventory-detail.jsp").forward(req, resp);
    }

    private void updateStock(HttpServletRequest req, HttpServletResponse resp)
            throws Exception, IOException {

        int productID = parseInt(req.getParameter("productID"), 0);
        int variantID = parseInt(req.getParameter("variantID"), 0);
        int newStock = parseInt(req.getParameter("newStock"), -1);

        String message;
        String type;

        if (productID <= 0 || variantID <= 0) {
            message = "Dữ liệu không hợp lệ.";
            type = "error";
        } else if (newStock < 0) {
            message = "Số lượng tồn kho phải lớn hơn hoặc bằng 0.";
            type = "error";
        } else {
            boolean ok = inventoryDAO.updateVariantStock(variantID, newStock);
            if (ok) {
                message = "Cập nhật tồn kho thành công.";
                type = "success";
            } else {
                message = "Không cập nhật được tồn kho.";
                type = "error";
            }
        }

        resp.sendRedirect(
                req.getContextPath()
                        + "/inventory?action=detail&productID=" + productID
                        + "&msg=" + URLEncoder.encode(message, StandardCharsets.UTF_8)
                        + "&type=" + type
        );
    }

    private int parseInt(String value, int defaultValue) {
        try {
            return Integer.parseInt(value);
        } catch (Exception e) {
            return defaultValue;
        }
    }
}