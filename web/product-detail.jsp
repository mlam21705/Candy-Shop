<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<%@taglib prefix="fn" uri="jakarta.tags.functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>${p.productName} - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-detail.css">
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
.top-bar{background:var(--sp);color:rgba(255,255,255,.8);font-size:12px;padding:5px 0;}
.top-bar .inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;justify-content:flex-end;gap:14px;}
.top-bar a{color:rgba(255,255,255,.85);text-decoration:none;}
nav{background:var(--sp);padding:10px 0 14px;}
.nav-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;gap:20px;}
.logo{color:#fff;font-size:26px;font-weight:700;text-decoration:none;min-width:130px;}
.search-wrap{flex:1;display:flex;}
.search-input{flex:1;padding:11px 16px;border:none;border-radius:2px 0 0 2px;font-size:14px;outline:none;}
.search-btn{background:var(--sp-dark);color:#fff;border:none;padding:0 22px;border-radius:0 2px 2px 0;cursor:pointer;}
.nav-icon{text-decoration:none;color:#fff;font-size:12px;}
.breadcrumb{max-width:1200px;margin:12px auto;padding:0 16px;font-size:13px;color:var(--muted);}
.breadcrumb a{color:var(--sp);text-decoration:none;}
.breadcrumb a:hover{text-decoration:underline;}
.wrap{max-width:1200px;margin:0 auto;padding:0 16px 24px;}
.product-box{
  background:#fff;border-radius:4px;padding:24px;
  display:grid;grid-template-columns:400px 1fr;gap:32px;
}
@media(max-width:768px){
  .product-box{grid-template-columns:1fr;}
}
.main-img-wrap{
  border:1px solid var(--border);
  border-radius:4px;
  height:380px;
  display:flex;
  align-items:center;
  justify-content:center;
  overflow:hidden;
  background:#f9f9f9;
}
.main-img-wrap img{
  width:100%;
  height:100%;
  object-fit:contain;
  transition:.3s;
  display:block;
}
.thumb-list{
  display:flex;
  gap:10px;
  margin-top:12px;
  flex-wrap:wrap;
}
.thumb-item{
  width:70px;
  height:70px;
  border:1px solid var(--border);
  border-radius:4px;
  overflow:hidden;
  cursor:pointer;
  background:#fff;
  transition:.15s;
  flex:0 0 auto;
}
.thumb-item:hover,
.thumb-item.active{
  border-color:var(--sp);
  box-shadow:0 0 0 1px rgba(238,77,45,.15);
}
.thumb-item img{
  width:100%;
  height:100%;
  object-fit:cover;
  display:block;
}
.product-name{
  font-size:20px;
  font-weight:500;
  color:var(--text);
  line-height:1.3;
  margin-bottom:8px;
}
.rating-row{
  display:flex;
  align-items:center;
  gap:12px;
  margin-bottom:14px;
  font-size:13px;
  color:var(--muted);
}
.rating-score{
  font-weight:700;
  color:var(--sp);
  border-bottom:1px solid var(--sp);
}
.price-box{
  background:#fafafa;
  padding:16px 20px;
  border-radius:2px;
  margin-bottom:20px;
}
.price-main{
  font-size:28px;
  font-weight:500;
  color:var(--sp);
}
.price-original{
  font-size:16px;
  color:var(--muted);
  text-decoration:line-through;
  margin-left:10px;
}
.discount-badge{
  background:var(--sp);
  color:#fff;
  font-size:11px;
  font-weight:700;
  padding:2px 6px;
  border-radius:2px;
  margin-left:8px;
}
.section-label{font-size:14px;color:var(--muted);margin-bottom:10px;}
.variants{display:flex;flex-wrap:wrap;gap:10px;margin-bottom:20px;}
.variant-btn{
  border:1px solid var(--border);
  border-radius:2px;
  padding:8px 14px;
  cursor:pointer;
  background:#fff;
  transition:.15s;
  font-size:13px;
  text-align:center;
  min-width:90px;
  font-family:'Roboto',sans-serif;
  user-select:none;
}
.variant-btn:hover{border-color:var(--sp);color:var(--sp);}
.variant-btn.selected{
  border-color:var(--sp);
  color:var(--sp);
  background:#fff5f3;
}
.variant-btn.selected::after{content:'✓';margin-left:4px;}
.variant-price{
  font-size:11px;
  font-weight:700;
  display:block;
  margin-top:2px;
}
.qty-row{display:flex;align-items:center;gap:16px;margin-bottom:22px;flex-wrap:wrap;}
.qty-label{font-size:14px;color:var(--muted);min-width:60px;}
.qty-ctrl{display:flex;align-items:center;border:1px solid var(--border);border-radius:2px;overflow:hidden;}
.qty-btn{
  width:34px;height:34px;border:none;background:#fff;font-size:18px;
  cursor:pointer;color:var(--text);font-weight:300;transition:.1s;
}
.qty-btn:hover{background:var(--bg);}
.qty-inp{
  width:54px;height:34px;border:none;border-left:1px solid var(--border);
  border-right:1px solid var(--border);text-align:center;font-size:14px;
  font-weight:600;outline:none;font-family:'Roboto',sans-serif;
}
.qty-stock{font-size:13px;color:var(--muted);}
.alert-box{
  background:#fff1f0;
  border:1px solid #ffa39e;
  color:#cf1322;
  padding:10px 14px;
  border-radius:2px;
  font-size:13px;
  margin-bottom:14px;
  display:none;
}
.action-row{display:flex;gap:12px;margin-bottom:22px;}
.btn-add-cart{
  flex:1;padding:13px;border-radius:2px;
  border:1px solid var(--sp);background:#fff5f3;color:var(--sp);
  font-size:14px;font-weight:500;cursor:pointer;font-family:'Roboto',sans-serif;
  transition:.15s;display:flex;align-items:center;justify-content:center;gap:6px;
}
.btn-add-cart:hover{background:#ffe8e2;}
.btn-buy-now{
  flex:1;padding:13px;border-radius:2px;
  border:none;background:var(--sp);color:#fff;
  font-size:14px;font-weight:500;cursor:pointer;font-family:'Roboto',sans-serif;
  transition:.15s;
}
.btn-buy-now:hover{background:var(--sp-dark);}
.policy-row{
  display:flex;
  flex-direction:column;
  gap:8px;
  font-size:13px;
  color:var(--muted);
  border-top:1px solid var(--border);
  padding-top:16px;
}
.policy-item{display:flex;align-items:center;gap:8px;}
.desc-box{background:#fff;border-radius:4px;padding:20px 24px;margin-top:14px;}
.desc-box h3{font-size:16px;font-weight:700;margin-bottom:14px;color:var(--text);}
.review-summary{
  margin-bottom:12px;
  font-size:14px;
  color:var(--text);
}
.review-score{
  color:var(--sp);
  font-weight:700;
}
.review-item{
  border-top:1px solid #eee;
  padding:12px 0;
}
.review-name{
  font-weight:600;
  color:var(--text);
}
.review-stars{
  color:var(--sp);
  margin:4px 0;
}
.review-comment{
  color:#444;
  line-height:1.6;
}
.review-time{
  font-size:12px;
  color:#888;
  margin-top:4px;
}
.review-form select,
.review-form textarea{
  width:100%;
  border:1px solid #ddd;
  border-radius:4px;
  padding:10px;
  font-family:'Roboto',sans-serif;
  font-size:14px;
}
.review-form textarea{
  resize:vertical;
}
.review-btn{
  background:var(--sp);
  color:#fff;
  border:none;
  padding:10px 18px;
  border-radius:4px;
  cursor:pointer;
  font-weight:500;
}
.review-btn:hover{
  background:var(--sp-dark);
}
.msg-success{
  background:#f6ffed;
  border:1px solid #b7eb8f;
  color:#389e0d;
  padding:10px 12px;
  border-radius:4px;
  margin-bottom:12px;
}
.msg-error{
  background:#fff1f0;
  border:1px solid #ffa39e;
  color:#cf1322;
  padding:10px 12px;
  border-radius:4px;
  margin-bottom:12px;
}
</style>
</head>
<body>
<div class="top-bar">
  <div class="inner">
    <a href="${pageContext.request.contextPath}/account">Tài khoản</a>
    <a href="${pageContext.request.contextPath}/my-orders">Đơn hàng</a>
    <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
  </div>
</div>

<nav>
  <div class="nav-inner">
    <a class="logo" href="${pageContext.request.contextPath}/">Bánh Kẹo</a>
    <div class="search-wrap">
      <input class="search-input" type="text" id="searchBox" placeholder="Tìm kiếm sản phẩm..."/>
      <button class="search-btn" type="button" onclick="doSearch()">🔍</button>
    </div>
    <a class="nav-icon" href="${pageContext.request.contextPath}/cart">🛒 Giỏ hàng</a>
  </div>
</nav>

<div class="breadcrumb">
  <a href="${pageContext.request.contextPath}/">Trang chủ</a> &rsaquo;
  <a href="${pageContext.request.contextPath}/products">Sản phẩm</a> &rsaquo;
  ${p.productName}
</div>

<div class="wrap">

  <c:if test="${not empty sessionScope.error}">
    <div class="msg-error">${sessionScope.error}</div>
    <c:remove var="error" scope="session"/>
  </c:if>

  <c:if test="${not empty sessionScope.successMessage}">
    <div class="msg-success">${sessionScope.successMessage}</div>
    <c:remove var="successMessage" scope="session"/>
  </c:if>

  <c:if test="${not empty sessionScope.errorMessage}">
    <div class="msg-error">${sessionScope.errorMessage}</div>
    <c:remove var="errorMessage" scope="session"/>
  </c:if>

  <div class="product-box">
    <div>
      <div class="main-img-wrap">
        <img id="mainImg"
             src="${pageContext.request.contextPath}/${p.image}"
             alt="${p.productName}"
             onerror="this.src='${pageContext.request.contextPath}/images/no-image.png'"/>
      </div>

      <div class="thumb-list" id="thumbList">
        <div class="thumb-item active"
             onclick="changeMainImage('${pageContext.request.contextPath}/${p.image}', this)">
          <img src="${pageContext.request.contextPath}/${p.image}"
               alt="${p.productName}"
               onerror="this.src='${pageContext.request.contextPath}/images/no-image.png'"/>
        </div>

        <c:forEach var="img" items="${allImages}">
          <c:if test="${not empty img and fn:trim(img) ne '' and fn:trim(img) ne fn:trim(p.image)}">
            <div class="thumb-item"
                 data-img="${pageContext.request.contextPath}/${fn:trim(img)}"
                 data-variant-id="${imageVariantMap[img]}"
                 onclick="selectByThumbnail(this)">
              <img src="${pageContext.request.contextPath}/${fn:trim(img)}"
                   alt="${p.productName}"
                   onerror="this.parentElement.style.display='none'"/>
            </div>
          </c:if>
        </c:forEach>
      </div>
    </div>

    <div>
      <h1 class="product-name">${p.productName}</h1>

      <div class="rating-row">
        <span class="rating-score">
          <c:choose>
            <c:when test="${reviewCount > 0}">${avgRating}</c:when>
            <c:otherwise>0</c:otherwise>
          </c:choose>
        </span>
        <span>⭐⭐⭐⭐⭐</span>
        <span>|</span>
        <span>${reviewCount} đánh giá</span>
      </div>

      <div class="price-box">
        <span class="price-main" id="priceText">
          <c:choose>
            <c:when test="${p.minPrice > 0 && p.maxPrice > 0 && p.minPrice != p.maxPrice}">
              <fmt:formatNumber value="${p.minPrice}" type="number" groupingUsed="true"/>₫
              -
              <fmt:formatNumber value="${p.maxPrice}" type="number" groupingUsed="true"/>₫
            </c:when>
            <c:otherwise>
              <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/>₫
            </c:otherwise>
          </c:choose>
        </span>
        <span class="price-original"></span>
        <span class="discount-badge" id="discBadge" style="display:none"></span>
      </div>

      <form method="post" action="${pageContext.request.contextPath}/product" id="pdForm">
        <input type="hidden" name="id" value="${p.productID}"/>
        <input type="hidden" name="variantId" id="variantId" value=""/>

        <c:if test="${not empty variants}">
          <div class="section-label">
            Chọn vị:
            <b id="flavorText" style="color:var(--sp);">— Chưa chọn —</b>
          </div>

          <div class="alert-box" id="alertBox">
            ⚠ Vui lòng chọn vị trước khi thêm vào giỏ hàng!
          </div>

          <div class="variants" id="variantList">
            <c:forEach var="v" items="${variants}">
              <div class="variant-btn"
                   id="vbtn_${v.variantID}"
                   onclick="choose(
                     ${v.variantID},
                     '${v.price}',
                     '${v.flavor}',
                     '${pageContext.request.contextPath}/${variantMainImages[v.variantID]}',
                     ${v.stock}
                   )">
                ${v.flavor}
                <span class="variant-price">
                  <fmt:formatNumber value="${v.price}" type="number" groupingUsed="true"/>₫
                </span>
              </div>
            </c:forEach>
          </div>
        </c:if>

        <div class="qty-row">
          <span class="qty-label">Số lượng</span>
          <div class="qty-ctrl">
            <button type="button" class="qty-btn" onclick="changeQty(-1)">−</button>
            <input class="qty-inp" type="number" name="qty" id="qtyInput" value="1" min="1"/>
            <button type="button" class="qty-btn" onclick="changeQty(1)">+</button>
          </div>
          <span class="qty-stock" id="stockText">
            <c:choose>
              <c:when test="${not empty variants}">
                Vui lòng chọn vị
              </c:when>
              <c:otherwise>
                Còn hàng
              </c:otherwise>
            </c:choose>
          </span>
        </div>

        <div class="action-row">
          <button class="btn-add-cart" type="submit" name="action" value="add">
            🛒 Thêm vào giỏ hàng
          </button>
          <button class="btn-buy-now" type="submit" name="action" value="buyNow">
            Mua ngay
          </button>
        </div>
      </form>

      <div class="policy-row">
        <div class="policy-item">🛡️ <span>Hàng chính hãng 100%, đổi trả trong 7 ngày</span></div>
        <div class="policy-item">🚚 <span>Giao hàng toàn quốc, nhận hàng trong 24h</span></div>
        <div class="policy-item">🎁 <span>Áp dụng voucher giảm giá khi thanh toán</span></div>
        <div class="policy-item">💬 <span>Hỗ trợ khách hàng 7/7</span></div>
      </div>
    </div>
  </div>

  <div class="desc-box">
    <h3>Mô tả sản phẩm</h3>
    <p style="font-size:14px;color:var(--muted);line-height:1.7;">
      <c:choose>
        <c:when test="${not empty p.description}">
          ${p.description}
        </c:when>
        <c:otherwise>
          ${p.productName} là sản phẩm chất lượng cao từ thương hiệu uy tín.
          Hương vị thơm ngon, được làm từ nguyên liệu tự nhiên, phù hợp làm quà tặng,
          ăn vặt hoặc dùng trong các dịp đặc biệt.
        </c:otherwise>
      </c:choose>
    </p>
  </div>

  <div class="desc-box">
    <h3>Đánh giá sản phẩm</h3>
    <div class="review-summary">
      <span class="review-score">
        <c:choose>
          <c:when test="${reviewCount > 0}">${avgRating}</c:when>
          <c:otherwise>0</c:otherwise>
        </c:choose>
      </span> / 5 ⭐
      (<span>${reviewCount}</span> đánh giá)
    </div>

    <c:choose>
      <c:when test="${empty reviews}">
        <p style="font-size:14px;color:var(--muted);">Chưa có đánh giá nào cho sản phẩm này.</p>
      </c:when>
      <c:otherwise>
        <c:forEach var="r" items="${reviews}">
          <div class="review-item">
            <div class="review-name">
              <c:choose>
                <c:when test="${not empty r.fullName}">${r.fullName}</c:when>
                <c:otherwise>${r.userName}</c:otherwise>
              </c:choose>
            </div>
            <div class="review-stars">${r.rating} ⭐</div>
            <div class="review-comment">${r.comment}</div>
            <div class="review-time">${r.createTime}</div>
          </div>
        </c:forEach>
      </c:otherwise>
    </c:choose>
  </div>

  <c:if test="${not empty sessionScope.user}">
    <div class="desc-box">
      <h3>Viết đánh giá</h3>

      <c:if test="${param.reviewSuccess == '1'}">
        <div class="msg-success">Đánh giá thành công.</div>
      </c:if>
      <c:if test="${param.reviewExists == '1'}">
        <div class="msg-error">Bạn đã đánh giá sản phẩm này rồi.</div>
      </c:if>
      <c:if test="${param.reviewError == '1'}">
        <div class="msg-error">Số sao không hợp lệ.</div>
      </c:if>
      <c:if test="${param.notPurchased == '1'}">
        <div class="msg-error">Bạn phải mua sản phẩm này mới được đánh giá.</div>
      </c:if>

      <c:choose>
        <c:when test="${canReview and not hasReviewed}">
          <form class="review-form" action="${pageContext.request.contextPath}/add-review" method="post">
            <input type="hidden" name="productID" value="${p.productID}"/>
            <div style="margin-bottom:12px;">
              <label for="rating" style="display:block;margin-bottom:6px;">Số sao</label>
              <select name="rating" id="rating" required>
                <option value="">Chọn số sao</option>
                <option value="5">5 sao</option>
                <option value="4">4 sao</option>
                <option value="3">3 sao</option>
                <option value="2">2 sao</option>
                <option value="1">1 sao</option>
              </select>
            </div>
            <div style="margin-bottom:12px;">
              <label for="comment" style="display:block;margin-bottom:6px;">Nhận xét</label>
              <textarea name="comment" id="comment" rows="4" placeholder="Nhập đánh giá của bạn"></textarea>
            </div>
            <button class="review-btn" type="submit">Gửi đánh giá</button>
          </form>
        </c:when>
        <c:when test="${hasReviewed}">
          <p style="font-size:14px;color:var(--muted);">Bạn đã đánh giá sản phẩm này rồi.</p>
        </c:when>
        <c:otherwise>
          <p style="font-size:14px;color:var(--muted);">Bạn cần mua sản phẩm này trước khi đánh giá.</p>
        </c:otherwise>
      </c:choose>
    </div>
  </c:if>
</div>

<script>
  window.contextPath = '${pageContext.request.contextPath}';
</script>
<script src="${pageContext.request.contextPath}/js/product-detail.js"></script>
</body>
</html>