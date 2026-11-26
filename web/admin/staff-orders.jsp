<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Xử lý đơn hàng – Staff</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/staff-orders.css">
</head>
<body>
<div class="main-wrap">
  <div class="topbar"><h1>📋 Xử lý đơn hàng</h1><div class="topbar-right"><span class="badge-role badge-staff">Staff</span></div></div>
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
        <tr><th>#</th><th>Khách hàng</th><th>Ngày đặt</th><th>Tổng tiền</th><th>Trạng thái</th><th>Cập nhật</th></tr>
      </thead>
      <tbody>
        <c:forEach var="o" items="${orders}">
          <tr>
            <td><strong>#${o.orderID}</strong></td>
            <td>${o.customerName}</td>
            <td>${o.orderDate}</td>
            <td><fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true"/>₫</td>
            <td><span class="badge badge-${o.status}">${o.status}</span></td>
            <td>
              <form method="post" action="${pageContext.request.contextPath}/staff" class="status-form">
                <input type="hidden" name="action" value="updateStatus"/>
                <input type="hidden" name="id" value="${o.orderID}"/>
                <select name="status">
                  <option value="Processing" ${o.status=='Processing'?'selected':''}>Processing</option>
                  <option value="Approved"   ${o.status=='Approved'  ?'selected':''}>Approved</option>
                  <option value="Shipped"    ${o.status=='Shipped'   ?'selected':''}>Shipped</option>
                  <option value="Delivered"  ${o.status=='Delivered' ?'selected':''}>Delivered</option>
                  <option value="Completed"  ${o.status=='Completed' ?'selected':''}>Completed</option>
                </select>
                <button type="submit">Cập nhật</button>
              </form>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty orders}">
          <tr><td colspan="6" style="text-align:center;padding:32px;color:#999;">Chưa có đơn hàng nào.</td></tr>
        </c:if>
      </tbody>
    </table>

    <div class="pagination">
      <c:forEach begin="1" end="${totalPages}" var="i">
        <a class="page-btn ${i==page?'active':''}" href="${pageContext.request.contextPath}/staff?action=orders&page=${i}">${i}</a>
      </c:forEach>
    </div>

  </div>
</div>
</body>
</html>
