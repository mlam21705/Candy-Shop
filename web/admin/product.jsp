<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Quản lý sản phẩm – Admin</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-product.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<div class="main-wrap">
  <div class="topbar"><h1>🍫 Quản lý sản phẩm</h1></div>

  <div class="content">
    <div class="toolbar">
      <form class="search-form" method="get" action="${pageContext.request.contextPath}/admin-control">
        <input type="hidden" name="action" value="listProduct"/>
        <input type="text" name="keyword" value="${keyword}" placeholder="Tìm tên sản phẩm..."/>
        <button type="submit">🔍 Tìm</button>
        <c:if test="${not empty keyword}">
          <a href="${pageContext.request.contextPath}/admin-control?action=listProduct"
             style="padding:8px 12px;border:1px solid #ddd;border-radius:4px;font-size:13px;color:#666;text-decoration:none;">✕ Xóa</a>
        </c:if>
      </form>

      <a class="btn-add" href="${pageContext.request.contextPath}/admin-control?action=addProductPage">➕ Thêm sản phẩm</a>
    </div>

    <c:choose>
      <c:when test="${not empty products}">
        <table>
          <thead>
            <tr>
              <th>ID</th>
              <th>Ảnh</th>
              <th>Tên sản phẩm</th>
              <th>Danh mục</th>
              <th>Trạng thái</th>
              <th>Hành động</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="p" items="${products}">
              <tr>
                <td>${p.productID}</td>

                <td>
                  <c:choose>
                    <c:when test="${not empty p.image}">
                      <img class="product-thumb"
                           src="${pageContext.request.contextPath}/${p.image}"
                           alt="${p.productName}"
                           onerror="this.style.display='none'; this.nextElementSibling.style.display='inline';"/>
                      <span class="no-image" style="display:none;">Lỗi ảnh</span>
                    </c:when>
                    <c:otherwise>
                      <span class="no-image">Chưa có ảnh</span>
                    </c:otherwise>
                  </c:choose>
                </td>

                <td><strong>${p.productName}</strong></td>
                <td>${p.categoryID}</td>

                <td>
                  <c:choose>
                    <c:when test="${p.status}">
                      <span class="badge-on">Đang hoạt động</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge-off">Đã tắt</span>
                    </c:otherwise>
                  </c:choose>
                </td>

                <td>
                  <div class="action-group">
                    <a class="btn btn-variant"
                       href="${pageContext.request.contextPath}/admin-control?action=productVariants&productID=${p.productID}">
                      🍦 Quản lý vị
                    </a>

                    <a class="btn btn-edit"
                       href="${pageContext.request.contextPath}/admin-control?action=editProductPage&productID=${p.productID}">
                      ✏️ Sửa
                    </a>

                    <a class="btn btn-del"
                       href="${pageContext.request.contextPath}/admin-control?action=deleteProduct&id=${p.productID}"
                       onclick="return confirm('Ẩn sản phẩm này? Sản phẩm sẽ không bị xóa khỏi database.')">
                      🗂️ Ẩn
                    </a>
                  </div>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </c:when>

      <c:otherwise>
        <div class="empty-box">
          <div style="font-size:36px;margin-bottom:8px;">📦</div>
          <div style="font-size:16px;font-weight:600;margin-bottom:6px;">Không tìm thấy sản phẩm nào</div>
          <div class="muted">Hãy thử tìm với từ khóa khác hoặc thêm sản phẩm mới.</div>
        </div>
      </c:otherwise>
    </c:choose>

    <div class="pagination">
      <c:forEach begin="1" end="${totalPages}" var="i">
        <a class="page-btn ${i==page?'active':''}"
           href="${pageContext.request.contextPath}/admin-control?action=listProduct&page=${i}${not empty keyword ? '&keyword='.concat(keyword) : ''}">
          ${i}
        </a>
      </c:forEach>
      <span style="font-size:12px;color:#999;margin-left:8px;">Trang ${page}/${totalPages}</span>
    </div>
  </div>
</div>
</body>
</html>