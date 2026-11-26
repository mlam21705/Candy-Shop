<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Quản lý Voucher – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/vouchers.css">
</head>
<body>
<div class="main-wrap">
  <div class="topbar"><h1>🎟️ Quản lý Voucher</h1></div>
  <div class="content">

    <c:if test="${not empty sessionScope.msg}">
      <div class="msg-box msg-success">${sessionScope.msg}</div>
      <c:remove var="msg" scope="session"/>
    </c:if>

    <!-- Add form -->
    <div class="add-form">
      <h3>➕ Thêm mã giảm giá mới</h3>
      <form method="post" action="${pageContext.request.contextPath}/admin-control">
        <input type="hidden" name="action" value="addVoucher"/>
        <div class="form-grid">
          <div class="form-group"><label>Mã voucher *</label><input type="text" name="code" required placeholder="VD: SALE20"/></div>
          <div class="form-group"><label>Giảm giá (₫) *</label><input type="number" name="discount" required min="0" placeholder="50000"/></div>
          <div class="form-group"><label>Đơn tối thiểu (₫)</label><input type="number" name="minValue" value="0" min="0"/></div>
          <div class="form-group"><label>Số lượng *</label><input type="number" name="quantity" required min="1" placeholder="100"/></div>
          <div class="form-group"><label>Ngày bắt đầu *</label><input type="date" name="startDate" required/></div>
          <div class="form-group"><label>Ngày kết thúc *</label><input type="date" name="endDate" required/></div>
        </div>
        <div class="form-group" style="margin-top:10px;">
          <label><input type="checkbox" name="status" checked/> Kích hoạt ngay</label>
        </div>
        <button type="submit" class="btn-submit">💾 Thêm voucher</button>
      </form>
    </div>

    <!-- Table -->
    <table>
      <thead>
        <tr><th>ID</th><th>Mã</th><th>Giảm giá</th><th>Đơn tối thiểu</th><th>Số lượng</th><th>Từ ngày</th><th>Đến ngày</th><th>Trạng thái</th></tr>
      </thead>
      <tbody>
        <c:forEach var="v" items="${voucherList}">
          <tr>
            <td>${v.voucherID}</td>
            <td><strong>${v.code}</strong></td>
            <td><fmt:formatNumber value="${v.discountAmount}" type="number" groupingUsed="true"/>₫</td>
            <td><fmt:formatNumber value="${v.minOrderValue}" type="number" groupingUsed="true"/>₫</td>
            <td>${v.quantity}</td>
            <td>${v.startDate}</td>
            <td>${v.endDate}</td>
            <td><span class="badge ${v.status?'badge-on':'badge-off'}">${v.status?'Đang hoạt động':'Đã tắt'}</span></td>
          </tr>
        </c:forEach>
        <c:if test="${empty voucherList}">
          <tr><td colspan="8" style="text-align:center;padding:32px;color:#999;">Chưa có voucher nào.</td></tr>
        </c:if>
      </tbody>
    </table>

  </div>
</div>
</body>
</html>
