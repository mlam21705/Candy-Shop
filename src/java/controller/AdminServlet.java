package controller;

import dal.AdminDAO;
import dal.OrderDAO;
import dal.ShipmentDAO;
import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.sql.Timestamp;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import model.Product;
import model.User;
import model.Variant;
import model.Voucher;
import model.Category;

@WebServlet(name = "AdminServlet", urlPatterns = {"/admin-control"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 1024 * 1024 * 5,
    maxRequestSize = 1024 * 1024 * 25
)
public class AdminServlet extends HttpServlet {

    private static final int PAGE_SIZE = 10;

    private boolean isAdmin(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession session = req.getSession(false);
        User u = (session == null) ? null : (User) session.getAttribute("user");

        System.out.println("========== ADMIN SERVLET isAdmin ==========");
        System.out.println("SESSION    : " + session);
        System.out.println("SESSION ID : " + (session == null ? "null" : session.getId()));
        System.out.println("USER       : " + (u == null ? "null" : u.getUserName()));
        System.out.println("ROLE       : " + (u == null ? "null" : u.getRoleID()));
        System.out.println("URI        : " + req.getRequestURI());
        System.out.println("QUERY      : " + req.getQueryString());
        System.out.println("===========================================");

        if (u == null || u.getRoleID() != 1) {
            try {
                req.setAttribute("error", "Bạn không có quyền truy cập trang này.");
                req.getRequestDispatcher("/admin/error.jsp").forward(req, res);
            } catch (ServletException e) {
                throw new IOException(e);
            }
            return false;
        }
        return true;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request, response)) return;

        String action = request.getParameter("action");
        String ctx = request.getContextPath();
        AdminDAO dao = new AdminDAO();
        OrderDAO orderDAO = new OrderDAO();

        try {
            if (action == null || "viewStats".equals(action)) {
                request.setAttribute("revenue", dao.getTotalRevenue());
                request.setAttribute("cost", dao.getTotalCost());
                request.setAttribute("profit", dao.getTotalProfit());
                request.setAttribute("totalLoss", dao.getTotalLoss());
                request.setAttribute("topProducts", dao.getTopSellingProducts());
                request.setAttribute("revenueByMonth", dao.getRevenueByMonth());
                request.setAttribute("costByMonth", dao.getCostByMonth());
                request.setAttribute("profitByMonth", dao.getProfitByMonth());
                request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
                return;

            } else if ("listProduct".equals(action)) {
                int page = parsePage(request);
                String keyword = request.getParameter("keyword");
                if (keyword == null) keyword = "";
                keyword = keyword.trim();

                request.setAttribute("keyword", keyword);
                request.setAttribute("page", page);

                if (keyword.isEmpty()) {
                    request.setAttribute("products", dao.getProductsByPage(page));
                    int total = dao.countProducts();
                    int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);
                    request.setAttribute("totalPages", Math.max(totalPages, 1));
                } else {
                    request.setAttribute("products", dao.searchProducts(keyword, page));
                    int total = dao.countSearchProducts(keyword);
                    int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);
                    request.setAttribute("totalPages", Math.max(totalPages, 1));
                }

                request.getRequestDispatcher("/admin/product.jsp").forward(request, response);
                return;

            } else if ("addProductPage".equals(action)) {
                request.setAttribute("categories", dao.getAllCategories());
                request.getRequestDispatcher("/admin/product-add.jsp").forward(request, response);
                return;

            } else if ("editProductPage".equals(action)) {
                int productID = Integer.parseInt(request.getParameter("productID"));
                Product product = dao.getProductById(productID);

                if (product == null) {
                    request.setAttribute("error", "Không tìm thấy sản phẩm.");
                    request.getRequestDispatcher("/admin/error.jsp").forward(request, response);
                    return;
                }

                request.setAttribute("product", product);
                request.setAttribute("categories", dao.getAllCategories());
                request.getRequestDispatcher("/admin/product-edit.jsp").forward(request, response);
                return;

            } else if ("deleteProduct".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.softDeleteProduct(id);
                response.sendRedirect(ctx + "/admin-control?action=listProduct");
                return;

            } else if ("productVariants".equals(action)) {
                int productID = Integer.parseInt(request.getParameter("productID"));
                Product product = dao.getProductById(productID);

                if (product == null) {
                    request.setAttribute("error", "Không tìm thấy sản phẩm.");
                    request.getRequestDispatcher("/admin/error.jsp").forward(request, response);
                    return;
                }

                request.setAttribute("product", product);
                request.setAttribute("variants", dao.getVariantsByProduct(productID));
                request.getRequestDispatcher("/admin/product-variants.jsp").forward(request, response);
                return;

            } else if ("editVariantPage".equals(action)) {
                int variantID = Integer.parseInt(request.getParameter("variantID"));
                Variant variant = dao.getVariantById(variantID);

                if (variant == null) {
                    request.setAttribute("error", "Không tìm thấy biến thể.");
                    request.getRequestDispatcher("/admin/error.jsp").forward(request, response);
                    return;
                }

                Product product = dao.getProductById(variant.getProductID());
                request.setAttribute("product", product);
                request.setAttribute("variant", variant);
                request.setAttribute("variants", dao.getVariantsByProduct(variant.getProductID()));
                request.getRequestDispatcher("/admin/product-variants.jsp").forward(request, response);
                return;

            } else if ("deleteVariant".equals(action)) {
                int variantID = Integer.parseInt(request.getParameter("variantID"));
                int productID = Integer.parseInt(request.getParameter("productID"));
                dao.deleteVariant(variantID);
                response.sendRedirect(ctx + "/admin-control?action=productVariants&productID=" + productID);
                return;

            } else if ("listCategory".equals(action)) {
                request.setAttribute("categories", dao.getAllCategories());
                request.getRequestDispatcher("/admin/category-list.jsp").forward(request, response);
                return;

            } else if ("addCategoryPage".equals(action)) {
                request.getRequestDispatcher("/admin/category-add.jsp").forward(request, response);
                return;

            } else if ("editCategoryPage".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                Category category = dao.getCategoryById(id);

                if (category == null) {
                    response.sendRedirect(ctx + "/admin-control?action=listCategory");
                    return;
                }

                request.setAttribute("category", category);
                request.getRequestDispatcher("/admin/category-edit.jsp").forward(request, response);
                return;

            } else if ("deleteCategory".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.deleteCategory(id);
                response.sendRedirect(ctx + "/admin-control?action=listCategory");
                return;

            } else if ("listInventory".equals(action)) {
                request.getRequestDispatcher("/admin/inventory-list.jsp").forward(request, response);
                return;

            } else if ("addInventoryPage".equals(action)) {
                request.getRequestDispatcher("/admin/inventory-add.jsp").forward(request, response);
                return;

            } else if ("listOrder".equals(action)) {
                int page = parsePage(request);
                int total = orderDAO.countAll();
                int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

                request.setAttribute("orderList", orderDAO.getByPage(page));
                request.setAttribute("page", page);
                request.setAttribute("totalPages", Math.max(totalPages, 1));
                request.getRequestDispatcher("/admin/order.jsp").forward(request, response);
                return;

            } else if ("listShipment".equals(action)) {
                ShipmentDAO shipmentDAO = new ShipmentDAO();
                int page = parsePage(request);
                int total = shipmentDAO.countAll();
                int totalPages = (int) Math.ceil((double) total / shipmentDAO.getPageSize());

                request.setAttribute("shipments", shipmentDAO.getByPage(page));
                request.setAttribute("page", page);
                request.setAttribute("totalPages", Math.max(totalPages, 1));
                request.getRequestDispatcher("/admin/shipment.jsp").forward(request, response);
                return;

            } else if ("listUser".equals(action)) {
                int page = parsePage(request);
                int total = dao.countUsers();
                int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

                request.setAttribute("userList", dao.getUsersByPage(page));
                request.setAttribute("page", page);
                request.setAttribute("totalPages", Math.max(totalPages, 1));
                request.getRequestDispatcher("/admin/users.jsp").forward(request, response);
                return;

            } else if ("listVoucher".equals(action)) {
                request.setAttribute("voucherList", dao.getAllVouchers());
                request.getRequestDispatcher("/admin/vouchers.jsp").forward(request, response);
                return;

            } else if ("listReview".equals(action)) {
                int page = parsePage(request);
                int total = dao.countReviews();
                int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

                request.setAttribute("reviewList", dao.getReviewsByPage(page));
                request.setAttribute("page", page);
                request.setAttribute("totalPages", Math.max(totalPages, 1));
                request.getRequestDispatcher("/admin/reviews.jsp").forward(request, response);
                return;
            }

            response.sendRedirect(ctx + "/admin-control?action=viewStats");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi hệ thống: " + e.getMessage());
            request.getRequestDispatcher("/admin/error.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request, response)) return;

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String ctx = request.getContextPath();
        AdminDAO dao = new AdminDAO();
        OrderDAO orderDAO = new OrderDAO();

        try {
            if (action == null) {
                response.sendRedirect(ctx + "/admin-control?action=viewStats");
                return;
            }

            switch (action) {
                case "updateShippingConfig": {
                    String carrier = request.getParameter("carrierName");
                    String feeRaw = request.getParameter("shippingFee");

                    double fee = 30000;
                    try {
                        fee = Double.parseDouble(feeRaw);
                        if (fee < 0) fee = 0;
                    } catch (Exception ignored) {
                    }

                    CheckoutServlet.DEFAULT_CARRIER =
                            (carrier == null || carrier.trim().isEmpty())
                                    ? "Giao Hàng Tiết Kiệm"
                                    : carrier.trim();

                    CheckoutServlet.SHIPPING_FEE = fee;

                    setMsg(request, "Cập nhật cấu hình vận chuyển thành công!");
                    response.sendRedirect(ctx + "/admin-control?action=listShipment");
                    break;
                }

                case "updateOrderStatus": {
                    int orderId = Integer.parseInt(request.getParameter("id"));
                    String status = request.getParameter("status");
                    orderDAO.updateStatus(orderId, status);
                    setMsg(request, "Cập nhật trạng thái đơn hàng thành công!");
                    response.sendRedirect(ctx + "/admin-control?action=listOrder");
                    break;
                }

                case "bombOrder": {
                    int orderId = Integer.parseInt(request.getParameter("id"));
                    int userId = Integer.parseInt(request.getParameter("userID"));
                    boolean ok = orderDAO.markBombOnce(orderId, userId);
                    if (ok) {
                        setMsg(request, "Đã đánh dấu đơn hàng là BOM!");
                    } else {
                        setMsg(request, "Đơn này không thể đánh dấu BOM thêm lần nữa!");
                    }
                    response.sendRedirect(ctx + "/admin-control?action=listOrder");
                    break;
                }

                case "addVoucher": {
                    String code = request.getParameter("code");
                    double discount = Double.parseDouble(request.getParameter("discount"));
                    double minValue = Double.parseDouble(request.getParameter("minValue"));
                    int qty = Integer.parseInt(request.getParameter("quantity"));
                    Timestamp start = Timestamp.valueOf(request.getParameter("startDate") + " 00:00:00");
                    Timestamp end = Timestamp.valueOf(request.getParameter("endDate") + " 23:59:59");
                    boolean status = request.getParameter("status") != null;

                    dao.insertVoucher(new Voucher(0, code, discount, minValue, qty, start, end, status));
                    setMsg(request, "Thêm mã giảm giá thành công!");
                    response.sendRedirect(ctx + "/admin-control?action=listVoucher");
                    break;
                }

                case "addProduct": {
                    String productName = request.getParameter("productName");
                    String description = request.getParameter("description");
                    int categoryID = Integer.parseInt(request.getParameter("categoryID"));
                    boolean status = Boolean.parseBoolean(request.getParameter("status"));

                    Product p = new Product();
                    p.setProductName(productName);
                    p.setDescription(description);
                    p.setCategoryID(categoryID);
                    p.setStatus(status);

                    int productID = dao.insertProductReturnId(p);
                    Part imagePart = safeGetPart(request, "productImage");
                    if (productID > 0 && imagePart != null && imagePart.getSize() > 0) {
                        String imagePath = saveProductImage(imagePart, productID);
                        dao.updateProductImage(productID, imagePath);
                    }

                    setMsg(request, "Thêm sản phẩm thành công!");
                    response.sendRedirect(ctx + "/admin-control?action=listProduct");
                    break;
                }

                case "updateProduct": {
                    int productID = Integer.parseInt(request.getParameter("productID"));
                    String productName = request.getParameter("productName");
                    String description = request.getParameter("description");
                    int categoryID = Integer.parseInt(request.getParameter("categoryID"));
                    boolean status = Boolean.parseBoolean(request.getParameter("status"));

                    Product oldProduct = dao.getProductById(productID);
                    String imagePath = (oldProduct != null) ? oldProduct.getImage() : null;

                    Part imagePart = safeGetPart(request, "productImage");
                    if (imagePart != null && imagePart.getSize() > 0) {
                        imagePath = saveProductImage(imagePart, productID);
                    }

                    Product p = new Product();
                    p.setProductID(productID);
                    p.setProductName(productName);
                    p.setDescription(description);
                    p.setCategoryID(categoryID);
                    p.setStatus(status);
                    p.setImage(imagePath);

                    dao.updateProduct(p);
                    setMsg(request, "Cập nhật sản phẩm thành công!");
                    response.sendRedirect(ctx + "/admin-control?action=listProduct");
                    break;
                }

                case "addVariant": {
                    int productID = Integer.parseInt(request.getParameter("productID"));
                    String flavor = request.getParameter("flavor");
                    double price = Double.parseDouble(request.getParameter("price"));
                    double costPrice = Double.parseDouble(request.getParameter("costPrice"));
                    int stock = Integer.parseInt(request.getParameter("stock"));
                    Timestamp getDate = Timestamp.valueOf(request.getParameter("getDate") + " 00:00:00");
                    boolean status = request.getParameter("status") != null;

                    Variant v = new Variant();
                    v.setProductID(productID);
                    v.setFlavor(flavor);
                    v.setPrice(price);
                    v.setCostPrice(costPrice);
                    v.setStock(stock);
                    v.setGetDate(getDate);
                    v.setStatus(status);

                    Part imagePart = safeGetPart(request, "variantImage");
                    int variantID = dao.insertVariantReturnId(v);
                    if (variantID > 0 && imagePart != null && imagePart.getSize() > 0) {
                        String imageUrl = saveVariantImage(imagePart, variantID);
                        dao.insertVariantImage(productID, variantID, imageUrl, true);
                    }

                    response.sendRedirect(ctx + "/admin-control?action=productVariants&productID=" + productID);
                    break;
                }

                case "updateVariant": {
                    int variantID = Integer.parseInt(request.getParameter("variantID"));
                    int productID = Integer.parseInt(request.getParameter("productID"));
                    String flavor = request.getParameter("flavor");
                    double price = Double.parseDouble(request.getParameter("price"));
                    double costPrice = Double.parseDouble(request.getParameter("costPrice"));
                    int stock = Integer.parseInt(request.getParameter("stock"));
                    Timestamp getDate = Timestamp.valueOf(request.getParameter("getDate") + " 00:00:00");
                    boolean status = request.getParameter("status") != null;

                    Variant v = new Variant();
                    v.setVariantID(variantID);
                    v.setProductID(productID);
                    v.setFlavor(flavor);
                    v.setPrice(price);
                    v.setCostPrice(costPrice);
                    v.setStock(stock);
                    v.setGetDate(getDate);
                    v.setStatus(status);

                    dao.updateVariant(v);

                    Part imagePart = safeGetPart(request, "variantImage");
                    if (imagePart != null && imagePart.getSize() > 0) {
                        String imageUrl = saveVariantImage(imagePart, variantID);
                        dao.upsertVariantImage(productID, variantID, imageUrl, true);
                    }

                    response.sendRedirect(ctx + "/admin-control?action=productVariants&productID=" + productID);
                    break;
                }

                case "addCategory": {
                    String categoryName = request.getParameter("categoryName");
                    if (categoryName == null || categoryName.trim().isEmpty()) {
                        request.setAttribute("error", "Tên danh mục không được để trống.");
                        request.getRequestDispatcher("/admin/error.jsp").forward(request, response);
                        return;
                    }

                    dao.insertCategory(categoryName.trim());
                    setMsg(request, "Thêm danh mục thành công!");
                    response.sendRedirect(ctx + "/admin-control?action=listCategory");
                    break;
                }

                case "updateCategory": {
                    int id = Integer.parseInt(request.getParameter("categoryID"));
                    String categoryName = request.getParameter("categoryName");
                    if (categoryName == null || categoryName.trim().isEmpty()) {
                        request.setAttribute("error", "Tên danh mục không được để trống.");
                        request.getRequestDispatcher("/admin/error.jsp").forward(request, response);
                        return;
                    }

                    dao.updateCategory(id, categoryName.trim());
                    setMsg(request, "Cập nhật danh mục thành công!");
                    response.sendRedirect(ctx + "/admin-control?action=listCategory");
                    break;
                }

                case "updateRole": {
                    int uid = Integer.parseInt(request.getParameter("userID"));
                    int rid = Integer.parseInt(request.getParameter("roleID"));
                    dao.updateRole(uid, rid);
                    setMsg(request, "Cập nhật quyền thành công!");
                    response.sendRedirect(ctx + "/admin-control?action=listUser");
                    break;
                }

                case "banUser": {
                    int uid = Integer.parseInt(request.getParameter("userID"));
                    dao.banUser(uid);
                    setMsg(request, "Đã cấm tài khoản!");
                    response.sendRedirect(ctx + "/admin-control?action=listUser");
                    break;
                }

                case "unbanUser": {
                    int uid = Integer.parseInt(request.getParameter("userID"));
                    dao.unbanUser(uid);
                    setMsg(request, "Đã mở khóa tài khoản!");
                    response.sendRedirect(ctx + "/admin-control?action=listUser");
                    break;
                }

                case "replyReview": {
                    int rid = Integer.parseInt(request.getParameter("reviewID"));
                    String reply = request.getParameter("reply");
                    if (reply == null || reply.isBlank()) {
                        setMsg(request, "Nội dung phản hồi không được để trống!");
                    } else {
                        dao.replyReview(rid, reply);
                        setMsg(request, "Đã gửi phản hồi!");
                    }
                    response.sendRedirect(ctx + "/admin-control?action=listReview");
                    break;
                }

                case "clearReply": {
                    dao.clearReply(Integer.parseInt(request.getParameter("reviewID")));
                    setMsg(request, "Đã xóa phản hồi!");
                    response.sendRedirect(ctx + "/admin-control?action=listReview");
                    break;
                }

                case "deleteReview": {
                    dao.deleteReview(Integer.parseInt(request.getParameter("reviewID")));
                    setMsg(request, "Đã xóa bình luận!");
                    response.sendRedirect(ctx + "/admin-control?action=listReview");
                    break;
                }

                default:
                    response.sendRedirect(ctx + "/admin-control?action=viewStats");
                    break;
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi hệ thống: " + e.getMessage());
            request.getRequestDispatcher("/admin/error.jsp").forward(request, response);
        }
    }

    private int parsePage(HttpServletRequest req) {
        try {
            return Math.max(1, Integer.parseInt(req.getParameter("page")));
        } catch (Exception e) {
            return 1;
        }
    }

    private void setMsg(HttpServletRequest req, String msg) {
        HttpSession session = req.getSession();
        session.setAttribute("msg", msg);
    }

    private Part safeGetPart(HttpServletRequest request, String partName) {
        try {
            return request.getPart(partName);
        } catch (Exception e) {
            return null;
        }
    }

    private String saveVariantImage(Part imagePart, int variantID) throws Exception {
        String submittedFileName = Paths.get(imagePart.getSubmittedFileName()).getFileName().toString();
        String ext = "";
        int dotIndex = submittedFileName.lastIndexOf(".");
        if (dotIndex >= 0) {
            ext = submittedFileName.substring(dotIndex);
        }

        String fileName = "variant_" + variantID + ext;
        String uploadPath = "D:/uploads/variants";
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        imagePart.write(uploadPath + File.separator + fileName);
        return "uploads/variants/" + fileName;
    }

    private String saveProductImage(Part imagePart, int productID) throws Exception {
        String submittedFileName = Paths.get(imagePart.getSubmittedFileName()).getFileName().toString();
        String ext = "";
        int dotIndex = submittedFileName.lastIndexOf(".");
        if (dotIndex >= 0) {
            ext = submittedFileName.substring(dotIndex);
        }

        String fileName = "product_" + productID + ext;
        String uploadPath = "D:/uploads/products";
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        imagePart.write(uploadPath + File.separator + fileName);
        return "uploads/products/" + fileName;
    }
}