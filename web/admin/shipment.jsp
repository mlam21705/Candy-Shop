<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="controller.CheckoutServlet" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Quản lý vận chuyển – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/shipments.css">
</head>
<body>
<div class="main-wrap">
    <div class="topbar">
        <h1>🚚 Quản lý vận chuyển</h1>
    </div>

    <div class="content">

        <c:if test="${not empty sessionScope.msg}">
            <div class="msg-box msg-success">${sessionScope.msg}</div>
            <c:remove var="msg" scope="session"/>
        </c:if>

        <c:if test="${not empty error}">
            <div class="msg-box msg-error">${error}</div>
        </c:if>

        <div class="config-card">
            <div class="config-title">Cấu hình mặc định cho đơn hàng mới</div>
            <form class="config-form" method="post" action="${pageContext.request.contextPath}/admin-control">
                <input type="hidden" name="action" value="updateShippingConfig"/>

                <div class="form-group">
                    <label for="carrierName">Đơn vị vận chuyển mặc định</label>
                    <input type="text" id="carrierName" name="carrierName"
                           value="<%= CheckoutServlet.DEFAULT_CARRIER %>" required />
                </div>

                <div class="form-group">
                    <label for="shippingFee">Phí ship mặc định</label>
                    <input type="number" id="shippingFee" name="shippingFee"
                           value="<%= (long) CheckoutServlet.SHIPPING_FEE %>" min="0" step="1000" required />
                </div>

                <button type="submit" class="btn btn-save">Cập nhật</button>
            </form>
        </div>

        <table>
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Đơn hàng</th>
                    <th>Mã tracking</th>
                    <th>Hãng vận chuyển</th>
                    <th>Người nhận</th>
                    <th>Trạng thái</th>
                    <th>Hành động</th>
                </tr>
            </thead>
            <tbody>
                <c:choose>
                    <c:when test="${not empty shipments}">
                        <c:forEach var="s" items="${shipments}">
                            <tr>
                                <td>${s.shipmentID}</td>
                                <td>
                                    <strong>
                                        <c:choose>
                                            <c:when test="${not empty s.orderCode}">
                                                #${s.orderCode}
                                            </c:when>
                                            <c:otherwise>
                                                #${s.orderID}
                                            </c:otherwise>
                                        </c:choose>
                                    </strong>
                                </td>
                                <td>${empty s.trackingNo ? '-' : s.trackingNo}</td>
                                <td>${empty s.carrierName ? '-' : s.carrierName}</td>
                                <td>
                                    ${s.receiverName}<br/>
                                    <small style="color:#999">${s.receiverPhone}</small>
                                </td>
                                <td>
                                    <span class="badge badge-${s.status}">${s.status}</span>
                                </td>
                                <td>
                                    <a class="btn btn-edit"
                                       href="${pageContext.request.contextPath}/shipment?action=edit&id=${s.shipmentID}">
                                        ✏️ Sửa
                                    </a>
                                </td>
                            </tr>
                        </c:forEach>
                    </c:when>
                    <c:otherwise>
                        <tr>
                            <td colspan="7" style="text-align:center;padding:32px;color:#999;">
                                Chưa có dữ liệu vận chuyển.
                            </td>
                        </tr>
                    </c:otherwise>
                </c:choose>
            </tbody>
        </table>

        <c:if test="${totalPages > 1}">
            <div class="pagination">
                <c:forEach begin="1" end="${totalPages}" var="i">
                    <a class="page-btn ${i == page ? 'active' : ''}"
                       href="${pageContext.request.contextPath}/admin-control?action=listShipment&page=${i}">
                        ${i}
                    </a>
                </c:forEach>
            </div>
        </c:if>
    </div>
</div>
</body>
</html>