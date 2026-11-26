<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Thanh toán - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/checkout.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:"Segoe UI",Tahoma,Arial,sans-serif}
:root{--orange:#ee4d2d;--bg:#f5f5f5;--border:#e8e8e8;--text:#212121;}
body{background:var(--bg);color:var(--text);}
nav{background:#fff;border-bottom:1px solid var(--border);padding:0 24px;height:56px;display:flex;align-items:center;justify-content:space-between;}
.logo{font-size:20px;font-weight:900;color:var(--orange);text-decoration:none;}
.nav-step{font-size:14px;color:#888;}
.nav-step span{color:var(--orange);font-weight:700;}
.wrap{max-width:1200px;margin:16px auto;padding:0 16px;display:flex;gap:16px;align-items:flex-start;}
.left{flex:1;display:flex;flex-direction:column;gap:12px;}
.right{width:380px;display:flex;flex-direction:column;gap:12px;}
.card{background:#fff;border-radius:4px;padding:16px 20px;border:1px solid var(--border);}
.card-title{font-size:16px;font-weight:700;color:var(--orange);margin-bottom:14px;display:flex;align-items:center;gap:8px;}
.addr-select{width:100%;padding:10px 12px;border:1px solid var(--border);border-radius:4px;font-size:14px;outline:none;background:#fff;}
.addr-select:focus{border-color:var(--orange);}
.addr-new{font-size:13px;color:var(--orange);text-decoration:none;margin-top:8px;display:inline-block;}
.no-addr{color:#d9534f;font-size:14px;font-weight:600;}
.prod-row{display:flex;align-items:center;gap:12px;padding:10px 0;border-bottom:1px solid #f5f5f5;}
.prod-row:last-child{border-bottom:none;}
.prod-thumb{
  width:56px;
  height:56px;
  border-radius:4px;
  border:1px solid #f0f0f0;
  overflow:hidden;
  flex-shrink:0;
  background:#fff;
  display:flex;
  align-items:center;
  justify-content:center;
}
.prod-img{
  width:100%;
  height:100%;
  object-fit:cover;
  display:block;
}
.prod-name{flex:1;font-size:14px;font-weight:600;}
.prod-flavor{font-size:12px;color:#888;margin-top:2px;}
.prod-price{font-size:13px;color:#888;margin-top:2px;}
.prod-total{font-size:14px;font-weight:700;color:var(--orange);text-align:right;min-width:90px;}
.voucher-row{display:flex;gap:8px;flex-wrap:wrap;}
.voucher-row input{flex:1;min-width:220px;padding:9px 12px;border:1px solid var(--border);border-radius:4px;font-size:14px;outline:none;}
.voucher-row input:focus{border-color:var(--orange);}
.btn-voucher{background:#fff;border:1px solid var(--orange);color:var(--orange);padding:9px 16px;border-radius:4px;cursor:pointer;font-weight:700;font-size:13px;white-space:nowrap;}
.btn-voucher:hover{background:#fff5f3;}
.voucher-list{margin-top:10px;display:flex;flex-direction:column;gap:8px;}
.voucher-item{border:1px dashed var(--orange);border-radius:4px;padding:12px 14px;cursor:pointer;display:flex;justify-content:space-between;align-items:center;gap:10px;}
.voucher-item:hover{background:#fff5f3;}
.v-code{font-weight:800;color:var(--orange);font-size:16px;}
.v-desc{font-size:12px;color:#888;margin-top:2px;}
.pay-opts{display:flex;gap:12px;margin-top:8px;flex-wrap:wrap;}
.pay-opt{flex:1;min-width:240px;border:2px solid var(--border);border-radius:4px;padding:10px;cursor:pointer;text-align:center;font-size:14px;font-weight:600;transition:.15s;user-select:none;}
.pay-opt input{display:none;}
.pay-opt.active{border-color:var(--orange);background:#fff5f3;color:var(--orange);}
.pay-opt:focus-within{border-color:var(--orange);background:#fff5f3;color:var(--orange);}
.pay-hint{margin-top:10px;font-size:12px;color:#888;line-height:1.5;}
.pay-hint b{color:var(--orange);}
.sum-row{display:flex;justify-content:space-between;font-size:14px;margin-bottom:10px;}
.sum-row.muted{color:#888;}
.sum-divider{border:none;border-top:1px dashed var(--border);margin:12px 0;}
.sum-total{display:flex;justify-content:space-between;font-size:22px;font-weight:900;color:var(--orange);}
.btn-order{width:100%;background:var(--orange);color:#fff;border:none;padding:14px;border-radius:4px;font-size:16px;font-weight:800;cursor:pointer;margin-top:14px;transition:.15s;}
.btn-order:hover{background:#d93d1f;}
.btn-order:disabled{background:#ccc;cursor:not-allowed;}
.msg-err{background:#fff1f1;border:1px solid #ffcccc;color:#b40000;padding:10px 14px;border-radius:4px;font-weight:700;margin-bottom:8px;}
.msg-ok{background:#f0fff4;border:1px solid #b7f5c8;color:#0f7a2a;padding:10px 14px;border-radius:4px;font-weight:700;margin-bottom:8px;}
.empty-box{font-size:14px;color:#666;line-height:1.6;}
.note-box{margin-top:10px;font-size:12px;color:#777;line-height:1.6;}
@media(max-width:768px){.wrap{flex-direction:column;}.right{width:100%;}}
</style>
</head>
<body>
<nav>
  <a class="logo" href="${pageContext.request.contextPath}/">BánhKẹo</a>
  <div class="nav-step">Giỏ hàng &rsaquo; <span>Thanh toán</span> &rsaquo; Đặt hàng thành công</div>
</nav>

<form id="checkoutForm" action="${pageContext.request.contextPath}/checkout" method="post">
  <input type="hidden" name="checkoutToken" value="${checkoutToken}"/>
  <input type="hidden" name="action" id="actionField" value=""/>

  <div class="wrap">
    <div class="left">
      <c:if test="${not empty error}">
        <div class="msg-err">${error}</div>
      </c:if>

      <c:if test="${not empty message}">
        <div class="msg-ok">${message}</div>
      </c:if>

      <div class="card">
        <div class="card-title">&#128205; Địa chỉ nhận hàng</div>
        <c:choose>
          <c:when test="${empty addresses}">
            <div class="no-addr">Bạn chưa có địa chỉ. Vui lòng thêm địa chỉ trước khi đặt hàng.</div>
            <a class="addr-new" href="${pageContext.request.contextPath}/address-form?mode=add">+ Thêm địa chỉ mới</a>
          </c:when>
          <c:otherwise>
            <select class="addr-select" name="addressId" required>
              <c:forEach var="a" items="${addresses}">
                <option value="${a.addressID}" ${a.defaultAddr ? 'selected' : ''}>
                  ${a.fullName} — ${a.phone} | ${a.addressLine} ${a.defaultAddr ? '[Mặc định]' : ''}
                </option>
              </c:forEach>
            </select>
            <a class="addr-new" href="${pageContext.request.contextPath}/address-form?mode=add">+ Thêm địa chỉ mới</a>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="card">
        <div class="card-title">&#128722; Sản phẩm</div>
        <c:choose>
          <c:when test="${empty items}">
            <div class="empty-box">
              Không có sản phẩm nào để thanh toán.
            </div>
          </c:when>
          <c:otherwise>
            <c:forEach var="it" items="${items}">
              <c:set var="imgPath" value="${empty it.image ? '/images/no-image.png' : it.image}" />
              <c:if test="${not empty it.image and not it.image.startsWith('/')}">
                <c:set var="imgPath" value="/${it.image}" />
              </c:if>

              <div class="prod-row">
                <div class="prod-thumb">
                  <img class="prod-img"
                       src="${pageContext.request.contextPath}${imgPath}"
                       alt="${it.productName}"
                       onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';"/>
                </div>

                <div style="flex:1">
                  <div class="prod-name">${it.productName}</div>

                  <div class="prod-flavor">
                    <c:choose>
                      <c:when test="${not empty it.flavor}">
                        Vị: ${it.flavor}
                      </c:when>
                      <c:otherwise>
                        Phân loại: ${it.sizeName}
                      </c:otherwise>
                    </c:choose>
                  </div>

                  <div class="prod-price">
                    <fmt:formatNumber value="${it.unitPrice}" type="number" groupingUsed="true"/> đ x ${it.quantity}
                  </div>
                </div>

                <div class="prod-total">
                  <fmt:formatNumber value="${it.lineTotal}" type="number" groupingUsed="true"/> đ
                </div>
              </div>
            </c:forEach>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="card">
        <div class="card-title">&#128179; Phương thức thanh toán</div>
        <div class="pay-opts">
          <label class="pay-opt" tabindex="0">
            <input type="radio" name="paymentMethod" value="COD"
                   ${empty param.paymentMethod || param.paymentMethod == 'COD' ? 'checked' : ''}/>
            &#128230; Thanh toán khi nhận hàng (COD)
          </label>

          <label class="pay-opt" tabindex="0">
            <input type="radio" name="paymentMethod" value="BANK_TRANSFER"
                   ${param.paymentMethod == 'BANK_TRANSFER' ? 'checked' : ''}/>
            &#127981; Chuyển khoản ngân hàng
          </label>
        </div>

        <div class="pay-hint" id="payHint">
          Nếu chọn <b>Chuyển khoản</b>, sau khi đặt hàng hệ thống sẽ hiển thị QR với <b>số tiền</b> và <b>nội dung</b> tự động.
        </div>
      </div>

      <div class="card">
        <div class="card-title">&#127381; Voucher</div>
        <div class="voucher-row">
          <input type="text" id="voucherInput" name="voucherCode"
                 value="${selectedVoucherCode}" placeholder="Nhập mã voucher"/>
          <button class="btn-voucher" type="button" onclick="submitCheckoutAction('showVoucher')">Xem</button>
          <button class="btn-voucher" type="button" onclick="submitCheckoutAction('applyVoucher')">Áp dụng</button>
        </div>

        <c:if test="${not empty voucherList}">
          <div class="voucher-list">
            <c:forEach var="v" items="${voucherList}">
              <div class="voucher-item" onclick="selectVoucher('${v.code}')">
                <div>
                  <div class="v-code">${v.code}</div>
                  <div class="v-desc">
                    Đơn tối thiểu
                    <fmt:formatNumber value="${v.minOrderValue}" type="number" groupingUsed="true"/> đ
                  </div>
                </div>
                <div style="font-weight:800;color:var(--orange);">
                  Giảm
                  <fmt:formatNumber value="${v.discountAmount}" type="number" groupingUsed="true"/> đ
                </div>
              </div>
            </c:forEach>
          </div>
        </c:if>
      </div>
    </div>

    <div class="right">
      <div class="card">
        <div class="card-title">&#129534; Tổng đơn hàng</div>

        <div class="sum-row muted">
          <span>Tạm tính</span>
          <span><fmt:formatNumber value="${subtotal}" type="number" groupingUsed="true"/> đ</span>
        </div>

        <div class="sum-row muted">
          <span>Phí vận chuyển</span>
          <span><fmt:formatNumber value="${shippingFee}" type="number" groupingUsed="true"/> đ</span>
        </div>

        <c:if test="${discount > 0}">
          <div class="sum-row" style="color:#28a745;font-weight:700;">
            <span>Giảm giá (Voucher)</span>
            <span>-<fmt:formatNumber value="${discount}" type="number" groupingUsed="true"/> đ</span>
          </div>
        </c:if>

        <hr class="sum-divider"/>

        <div class="sum-total">
          <span>Tổng cộng</span>
          <span><fmt:formatNumber value="${total}" type="number" groupingUsed="true"/> đ</span>
        </div>

        <button id="placeOrderBtn" class="btn-order" type="button"
                onclick="submitCheckoutAction('placeOrder')"
                ${empty addresses || empty items ? 'disabled' : ''}>
          ĐẶT HÀNG
        </button>

        <div class="note-box" style="text-align:center;">
          Nhấn "Đặt hàng" là bạn đồng ý với các điều khoản của BánhKẹo.
        </div>
      </div>
    </div>
  </div>
</form>

<script src="${pageContext.request.contextPath}/js/checkout.js"></script>
</body>
</html>