<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="model.User" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%
    User u = (User) session.getAttribute("user");

    if (u == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    int roleId = u.getRoleID();
    if (roleId == 1) {
        response.sendRedirect(request.getContextPath() + "/admin-control");
        return;
    }
    if (roleId == 3) {
        response.sendRedirect(request.getContextPath() + "/staff");
        return;
    }

    String fullName = (u.getFullName() != null) ? u.getFullName().trim() : "Bạn";
    String[] parts = fullName.split("\\s+");
    String firstName = parts[parts.length - 1];
    char av = firstName.isEmpty() ? 'U' : Character.toUpperCase(firstName.charAt(0));
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>Trang chủ – Tiệm Bánh Kẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/home.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;}
:root{
  --sp:#ee4d2d;--sp-dark:#c73e22;--sp-light:#fff3f0;
  --bg:#f5f5f5;--border:#e8e8e8;--text:#222;--muted:#757575;
  --card:#fff;
}
body{font-family:'Nunito',sans-serif;background:var(--bg);color:var(--text);}

/* ── TOP BAR ── */
.top-bar{background:var(--sp);color:rgba(255,255,255,.85);font-size:12px;padding:5px 0;}
.top-bar .inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;justify-content:flex-end;gap:14px;}
.top-bar a{color:rgba(255,255,255,.85);text-decoration:none;transition:.15s;}
.top-bar a:hover{color:#fff;}

/* ── NAV ── */
nav{background:var(--sp);padding:10px 0 14px;position:sticky;top:0;z-index:100;box-shadow:0 2px 8px rgba(0,0,0,.15);}
.nav-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;gap:20px;}
.logo{color:#fff;font-family:'Playfair Display',serif;font-size:26px;font-weight:900;text-decoration:none;letter-spacing:-.5px;}
.logo span{font-size:13px;font-family:'Nunito',sans-serif;font-weight:400;display:block;letter-spacing:.5px;opacity:.85;}
.search-wrap{flex:1;display:flex;}
.search-input{flex:1;padding:11px 16px;border:none;border-radius:2px 0 0 2px;font-size:14px;outline:none;font-family:'Nunito',sans-serif;}
.search-btn{background:var(--sp-dark);color:#fff;border:none;padding:0 22px;border-radius:0 2px 2px 0;cursor:pointer;font-size:16px;transition:.15s;}
.search-btn:hover{background:#a83318;}
.nav-icons{display:flex;gap:18px;color:#fff;min-width:140px;justify-content:flex-end;}
.nav-icon{text-decoration:none;color:#fff;font-size:13px;font-weight:600;transition:.15s;}
.nav-icon:hover{opacity:.85;}

/* ── HERO ── */
.hero{
  background:linear-gradient(135deg,#c73e22 0%,#ee4d2d 45%,#ff7043 100%);
  padding:60px 16px 50px;
  position:relative;overflow:hidden;
}
.hero::before{
  content:'';position:absolute;inset:0;
  background:url("data:image/svg+xml,%3Csvg width='60' height='60' viewBox='0 0 60 60' xmlns='http://www.w3.org/2000/svg'%3E%3Cg fill='none' fill-rule='evenodd'%3E%3Cg fill='%23ffffff' fill-opacity='0.05'%3E%3Ccircle cx='30' cy='30' r='20'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E");
}
.hero-inner{max-width:1200px;margin:0 auto;display:flex;align-items:center;gap:40px;position:relative;}
.hero-text{flex:1;color:#fff;}
.hero-greeting{font-size:15px;font-weight:600;opacity:.9;margin-bottom:8px;letter-spacing:.5px;}
.hero-title{font-family:'Playfair Display',serif;font-size:48px;font-weight:900;line-height:1.1;margin-bottom:16px;}
.hero-title span{color:#ffe0b2;}
.hero-sub{font-size:16px;opacity:.9;margin-bottom:32px;line-height:1.6;max-width:480px;}
.hero-btns{display:flex;gap:12px;flex-wrap:wrap;}
.btn-primary{
  background:#fff;color:var(--sp);font-weight:700;font-size:15px;
  padding:13px 28px;border-radius:2px;text-decoration:none;border:none;cursor:pointer;
  transition:.15s;font-family:'Nunito',sans-serif;
}
.btn-primary:hover{background:#ffe8e3;}
.btn-outline{
  background:transparent;color:#fff;font-weight:700;font-size:15px;
  padding:13px 28px;border-radius:2px;text-decoration:none;border:2px solid rgba(255,255,255,.6);
  transition:.15s;
}
.btn-outline:hover{border-color:#fff;background:rgba(255,255,255,.1);}
.hero-emojis{
  font-size:90px;line-height:1;text-align:center;min-width:200px;
  animation:float 3s ease-in-out infinite;user-select:none;
}
@keyframes float{0%,100%{transform:translateY(0);}50%{transform:translateY(-12px);}}

/* ── STATS ── */
.stats-bar{background:var(--sp-dark);padding:16px 0;}
.stats-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:grid;grid-template-columns:repeat(4,1fr);gap:0;}
.stat-item{text-align:center;color:#fff;padding:6px;border-right:1px solid rgba(255,255,255,.2);}
.stat-item:last-child{border:none;}
.stat-num{font-family:'Playfair Display',serif;font-size:28px;font-weight:700;}
.stat-label{font-size:12px;opacity:.8;margin-top:2px;}

/* ── SECTION COMMON ── */
.section{max-width:1200px;margin:0 auto;padding:36px 16px 0;}
.section-header{display:flex;align-items:center;justify-content:space-between;margin-bottom:20px;}
.section-title{font-family:'Playfair Display',serif;font-size:24px;font-weight:700;color:var(--text);}
.section-title::after{content:'';display:block;width:48px;height:3px;background:var(--sp);margin-top:6px;border-radius:2px;}
.see-all{color:var(--sp);text-decoration:none;font-size:14px;font-weight:600;}
.see-all:hover{text-decoration:underline;}

/* ── CATEGORY GRID ── */
.cat-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(130px,1fr));gap:12px;margin-bottom:8px;}
.cat-card{
  background:var(--card);border-radius:8px;text-decoration:none;color:var(--text);
  text-align:center;padding:20px 12px 16px;border:1px solid var(--border);
  transition:.15s;display:flex;flex-direction:column;align-items:center;gap:10px;
}
.cat-card:hover{border-color:var(--sp);transform:translateY(-2px);box-shadow:0 4px 16px rgba(238,77,45,.12);}
.cat-icon{font-size:40px;line-height:1;}
.cat-name{font-size:13px;font-weight:600;}

/* ── PRODUCT GRID ── */
.product-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(185px,1fr));gap:10px;}
.product-card{
  background:var(--card);border-radius:4px;overflow:hidden;
  text-decoration:none;color:var(--text);border:1px solid transparent;transition:.15s;
}
.product-card:hover{border-color:var(--sp);box-shadow:0 2px 12px rgba(238,77,45,.1);transform:translateY(-2px);}
.product-img{height:185px;background:#f9f9f9;display:flex;align-items:center;justify-content:center;overflow:hidden;position:relative;}
.product-img img{width:100%;height:100%;object-fit:cover;transition:.3s;}
.product-card:hover .product-img img{transform:scale(1.04);}
.badge{position:absolute;top:0;left:0;color:#fff;font-size:10px;font-weight:700;padding:3px 8px;border-radius:0 0 6px 0;}
.badge-hot{background:var(--sp);}
.badge-new{background:#1e88e5;}
.product-info{padding:10px 10px 12px;}
.product-name{font-size:13px;margin-bottom:7px;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;line-height:1.4;height:36px;}
.product-price{font-size:15px;font-weight:700;color:var(--sp);margin-bottom:4px;}
.product-meta{display:flex;justify-content:space-between;font-size:11px;color:var(--muted);gap:8px;}

/* ── BANNER STRIP ── */
.banner-strip{max-width:1200px;margin:32px auto 0;padding:0 16px;}
.banner-inner{
  background:linear-gradient(120deg,#1a237e,#283593);
  border-radius:8px;padding:32px 40px;
  display:flex;align-items:center;justify-content:space-between;gap:20px;
  color:#fff;overflow:hidden;position:relative;
}
.banner-inner::after{
  content:'🎁';font-size:120px;position:absolute;right:40px;top:50%;
  transform:translateY(-50%);opacity:.15;
}
.banner-txt h3{font-family:'Playfair Display',serif;font-size:28px;font-weight:700;margin-bottom:8px;}
.banner-txt p{font-size:15px;opacity:.85;}
.btn-banner{
  background:#fff;color:#1a237e;font-weight:700;font-size:14px;
  padding:12px 28px;border-radius:4px;text-decoration:none;white-space:nowrap;transition:.15s;
  flex-shrink:0;
}
.btn-banner:hover{background:#e8eaf6;}

/* ── FEATURES ── */
.features{max-width:1200px;margin:32px auto 0;padding:0 16px;}
.features-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:14px;}
.feature-card{background:var(--card);border-radius:6px;padding:22px 18px;border:1px solid var(--border);text-align:center;}
.feature-icon{font-size:36px;margin-bottom:10px;}
.feature-title{font-weight:700;font-size:14px;margin-bottom:6px;}
.feature-desc{font-size:12px;color:var(--muted);line-height:1.5;}

/* ── FOOTER ── */
footer{background:#222;color:rgba(255,255,255,.7);margin-top:48px;padding:32px 16px;}
.footer-inner{max-width:1200px;margin:0 auto;display:grid;grid-template-columns:2fr 1fr 1fr;gap:32px;}
.footer-brand .logo-f{font-family:'Playfair Display',serif;font-size:22px;color:#fff;font-weight:900;margin-bottom:10px;}
.footer-brand p{font-size:13px;line-height:1.7;}
.footer-col h4{color:#fff;font-size:14px;font-weight:700;margin-bottom:12px;}
.footer-col a{display:block;color:rgba(255,255,255,.65);text-decoration:none;font-size:13px;margin-bottom:8px;transition:.15s;}
.footer-col a:hover{color:#fff;}
.footer-bottom{max-width:1200px;margin:24px auto 0;padding-top:20px;border-top:1px solid rgba(255,255,255,.1);text-align:center;font-size:12px;}

@media(max-width:768px){
  .hero-inner{flex-direction:column;text-align:left;}
  .hero-emojis{display:none;}
  .stats-inner{grid-template-columns:repeat(2,1fr);}
  .features-grid{grid-template-columns:repeat(2,1fr);}
  .footer-inner{grid-template-columns:1fr;}
}
</style>
</head>
<body>

<!-- TOP BAR -->
<div class="top-bar"><div class="inner">
  <a href="${pageContext.request.contextPath}/account">👤 Tài khoản</a>
  <a href="${pageContext.request.contextPath}/orders">📦 Đơn hàng</a>
  <a href="${pageContext.request.contextPath}/logout.jsp">Đăng xuất</a>
</div></div>

<!-- NAV -->
<nav>
  <div class="nav-inner">
    <a class="logo" href="${pageContext.request.contextPath}/home">
      Bánh Kẹo
      <span>Ngọt ngào mỗi ngày</span>
    </a>
    <div class="search-wrap">
      <input class="search-input" type="text" id="searchBox" placeholder="Tìm sản phẩm bánh kẹo..."/>
      <button class="search-btn" onclick="doSearch()">🔍</button>
    </div>
    <div class="nav-icons">
      <a class="nav-icon" href="${pageContext.request.contextPath}/cart">🛒 Giỏ hàng</a>
    </div>
  </div>
</nav>

<!-- HERO -->
<div class="hero">
  <div class="hero-inner">
    <div class="hero-text">
      <div class="hero-greeting">👋 Xin chào, <%= firstName %>!</div>
      <h1 class="hero-title">Thiên đường<br/><span>Bánh & Kẹo</span><br/>chính hãng</h1>
      <p class="hero-sub">Hàng trăm loại bánh kẹo nhập khẩu & nội địa. Giao hàng nhanh, giá tốt – ngọt ngào mỗi ngày!</p>
      <div class="hero-btns">
        <a class="btn-primary" href="${pageContext.request.contextPath}/products">🛍 Mua sắm ngay</a>
        <a class="btn-outline" href="${pageContext.request.contextPath}/orders">📦 Đơn hàng của tôi</a>
      </div>
    </div>
    <div class="hero-emojis">🍬<br/>🍫🧁<br/>🍪🍩🎂</div>
  </div>
</div>

<!-- STATS -->
<div class="stats-bar">
  <div class="stats-inner">
    <div class="stat-item"><div class="stat-num">500+</div><div class="stat-label">Sản phẩm</div></div>
    <div class="stat-item"><div class="stat-num">5.000+</div><div class="stat-label">Khách hàng</div></div>
    <div class="stat-item"><div class="stat-num">4.9 ⭐</div><div class="stat-label">Đánh giá TB</div></div>
    <div class="stat-item"><div class="stat-num">24h</div><div class="stat-label">Giao hàng toàn quốc</div></div>
  </div>
</div>

<!-- DANH MỤC -->
<div class="section">
  <div class="section-header">
    <div class="section-title">📂 Danh mục nổi bật</div>
    <a class="see-all" href="${pageContext.request.contextPath}/products">Xem tất cả →</a>
  </div>
  <div class="cat-grid">
    <c:choose>
      <c:when test="${not empty categories}">
        <c:forEach var="cat" items="${categories}">
          <a class="cat-card" href="${pageContext.request.contextPath}/products?cid=${cat.categoryID}">
            <div class="cat-icon">🍬</div>
            <div class="cat-name">${cat.categoryName}</div>
          </a>
        </c:forEach>
      </c:when>
      <c:otherwise>
        <a class="cat-card" href="${pageContext.request.contextPath}/products"><div class="cat-icon">🍫</div><div class="cat-name">Chocolate</div></a>
        <a class="cat-card" href="${pageContext.request.contextPath}/products"><div class="cat-icon">🍭</div><div class="cat-name">Kẹo ngọt</div></a>
        <a class="cat-card" href="${pageContext.request.contextPath}/products"><div class="cat-icon">🍪</div><div class="cat-name">Bánh quy</div></a>
        <a class="cat-card" href="${pageContext.request.contextPath}/products"><div class="cat-icon">🧁</div><div class="cat-name">Bánh kem</div></a>
        <a class="cat-card" href="${pageContext.request.contextPath}/products"><div class="cat-icon">🍬</div><div class="cat-name">Kẹo dẻo</div></a>
        <a class="cat-card" href="${pageContext.request.contextPath}/products"><div class="cat-icon">🍩</div><div class="cat-name">Donut</div></a>
      </c:otherwise>
    </c:choose>
  </div>
</div>

<!-- TOP 5 BÁN CHẠY -->
<div class="section" style="margin-top:32px;">
  <div class="section-header">
    <div class="section-title">🔥 Top 5 sản phẩm bán chạy</div>
    <a class="see-all" href="${pageContext.request.contextPath}/products?sort=best_selling">Xem tất cả →</a>
  </div>
  <div class="product-grid">
    <c:choose>
      <c:when test="${not empty topProducts}">
        <c:forEach var="p" items="${topProducts}">
          <a class="product-card" href="${pageContext.request.contextPath}/product?id=${p.productID}">
            <div class="product-img">
              <span class="badge badge-hot">Bán chạy</span>
              <img src="${pageContext.request.contextPath}/${p.image}"
                   alt="${p.productName}"
                   onerror="this.onerror=null;this.outerHTML='&lt;span style=&quot;font-size:60px&quot;&gt;🍬&lt;/span&gt;'"/>
            </div>
            <div class="product-info">
              <div class="product-name">${p.productName}</div>
              <div class="product-price">
                <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/>₫
              </div>
              <div class="product-meta">
                <span>
                  ⭐
                  <c:choose>
                    <c:when test="${p.reviewCount > 0}">
                      <fmt:formatNumber value="${p.avgRating}" minFractionDigits="1" maxFractionDigits="1"/>
                    </c:when>
                    <c:otherwise>Chưa có</c:otherwise>
                  </c:choose>
                </span>
                <span>Đã bán ${p.soldCount}</span>
              </div>
            </div>
          </a>
        </c:forEach>
      </c:when>
      <c:otherwise>
        <div style="grid-column:1/-1;text-align:center;padding:40px;background:#fff;border-radius:4px;">
          <div style="font-size:48px;margin-bottom:12px;">🍬</div>
          <p style="color:var(--muted);">
            Chưa có sản phẩm bán chạy.
            <a href="${pageContext.request.contextPath}/products" style="color:var(--sp);">Xem tất cả</a>
          </p>
        </div>
      </c:otherwise>
    </c:choose>
  </div>
</div>

<!-- BANNER KHUYẾN MÃI -->
<div class="banner-strip">
  <div class="banner-inner">
    <div class="banner-txt">
      <h3>🎉 Ưu đãi đặc biệt hôm nay!</h3>
      <p>Giảm ngay 15% cho đơn hàng đầu tiên – Nhập mã <strong>NGOTNGAO</strong> khi thanh toán.</p>
    </div>
    <a class="btn-banner" href="${pageContext.request.contextPath}/products">Mua ngay</a>
  </div>
</div>

<!-- ĐẶC ĐIỂM NỔI BẬT -->
<div class="features">
  <div class="features-grid">
    <div class="feature-card">
      <div class="feature-icon">🚚</div>
      <div class="feature-title">Giao hàng nhanh</div>
      <div class="feature-desc">Giao trong 24h toàn quốc, miễn phí vận chuyển đơn trên 300.000₫</div>
    </div>
    <div class="feature-card">
      <div class="feature-icon">✅</div>
      <div class="feature-title">Hàng chính hãng</div>
      <div class="feature-desc">100% sản phẩm có nguồn gốc rõ ràng, đảm bảo chất lượng</div>
    </div>
    <div class="feature-card">
      <div class="feature-icon">💳</div>
      <div class="feature-title">Thanh toán dễ dàng</div>
      <div class="feature-desc">Hỗ trợ COD, chuyển khoản, ví điện tử – linh hoạt & an toàn</div>
    </div>
    <div class="feature-card">
      <div class="feature-icon">🔄</div>
      <div class="feature-title">Đổi trả 7 ngày</div>
      <div class="feature-desc">Không hài lòng? Đổi trả miễn phí trong 7 ngày kể từ ngày nhận</div>
    </div>
  </div>
</div>

<!-- FOOTER -->
<footer>
  <div class="footer-inner">
    <div class="footer-brand">
      <div class="logo-f">🍬 Bánh Kẹo</div>
      <p>Tiệm bánh kẹo trực tuyến hàng đầu Việt Nam.<br/>Ngọt ngào mỗi ngày – Chất lượng mỗi giờ.</p>
    </div>
    <div class="footer-col">
      <h4>Mua sắm</h4>
      <a href="${pageContext.request.contextPath}/products">Tất cả sản phẩm</a>
      <a href="${pageContext.request.contextPath}/products">Bánh</a>
      <a href="${pageContext.request.contextPath}/products">Kẹo</a>
      <a href="${pageContext.request.contextPath}/cart">Giỏ hàng</a>
    </div>
    <div class="footer-col">
      <h4>Hỗ trợ</h4>
      <a href="${pageContext.request.contextPath}/orders">Đơn hàng của tôi</a>
      <a href="${pageContext.request.contextPath}/account">Tài khoản</a>
      <a href="${pageContext.request.contextPath}/address">Địa chỉ giao hàng</a>
    </div>
  </div>
  <div class="footer-bottom">&copy; 2025 Tiệm Bánh Kẹo Online – Ngọt ngào mỗi ngày 🍬</div>
</footer>

<script>
    window.contextPath = '${pageContext.request.contextPath}';
</script>
<script src="${pageContext.request.contextPath}/js/home.js"></script>
</body>
</html>