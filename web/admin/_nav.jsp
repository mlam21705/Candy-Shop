<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="model.User" %>
<%
    User navUser = (User) session.getAttribute("user");
    String navName = (navUser != null && navUser.getFullName() != null) ? navUser.getFullName() : "Admin";
    int navRole = (navUser != null) ? navUser.getRoleID() : 0;
    String ctx = request.getContextPath();
    String currentURI = request.getRequestURI();
    String currentQuery = request.getQueryString();
    if (currentQuery == null) currentQuery = "";

    boolean isDashboard = currentURI.contains("/admin-control")
            && (currentQuery.isEmpty() || currentQuery.contains("action=viewStats"));

    boolean isProduct = currentQuery.contains("action=listProduct")
            || currentQuery.contains("action=addProductPage")
            || currentQuery.contains("action=editProductPage")
            || currentQuery.contains("action=deleteProduct")
            || currentURI.contains("/product.jsp");

    boolean isCategory = currentQuery.contains("action=listCategory")
            || currentQuery.contains("action=addCategoryPage")
            || currentURI.contains("category");

    boolean isInventory = currentQuery.contains("action=listInventory")
            || currentQuery.contains("action=addInventoryPage")
            || currentQuery.contains("action=inventoryDetail")
            || currentQuery.contains("action=list")
            || currentURI.contains("/inventory");

    boolean isOrder = currentQuery.contains("action=listOrder")
            || currentQuery.contains("action=orders")
            || currentURI.contains("/order")
            || currentURI.contains("staff-orders");

    boolean isShipment = currentQuery.contains("action=listShipment")
            || currentQuery.contains("action=shipments")
            || currentURI.contains("/shipment");

    boolean isUsers = currentQuery.contains("action=listUser") || currentURI.contains("users");
    boolean isVoucher = currentQuery.contains("action=listVoucher") || currentURI.contains("voucher");
    boolean isReview = currentQuery.contains("action=listReview") || currentURI.contains("review");
%>

<link rel="stylesheet" href="<%=ctx%>/css/_nav.css">

<div class="sidebar">
    <div class="sidebar-logo">
        <span>🍬</span>
        <div>
            <span>BánhKẹo</span>
            <small>Quản trị hệ thống</small>
        </div>
    </div>

    <% if (navRole == 1) { %>
        <div class="nav-section">Tổng quan</div>
        <a class="nav-link <%= isDashboard ? "active" : "" %>"
           href="<%=ctx%>/admin-control?action=viewStats">
            <span class="ico">📊</span> Dashboard
        </a>

        <div class="nav-section">Quản lý</div>
        <a class="nav-link <%= isProduct ? "active" : "" %>"
           href="<%=ctx%>/admin-control?action=listProduct">
            <span class="ico">🍫</span> Sản phẩm
        </a>
        <a class="nav-link <%= isCategory ? "active" : "" %>"
           href="<%=ctx%>/admin-control?action=listCategory">
            <span class="ico">📂</span> Danh mục
        </a>
        <a class="nav-link <%= isInventory ? "active" : "" %>"
           href="<%=ctx%>/inventory?action=list">
            <span class="ico">📦</span> Kho hàng
        </a>
        <a class="nav-link <%= isOrder ? "active" : "" %>"
           href="<%=ctx%>/admin-control?action=listOrder">
            <span class="ico">📋</span> Đơn hàng
        </a>
        <a class="nav-link <%= isShipment ? "active" : "" %>"
           href="<%=ctx%>/admin-control?action=listShipment">
            <span class="ico">🚚</span> Vận chuyển
        </a>

        <div class="nav-section">Quản trị</div>
        <a class="nav-link <%= isUsers ? "active" : "" %>"
           href="<%=ctx%>/admin-control?action=listUser">
            <span class="ico">👥</span> Người dùng
        </a>
        <a class="nav-link <%= isVoucher ? "active" : "" %>"
           href="<%=ctx%>/admin-control?action=listVoucher">
            <span class="ico">🎟️</span> Voucher
        </a>
        <a class="nav-link <%= isReview ? "active" : "" %>"
           href="<%=ctx%>/admin-control?action=listReview">
            <span class="ico">⭐</span> Đánh giá
        </a>
    <% } %>

    <% if (navRole == 3) { %>
        <div class="nav-section">Nhân viên</div>

        <a class="nav-link <%= isInventory ? "active" : "" %>"
           href="<%=ctx%>/inventory?action=list">
            <span class="ico">📦</span> Kho hàng
        </a>

        <a class="nav-link <%= isOrder ? "active" : "" %>"
           href="<%=ctx%>/staff?action=orders">
            <span class="ico">📋</span> Đơn hàng
        </a>

        <a class="nav-link <%= isShipment ? "active" : "" %>"
           href="<%=ctx%>/staff?action=shipments">
            <span class="ico">🚚</span> Vận chuyển
        </a>
    <% } %>

    <div class="sidebar-footer">
        Xin chào, <strong style="color:#fff"><%=navName%></strong><br/>
        <a href="<%=ctx%>/logout">Đăng xuất</a>
    </div>
</div>