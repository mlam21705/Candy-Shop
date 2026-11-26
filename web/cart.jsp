<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Giỏ hàng - BánhKẹo</title>

<link rel="stylesheet" href="${pageContext.request.contextPath}/css/cart.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;}
:root{--sp:#ee4d2d;--sp-dark:#c73e22;--bg:#f5f5f5;--border:#e8e8e8;--text:#222;--muted:#757575;}
body{font-family:'Roboto',sans-serif;background:var(--bg);}
nav{background:var(--sp);padding:12px 0;}
.nav-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;gap:24px;}
.logo{color:#fff;font-size:26px;font-weight:700;text-decoration:none;}
.nav-step{font-size:14px;color:rgba(255,255,255,.7);}
.nav-step .active{color:#fff;font-weight:700;}
.breadcrumb{max-width:1200px;margin:12px auto;padding:0 16px;font-size:13px;color:var(--muted);}
.breadcrumb a{color:var(--sp);text-decoration:none;}
.wrap{max-width:1200px;margin:0 auto;padding:0 16px 80px;}
/* HEADER ROW */
.cart-header{background:#fff;border-radius:4px;display:flex;align-items:center;padding:14px 18px;margin-bottom:8px;font-size:13px;color:var(--muted);border:1px solid var(--border);}
.col-chk{width:52px;}
.col-prod{flex:1;}
.col-price{width:120px;text-align:center;}
.col-qty{width:150px;text-align:center;}
.col-total{width:120px;text-align:right;}
.col-del{width:60px;text-align:center;}
/* SHOP GROUP */
.shop-header{background:#fff;border:1px solid var(--border);border-radius:4px 4px 0 0;padding:12px 18px;display:flex;align-items:center;gap:8px;font-size:14px;font-weight:600;margin-top:8px;border-bottom:1px solid var(--border);}
/* ITEM */
.cart-item{background:#fff;display:flex;align-items:center;padding:14px 18px;border:1px solid var(--border);border-top:none;gap:0;}
.cart-item:last-child{border-radius:0 0 4px 4px;}
.item-img{width:80px;height:80px;object-fit:cover;border-radius:4px;border:1px solid #f0f0f0;flex-shrink:0;}
.item-info{flex:1;padding-left:14px;}
.item-name{font-size:14px;color:var(--text);margin-bottom:5px;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;}
.item-name a{color:inherit;text-decoration:none;}
.item-name a:hover{color:var(--sp);}
.item-flavor{font-size:12px;color:var(--muted);}
.item-price{width:120px;text-align:center;font-size:14px;color:var(--sp);font-weight:500;}
.qty-box{width:150px;display:flex;align-items:center;justify-content:center;}
.qty-ctrl{display:flex;align-items:center;border:1px solid var(--border);border-radius:2px;overflow:hidden;}
.qty-btn{width:30px;height:30px;border:none;background:#fff;font-size:16px;cursor:pointer;color:var(--text);transition:.1s;}
.qty-btn:hover{border-color:var(--sp);color:var(--sp);}
.qty-inp{width:48px;height:30px;border:none;border-left:1px solid var(--border);border-right:1px solid var(--border);text-align:center;font-size:14px;outline:none;font-family:'Roboto',sans-serif;}
.item-total{width:120px;text-align:right;font-size:15px;font-weight:700;color:var(--sp);}
.btn-del{width:60px;text-align:center;background:none;border:none;cursor:pointer;color:var(--muted);font-size:13px;padding:6px;}
.btn-del:hover{color:var(--sp);}
input[type=checkbox]{accent-color:var(--sp);width:16px;height:16px;cursor:pointer;}
/* EMPTY */
.empty{background:#fff;border-radius:4px;padding:60px;text-align:center;border:1px solid var(--border);}
/* BOTTOM BAR */
.bottom-bar{
  position:fixed;bottom:0;left:0;right:0;
  background:#fff;border-top:1px solid var(--border);
  padding:12px 0;z-index:100;box-shadow:0 -2px 8px rgba(0,0,0,.06);
}
.bottom-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;justify-content:space-between;}
.chk-all{display:flex;align-items:center;gap:10px;font-size:14px;}
.bottom-actions{display:flex;align-items:center;gap:24px;}
.total-info{text-align:right;}
.total-label{font-size:13px;color:var(--muted);}
.total-val{font-size:22px;font-weight:700;color:var(--sp);}
.saving{font-size:12px;color:#26aa99;margin-top:2px;}
.btn-checkout{
  background:var(--sp);color:#fff;border:none;
  padding:13px 40px;border-radius:2px;font-size:15px;font-weight:500;
  cursor:pointer;font-family:'Roboto',sans-serif;transition:.15s;
  white-space:nowrap;
}
.btn-checkout:hover{background:var(--sp-dark);}
.btn-checkout:disabled{background:#ccc;cursor:not-allowed;}
/* VOUCHER BAR */
.voucher-bar{background:#fff;border:1px solid var(--border);border-radius:4px;padding:12px 18px;margin-bottom:8px;display:flex;align-items:center;justify-content:space-between;font-size:14px;}
.voucher-bar a{color:var(--sp);text-decoration:none;font-size:13px;}
</style>
</head>
<body>
<nav>
  <div class="nav-inner">
    <a class="logo" href="${pageContext.request.contextPath}/">Bánh Kẹo</a>
    <div class="nav-step">
      <a href="${pageContext.request.contextPath}/cart" style="color:#fff;text-decoration:none;">Giỏ hàng</a>
      <span style="margin:0 12px;color:rgba(255,255,255,.5);">&rsaquo;</span>
      <span>Thanh toán</span>
      <span style="margin:0 12px;color:rgba(255,255,255,.5);">&rsaquo;</span>
      <span>Đặt hàng thành công</span>
    </div>
  </div>
</nav>

<div class="breadcrumb">
  <a href="${pageContext.request.contextPath}/">Trang chủ</a> &rsaquo; Giỏ hàng
</div>

<div class="wrap">
  <c:choose>
  <c:when test="${empty cartItems}">
    <div class="empty">
      <div style="font-size:64px;margin-bottom:16px;">🛒</div>
      <h3 style="font-size:16px;margin-bottom:8px;color:var(--text);">Giỏ hàng của bạn đang trống</h3>
      <p style="font-size:14px;color:var(--muted);margin-bottom:20px;">Hãy mua sắm thêm để có nhiều ưu đãi hơn!</p>
      <a href="${pageContext.request.contextPath}/products"
         style="display:inline-block;background:var(--sp);color:#fff;padding:12px 32px;border-radius:2px;text-decoration:none;font-weight:500;">
        Mua ngay
      </a>
    </div>
  </c:when>
  <c:otherwise>

  <!-- HEADER ROW -->
  <div class="cart-header">
    <div class="col-chk"><input type="checkbox" id="selectAllTop"/></div>
    <div class="col-prod">Sản phẩm</div>
    <div class="col-price">Đơn giá</div>
    <div class="col-qty">Số lượng</div>
    <div class="col-total">Số tiền</div>
    <div class="col-del">Thao tác</div>
  </div>

  <form action="${pageContext.request.contextPath}/cart" method="post" id="cartForm">
    <div class="shop-header">
      <input type="checkbox" class="shopCheck" onclick="toggleShop(this)"/>
      🍬 <span>Tiệm Bánh Kẹo</span>
    </div>

    <c:forEach var="it" items="${cartItems}">
    <div class="cart-item">
      <div class="col-chk">
        <input type="checkbox" class="itemCheck"
               name="selectedItems" value="${it.productID}_${it.variantID}"
               ${it.selected ? 'checked' : ''}/>
      </div>
      <div class="col-prod" style="display:flex;align-items:center;">
        <img class="item-img"
             src="${pageContext.request.contextPath}${it.image}"
             onerror="this.src='data:image/svg+xml,<svg xmlns=\'http://www.w3.org/2000/svg\' width=\'80\' height=\'80\'><text y=\'50\' x=\'40\' text-anchor=\'middle\' font-size=\'40\'>🍬</text></svg>'"/>
        <div class="item-info">
          <div class="item-name">
            <a href="${pageContext.request.contextPath}/product?id=${it.productID}">${it.productName}</a>
          </div>
          <div class="item-flavor">Vị: ${it.flavor}</div>
        </div>
      </div>
      <div class="item-price">
        <fmt:formatNumber value="${it.unitPrice}" type="number" groupingUsed="true"/>₫
      </div>
      <div class="qty-box">
        <div class="qty-ctrl">
          <button type="button" class="qty-btn minus">−</button>
          <input type="number" class="qty-inp"
                 name="qty_${it.productID}_${it.variantID}"
                 value="${it.quantity}" min="1"/>
          <button type="button" class="qty-btn plus">+</button>
        </div>
      </div>
      <div class="item-total">
        <fmt:formatNumber value="${it.lineTotal}" type="number" groupingUsed="true"/>₫
      </div>
      <div class="col-del">
        <button type="submit" class="btn-del"
                name="remove" value="${it.productID}_${it.variantID}"
                onclick="return confirm('Xóa sản phẩm này?')">Xóa</button>
      </div>
    </div>
    </c:forEach>

    <!-- VOUCHER BAR -->
    <div class="voucher-bar">
      <span>🎫 BánhKẹo Voucher</span>
      <a href="${pageContext.request.contextPath}/checkout">Chọn hoặc nhập mã &rsaquo;</a>
    </div>

    <!-- BOTTOM BAR -->
    <div class="bottom-bar">
      <div class="bottom-inner">
        <div class="chk-all">
          <input type="checkbox" id="selectAll"/>
          <label for="selectAll" style="cursor:pointer;">Chọn tất cả (<span id="totalItems">${cartItems.size()}</span>)</label>
          <button type="button" style="background:none;border:none;color:var(--muted);font-size:13px;cursor:pointer;"
                  onclick="deleteSelected()">Xóa</button>
        </div>
        <div class="bottom-actions">
          <div class="total-info">
            <div class="total-label">Tổng thanh toán (<span id="selectedCount">0</span> sản phẩm):</div>
            <div class="total-val"><span id="totalDisplay">0</span>₫</div>
            <div class="saving" id="savingText"></div>
          </div>
          <button class="btn-checkout" type="button" id="checkoutBtn" disabled onclick="doCheckout()">
            Mua hàng
          </button>
        </div>
      </div>
    </div>

  </form>

  </c:otherwise>
  </c:choose>
</div>

<script>
    window.itemData = {};
    <c:forEach var="it" items="${cartItems}">
        window.itemData['${it.productID}_${it.variantID}'] = {
            price: Number('${it.unitPrice}'),
            qty: Number('${it.quantity}')
        };
    </c:forEach>
</script>
<script src="${pageContext.request.contextPath}/js/cart.js"></script>
</body>
</html>
