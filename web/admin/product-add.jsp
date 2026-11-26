<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Thêm sản phẩm – Admin</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-add.css">
</head>
<body>

<%@ include file="_nav.jsp" %>

<div class="main-wrap">
  <div class="topbar"><h1>➕ Thêm sản phẩm mới</h1></div>

  <div class="content">
    <div class="form-card">
      <div class="notice-box">
        Sản phẩm chỉ lưu thông tin chung. Giá bán, giá vốn, tồn kho và ngày nhập sẽ được tạo ở phần biến thể sau.
      </div>

      <form method="post"
            action="${pageContext.request.contextPath}/admin-control"
            enctype="multipart/form-data">
        <input type="hidden" name="action" value="addProduct"/>

        <div class="form-group">
          <label>Tên sản phẩm *</label>
          <input type="text" name="productName" required placeholder="Nhập tên sản phẩm..."/>
        </div>

        <div class="form-group">
          <label>Mô tả</label>
          <textarea name="description" placeholder="Nhập mô tả sản phẩm..."></textarea>
        </div>

        <div class="form-group">
          <label>Ảnh sản phẩm</label>
          <input type="file" name="productImage" accept="image/*" onchange="previewProductImage(this)"/>
          <div class="preview-box">
            <img id="productPreview" class="preview-img" src="" alt="preview">
            <span class="preview-note">Bạn có thể thêm ảnh ngay khi tạo sản phẩm.</span>
          </div>
        </div>

        <div class="form-group">
          <label>Danh mục *</label>
          <select name="categoryID" required>
            <option value="">-- Chọn danh mục --</option>
            <c:forEach var="c" items="${categories}">
              <option value="${c.categoryID}">${c.categoryName}</option>
            </c:forEach>
          </select>
        </div>

        <div class="form-group">
          <label>Trạng thái</label>
          <select name="status">
            <option value="true" selected>Đang hoạt động</option>
            <option value="false">Ngừng bán</option>
          </select>
        </div>

        <div style="margin-top:20px;">
          <button type="submit" class="btn-submit">💾 Thêm sản phẩm</button>
          <a href="${pageContext.request.contextPath}/admin-control?action=listProduct" class="btn-cancel">Hủy</a>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="${pageContext.request.contextPath}/js/product-add.js"></script>

</body>
</html>