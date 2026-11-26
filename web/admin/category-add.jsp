<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Thêm danh mục – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/category-add.css">
</head>
<body>
<div class="main-wrap">
    <div class="topbar">
        <h1>➕ Thêm danh mục</h1>
    </div>

    <div class="content">
        <div class="form-card">
            <form action="${pageContext.request.contextPath}/admin-control" method="post">
                <input type="hidden" name="action" value="addCategory"/>

                <div class="form-group">
                    <label>Tên danh mục</label>
                    <input type="text" name="categoryName" required/>
                </div>

                <button type="submit" class="btn-submit">Thêm danh mục</button>
                <a class="btn-back" href="${pageContext.request.contextPath}/admin-control?action=listCategory">Quay lại</a>
            </form>
        </div>
    </div>
</div>
</body>
</html>