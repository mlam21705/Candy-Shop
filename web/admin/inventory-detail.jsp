<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"/>
    <title>Chi tiết kho theo vị</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/inventory-detail.css">
</head>
<body>

    <%@ include file="_nav.jsp" %>

    <div class="main-wrap">
        <div class="content">

            <div class="page-header">
                <div class="title">🍬 Chi tiết kho: ${productName}</div>
                <a class="btn" href="${pageContext.request.contextPath}/inventory?action=list">← Quay lại kho</a>
            </div>

            <c:if test="${not empty param.msg}">
                <div class="msg ${param.type == 'success' ? 'msg-success' : 'msg-error'}">
                    ${param.msg}
                </div>
            </c:if>

            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Variant ID</th>
                            <th>Vị</th>
                            <th>Giá</th>
                            <th>Tồn kho</th>
                            <th>Trạng thái</th>
                            <th>Cập nhật kho</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty variantList}">
                                <c:forEach var="v" items="${variantList}">
                                    <tr>
                                        <td>${v.variantID}</td>
                                        <td>${v.flavor}</td>
                                        <td><fmt:formatNumber value="${v.price}" type="number" maxFractionDigits="0"/> đ</td>
                                        <td>${v.stock}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${v.status == 1}">
                                                    <span class="badge ok">Đang bán</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge stop">Ngừng bán</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <form class="stock-form" method="post" action="${pageContext.request.contextPath}/inventory">
                                                <input type="hidden" name="action" value="updateStock"/>
                                                <input type="hidden" name="productID" value="${productID}"/>
                                                <input type="hidden" name="variantID" value="${v.variantID}"/>
                                                <input class="stock-input" type="number" name="newStock" min="0" value="${v.stock}" required/>
                                                <button class="btn-save" type="submit">Lưu</button>
                                            </form>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="6" class="empty">Sản phẩm này chưa có vị nào.</td>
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