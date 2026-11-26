<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Quản lý vị sản phẩm</title>


<%@ include file="_nav.jsp" %>
<link rel="stylesheet"
href="${pageContext.request.contextPath}/css/product-variants.css">

</head>
<body>
<div class="main-wrap">
  <div class="topbar">
    <h1>🍦 Quản lý vị sản phẩm</h1>
  </div>

  <div class="content">
    <div class="page-head">
      <div>
        <div class="info-title">${product.productName}</div>
        <div class="info-sub">Quản lý các vị / biến thể của sản phẩm này</div>
      </div>
      <a class="btn-back" href="${pageContext.request.contextPath}/admin-control?action=listProduct">← Quay lại sản phẩm</a>
    </div>

    <div class="grid">
      <div class="card form-card">
        <c:choose>
          <c:when test="${not empty variant}">
            <h3>✏️ Chỉnh sửa vị</h3>

            <form method="post"
                  action="${pageContext.request.contextPath}/admin-control"
                  enctype="multipart/form-data">
              <input type="hidden" name="action" value="updateVariant"/>
              <input type="hidden" name="variantID" value="${variant.variantID}"/>
              <input type="hidden" name="productID" value="${product.productID}"/>

              <div class="form-group">
                <label>Tên vị *</label>
                <input type="text" name="flavor" required value="${variant.flavor}" placeholder="Ví dụ: Dâu, Socola, Matcha..."/>
              </div>

              <div class="form-group">
                <label>Giá bán *</label>
                <input type="number" step="0.01" min="0" name="price" required value="${variant.price}"/>
              </div>

              <div class="form-group">
                <label>Giá vốn *</label>
                <input type="number" step="0.01" min="0" name="costPrice" required value="${variant.costPrice}"/>
              </div>

              <div class="form-group">
                <label>Tồn kho *</label>
                <input type="number" min="0" name="stock" required value="${variant.stock}"/>
              </div>

              <div class="form-group">
                <label>Ngày nhập *</label>
                <input type="date" name="getDate"
                       value="<fmt:formatDate value='${variant.getDate}' pattern='yyyy-MM-dd'/>" required/>
              </div>

              <div class="form-group">
                <label>Ảnh vị</label>
                <input type="file" name="variantImage" accept="image/*" onchange="previewVariantImage(this, 'editPreview')"/>

                <div class="preview-box">
                  <c:choose>
                    <c:when test="${not empty variant.imageUrl}">
                      <img id="editPreview"
                           src="${pageContext.request.contextPath}/${variant.imageUrl}?v=${variant.variantID}"
                           alt="${variant.flavor}"
                           onerror="this.style.display='none'; this.nextElementSibling.style.display='inline';"/>
                      <span class="preview-note" style="display:none;">Không tải được ảnh hiện tại.</span>
                    </c:when>
                    <c:otherwise>
                      <img id="editPreview"
                           src=""
                           alt="preview"
                           style="display:none;"/>
                      <span class="preview-note">Chưa có ảnh hiện tại. Chọn file mới để cập nhật.</span>
                    </c:otherwise>
                  </c:choose>
                </div>
              </div>

              <label class="check-row">
                <input type="checkbox" name="status" ${variant.status ? 'checked' : ''}/>
                Đang hoạt động
              </label>

              <div style="margin-top:16px;">
                <button class="btn-primary" type="submit">💾 Cập nhật vị</button>
                <a class="btn-back" href="${pageContext.request.contextPath}/admin-control?action=productVariants&productID=${product.productID}">Hủy</a>
              </div>
            </form>
          </c:when>

          <c:otherwise>
            <h3>➕ Thêm vị mới</h3>

            <form method="post"
                  action="${pageContext.request.contextPath}/admin-control"
                  enctype="multipart/form-data">
              <input type="hidden" name="action" value="addVariant"/>
              <input type="hidden" name="productID" value="${product.productID}"/>

              <div class="form-group">
                <label>Tên vị *</label>
                <input type="text" name="flavor" required placeholder="Ví dụ: Dâu, Socola, Matcha..."/>
              </div>

              <div class="form-group">
                <label>Giá bán *</label>
                <input type="number" step="0.01" min="0" name="price" required/>
              </div>

              <div class="form-group">
                <label>Giá vốn *</label>
                <input type="number" step="0.01" min="0" name="costPrice" required/>
              </div>

              <div class="form-group">
                <label>Tồn kho *</label>
                <input type="number" min="0" name="stock" required/>
              </div>

              <div class="form-group">
                <label>Ngày nhập *</label>
                <input type="date" name="getDate" required/>
              </div>

              <div class="form-group">
                <label>Ảnh vị</label>
                <input type="file" name="variantImage" accept="image/*" onchange="previewVariantImage(this, 'addPreview')"/>
                <div class="preview-box">
                  <img id="addPreview" src="" alt="preview" style="display:none;"/>
                  <span class="preview-note">Có thể thêm ảnh ngay khi tạo vị mới.</span>
                </div>
              </div>

              <label class="check-row">
                <input type="checkbox" name="status" checked/>
                Đang hoạt động
              </label>

              <div style="margin-top:16px;">
                <button class="btn-primary" type="submit">💾 Thêm vị</button>
              </div>
            </form>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="card table-card">
        <table>
          <thead>
            <tr>
              <th>ID vị</th>
              <th>Ảnh</th>
              <th>Vị</th>
              <th>Giá bán</th>
              <th>Giá vốn</th>
              <th>Tồn kho</th>
              <th>Ngày nhập</th>
              <th>Trạng thái</th>
              <th>Hành động</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="v" items="${variants}">
              <tr>
                <td>${v.variantID}</td>
                <td>
                  <c:choose>
                    <c:when test="${not empty v.imageUrl}">
                      <img class="variant-thumb"
                           src="${pageContext.request.contextPath}/${v.imageUrl}?v=${v.variantID}"
                           alt="${v.flavor}"
                           onerror="this.style.display='none'; this.nextElementSibling.style.display='inline';"/>

                      <span class="no-image" style="display:none;">Lỗi ảnh</span>
                    </c:when>
                    <c:otherwise>
                      <span class="no-image">Chưa có ảnh</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td><strong>${v.flavor}</strong></td>
                <td><fmt:formatNumber value="${v.price}" type="number" groupingUsed="true"/>₫</td>
                <td><fmt:formatNumber value="${v.costPrice}" type="number" groupingUsed="true"/>₫</td>
                <td>${v.stock}</td>
                <td><fmt:formatDate value="${v.getDate}" pattern="dd/MM/yyyy"/></td>
                <td>
                  <c:choose>
                    <c:when test="${v.status}">
                      <span class="badge-on">Hoạt động</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge-off">Tắt</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <div class="table-actions">
                    <a class="btn btn-edit"
                       href="${pageContext.request.contextPath}/admin-control?action=editVariantPage&variantID=${v.variantID}">
                      ✏️ Sửa
                    </a>
                    <a class="btn btn-del"
                       href="${pageContext.request.contextPath}/admin-control?action=deleteVariant&variantID=${v.variantID}&productID=${product.productID}"
                       onclick="return confirm('Xóa vị này?')">
                      🗑️ Xóa
                    </a>
                  </div>
                </td>
              </tr>
            </c:forEach>

            <c:if test="${empty variants}">
              <tr>
                <td colspan="9" class="empty">Sản phẩm này chưa có vị nào.</td>
              </tr>
            </c:if>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>

<script src="${pageContext.request.contextPath}/js/admin-variant.js"></script>
</body>
</html>