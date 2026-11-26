<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"/>
    <title>Chỉnh sửa danh mục – Admin</title>
    <%@ include file="_nav.jsp" %>
   <link rel="stylesheet" href="${pageContext.request.contextPath}/css/category-edit.css">
</head>
<body>
<div class="main-wrap">
    <div class="topbar">
        <h1>✏️ Chỉnh sửa danh mục</h1>
    </div>

    <div class="content">
        <c:choose>
            <c:when test="${not empty category}">
                <div class="form-card">
                    <form action="${pageContext.request.contextPath}/admin-control" method="post">
                        <input type="hidden" name="action" value="updateCategory"/>
                        <input type="hidden" name="categoryID" value="${category.categoryID}"/>

                        <div class="form-group">
                            <label>ID danh mục</label>
                            <input type="text" value="${category.categoryID}" readonly/>
                        </div>

                        <div class="form-group">
                            <label>Tên danh mục</label>
                            <input type="text" name="categoryName" value="${category.categoryName}" required/>
                        </div>

                        <div class="form-actions">
                            <button type="submit" class="btn btn-save">Lưu thay đổi</button>
                            <a class="btn btn-back" href="${pageContext.request.contextPath}/admin-control?action=listCategory">Quay lại</a>
                        </div>
                    </form>
                </div>
            </c:when>

            <c:otherwise>
                <div class="not-found">Không tìm thấy danh mục cần chỉnh sửa.</div>
                <a class="btn btn-back" href="${pageContext.request.contextPath}/admin-control?action=listCategory">Quay lại</a>
            </c:otherwise>
        </c:choose>
    </div>
</div>
</body>
</html>