package controller;

import dal.AddressDAO;
import dal.CartDAO;
import dal.OrderDAO;
import dal.ShipmentDAO;
import dal.UserDAO;
import dal.VoucherDAO;
import model.CartItemView;
import model.Shipment;
import model.User;
import model.UserAddress;
import model.Voucher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.UUID;

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

    public static double SHIPPING_FEE = 30000;
    public static String DEFAULT_CARRIER = "Giao Hàng Tiết Kiệm";

    private static final String BANK_CODE = "MB";
    private static final String BANK_ACC = "0967629020";
    private static final String BANK_NAME = "DANG ICH DUNG";

    private final CartDAO cartDAO = new CartDAO();
    private final OrderDAO orderDAO = new OrderDAO();
    private final VoucherDAO voucherDAO = new VoucherDAO();
    private final AddressDAO addressDAO = new AddressDAO();
    private final UserDAO userDAO = new UserDAO();
    private final ShipmentDAO shipmentDAO = new ShipmentDAO();

    private void dbg(String msg) {
        System.out.println("[CHECKOUT] " + msg);
    }

    private boolean isLockedUser(User user) {
        return user != null && user.isLocked();
    }

    private void redirectLockedUser(HttpServletRequest req, HttpServletResponse resp, String msg)
            throws IOException {
        HttpSession session = req.getSession();
        session.setAttribute("error", msg);
        resp.sendRedirect(req.getContextPath() + "/cart");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            dbg("user=null -> redirect /login");
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // User bị khóa không được vào luồng checkout
        if (isLockedUser(user)) {
            dbg("GET blocked: locked user");
            redirectLockedUser(req, resp, "Tài khoản của bạn đang bị khóa nên không thể mua hàng.");
            return;
        }

        try {
            String checkoutToken = UUID.randomUUID().toString();
            session.setAttribute("checkoutToken", checkoutToken);
            req.setAttribute("checkoutToken", checkoutToken);

            loadCheckoutData(req, user, 0, session);
            req.getRequestDispatcher("checkout.jsp").forward(req, resp);

        } catch (Exception e) {
            dbg("GET crashed: " + e.getClass().getName() + " - " + e.getMessage());
            throw new ServletException("Checkout doGet crashed. See server console stacktrace.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            dbg("user=null -> redirect /login");
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            String action = trimToEmpty(req.getParameter("action"));
            String voucherCode = trimToEmpty(req.getParameter("voucherCode"));
            String paymentMethod = normalizePaymentMethod(req.getParameter("paymentMethod"));
            String addressIdRaw = trimToEmpty(req.getParameter("addressId"));

            // Chặn toàn bộ action liên quan mua hàng / voucher
            if (isLockedUser(user)) {
                dbg("POST blocked: locked user, action=" + action);

                if ("showVoucher".equals(action) || "applyVoucher".equals(action)) {
                    redirectLockedUser(req, resp, "Tài khoản của bạn đang bị khóa nên không thể sử dụng voucher.");
                    return;
                }

                if ("placeOrder".equals(action)) {
                    redirectLockedUser(req, resp, "Tài khoản của bạn đang bị khóa nên không thể mua hàng.");
                    return;
                }

                redirectLockedUser(req, resp, "Tài khoản của bạn đang bị khóa nên không thể mua hàng.");
                return;
            }

            Integer buyNowProductId = (Integer) session.getAttribute("buyNowProductId");
            Integer buyNowVariantId = (Integer) session.getAttribute("buyNowVariantId");
            Integer buyNowQty = (Integer) session.getAttribute("buyNowQty");
            boolean buyNowMode = (buyNowProductId != null && buyNowQty != null);

            int cartId = cartDAO.getOrCreateCartId(user.getUserID());
            List<CartItemView> selected;

            if (buyNowMode) {
                try {
                    dbg("BUY NOW MODE: buildBuyNowItem");
                    CartItemView buyNowItem = cartDAO.buildBuyNowItem(
                            buyNowProductId,
                            buyNowVariantId == null ? 0 : buyNowVariantId,
                            buyNowQty
                    );

                    if (buyNowItem == null) {
                        dbg("BUY NOW MODE: buyNowItem = null");
                        req.setAttribute("error", "Không thể tải thông tin sản phẩm mua ngay.");
                        req.setAttribute("selectedVoucherCode", voucherCode);
                        attachCheckoutToken(req, session);
                        loadCheckoutData(req, user, 0, session);
                        req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                        return;
                    }

                    selected = java.util.List.of(buyNowItem);
                    dbg("BUY NOW MODE: selected size = 1");

                } catch (Exception ex) {
                    dbg("BUY NOW MODE ERROR: " + ex.getClass().getName() + " - " + ex.getMessage());
                    req.setAttribute("error", ex.getMessage());
                    req.setAttribute("selectedVoucherCode", voucherCode);
                    attachCheckoutToken(req, session);
                    loadCheckoutData(req, user, 0, session);
                    req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                    return;
                }
            } else {
                selected = cartDAO.getSelectedItems(cartId);

                dbg("POST action=" + action
                        + " userId=" + user.getUserID()
                        + " cartId=" + cartId
                        + " selected=" + (selected == null ? "null" : selected.size())
                        + " addressIdRaw=" + addressIdRaw
                        + " payment=" + paymentMethod
                        + " voucher=" + voucherCode);

                if (selected == null || selected.isEmpty()) {
                    dbg("POST selected empty");
                    req.setAttribute("error", "Vui lòng chọn ít nhất 1 sản phẩm để thanh toán.");
                    req.setAttribute("selectedVoucherCode", voucherCode);
                    attachCheckoutToken(req, session);
                    loadCheckoutData(req, user, 0, session);
                    req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                    return;
                }
            }

            if (selected == null || selected.isEmpty()) {
                dbg("selected empty final check");
                req.setAttribute("error", "Giỏ hàng đang trống hoặc chưa chọn sản phẩm để thanh toán.");
                req.setAttribute("selectedVoucherCode", voucherCode);
                attachCheckoutToken(req, session);
                loadCheckoutData(req, user, 0, session);
                req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                return;
            }

            double subtotal = selected.stream()
                    .mapToDouble(CartItemView::getLineTotal)
                    .sum();

            dbg("subtotal = " + subtotal);

            if ("showVoucher".equals(action)) {
                dbg("ACTION showVoucher");
                req.setAttribute("selectedVoucherCode", voucherCode);
                attachCheckoutToken(req, session);
                loadCheckoutData(req, user, 0, session);
                req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                return;
            }

            if ("applyVoucher".equals(action)) {
                dbg("ACTION applyVoucher");

                double discount = 0;
                Voucher v = voucherDAO.getValidVoucherForUser(user.getUserID(), voucherCode, subtotal);
                req.setAttribute("selectedVoucherCode", voucherCode);

                if (v != null) {
                    discount = v.getDiscountAmount();
                    dbg("applyVoucher success, discount = " + discount);
                } else {
                    dbg("applyVoucher invalid");
                    req.setAttribute("error", "Voucher không hợp lệ");
                }

                attachCheckoutToken(req, session);
                loadCheckoutData(req, user, discount, session);
                req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                return;
            }

            if ("placeOrder".equals(action)) {
                dbg("ACTION placeOrder");

                String reqToken = req.getParameter("checkoutToken");
                String sessionToken = (String) session.getAttribute("checkoutToken");

                if (sessionToken == null || reqToken == null || !sessionToken.equals(reqToken)) {
                    dbg("TOKEN invalid");
                    req.setAttribute("error", "Yêu cầu không hợp lệ hoặc đã được xử lý trước đó.");
                    req.setAttribute("selectedVoucherCode", voucherCode);
                    attachCheckoutToken(req, session);
                    loadCheckoutData(req, user, 0, session);
                    req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                    return;
                }

                if (userDAO.isUserBanned(user.getUserID())) {
                    dbg("USER banned");
                    String msg = "Tài khoản của bạn đã bị hạn chế đặt hàng";
                    User freshUser = userDAO.getById(user.getUserID());

                    if (freshUser != null
                            && freshUser.getBanReason() != null
                            && !freshUser.getBanReason().trim().isEmpty()) {
                        msg += ". Lý do: " + freshUser.getBanReason();
                    }

                    req.setAttribute("error", msg + ".");
                    req.setAttribute("selectedVoucherCode", voucherCode);
                    attachCheckoutToken(req, session);
                    loadCheckoutData(req, user, 0, session);
                    req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                    return;
                }

                UserAddress addr = resolveAddress(addressIdRaw, user.getUserID());
                if (addr == null) {
                    dbg("ADDRESS null");
                    req.setAttribute("error", "Bạn chưa có địa chỉ. Vui lòng thêm địa chỉ trước khi đặt hàng.");
                    req.setAttribute("selectedVoucherCode", voucherCode);
                    attachCheckoutToken(req, session);
                    loadCheckoutData(req, user, 0, session);
                    req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                    return;
                }

                double discount = 0;
                Integer voucherId = null;

                if (!voucherCode.isBlank()) {
                    dbg("CHECK voucher before placeOrder");
                    Voucher v = voucherDAO.getValidVoucherForUser(user.getUserID(), voucherCode, subtotal);

                    if (v != null) {
                        discount = v.getDiscountAmount();
                        voucherId = v.getVoucherID();
                        dbg("voucher valid, voucherId=" + voucherId + ", discount=" + discount);
                    } else {
                        dbg("voucher invalid before placeOrder");
                        req.setAttribute("error", "Voucher không hợp lệ");
                        req.setAttribute("selectedVoucherCode", voucherCode);
                        attachCheckoutToken(req, session);
                        loadCheckoutData(req, user, 0, session);
                        req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                        return;
                    }
                }

                double total = subtotal + SHIPPING_FEE - discount;
                if (total < 0) total = 0;

                dbg("total = " + total);

                try {
                    dbg("START createOrderFull");
                    int orderId = orderDAO.createOrderFull(
                            user.getUserID(),
                            selected,
                            subtotal,
                            SHIPPING_FEE,
                            total,
                            voucherId,
                            "Pending",
                            paymentMethod,
                            safe(addr.getFullName()),
                            safe(addr.getPhone()),
                            safe(addr.getAddressLine())
                    );
                    dbg("DONE createOrderFull, orderId=" + orderId);

                    String orderCode = "BK" + orderId;

                    dbg("SKIP create shipment here because Shipment is already created in createOrderFull()");

                    if ("BANK_TRANSFER".equalsIgnoreCase(paymentMethod)) {
                        dbg("SET BANK_TRANSFER SESSION");
                        String qrUrl =
                                "https://img.vietqr.io/image/" + BANK_CODE + "-" + BANK_ACC + "-compact2.png"
                                        + "?amount=" + (long) total
                                        + "&addInfo=" + URLEncoder.encode(orderCode, StandardCharsets.UTF_8)
                                        + "&accountName=" + URLEncoder.encode(BANK_NAME, StandardCharsets.UTF_8);

                        session.setAttribute("PAY_METHOD", "BANK_TRANSFER");
                        session.setAttribute("QR_URL", qrUrl);
                        session.setAttribute("ORDER_CODE", orderCode);
                        session.setAttribute("TOTAL_AMOUNT", (long) total);
                    } else {
                        dbg("SET COD SESSION");
                        session.setAttribute("PAY_METHOD", "COD");
                        session.removeAttribute("QR_URL");
                        session.removeAttribute("ORDER_CODE");
                        session.removeAttribute("TOTAL_AMOUNT");
                    }

                    if (voucherId != null) {
                        try {
                            dbg("START consumeVoucher");
                            voucherDAO.consumeVoucher(user.getUserID(), voucherId);
                            dbg("DONE consumeVoucher");
                        } catch (Exception ve) {
                            dbg("consumeVoucher failed (order still OK): " + ve.getMessage());
                        }
                    }

                    if (buyNowMode) {
                        dbg("CLEAR buyNow session");
                        session.removeAttribute("buyNowProductId");
                        session.removeAttribute("buyNowVariantId");
                        session.removeAttribute("buyNowQty");
                    } else {
                        dbg("START removeSelectedItems");
                        cartDAO.removeSelectedItems(cartId);
                        dbg("DONE removeSelectedItems");
                    }

                    session.removeAttribute("checkoutToken");

                    dbg("REDIRECT order-success");
                    resp.sendRedirect(req.getContextPath() + "/order-success?orderId=" + orderId);
                    return;

                } catch (RuntimeException ex) {
                    dbg("RUNTIME ERROR placeOrder: " + ex.getMessage());
                    req.setAttribute("error", ex.getMessage());
                    req.setAttribute("selectedVoucherCode", voucherCode);
                    attachCheckoutToken(req, session);
                    loadCheckoutData(req, user, 0, session);
                    req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                    return;
                }
            }

            dbg("UNKNOWN action -> redirect /checkout");
            resp.sendRedirect(req.getContextPath() + "/checkout");

        } catch (Exception e) {
            dbg("POST crashed: " + e.getClass().getName() + " - " + e.getMessage());
            throw new ServletException("Checkout doPost crashed. See server console stacktrace.", e);
        }
    }

    private void createDefaultShipment(int orderId, UserAddress addr) {
        Shipment s = new Shipment();
        s.setOrderID(orderId);
        s.setTrackingNo("TRK" + String.format("%05d", orderId));
        s.setCarrierName(DEFAULT_CARRIER);
        s.setReceiverName(safe(addr.getFullName()));
        s.setReceiverPhone(safe(addr.getPhone()));
        s.setAddressText(safe(addr.getAddressLine()));
        s.setStatus("Preparing");
        shipmentDAO.insert(s);
    }

    private void attachCheckoutToken(HttpServletRequest req, HttpSession session) {
        String token = UUID.randomUUID().toString();
        session.setAttribute("checkoutToken", token);
        req.setAttribute("checkoutToken", token);
    }

    private String normalizePaymentMethod(String s) {
        if (s == null || s.isBlank()) return "COD";
        return s.trim().toUpperCase();
    }

    private String trimToEmpty(String s) {
        return s == null ? "" : s.trim();
    }

    private String safe(String s) {
        return (s == null) ? "" : s.trim();
    }

    private UserAddress resolveAddress(String addressIdRaw, int userId) throws Exception {
        UserAddress addr = null;

        if (addressIdRaw != null && !addressIdRaw.isBlank()) {
            try {
                int addressId = Integer.parseInt(addressIdRaw);
                addr = addressDAO.getById(addressId, userId);
            } catch (NumberFormatException ignored) {
                addr = null;
            }
        }

        if (addr == null) {
            List<UserAddress> addresses = addressDAO.listByUser(userId);
            if (addresses != null && !addresses.isEmpty()) {
                for (UserAddress a : addresses) {
                    if (a.isDefaultAddr()) {
                        addr = a;
                        break;
                    }
                }
                if (addr == null) {
                    addr = addresses.get(0);
                }
            }
        }

        return addr;
    }

    private void loadCheckoutData(HttpServletRequest req, User user, double discount, HttpSession session) throws Exception {
        Integer buyNowProductId = (Integer) session.getAttribute("buyNowProductId");
        Integer buyNowVariantId = (Integer) session.getAttribute("buyNowVariantId");
        Integer buyNowQty = (Integer) session.getAttribute("buyNowQty");
        boolean buyNowMode = (buyNowProductId != null && buyNowQty != null);

        List<CartItemView> selected;
        double subtotal = 0;

        if (buyNowMode) {
            try {
                CartItemView buyNowItem = cartDAO.buildBuyNowItem(
                        buyNowProductId,
                        buyNowVariantId == null ? 0 : buyNowVariantId,
                        buyNowQty
                );

                if (buyNowItem == null) {
                    selected = java.util.List.of();
                } else {
                    selected = java.util.List.of(buyNowItem);
                    subtotal = buyNowItem.getLineTotal();
                }
            } catch (Exception e) {
                selected = java.util.List.of();
                req.setAttribute("error", e.getMessage());
            }

            req.setAttribute("buyNowMode", true);

        } else {
            int cartId = cartDAO.getOrCreateCartId(user.getUserID());
            selected = cartDAO.getSelectedItems(cartId);

            if (selected == null) {
                selected = java.util.List.of();
            }

            subtotal = selected.stream()
                    .mapToDouble(CartItemView::getLineTotal)
                    .sum();
        }

        double total = subtotal + SHIPPING_FEE - discount;
        if (total < 0) total = 0;

        req.setAttribute("items", selected);
        req.setAttribute("subtotal", subtotal);
        req.setAttribute("shippingFee", SHIPPING_FEE);
        req.setAttribute("discount", discount);
        req.setAttribute("total", total);

        String token = (String) session.getAttribute("checkoutToken");
        if (token != null) {
            req.setAttribute("checkoutToken", token);
        }

        List<UserAddress> addresses = addressDAO.listByUser(user.getUserID());
        dbg("loadCheckoutData addresses=" + (addresses == null ? "null" : addresses.size()));
        req.setAttribute("addresses", addresses);

        // User bị khóa thì không load voucher nữa
        List<Voucher> vouchers = user.isLocked()
                ? java.util.List.of()
                : voucherDAO.getVouchersByUser(user.getUserID());

        dbg("loadCheckoutData vouchers=" + (vouchers == null ? "null" : vouchers.size()));
        req.setAttribute("voucherList", vouchers);
    }
}