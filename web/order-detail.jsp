<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<%@taglib prefix="fn" uri="jakarta.tags.functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Chi tiết đơn hàng - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/order-detail.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;}
:root{
  --sp:#ee4d2d;
  --sp-dark:#c73e22;
  --bg:#f5f5f5;
  --border:#e8e8e8;
  --text:#222;
  --muted:#757575;
}
body{font-family:'Roboto',sans-serif;background:var(--bg);}
nav{background:var(--sp);padding:10px 0;}
.nav-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;gap:16px;}
.logo{color:#fff;font-size:24px;font-weight:700;text-decoration:none;}
.breadcrumb{max-width:1200px;margin:14px auto;padding:0 16px;font-size:13px;color:var(--muted);}
.breadcrumb a{color:var(--sp);text-decoration:none;}
.breadcrumb a:hover{text-decoration:underline;}

.wrap{max-width:1200px;margin:0 auto;padding:0 16px 32px;display:flex;flex-direction:column;gap:12px;}
.card{background:#fff;border:1px solid var(--border);border-radius:4px;overflow:hidden;}
.card-head{
  padding:14px 20px;background:#fafafa;border-bottom:1px solid var(--border);
  display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;
}
.card-head h3{font-size:15px;font-weight:700;color:var(--text);}
.card-body{padding:18px 20px;}

.status-badge{
  font-size:12px;font-weight:700;padding:5px 14px;border-radius:20px;text-transform:uppercase;
}
.status-Pending,.status-PENDING{background:#fff7e6;color:#d46b08;}
.status-Processing,.status-PROCESSING,.status-Confirmed,.status-CONFIRMED,.status-Approved,.status-APPROVED{
  background:#e6f4ff;color:#1677ff;
}
.status-Shipped,.status-SHIPPED{background:#fff7e6;color:#d46b08;}
.status-Delivered,.status-DELIVERED,.status-Completed,.status-COMPLETED{background:#f6ffed;color:#389e0d;}
.status-Cancelled,.status-CANCELLED{background:#fff1f0;color:#cf1322;}
.status-Bomb,.status-BOMB{background:#fff1f0;color:#cf1322;}

.info-item{
  padding:10px 0;border-bottom:1px solid #f5f5f5;display:flex;gap:8px;font-size:14px;
}
.info-item:last-child{border-bottom:none;}
.info-label{color:var(--muted);min-width:140px;}
.info-val{font-weight:500;word-break:break-word;}

/* TRACK */
.track-bar{
  display:flex;align-items:flex-start;justify-content:space-between;
  padding:16px 0;position:relative;gap:8px;
}
.track-bar::before{
  content:'';position:absolute;top:20px;left:10%;right:10%;height:3px;background:var(--border);
}
.track-step{
  display:flex;flex-direction:column;align-items:center;gap:6px;z-index:1;flex:1;
}
.track-dot{
  width:36px;height:36px;border-radius:50%;background:var(--border);border:3px solid #fff;
  box-shadow:0 0 0 3px var(--border);display:flex;align-items:center;justify-content:center;font-size:14px;
}
.track-dot.done{background:var(--sp);box-shadow:0 0 0 3px rgba(238,77,45,.3);color:#fff;}
.track-dot.cancelled{background:#cf1322;box-shadow:0 0 0 3px rgba(207,19,34,.2);color:#fff;}
.track-label{font-size:11px;color:var(--muted);text-align:center;line-height:1.35;}
.track-label.done{color:var(--sp);font-weight:600;}
.track-label.cancelled{color:#cf1322;font-weight:600;}

/* TABLE */
table{width:100%;border-collapse:collapse;}
th{
  padding:11px 10px;text-align:left;font-size:12px;font-weight:700;color:var(--muted);
  background:#fafafa;border-bottom:1px solid var(--border);text-transform:uppercase;
}
td{padding:14px 10px;border-bottom:1px solid #f5f5f5;font-size:14px;vertical-align:middle;}
tr:last-child td{border-bottom:none;}
.prod-cell{display:flex;align-items:center;gap:12px;}
.prod-cell img{
  width:56px;height:56px;object-fit:cover;border-radius:4px;border:1px solid #f0f0f0;flex-shrink:0;
}
.text-right{text-align:right;}
.text-sp{color:var(--sp);font-weight:700;}

/* SUMMARY */
.sum-wrap{display:flex;justify-content:flex-end;}
.sum-box{width:300px;}
.sum-row{
  display:flex;justify-content:space-between;padding:8px 0;font-size:14px;border-bottom:1px solid #f5f5f5;
}
.sum-row:last-child{border-bottom:none;}
.sum-row .label{color:var(--muted);}
.sum-total{
  display:flex;justify-content:space-between;font-size:20px;font-weight:700;color:var(--sp);padding:12px 0;
}

/* ACTIONS */
.footer-bar{
  display:flex;justify-content:space-between;align-items:center;padding:14px 20px;
  background:#fafafa;border-top:1px solid var(--border);gap:10px;flex-wrap:wrap;
}
.btn{
  padding:9px 20px;border-radius:2px;font-size:14px;font-weight:500;cursor:pointer;border:none;
  text-decoration:none;display:inline-block;font-family:'Roboto',sans-serif;
}
.btn-back{background:#fff;border:1px solid var(--border);color:var(--text);}
.btn-back:hover{border-color:#aaa;}
.btn-cancel{background:#fff;border:1px solid #d9534f;color:#d9534f;}
.btn-cancel:hover{background:#fff5f5;}
.btn-review{
  background:var(--sp);color:#fff;padding:7px 12px;border-radius:4px;font-size:13px;font-weight:500;
}
.btn-review:hover{background:var(--sp-dark);}
.review-disabled{color:var(--muted);font-size:13px;}

.state-desc{
  margin-top:6px;font-size:13px;color:var(--muted);
}

@media (max-width: 900px){
  .info-grid{display:block !important;}
  .info-grid > div{margin-bottom:12px;}
}

@media (max-width: 768px){
  .card-head{flex-direction:column;align-items:flex-start;gap:8px;}
  .track-bar{overflow-x:auto;gap:10px;}
  .track-step{min-width:90px;}
  .track-bar::before{left:50px;right:50px;}
  .sum-box{width:100%;}
  .footer-bar{flex-direction:column;align-items:stretch;}
}
</style>
</head>
<body>
<nav>
  <div class="nav-inner">
    <a class="logo" href="${pageContext.request.contextPath}/landing">Bánh Kẹo</a>
  </div>
</nav>

<div class="breadcrumb">
  <a href="${pageContext.request.contextPath}/landing">Trang chủ</a> &rsaquo;
  <a href="${pageContext.request.contextPath}/orders">Đơn hàng</a> &rsaquo;
  Chi tiết đơn hàng
</div>

<div class="wrap">
  <c:if test="${empty summary}">
    <div style="text-align:center;padding:40px;background:#fff;border-radius:4px;">
      <p style="color:var(--muted);font-size:15px;">Không tìm thấy đơn hàng.</p>
      <a href="${pageContext.request.contextPath}/orders"
         style="color:var(--sp);text-decoration:none;font-weight:500;">← Quay lại đơn hàng</a>
    </div>
  </c:if>

  <c:if test="${not empty summary}">
    <c:set var="st" value="${fn:toLowerCase(summary.status)}"/>

    <c:set var="paymentText" value="${not empty payment ? payment.status : '—'}"/>
    <c:set var="shippingText" value="${not empty shipment ? shipment.status : '—'}"/>
    <c:set var="statusText" value="${summary.status}"/>
    <c:set var="statusDesc" value="Trạng thái đơn hàng đang được cập nhật."/>

    <c:if test="${st == 'pending'}">
      <c:set var="statusText" value="Chờ xác nhận"/>
      <c:set var="statusDesc" value="Shop đã nhận được đơn hàng và đang chờ xác nhận."/>
      <c:set var="shippingText" value="Preparing"/>
    </c:if>

    <c:if test="${st == 'processing' || st == 'confirmed' || st == 'approved'}">
      <c:set var="statusText" value="Đang xử lý"/>
      <c:set var="statusDesc" value="Đơn hàng đang được chuẩn bị và đóng gói."/>
      <c:set var="shippingText" value="Confirmed"/>
    </c:if>

    <c:if test="${st == 'shipped'}">
      <c:set var="statusText" value="Đang giao"/>
      <c:set var="statusDesc" value="Đơn hàng đang trên đường giao đến bạn."/>
      <c:set var="shippingText" value="Shipping"/>
    </c:if>

    <c:if test="${st == 'delivered'}">
      <c:set var="statusText" value="Đã giao"/>
      <c:set var="statusDesc" value="Đơn hàng đã được giao thành công."/>
      <c:set var="shippingText" value="Delivered"/>
    </c:if>

    <c:if test="${st == 'completed'}">
      <c:set var="statusText" value="Hoàn tất"/>
      <c:set var="statusDesc" value="Đơn hàng đã hoàn tất. Bạn có thể đánh giá sản phẩm."/>
      <c:set var="shippingText" value="Delivered"/>
      <c:if test="${not empty payment}">
        <c:set var="paymentText" value="Paid"/>
      </c:if>
    </c:if>

    <c:if test="${st == 'cancelled'}">
      <c:set var="statusText" value="Đã hủy"/>
      <c:set var="statusDesc" value="Đơn hàng đã bị hủy."/>
      <c:set var="shippingText" value="Cancelled"/>
      <c:if test="${not empty payment}">
        <c:set var="paymentText" value="Cancelled"/>
      </c:if>
    </c:if>

    <c:if test="${st == 'bomb'}">
      <c:set var="statusText" value="Bom hàng"/>
      <c:set var="statusDesc" value="Đơn hàng được đánh dấu là bom hàng hoặc giao thất bại."/>
      <c:set var="shippingText" value="Failed"/>
    </c:if>

    <div class="card">
      <div class="card-head">
        <div>
          <h3>Mã đơn hàng: #${not empty summary.orderCode ? summary.orderCode : summary.orderID}</h3>
          <div class="state-desc">${statusDesc}</div>
        </div>

        <span class="status-badge
          ${st == 'pending' ? 'status-Pending' : ''}
          ${st == 'processing' || st == 'confirmed' || st == 'approved' ? 'status-Processing' : ''}
          ${st == 'shipped' ? 'status-Shipped' : ''}
          ${st == 'delivered' || st == 'completed' ? 'status-Delivered' : ''}
          ${st == 'cancelled' ? 'status-Cancelled' : ''}
          ${st == 'bomb' ? 'status-Bomb' : ''}">
          ${statusText}
        </span>
      </div>

      <div class="card-body">
        <div class="track-bar">
          <div class="track-step">
            <div class="track-dot ${st == 'cancelled' || st == 'bomb' ? 'cancelled' : 'done'}">📝</div>
            <div class="track-label ${st == 'cancelled' || st == 'bomb' ? 'cancelled' : 'done'}">Đặt hàng</div>
          </div>

          <div class="track-step">
            <div class="track-dot ${st != 'pending' && st != 'cancelled' && st != 'bomb' ? 'done' : ''} ${st == 'cancelled' || st == 'bomb' ? 'cancelled' : ''}">✅</div>
            <div class="track-label ${st != 'pending' && st != 'cancelled' && st != 'bomb' ? 'done' : ''} ${st == 'cancelled' || st == 'bomb' ? 'cancelled' : ''}">Xác nhận</div>
          </div>

          <div class="track-step">
            <div class="track-dot ${st == 'shipped' || st == 'delivered' || st == 'completed' ? 'done' : ''} ${st == 'bomb' ? 'cancelled' : ''}">🚚</div>
            <div class="track-label ${st == 'shipped' || st == 'delivered' || st == 'completed' ? 'done' : ''} ${st == 'bomb' ? 'cancelled' : ''}">Đang giao</div>
          </div>

          <div class="track-step">
            <div class="track-dot ${st == 'delivered' || st == 'completed' ? 'done' : ''} ${st == 'cancelled' ? 'cancelled' : ''}">🏠</div>
            <div class="track-label ${st == 'delivered' || st == 'completed' ? 'done' : ''} ${st == 'cancelled' ? 'cancelled' : ''}">Đã giao</div>
          </div>

          <div class="track-step">
            <div class="track-dot ${st == 'completed' ? 'done' : ''}">⭐</div>
            <div class="track-label ${st == 'completed' ? 'done' : ''}">Hoàn tất</div>
          </div>
        </div>
      </div>
    </div>

    <div class="info-grid" style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
      <div class="card">
        <div class="card-head"><h3>📍 Địa chỉ nhận hàng</h3></div>
        <div class="card-body">
          <c:choose>
            <c:when test="${not empty shipment}">
              <div class="info-item">
                <span class="info-label">Người nhận:</span>
                <span class="info-val">${shipment.receiverName}</span>
              </div>
              <div class="info-item">
                <span class="info-label">Điện thoại:</span>
                <span class="info-val">${shipment.receiverPhone}</span>
              </div>
              <div class="info-item">
                <span class="info-label">Địa chỉ:</span>
                <span class="info-val">${shipment.addressText}</span>
              </div>
            </c:when>
            <c:otherwise>
              <p style="color:var(--muted);font-size:14px;">Không có thông tin giao hàng.</p>
            </c:otherwise>
          </c:choose>
        </div>
      </div>

      <div class="card">
        <div class="card-head"><h3>💳 Thông tin thanh toán</h3></div>
        <div class="card-body">
          <div class="info-item">
            <span class="info-label">Ngày đặt:</span>
            <span class="info-val">
              <fmt:formatDate value="${summary.orderDate}" pattern="dd/MM/yyyy HH:mm"/>
            </span>
          </div>
          <div class="info-item">
            <span class="info-label">Phương thức:</span>
            <span class="info-val">
              <c:choose>
                <c:when test="${not empty payment && payment.method == 'BANK_TRANSFER'}">Chuyển khoản</c:when>
                <c:when test="${not empty payment && not empty payment.method}">${payment.method}</c:when>
                <c:otherwise>COD</c:otherwise>
              </c:choose>
            </span>
          </div>
          <div class="info-item">
            <span class="info-label">Trạng thái TT:</span>
            <span class="info-val">${paymentText}</span>
          </div>
          <div class="info-item">
            <span class="info-label">Vận chuyển:</span>
            <span class="info-val">${shippingText}</span>
          </div>
        </div>
      </div>
    </div>

    <div class="card">
      <div class="card-head"><h3>🛒 Sản phẩm đã đặt</h3></div>
      <table>
        <thead>
          <tr>
            <th style="padding-left:20px;width:34%">Sản phẩm</th>
            <th>Vị</th>
            <th>Đơn giá</th>
            <th>Số lượng</th>
            <th>Đánh giá</th>
            <th class="text-right" style="padding-right:20px;">Thành tiền</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="i" items="${items}">
            <tr>
              <td style="padding-left:20px;">
                <div class="prod-cell">
                  <img src="${pageContext.request.contextPath}${i.image}" onerror="this.style.display='none'"/>
                  <span>${i.productName}</span>
                </div>
              </td>
              <td style="color:var(--muted);">${i.flavor}</td>
              <td><fmt:formatNumber value="${i.unitPrice}" type="number" groupingUsed="true"/>₫</td>
              <td>×${i.quantity}</td>

              <td>
                <c:choose>
                  <c:when test="${st == 'delivered' || st == 'completed'}">
                    <a class="btn btn-review"
                       href="${pageContext.request.contextPath}/review-form.jsp?orderId=${summary.orderID}&productId=${i.productID}">
                      Đánh giá
                    </a>
                  </c:when>
                  <c:otherwise>
                    <span class="review-disabled">Chưa khả dụng</span>
                  </c:otherwise>
                </c:choose>
              </td>

              <td class="text-right text-sp" style="padding-right:20px;">
                <fmt:formatNumber value="${i.lineTotal}" type="number" groupingUsed="true"/>₫
              </td>
            </tr>
          </c:forEach>
        </tbody>
      </table>

      <div class="card-body">
        <div class="sum-wrap">
          <div class="sum-box">
            <div class="sum-row">
              <span class="label">Tạm tính</span>
              <span><fmt:formatNumber value="${summary.subTotal}" type="number" groupingUsed="true"/>₫</span>
            </div>
            <div class="sum-row">
              <span class="label">Phí vận chuyển</span>
              <span><fmt:formatNumber value="${summary.shippingFee}" type="number" groupingUsed="true"/>₫</span>
            </div>
            <div class="sum-total">
              <span>Tổng cộng</span>
              <span><fmt:formatNumber value="${summary.totalAmount}" type="number" groupingUsed="true"/>₫</span>
            </div>
          </div>
        </div>
      </div>

      <div class="footer-bar">
        <a class="btn btn-back" href="${pageContext.request.contextPath}/orders">← Quay lại đơn hàng</a>

        <c:if test="${st == 'pending'}">
          <form method="post" action="${pageContext.request.contextPath}/orders" style="display:inline">
            <input type="hidden" name="action" value="cancel"/>
            <input type="hidden" name="orderId" value="${summary.orderID}"/>
            <button class="btn btn-cancel" type="submit"
                    onclick="return confirm('Hủy đơn hàng này?')">Hủy đơn hàng</button>
          </form>
        </c:if>
      </div>
    </div>
  </c:if>
</div>
</body>
</html>