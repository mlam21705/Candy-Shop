<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Quản lý danh mục – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/category-list.css">
</head>
<body>
<div class="main-wrap">
    <div class="topbar">
        <h1>📂 Quản lý danh mục</h1>
    </div>

    <div class="content">
        <div class="toolbar">
            <a class="btn-add" href="${pageContext.request.contextPath}/admin-control?action=addCategoryPage">
                ➕ Thêm danh mục
            </a>
        </div>

        <table>
            <thead>
                <tr>
                    <th style="width:120px;">ID</th>
                    <th>Tên danh mục</th>
                    <th style="width:220px;">Hành động</th>
                </tr>
            </thead>
            <tbody>
                <c:if test="${not empty categories}">
                    <c:forEach var="c" items="${categories}">
                        <tr>
                            <td>${c.categoryID}</td>
                            <td><strong>${c.categoryName}</strong></td>
                            <td>
                                <div class="action-wrap">
                                    <a class="btn btn-edit"
                                       href="${pageContext.request.contextPath}/admin-control?action=editCategoryPage&id=${c.categoryID}">
                                        ✏️ Chỉnh sửa
                                    </a>

                                    <a class="btn btn-del"
                                       href="${pageContext.request.contextPath}/admin-control?action=deleteCategory&id=${c.categoryID}"
                                       onclick="return confirm('Bạn có chắc muốn xóa danh mục này?')">
                                        🗑️ Xóa
                                    </a>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </c:if>

                <c:if test="${empty categories}">
                    <tr>
                        <td colspan="3" class="empty-row">Chưa có danh mục nào.</td>
                    </tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>