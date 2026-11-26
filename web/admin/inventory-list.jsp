<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"/>
    <title>Quản lý kho hàng</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/inventory-list.css">
</head>
<body>

    <%@ include file="_nav.jsp" %>

    <div class="main-wrap">
        <div class="content">

            <div class="page-header">
                <div class="page-title">📦 Quản lý kho hàng</div>
            </div>

            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Sản phẩm</th>
                            <th>Tổng tồn</th>
                            <th>Kho</th>
                            <th>Cập nhật</th>
                            <th>Hành động</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty inventoryList}">
                                <c:forEach var="item" items="${inventoryList}">
                                    <tr>
                                        <td>${item.productID}</td>
                                        <td>
                                            <div class="product-cell">
                                                <img src="${pageContext.request.contextPath}/${item.image}"
                                                     alt="${item.productName}"
                                                     onerror="this.src='https://via.placeholder.com/56x56?text=No+Img'"/>
                                                <div>${item.productName}</div>
                                            </div>
                                        </td>
                                        <td>
                                            <span class="badge-stock">${item.totalStock}</span>
                                        </td>
                                        <td>${item.warehouseLocation}</td>
                                        <td>${item.updatedTime}</td>
                                        <td>
                                            <a class="btn-detail"
                                               href="${pageContext.request.contextPath}/inventory?action=detail&productID=${item.productID}">
                                                Xem vị
                                            </a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="6" class="empty">Chưa có dữ liệu kho.</td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>

        </div>
    </div>

</body>
</html>