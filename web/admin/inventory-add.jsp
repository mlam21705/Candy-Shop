<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Thêm tồn kho – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/inventory-add.css">
</head>
<body>
<div class="main-wrap">
  <div class="topbar"><h1>➕ Thêm tồn kho</h1></div>
  <div class="content">
    <c:if test="${not empty error}"><div class="msg-box msg-error">${error}</div></c:if>
    <div class="form-card">
      <form method="post" action="${pageContext.request.contextPath}/inventory">
        <input type="hidden" name="action" value="insert"/>
        <div class="form-group">
          <label>Sản phẩm *</label>
          <select name="productID" required>
            <option value="">-- Chọn sản phẩm --</option>
            <c:forEach var="p" items="${products}">
              <option value="${p.productID}">${p.productName}</option>
            </c:forEach>
          </select>
        </div>
        <div class="form-group">
          <label>Số lượng tồn kho *</label>
          <input type="number" name="stockQty" required min="0" placeholder="100"/>
        </div>
        <div style="margin-top:20px;">
          <button type="submit" class="btn-submit">💾 Lưu</button>
          <a href="${pageContext.request.contextPath}/inventory" class="btn-cancel">Hủy</a>
        </div>
      </form>
    </div>
  </div>
</div>
</body>
</html>
