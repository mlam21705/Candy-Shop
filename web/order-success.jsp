<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Đặt hàng thành công - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/order-success.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;}
:root{--sp:#ee4d2d;--sp-dark:#c73e22;--bg:#f5f5f5;--border:#e8e8e8;--text:#222;--muted:#757575;--green:#26aa99;}
body{font-family:'Roboto',sans-serif;background:var(--bg);}
nav{background:var(--sp);padding:10px 0;}
.nav-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;gap:16px;}
.logo{color:#fff;font-size:24px;font-weight:700;text-decoration:none;}
.nav-step{font-size:13px;color:rgba(255,255,255,.7);}
.nav-step .done{color:#fff;}
.wrap{max-width:800px;margin:24px auto;padding:0 16px;display:flex;flex-direction:column;gap:12px;}
.success-banner{background:#fff;border:1px solid var(--border);border-radius:4px;padding:32px;text-align:center;}
.success-icon{font-size:64px;margin-bottom:12px;}
.success-title{font-size:22px;font-weight:700;color:var(--green);margin-bottom:6px;}
.success-sub{font-size:14px;color:var(--muted);margin-bottom:16px;}
.order-code{display:inline-block;background:#f5f5f5;border-radius:2px;padding:10px 24px;font-size:15px;font-weight:700;margin-bottom:8px;}
.order-meta{font-size:13px;color:var(--muted);}
.card{background:#fff;border:1px solid var(--border);border-radius:4px;overflow:hidden;}
.card-head{padding:12px 18px;background:#fafafa;border-bottom:1px solid var(--border);font-size:14px;font-weight:700;color:var(--text);}
.card-body{padding:16px 18px;}
.info-row{display:flex;gap:8px;margin-bottom:8px;font-size:14px;}
.info-label{color:var(--muted);min-width:120px;}
.info-val{font-weight:500;}
table{width:100%;border-collapse:collapse;}
th,td{padding:11px 10px;border-bottom:1px solid #f5f5f5;font-size:14px;text-align:left;}
th{font-size:12px;color:var(--muted);font-weight:700;background:#fafafa;}
tr:last-child td{border-bottom:none;}
.prod-cell{display:flex;align-items:center;gap:10px;}
.prod-cell img{width:50px;height:50px;object-fit:cover;border-radius:4px;border:1px solid #f0f0f0;}
.text-right{text-align:right;}
.text-sp{color:var(--sp);font-weight:700;}
.sum-wrap{display:flex;justify-content:flex-end;padding:14px 18px;border-top:1px solid var(--border);}
.sum-box{width:260px;}
.sum-row{display:flex;justify-content:space-between;font-size:14px;padding:5px 0;color:var(--muted);}
.sum-total{display:flex;justify-content:space-between;font-size:20px;font-weight:700;color:var(--sp);padding:10px 0;border-top:1px dashed var(--border);margin-top:4px;}
.actions{display:flex;gap:10px;justify-content:center;}
.btn{padding:12px 30px;border-radius:2px;font-size:14px;font-weight:500;cursor:pointer;border:none;text-decoration:none;display:inline-block;font-family:'Roboto',sans-serif;}
.btn-outline{background:#fff;border:1.5px solid var(--border);color:var(--text);}
.btn-outline:hover{border-color:#aaa;}
.btn-primary{background:var(--sp);color:#fff;}
.btn-primary:hover{background:var(--sp-dark);}

/* ====== QR CARD ====== */
.qr-grid{display:flex;gap:16px;align-items:flex-start;flex-wrap:wrap;}
.qr-img{width:240px;height:auto;border:1px solid var(--border);border-radius:4px;background:#fff;padding:10px;}
.qr-note{flex:1;min-width:260px;}
.pill{display:inline-block;background:#fff7f5;border:1px solid #ffd6cf;color:var(--sp);font-weight:700;border-radius:999px;padding:6px 10px;font-size:12px;margin-bottom:10px;}
.copy-row{display:flex;gap:8px;align-items:center;margin-top:8px;flex-wrap:wrap;}
.copy-val{background:#f5f5f5;border:1px solid var(--border);border-radius:2px;padding:8px 10px;font-weight:700;}
.copy-btn{padding:8px 12px;border-radius:2px;border:1px solid var(--border);background:#fff;cursor:pointer;}
.copy-btn:hover{border-color:#aaa;}
.small-muted{font-size:12px;color:var(--muted);margin-top:8px;line-height:1.5;}
</style>
</head>
<body>
<nav>
  <div class="nav-inner">
    <a class="logo" href="${pageContext.request.contextPath}/">Bánh Kẹo</a>
    <div class="nav-step">
      <span class="done">Giỏ hàng</span> &rsaquo;
      <span class="done">Thanh toán</span> &rsaquo;
      <span class="done">✓ Đặt hàng thành công</span>
    </div>
  </div>
</nav>

<div class="wrap">
  <div class="success-banner">
    <div class="success-icon">🎉</div>
    <div class="success-title">Đặt hàng thành công!</div>
    <div class="success-sub">Cảm ơn bạn đã mua hàng tại BánhKẹo. Đơn hàng của bạn đang được xử lý.</div>
    <div class="order-code">
      Mã đơn hàng: <span style="color:var(--sp);">#${not empty order.orderCode ? order.orderCode : order.orderID}</span>
    </div>
    <div class="order-meta">
      Trạng thái: <b>${order.status}</b> &nbsp;•&nbsp;
      Thanh toán: <b>${not empty pay ? pay.method : 'COD'}</b>
      <c:if test="${not empty pay}"> (${pay.status})</c:if>
    </div>
  </div>

  <!-- ====== NEW: Card QR chuyển khoản ====== -->
  <c:if test="${not empty pay && pay.method == 'BANK_TRANSFER'}">
    <div class="card">
      <div class="card-head">🏦 Thanh toán chuyển khoản (QR)</div>
      <div class="card-body">
        <div class="pill">Vui lòng chuyển khoản đúng nội dung để hệ thống đối soát</div>

        <div class="qr-grid">
          <div>
            <img class="qr-img" src="${qrUrl}" alt="QR chuyển khoản"
                 onerror="this.style.display='none'"/>
          </div>

          <div class="qr-note">
            <div class="info-row">
              <span class="info-label">Số tiền:</span>
              <span class="info-val text-sp">
                <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true"/>₫
              </span>
            </div>

            <div class="info-row">
              <span class="info-label">Nội dung CK:</span>
              <span class="info-val">${orderCodeText}</span>
            </div>

            <div class="copy-row">
              <span class="copy-val" id="ckContent">${orderCodeText}</span>
              <button class="copy-btn" type="button" onclick="copyText('ckContent')">Copy nội dung</button>
            </div>

            <div class="small-muted">
              - Sau khi chuyển khoản, trạng thái thanh toán sẽ chuyển sang <b>Paid</b> khi shop/ hệ thống đối soát.<br/>
              - Nếu bạn chuyển khoản xong mà lâu chưa cập nhật, hãy liên hệ shop và cung cấp <b>mã đơn</b>.
            </div>
          </div>
        </div>
      </div>
    </div>
  </c:if>
  <!-- ====== /NEW ====== -->

  <c:if test="${not empty ship}">
    <div class="card">
      <div class="card-head">📍 Địa chỉ giao hàng</div>
      <div class="card-body">
        <div class="info-row"><span class="info-label">Người nhận:</span><span class="info-val">${ship.receiverName}</span></div>
        <div class="info-row"><span class="info-label">Điện thoại:</span><span class="info-val">${ship.receiverPhone}</span></div>
        <div class="info-row"><span class="info-label">Địa chỉ:</span><span class="info-val">${ship.addressText}</span></div>
        <div class="info-row"><span class="info-label">Vận chuyển:</span><span class="info-val" style="color:var(--green);">${ship.status}</span></div>
      </div>
    </div>
  </c:if>

  <c:if test="${not empty items}">
    <div class="card">
      <div class="card-head">🛒 Sản phẩm</div>
      <table>
        <thead><tr>
          <th style="padding-left:18px;">Sản phẩm</th>
          <th class="text-right">Số lượng</th>
          <th class="text-right">Đơn giá</th>
          <th class="text-right" style="padding-right:18px;">Thành tiền</th>
        </tr></thead>
        <tbody>
        <c:forEach var="it" items="${items}">
          <tr>
            <td style="padding-left:18px;">
              <div class="prod-cell">
                <img src="${pageContext.request.contextPath}${it.image}" onerror="this.style.display='none'"/>
                <div>
                  <div style="font-weight:500;">${it.productName}</div>
                  <div style="font-size:12px;color:var(--muted);">Vị: ${it.flavor}</div>
                </div>
              </div>
            </td>
            <td class="text-right">×${it.quantity}</td>
            <td class="text-right"><fmt:formatNumber value="${it.unitPrice}" type="number" groupingUsed="true"/>₫</td>
            <td class="text-right text-sp" style="padding-right:18px;">
              <fmt:formatNumber value="${it.lineTotal}" type="number" groupingUsed="true"/>₫
            </td>
          </tr>
        </c:forEach>
        </tbody>
      </table>
      <div class="sum-wrap">
        <div class="sum-box">
          <div class="sum-row"><span>Phí vận chuyển</span><span><fmt:formatNumber value="${order.shippingFee}" type="number" groupingUsed="true"/>₫</span></div>
          <div class="sum-total"><span>Tổng thanh toán</span><span><fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true"/>₫</span></div>
        </div>
      </div>
    </div>
  </c:if>

  <div class="actions">
    <a class="btn btn-outline" href="${pageContext.request.contextPath}/products">Tiếp tục mua sắm</a>
    <a class="btn btn-primary" href="${pageContext.request.contextPath}/orders">Xem đơn hàng</a>
  </div>
</div>

<script src="${pageContext.request.contextPath}/js/order-success.js"></script>
</body>
</html>