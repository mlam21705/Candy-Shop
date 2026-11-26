<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Sửa vận chuyển – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/shipment-edit.css">
</head>
<body>
<div class="main-wrap">
  <div class="topbar"><h1>✏️ Sửa thông tin vận chuyển</h1></div>
  <div class="content">
    <div class="form-card">
      <form method="post" action="${pageContext.request.contextPath}/shipment">
        <input type="hidden" name="action" value="update"/>
        <input type="hidden" name="shipmentID" value="${shipment.shipmentID}"/>
        <input type="hidden" name="orderID" value="${shipment.orderID}"/>
        <div class="form-grid">
          <div class="form-group">
            <label>Mã tracking</label>
            <input type="text" name="trackingNo" value="${shipment.trackingNo}" placeholder="VD: GHTK123456"/>
          </div>
          <div class="form-group">
            <label>Hãng vận chuyển</label>
            <input type="text" name="carrierName" value="${shipment.carrierName}" placeholder="VD: GHTK, GHN..."/>
          </div>
          <div class="form-group">
            <label>Tên người nhận</label>
            <input type="text" name="receiverName" value="${shipment.receiverName}"/>
          </div>
          <div class="form-group">
            <label>Số điện thoại</label>
            <input type="text" name="receiverPhone" value="${shipment.receiverPhone}"/>
          </div>
        </div>
        <div class="form-group">
          <label>Địa chỉ giao hàng</label>
          <input type="text" name="addressText" value="${shipment.addressText}"/>
        </div>
        <div class="form-group">
          <label>Trạng thái</label>
          <select name="status">
            <option value="Preparing" ${shipment.status=='Preparing'?'selected':''}>Đang chuẩn bị</option>
            <option value="Shipping"  ${shipment.status=='Shipping' ?'selected':''}>Đang giao</option>
            <option value="Delivered" ${shipment.status=='Delivered'?'selected':''}>Đã giao thành công</option>
            <option value="Failed"    ${shipment.status=='Failed'   ?'selected':''}>Giao thất bại</option>
          </select>
        </div>
        <div style="margin-top:20px;">
          <button type="submit" class="btn-submit">💾 Lưu thay đổi</button>
          <a href="${pageContext.request.contextPath}/shipment" class="btn-cancel">Hủy</a>
        </div>
      </form>
    </div>
  </div>
</div>
</body>
</html>
