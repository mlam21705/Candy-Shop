<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Sửa tồn kho – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/inventory-edit.css">
</head>
</head>
<body>
<div class="main-wrap">
  <div class="topbar"><h1>✏️ Sửa tồn kho</h1></div>
  <div class="content">
    <div class="form-card">
      <form method="post" action="${pageContext.request.contextPath}/inventory">
        <input type="hidden" name="action" value="update"/>
        <input type="hidden" name="id" value="${inventory.inventoryID}"/>
        <div class="form-group">
          <label>Sản phẩm</label>
          <select name="productID">
            <c:forEach var="p" items="${products}">
              <option value="${p.productID}" ${inventory.productID==p.productID?'selected':''}>${p.productName}</option>
            </c:forEach>
          </select>
        </div>
        <div class="form-group">
          <label>Số lượng tồn kho *</label>
          <input type="number" name="stockQty" required min="0" value="${inventory.stockQty}"/>
        </div>
        <div style="margin-top:20px;">
          <button type="submit" class="btn-submit">💾 Lưu thay đổi</button>
          <a href="${pageContext.request.contextPath}/inventory" class="btn-cancel">Hủy</a>
        </div>
      </form>
    </div>
  </div>
</div>
</body>
</html>
