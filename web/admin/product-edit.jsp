<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Sửa sản phẩm – Admin</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-edit.css">

</head>

<body>

<%@ include file="_nav.jsp" %>

<div class="main-wrap">

<div class="topbar">
<h1>✏️ Sửa sản phẩm #${product.productID}</h1>
</div>

<div class="content">

<div class="form-card">

<div class="notice-box">
Sản phẩm chỉ lưu thông tin chung. Giá bán, giá vốn, tồn kho và ngày nhập được quản lý ở biến thể.
</div>

<form method="post"
      action="${pageContext.request.contextPath}/admin-control"
      enctype="multipart/form-data">

<input type="hidden" name="action" value="updateProduct">
<input type="hidden" name="productID" value="${product.productID}">

<div class="form-group">
<label>Tên sản phẩm *</label>
<input type="text" name="productName" required value="${product.productName}">
</div>

<div class="form-group">
<label>Mô tả</label>
<textarea name="description">${product.description}</textarea>
</div>

<div class="form-group">
<label>Ảnh hiện tại</label>
<div class="preview-box">
    <c:choose>
        <c:when test="${not empty product.image}">
            <img class="preview-img"
                 id="currentPreview"
                 src="${pageContext.request.contextPath}/${product.image}?v=${product.productID}"
                 alt="product"
                 onerror="this.style.display='none'; this.nextElementSibling.style.display='inline';"/>
            <span class="no-image" style="display:none;">Lỗi ảnh</span>
        </c:when>
        <c:otherwise>
            <span class="no-image">Chưa có ảnh</span>
        </c:otherwise>
    </c:choose>
</div>
</div>

<div class="form-group">
<label>Chọn ảnh mới</label>
<input type="file" name="productImage" accept="image/*" onchange="previewProductImage(this)">
<div class="preview-box">
    <img id="newPreview" class="preview-img" src="" alt="preview" style="display:none;">
    <span class="preview-note">Nếu không chọn ảnh mới, hệ thống sẽ giữ nguyên ảnh cũ.</span>
</div>
</div>

<div class="form-group">
<label>Danh mục *</label>
<select name="categoryID" required>
<option value="">-- Chọn danh mục --</option>
<c:forEach var="c" items="${categories}">
    <option value="${c.categoryID}" ${product.categoryID == c.categoryID ? 'selected' : ''}>
        ${c.categoryName}
    </option>
</c:forEach>
</select>
</div>

<div class="form-group">
<label>Trạng thái</label>
<select name="status">
<option value="true" ${product.status ? 'selected' : ''}>Đang hoạt động</option>
<option value="false" ${!product.status ? 'selected' : ''}>Ngừng bán</option>
</select>
</div>

<div style="margin-top:20px">
<button type="submit" class="btn-submit">💾 Lưu thay đổi</button>
<a href="${pageContext.request.contextPath}/admin-control?action=listProduct" class="btn-cancel">Hủy</a>
</div>

</form>

</div>

</div>

</div>

<script src="${pageContext.request.contextPath}/js/product-edit.js"></script>
</body>
</html>