<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Quản lý đơn hàng – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/order.css">
</head>
<body>
<div class="main-wrap">
  <div class="topbar">
    <h1>📋 Quản lý đơn hàng</h1>
  </div>

  <div class="content">

    <c:if test="${not empty sessionScope.msg}">
      <div class="msg-box msg-success">${sessionScope.msg}</div>
      <c:remove var="msg" scope="session"/>
    </c:if>

    <c:if test="${not empty error}">
      <div class="msg-box msg-error">${error}</div>
    </c:if>

    <table>
      <thead>
        <tr>
          <th>#</th>
          <th>Khách hàng</th>
          <th>Ngày đặt</th>
          <th>Tổng tiền</th>
          <th>Trạng thái</th>
          <th>Cập nhật</th>
          <th>Hành động</th>
        </tr>
      </thead>
      <tbody>
        <c:choose>
          <c:when test="${not empty orderList}">
            <c:forEach var="o" items="${orderList}">
              <tr>
                <td><strong>#${o.orderID}</strong></td>
                <td>${o.customerName}</td>
                <td>
                  <fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy"/>
                </td>
                <td>
                  <fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true"/>₫
                </td>
                <td>
                  <span class="badge badge-${o.status}">${o.status}</span>
                </td>
                <td>
                  <form method="post" action="${pageContext.request.contextPath}/admin-control" class="status-form">
                    <input type="hidden" name="action" value="updateOrderStatus"/>
                    <input type="hidden" name="id" value="${o.orderID}"/>
                    <select name="status">
                      <option value="Pending" ${o.status == 'Pending' ? 'selected' : ''}>Pending</option>
                      <option value="Processing" ${o.status == 'Processing' ? 'selected' : ''}>Processing</option>
                      <option value="Shipped" ${o.status == 'Shipped' ? 'selected' : ''}>Shipped</option>
                      <option value="Delivered" ${o.status == 'Delivered' ? 'selected' : ''}>Delivered</option>
                      <option value="Completed" ${o.status == 'Completed' ? 'selected' : ''}>Completed</option>
                      <option value="Cancelled" ${o.status == 'Cancelled' ? 'selected' : ''}>Cancelled</option>
                    </select>
                    <button type="submit">Cập nhật</button>
                  </form>
                </td>
                <td>
                  <div class="action-wrap">
                    <c:choose>
                      <c:when test="${o.status == 'Bomb'}">
                        <button type="button" class="btn btn-bomb btn-disabled" disabled>
                          Đã bom
                        </button>
                      </c:when>

                      <c:when test="${o.status == 'Completed' || o.status == 'Cancelled'}">
                        <button type="button" class="btn btn-bomb btn-disabled" disabled>
                          Không hợp lệ
                        </button>
                      </c:when>

                      <c:otherwise>
                        <form method="post" action="${pageContext.request.contextPath}/admin-control">
                          <input type="hidden" name="action" value="bombOrder"/>
                          <input type="hidden" name="id" value="${o.orderID}"/>
                          <input type="hidden" name="userID" value="${o.userID}"/>
                          <button type="submit" class="btn btn-bomb"
                                  onclick="return confirm('Đánh dấu đơn này là BOM HÀNG?')">
                            💣 Bom
                          </button>
                        </form>
                      </c:otherwise>
                    </c:choose>
                  </div>
                </td>
              </tr>
            </c:forEach>
          </c:when>

          <c:otherwise>
            <tr>
              <td colspan="7" class="empty-box">Chưa có đơn hàng nào.</td>
            </tr>
          </c:otherwise>
        </c:choose>
      </tbody>
    </table>

    <c:if test="${not empty totalPages and totalPages > 1}">
      <div class="pagination">
        <c:forEach begin="1" end="${totalPages}" var="i">
          <a class="page-btn ${i == page ? 'active' : ''}"
             href="${pageContext.request.contextPath}/admin-control?action=listOrder&page=${i}">
            ${i}
          </a>
        </c:forEach>
        <span style="font-size:12px;color:#999;margin-left:8px;">
          Trang ${page}/${totalPages}
        </span>
      </div>
    </c:if>

  </div>
</div>
</body>
</html>