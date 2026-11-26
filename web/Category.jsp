<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>${category.categoryName} - Tiệm Bánh Kẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/category.css">

</head>
<body>

<nav>
  <a class="logo" href="${pageContext.request.contextPath}/">Bánh<span>Kẹo</span></a>
  <div class="nav-right">
    <a href="${pageContext.request.contextPath}/products">Sản phẩm</a>
    <a href="${pageContext.request.contextPath}/orders">Đơn hàng</a>
    <a class="cart-btn" href="${pageContext.request.contextPath}/cart">🛒 Giỏ hàng</a>
  </div>
</nav>

<div class="hero-band">
  <h1>🍬 ${not empty category ? category.categoryName : 'Danh mục'}</h1>
  <p>Khám phá tất cả sản phẩm trong danh mục này</p>
</div>

<div class="breadcrumb">
  <a href="${pageContext.request.contextPath}/">Trang chủ</a> /
  <a href="${pageContext.request.contextPath}/products">Sản phẩm</a> /
  <span>${not empty category ? category.categoryName : 'Danh mục'}</span>
</div>

<div class="wrap">
  <div class="product-grid">
    <c:choose>
      <c:when test="${empty products}">
        <div class="empty" style="grid-column:1/-1">
          <div class="empty-icon">📦</div>
          <p>Chưa có sản phẩm trong danh mục này.</p>
        </div>
      </c:when>
      <c:otherwise>
        <c:forEach var="p" items="${products}">
          <a class="product-link" href="${pageContext.request.contextPath}/product?id=${p.productID}">
            <div class="product-card">
              <div class="product-img-wrap">
                <img src="${pageContext.request.contextPath}/${p.image}" alt="${p.productName}"
                     onerror="this.src='data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 width=%22100%22 height=%22100%22%3E%3Ctext y=%2260%22 x=%2250%22 text-anchor=%22middle%22 font-size=%2250%22%3E🍬%3C/text%3E%3C/svg%3E'"/>
              </div>
              <div class="product-info">
                <div class="product-name">${p.productName}</div>
                <div class="product-price">${p.price} đ</div>
                <div class="product-add">+ Xem & Thêm giỏ</div>
              </div>
            </div>
          </a>
        </c:forEach>
      </c:otherwise>
    </c:choose>
  </div>
</div>

</body>
</html>
