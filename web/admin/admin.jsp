<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Panel</title>
    <meta charset="UTF-8">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/css/admin-style.css">
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">
        <a class="navbar-brand fw-bold" href="${ctx}/admin/admin.jsp">🍪 Admin Panel - Bánh Kẹo</a>
    </div>
</nav>

<div class="container mt-5">
    <h2 class="text-center fw-bold text-primary mb-5">⚙️ System Management</h2>

    <div class="row g-4">

        <div class="col-md-3">
            <div class="card shadow text-center">
                <div class="card-body">
                    <h4 class="dashboard-title">📊 Dashboard</h4>
                    <p class="text-muted small">Thống kê doanh thu & lợi nhuận</p>
                    <a href="${ctx}/admin-control?action=viewStats" class="btn btn-dashboard w-100">Vào Dashboard</a>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card shadow text-center">
                <div class="card-body">
                    <h4 class="products-title">📦 Products</h4>
                    <p class="text-muted small">Quản lý sản phẩm & giá vốn</p>
                    <a href="${ctx}/admin-product" class="btn btn-products w-100">Vào Products</a>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card shadow text-center">
                <div class="card-body">
                    <h4 class="categories-title">📑 Categories</h4>
                    <p class="text-muted small">Quản lý danh mục</p>
                    <a href="${ctx}/category" class="btn btn-categories w-100">Vào Categories</a>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card shadow text-center">
                <div class="card-body">
                    <h4 class="inventory-title">🗄 Inventory</h4>
                    <p class="text-muted small">Quản lý tồn kho</p>
                    <a href="${ctx}/inventory" class="btn btn-inventory w-100">Vào Inventory</a>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card shadow text-center">
                <div class="card-body">
                    <h4 class="orders-title">📋 Orders</h4>
                    <p class="text-muted small">Quản lý đơn hàng & bom hàng</p>
                    <a href="${ctx}/order" class="btn btn-orders w-100">Vào Orders</a>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card shadow text-center">
                <div class="card-body">
                    <h4 class="shipment-title">🚚 Shipment</h4>
                    <p class="text-muted small">Quản lý vận chuyển đơn hàng</p>
                    <a href="${ctx}/shipment" class="btn btn-shipment w-100">Vào Shipment</a>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card shadow text-center">
                <div class="card-body">
                    <h4 class="users-title">👤 Users</h4>
                    <p class="text-muted small">Phân quyền & cấm tài khoản</p>
                    <a href="${ctx}/admin-control?action=listUser" class="btn btn-users w-100">Vào Users</a>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card shadow text-center">
                <div class="card-body">
                    <h4 class="vouchers-title">🎟 Vouchers</h4>
                    <p class="text-muted small">Quản lý mã giảm giá</p>
                    <a href="${ctx}/admin-control?action=listVoucher" class="btn btn-vouchers w-100">Vào Vouchers</a>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card shadow text-center">
                <div class="card-body">
                    <h4 class="reviews-title">⭐ Reviews</h4>
                    <p class="text-muted small">Trả lời đánh giá khách hàng</p>
                    <a href="${ctx}/admin-control?action=listReview" class="btn btn-reviews w-100">Vào Reviews</a>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card shadow text-center border border-2 border-info">
                <div class="card-body">
                    <h4 class="staff-title">👷 Staff Panel</h4>
                    <p class="text-muted small">Trang dành cho nhân viên</p>
                    <a href="${ctx}/staff" class="btn btn-staff w-100">Vào Staff Panel</a>
                </div>
            </div>
        </div>

    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
