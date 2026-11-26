<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>Sản phẩm - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/products.css">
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
body{
  font-family:'Roboto',sans-serif;
  background:var(--bg);
  color:var(--text);
}
.top-bar{
  background:var(--sp);
  color:rgba(255,255,255,.8);
  font-size:12px;
  padding:5px 0;
}
.top-bar .inner{
  max-width:1200px;
  margin:0 auto;
  padding:0 16px;
  display:flex;
  justify-content:flex-end;
  gap:14px;
}
.top-bar a{
  color:rgba(255,255,255,.85);
  text-decoration:none;
}
.top-bar a:hover{color:#fff;}
nav{
  background:var(--sp);
  padding:10px 0 14px;
}
.nav-inner{
  max-width:1200px;
  margin:0 auto;
  padding:0 16px;
  display:flex;
  align-items:center;
  gap:20px;
}
.logo{
  color:#fff;
  font-size:26px;
  font-weight:700;
  text-decoration:none;
  min-width:130px;
}
.search-wrap{
  flex:1;
  position:relative;
  display:flex;
}
.search-input{
  flex:1;
  padding:11px 16px;
  border:none;
  border-radius:2px 0 0 2px;
  font-size:14px;
  outline:none;
}
.search-btn{
  background:var(--sp-dark);
  color:#fff;
  border:none;
  padding:0 22px;
  border-radius:0 2px 2px 0;
  cursor:pointer;
  font-size:16px;
}
.search-btn:hover{opacity:.95;}
.suggest-box{
  position:absolute;
  top:calc(100% + 6px);
  left:0;
  right:58px;
  background:#fff;
  border:1px solid #e5e5e5;
  border-radius:10px;
  box-shadow:0 10px 24px rgba(0,0,0,.08);
  display:none;
  z-index:9999;
  max-height:320px;
  overflow-y:auto;
}
.suggest-item{
  display:flex;
  align-items:center;
  gap:10px;
  padding:10px 12px;
  cursor:pointer;
  border-bottom:1px solid #f1f1f1;
}
.suggest-item:last-child{
  border-bottom:none;
}
.suggest-item:hover{
  background:#fff6f3;
}
.suggest-item img{
  width:42px;
  height:42px;
  object-fit:cover;
  border-radius:8px;
  flex-shrink:0;
}
.suggest-info{
  min-width:0;
  display:flex;
  flex-direction:column;
  gap:4px;
}
.suggest-name{
  font-size:14px;
  color:var(--text);
  line-height:1.35;
  word-break:break-word;
}
.suggest-price{
  font-size:13px;
  font-weight:700;
  color:var(--sp);
}
.suggest-empty{
  padding:12px;
  color:var(--muted);
  font-size:14px;
}
.nav-icons{
  display:flex;
  gap:18px;
  color:#fff;
  min-width:140px;
  justify-content:flex-end;
}
.nav-icon{
  text-decoration:none;
  color:#fff;
  font-size:12px;
}
.breadcrumb{
  max-width:1200px;
  margin:12px auto;
  padding:0 16px;
  font-size:13px;
  color:var(--muted);
}
.breadcrumb a{
  color:var(--sp);
  text-decoration:none;
}
.breadcrumb a:hover{text-decoration:underline;}
.wrap{
  max-width:1200px;
  margin:0 auto;
  padding:0 16px 24px;
  display:grid;
  grid-template-columns:210px 1fr;
  gap:14px;
}
@media(max-width:900px){
  .wrap{
    grid-template-columns:1fr;
  }
  .suggest-box{
    right:0;
  }
}
.sidebar{
  display:flex;
  flex-direction:column;
  gap:12px;
}
.sidebar-box{
  background:#fff;
  border-radius:4px;
  padding:14px 16px;
}
.sidebar-box h3{
  font-size:14px;
  font-weight:700;
  color:var(--text);
  margin-bottom:12px;
}
.cat-link{
  display:block;
  padding:8px 10px;
  border-radius:2px;
  text-decoration:none;
  color:var(--text);
  font-size:14px;
  transition:.1s;
  margin-bottom:2px;
  border-left:3px solid transparent;
}
.cat-link:hover{
  color:var(--sp);
  background:var(--bg);
}
.cat-link.active{
  color:var(--sp);
  border-left-color:var(--sp);
  background:var(--bg);
  font-weight:600;
}
.filter-input{
  width:100%;
  padding:9px 10px;
  border:1px solid var(--border);
  border-radius:2px;
  font-size:13px;
  margin-bottom:8px;
}
.price-row{
  display:grid;
  grid-template-columns:1fr auto 1fr;
  gap:6px;
  align-items:center;
  margin-bottom:10px;
}
.btn-filter{
  width:100%;
  padding:9px;
  border:none;
  border-radius:2px;
  background:var(--sp);
  color:#fff;
  font-size:13px;
  font-weight:500;
  cursor:pointer;
}
.btn-filter:hover{
  background:var(--sp-dark);
}
.main-header{
  background:#fff;
  border-radius:4px;
  padding:12px 16px;
  margin-bottom:12px;
  display:flex;
  align-items:center;
  justify-content:space-between;
  gap:10px;
  flex-wrap:wrap;
}
.main-header span{
  font-size:14px;
  color:var(--muted);
}
.search-result-title{
  background:#fff;
  border-radius:4px;
  padding:12px 16px;
  margin-bottom:12px;
  font-size:14px;
  color:var(--text);
}
.search-result-title strong{
  color:var(--sp);
}
.sort-btns{
  display:flex;
  gap:8px;
  align-items:center;
  flex-wrap:wrap;
}
.sort-btn{
  padding:6px 14px;
  border:1px solid var(--border);
  border-radius:2px;
  background:#fff;
  font-size:13px;
  cursor:pointer;
  transition:.1s;
  text-decoration:none;
  color:var(--text);
  display:inline-block;
}
.sort-btn:hover,
.sort-btn.active{
  background:var(--sp);
  color:#fff;
  border-color:var(--sp);
}
.product-grid{
  display:grid;
  grid-template-columns:repeat(auto-fill,minmax(185px,1fr));
  gap:10px;
}
.product-card{
  background:#fff;
  border-radius:4px;
  overflow:hidden;
  text-decoration:none;
  color:var(--text);
  border:1px solid transparent;
  transition:.15s;
}
.product-card:hover{
  border-color:var(--sp);
  box-shadow:0 2px 12px rgba(238,77,45,.1);
  transform:translateY(-1px);
}
.product-img{
  height:185px;
  background:#f9f9f9;
  display:flex;
  align-items:center;
  justify-content:center;
  position:relative;
  overflow:hidden;
}
.product-img img{
  width:100%;
  height:100%;
  object-fit:cover;
  display:block;
}
.sale-badge{
  position:absolute;
  top:0;
  left:0;
  background:var(--sp);
  color:#fff;
  font-size:10px;
  font-weight:700;
  padding:2px 6px;
  border-radius:0 0 4px 0;
  z-index:2;
}
.product-info{
  padding:10px;
}
.product-name{
  font-size:13px;
  margin-bottom:7px;
  display:-webkit-box;
  -webkit-line-clamp:2;
  -webkit-box-orient:vertical;
  overflow:hidden;
  min-height:34px;
}
.product-price{
  font-size:15px;
  font-weight:700;
  color:var(--sp);
  margin-bottom:6px;
}
.product-meta{
  display:flex;
  justify-content:space-between;
  gap:8px;
  font-size:11px;
  color:var(--muted);
}
.empty-box{
  background:#fff;
  border-radius:4px;
  padding:30px 20px;
  text-align:center;
  color:var(--muted);
  font-size:14px;
}
.msg-err{
  background:#fff1f1;
  border:1px solid #ffcccc;
  color:#b40000;
  padding:10px 14px;
  border-radius:4px;
  font-weight:700;
  margin-bottom:12px;
}
.highlight-keyword{
  background:yellow;
  font-weight:700;
  padding:0 1px;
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
      <input class="search-input"
             type="text"
             id="searchBox"
             value="${q}"
             placeholder="Tìm sản phẩm bánh kẹo..."
             autocomplete="off"/>
      <button class="search-btn" type="button" onclick="doSearch()">🔍</button>
      <div id="suggestBox" class="suggest-box"></div>
    </div>
    <div class="nav-icons">
      <a class="nav-icon" href="${pageContext.request.contextPath}/cart">🛒 Giỏ hàng</a>
    </div>
  </div>
</nav>

<div class="breadcrumb">
  <a href="${pageContext.request.contextPath}/">Trang chủ</a> › Sản phẩm
</div>

<div class="wrap">
  <aside class="sidebar">
    <div class="sidebar-box">
      <h3>📂 Danh mục</h3>
      <a class="cat-link ${empty selectedCid ? 'active' : ''}"
         href="${pageContext.request.contextPath}/products?q=${q}&min=${min}&max=${max}&sort=${sort}">
         Tất cả sản phẩm
      </a>
      <c:forEach var="c" items="${categories}">
        <a class="cat-link ${selectedCid == c.categoryID ? 'active' : ''}"
           href="${pageContext.request.contextPath}/products?cid=${c.categoryID}&q=${q}&min=${min}&max=${max}&sort=${sort}">
          ${c.categoryName}
        </a>
      </c:forEach>
    </div>

    <div class="sidebar-box">
      <h3>🔍 Lọc theo giá</h3>
      <form action="${pageContext.request.contextPath}/products" method="get">
        <input type="hidden" name="cid" value="${selectedCid}"/>
        <input type="hidden" name="q" value="${q}"/>
        <input type="hidden" name="sort" value="${sort}"/>
        <div class="price-row">
          <input class="filter-input" type="number" name="min" value="${min}" placeholder="Từ"/>
          <span>-</span>
          <input class="filter-input" type="number" name="max" value="${max}" placeholder="Đến"/>
        </div>
        <button class="btn-filter" type="submit">Áp dụng</button>
      </form>
    </div>
  </aside>

  <main>
    <c:if test="${not empty param.error}">
      <div class="msg-err">${param.error}</div>
    </c:if>

    <c:if test="${not empty q}">
      <div class="search-result-title">
        Kết quả tìm kiếm cho <strong>"${q}"</strong>
      </div>
    </c:if>

    <div class="main-header">
      <span>
        <b>${empty products ? 0 : products.size()}</b> sản phẩm được tìm thấy
      </span>
      <div class="sort-btns">
        <span style="font-size:13px;color:var(--muted);margin-right:6px;">Sắp xếp:</span>
        <a class="sort-btn ${empty sort || sort=='relevant' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/products?cid=${selectedCid}&q=${q}&min=${min}&max=${max}&sort=relevant">
          Liên quan
        </a>
        <a class="sort-btn ${sort=='best_selling' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/products?cid=${selectedCid}&q=${q}&min=${min}&max=${max}&sort=best_selling">
          Bán chạy
        </a>
        <a class="sort-btn ${sort=='newest' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/products?cid=${selectedCid}&q=${q}&min=${min}&max=${max}&sort=newest">
          Mới nhất
        </a>
        <a class="sort-btn ${sort=='price_asc' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/products?cid=${selectedCid}&q=${q}&min=${min}&max=${max}&sort=price_asc">
          Giá ↑
        </a>
        <a class="sort-btn ${sort=='price_desc' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/products?cid=${selectedCid}&q=${q}&min=${min}&max=${max}&sort=price_desc">
          Giá ↓
        </a>
      </div>
    </div>

    <c:choose>
      <c:when test="${empty products}">
        <div class="empty-box">
          Không tìm thấy sản phẩm phù hợp.
        </div>
      </c:when>
      <c:otherwise>
        <div class="product-grid">
          <c:forEach var="p" items="${products}">
            <a class="product-card" href="${pageContext.request.contextPath}/product?id=${p.productID}">
              <div class="product-img">
                <c:if test="${p.soldCount >= 50}">
                  <div class="sale-badge">Bán chạy</div>
                </c:if>
                <img src="${pageContext.request.contextPath}/${p.image}"
                     alt="${p.productName}"
                     onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png'"/>
              </div>

              <div class="product-info">
                <div class="product-name product-name-highlight" data-name="${p.productName}">
                  ${p.productName}
                </div>
                <div class="product-price">
                  <c:choose>
                    <c:when test="${p.minPrice gt 0}">
                      <fmt:formatNumber value="${p.minPrice}" type="number" groupingUsed="true"/>₫
                    </c:when>
                    <c:otherwise>
                      <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/>₫
                    </c:otherwise>
                  </c:choose>
                </div>
                <div class="product-meta">
                  <span>
                    ⭐
                    <c:choose>
                      <c:when test="${p.avgRating gt 0}">
                        <fmt:formatNumber value="${p.avgRating}" minFractionDigits="1" maxFractionDigits="1"/>
                      </c:when>
                      <c:otherwise>0.0</c:otherwise>
                    </c:choose>
                  </span>
                  <span>
                    Đã bán
                    <c:choose>
                      <c:when test="${empty p.soldCount or p.soldCount le 0}">
                        0
                      </c:when>
                      <c:when test="${p.soldCount ge 1000}">
                        <fmt:formatNumber value="${p.soldCount / 1000.0}" minFractionDigits="0" maxFractionDigits="1"/>k
                      </c:when>
                      <c:otherwise>
                        <fmt:formatNumber value="${p.soldCount}" type="number" groupingUsed="true"/>
                      </c:otherwise>
                    </c:choose>
                  </span>
                </div>
              </div>
            </a>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </main>
</div>

<script>
  window.contextPath = '${pageContext.request.contextPath}';
  window.currentKeyword = '${q != null ? q : ""}';
</script>
<script src="${pageContext.request.contextPath}/js/products.js"></script>
</body>
</html>