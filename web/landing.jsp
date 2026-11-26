<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.User" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<%
    User landingUser = (User) session.getAttribute("user");
    String landingCtx = request.getContextPath();
    boolean isLoggedIn = (landingUser != null);
    int landingRole = isLoggedIn ? landingUser.getRoleID() : 0;

    String dashboardUrl = landingCtx + "/account";
    if (landingRole == 1) dashboardUrl = landingCtx + "/admin-control";
    else if (landingRole == 3) dashboardUrl = landingCtx + "/staff";

    String displayName = "Bạn";
    if (isLoggedIn && landingUser.getFullName() != null && !landingUser.getFullName().trim().isEmpty()) {
        String[] nameParts = landingUser.getFullName().trim().split("\\s+");
        displayName = nameParts[nameParts.length - 1];
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Tiệm Bánh Kẹo – Ngọt ngào mỗi ngày</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/landing.css"/>

    <style>
        .search-wrap{
            position:relative;
            width:100%;
            display:flex;
            align-items:center;
            gap:8px;
        }

        .search-wrap input{
            flex:1;
        }

        .suggest-box{
            position:absolute;
            top:calc(100% + 10px);
            left:0;
            right:0;
            background:#fff;
            border:1px solid #ece8e4;
            border-radius:18px;
            box-shadow:0 18px 40px rgba(0,0,0,.08);
            overflow:hidden;
            z-index:100;
            display:none;
            max-height:360px;
            overflow-y:auto;
        }

        .suggest-item{
            display:flex;
            align-items:center;
            gap:12px;
            padding:12px 14px;
            cursor:pointer;
            transition:.2s ease;
            border-bottom:1px solid #f4efeb;
        }

        .suggest-item:last-child{
            border-bottom:none;
        }

        .suggest-item:hover{
            background:#fff6f1;
        }

        .suggest-item img{
            width:54px;
            height:54px;
            object-fit:cover;
            border-radius:12px;
            background:#faf7f5;
            border:1px solid #f0e6e1;
            flex-shrink:0;
        }

        .suggest-info{
            min-width:0;
            flex:1;
        }

        .suggest-name{
            font-size:14px;
            font-weight:700;
            color:#1f1f1f;
            margin-bottom:4px;
            line-height:1.35;
            word-break:break-word;
        }

        .suggest-price{
            font-size:14px;
            font-weight:800;
            color:#e85a3b;
        }

        .suggest-empty{
            padding:16px;
            text-align:center;
            color:#6f6f76;
            font-weight:600;
        }

        .highlight-keyword{
            color:#e85a3b;
            font-weight:800;
        }
    </style>
</head>
<body>

<div class="announcement-bar">
    <div class="container announcement-inner">
        <div class="announcement-left">
            <span>📞 Hotline: 1900 xxxx</span>
            <span class="dot"></span>
            <span>🚚 Giao hàng toàn quốc</span>
            <span class="dot"></span>
            <span>🎁 Ưu đãi mỗi ngày</span>
        </div>
        <div class="announcement-right">
            <% if (isLoggedIn) { %>
                <span>Xin chào, <strong><%= displayName %></strong></span>
                <span class="dot"></span>
                <a href="<%= dashboardUrl %>">Trang của tôi</a>
                <span class="dot"></span>
                <a href="<%= landingCtx %>/logout">Đăng xuất</a>
            <% } else { %>
                <a href="<%= landingCtx %>/login">Đăng nhập</a>
                <span class="dot"></span>
                <a href="<%= landingCtx %>/register">Đăng ký</a>
            <% } %>
        </div>
    </div>
</div>

<header class="site-header">
    <div class="container header-inner">
        <a class="brand" href="${pageContext.request.contextPath}/landing">
            <span class="brand-icon">🍬</span>
            <span class="brand-text">
                <strong>Bánh Kẹo</strong>
                <small>Ngọt ngào mỗi ngày</small>
            </span>
        </a>

        <div class="header-search">
            <div class="search-wrap">
                <input type="text"
                       id="searchBox"
                       placeholder="Tìm kiếm bánh, kẹo, socola, snack..."
                       autocomplete="off"/>
                <button type="button" onclick="doSearch()">Tìm kiếm</button>
                <div id="suggestBox" class="suggest-box"></div>
            </div>
        </div>

        <div class="header-actions">
            <a href="${pageContext.request.contextPath}/products">Sản phẩm</a>
            <a href="${pageContext.request.contextPath}/cart">Giỏ hàng</a>

            <% if (isLoggedIn) { %>
                <a class="btn btn-light" href="<%= dashboardUrl %>">
                    <% if (landingRole == 1) { %>
                        Quản trị
                    <% } else if (landingRole == 3) { %>
                        Staff
                    <% } else { %>
                        Tài khoản
                    <% } %>
                </a>
            <% } else { %>
                <a class="btn btn-outline" href="${pageContext.request.contextPath}/login">Đăng nhập</a>
                <a class="btn btn-primary" href="${pageContext.request.contextPath}/register">Đăng ký</a>
            <% } %>
        </div>
    </div>
</header>

<section class="hero">
    <div class="container hero-grid">
        <div class="hero-content">
            <div class="hero-badge">✨ Bộ sưu tập bánh kẹo chọn lọc mỗi ngày</div>
            <h1>
                Thiên đường <span>Bánh &amp; Kẹo</span>
                <br/>chính hãng, đẹp mắt, ngon miệng
            </h1>
            <p>
                Khám phá hàng trăm loại bánh kẹo nhập khẩu và nội địa cao cấp.
                Phù hợp ăn vặt, làm quà tặng, trang trí tiệc và những khoảnh khắc ngọt ngào mỗi ngày.
            </p>

            <div class="hero-actions">
                <a class="btn btn-primary btn-lg" href="${pageContext.request.contextPath}/products">Khám phá sản phẩm</a>
                <% if (isLoggedIn) { %>
                    <a class="btn btn-outline btn-lg" href="<%= dashboardUrl %>">Trang của tôi</a>
                <% } else { %>
                    <a class="btn btn-light btn-lg" href="${pageContext.request.contextPath}/register">Tạo tài khoản miễn phí</a>
                <% } %>
            </div>

            <div class="hero-metrics">
                <div class="metric-card">
                    <strong>500+</strong>
                    <span>Sản phẩm</span>
                </div>
                <div class="metric-card">
                    <strong>5.000+</strong>
                    <span>Khách hàng</span>
                </div>
                <div class="metric-card">
                    <strong>4.9★</strong>
                    <span>Đánh giá TB</span>
                </div>
                <div class="metric-card">
                    <strong>24h</strong>
                    <span>Giao nhanh</span>
                </div>
            </div>
        </div>

        <div class="hero-visual">
            <div class="hero-card hero-card-main">
                <div class="hero-card-tag">Best Choice</div>
                <h3>Set quà ngọt ngào</h3>
                <p>Thiết kế tinh tế, phù hợp sinh nhật, lễ tết và quà tặng doanh nghiệp.</p>
                <div class="hero-card-price">Từ 149.000₫</div>
            </div>
            <div class="hero-floating hero-floating-1">🍫 Socola cao cấp</div>
            <div class="hero-floating hero-floating-2">🍪 Bánh quy bơ</div>
            <div class="hero-floating hero-floating-3">🍬 Kẹo nhập khẩu</div>
        </div>
    </div>
</section>

<section class="section voucher-section">
    <div class="container">
        <div class="section-head">
            <div>
                <span class="section-kicker">Ưu đãi</span>
                <h2>Voucher dành cho bạn</h2>
            </div>
            <a class="section-link" href="${pageContext.request.contextPath}/products">Dùng ngay khi mua sắm</a>
        </div>

        <c:if test="${not empty sessionScope.successMessage}">
            <div class="voucher-msg success">${sessionScope.successMessage}</div>
            <c:remove var="successMessage" scope="session"/>
        </c:if>

        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="voucher-msg error">${sessionScope.errorMessage}</div>
            <c:remove var="errorMessage" scope="session"/>
        </c:if>

        <div class="voucher-grid">
            <c:choose>
                <c:when test="${not empty landingVouchers}">
                    <c:forEach var="v" items="${landingVouchers}">
                        <div class="voucher-card fancy-voucher">
                            <div class="voucher-accent">
                                <span class="voucher-accent-text">SALE</span>
                            </div>

                            <div class="voucher-content">
                                <div class="voucher-top">
                                    <div>
                                        <div class="voucher-discount">
                                            Giảm <fmt:formatNumber value="${v.discountAmount}" type="number" groupingUsed="true"/>₫
                                        </div>
                                        <div class="voucher-code">${v.code}</div>
                                    </div>
                                    <div class="voucher-badge">Hot</div>
                                </div>

                                <div class="voucher-info">
                                    <div class="voucher-cond">
                                        Đơn tối thiểu
                                        <strong><fmt:formatNumber value="${v.minOrderValue}" type="number" groupingUsed="true"/>₫</strong>
                                    </div>
                                    <div class="voucher-time">
                                        Hạn dùng đến
                                        <strong><fmt:formatDate value="${v.endDate}" pattern="dd/MM/yyyy"/></strong>
                                    </div>
                                </div>

                                <div class="voucher-bottom">
                                    <div class="voucher-note">Áp dụng cho nhiều sản phẩm nổi bật</div>
                                    <% if (isLoggedIn) { %>
                                        <form method="post" action="${pageContext.request.contextPath}/claim-voucher">
                                            <input type="hidden" name="voucherId" value="${v.voucherID}"/>
                                            <button type="submit" class="voucher-btn">Lấy mã</button>
                                        </form>
                                    <% } else { %>
                                        <a class="voucher-btn" href="${pageContext.request.contextPath}/login">Đăng nhập để lấy</a>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </c:when>

                <c:otherwise>
                    <div class="voucher-empty-box">
                        <div class="voucher-empty-icon">🎟️</div>
                        <h3>Chưa có voucher khả dụng</h3>
                        <p>Những ưu đãi mới sẽ sớm xuất hiện tại đây.</p>
                        <a class="btn btn-primary" href="${pageContext.request.contextPath}/products">Tiếp tục mua sắm</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</section>

<section class="section section-categories">
    <div class="container">
        <div class="section-head">
            <div>
                <span class="section-kicker">Danh mục</span>
                <h2>Danh mục nổi bật</h2>
            </div>
            <a class="section-link" href="${pageContext.request.contextPath}/products">Xem tất cả</a>
        </div>

        <div class="category-grid">
            <c:choose>
                <c:when test="${not empty categories}">
                    <c:forEach var="cat" items="${categories}">
                        <a class="category-card" href="${pageContext.request.contextPath}/products?cid=${cat.categoryID}">
                            <div class="category-icon">🍬</div>
                            <div class="category-name">${cat.categoryName}</div>
                            <div class="category-arrow">Khám phá →</div>
                        </a>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <a class="category-card" href="${pageContext.request.contextPath}/products">
                        <div class="category-icon">🍭</div>
                        <div class="category-name">Tất cả sản phẩm</div>
                        <div class="category-arrow">Khám phá →</div>
                    </a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</section>

<section class="section section-products">
    <div class="container">
        <div class="section-head">
            <div>
                <span class="section-kicker">Nổi bật</span>
                <h2>Sản phẩm nổi bật</h2>
            </div>
            <a class="section-link" href="${pageContext.request.contextPath}/products?sort=best_selling">Xem tất cả</a>
        </div>

        <c:set var="featuredList" value="${not empty bestSellers ? bestSellers : newProducts}"/>

        <div class="product-grid">
            <c:choose>
                <c:when test="${not empty featuredList}">
                    <c:forEach var="p" items="${featuredList}">
                        <a class="product-card" href="${pageContext.request.contextPath}/product?id=${p.productID}">
                            <div class="product-image-wrap">
                                <span class="product-badge">Hot</span>
                                <img src="${pageContext.request.contextPath}/${p.image}"
                                     alt="${p.productName}"
                                     onerror="this.onerror=null; this.parentElement.innerHTML='&lt;div class=&quot;fallback-emoji&quot;&gt;🍬&lt;/div&gt;'"/>
                            </div>

                            <div class="product-body">
                                <h3 class="product-name">${p.productName}</h3>

                                <div class="product-price">
                                    <c:choose>
                                        <c:when test="${p.minPrice gt 0 and p.maxPrice gt 0 and p.minPrice ne p.maxPrice}">
                                            <fmt:formatNumber value="${p.minPrice}" type="number" groupingUsed="true"/>₫
                                            -
                                            <fmt:formatNumber value="${p.maxPrice}" type="number" groupingUsed="true"/>₫
                                        </c:when>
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
                                    <span>Đã bán ${p.soldCount}</span>
                                </div>
                            </div>
                        </a>
                    </c:forEach>
                </c:when>

                <c:otherwise>
                    <div class="empty-state">
                        <div class="empty-emoji">🍬</div>
                        <p>Đang cập nhật sản phẩm mới.</p>
                        <a href="${pageContext.request.contextPath}/products">Xem toàn bộ sản phẩm</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</section>

<section class="promo-band">
    <div class="container promo-inner">
        <div class="promo-text">
            <span class="promo-label">Ưu đãi hôm nay</span>
            <h3>Giảm 15% cho đơn hàng đầu tiên</h3>
            <p>Dùng mã <strong>NGOTNGAO</strong> khi thanh toán để nhận ưu đãi.</p>
        </div>
        <a class="btn btn-light btn-lg" href="${pageContext.request.contextPath}/products">Mua ngay</a>
    </div>
</section>

<section class="section section-features">
    <div class="container">
        <div class="section-head center">
            <div>
                <span class="section-kicker">Lý do chọn chúng tôi</span>
                <h2>Trải nghiệm mua sắm dễ chịu và an tâm</h2>
            </div>
        </div>

        <div class="feature-grid">
            <div class="feature-card">
                <div class="feature-icon">🚚</div>
                <h3>Giao hàng nhanh</h3>
                <p>Vận chuyển nhanh, đóng gói cẩn thận, giao toàn quốc.</p>
            </div>
            <div class="feature-card">
                <div class="feature-icon">✅</div>
                <h3>Chính hãng</h3>
                <p>Sản phẩm rõ nguồn gốc, đảm bảo chất lượng và an toàn.</p>
            </div>
            <div class="feature-card">
                <div class="feature-icon">💳</div>
                <h3>Thanh toán linh hoạt</h3>
                <p>Hỗ trợ COD, chuyển khoản và nhiều phương thức tiện lợi.</p>
            </div>
            <div class="feature-card">
                <div class="feature-icon">🎁</div>
                <h3>Phù hợp làm quà</h3>
                <p>Nhiều set quà đẹp mắt cho sinh nhật, lễ tết và sự kiện.</p>
            </div>
        </div>
    </div>
</section>

<% if (!isLoggedIn) { %>
<section class="cta-section">
    <div class="container cta-inner">
        <div>
            <span class="section-kicker light">Bắt đầu ngay</span>
            <h2>Tham gia để nhận ưu đãi và theo dõi đơn hàng dễ hơn</h2>
            <p>Đăng ký tài khoản miễn phí để mua sắm nhanh hơn và không bỏ lỡ khuyến mãi.</p>
        </div>

        <div class="cta-actions">
            <a class="btn btn-light btn-lg" href="${pageContext.request.contextPath}/register">Đăng ký miễn phí</a>
            <a class="btn btn-outline-light btn-lg" href="${pageContext.request.contextPath}/login">Đăng nhập</a>
        </div>
    </div>
</section>
<% } %>

<footer class="site-footer">
    <div class="container footer-grid">
        <div class="footer-brand">
            <div class="brand footer-logo">
                <span class="brand-icon">🍬</span>
                <span class="brand-text">
                    <strong>Bánh Kẹo</strong>
                    <small>Ngọt ngào mỗi ngày</small>
                </span>
            </div>
            <p>
                Tiệm bánh kẹo trực tuyến với phong cách hiện đại, sản phẩm đa dạng
                và trải nghiệm mua sắm tinh gọn, thân thiện.
            </p>
        </div>

        <div class="footer-col">
            <h4>Mua sắm</h4>
            <a href="${pageContext.request.contextPath}/products">Tất cả sản phẩm</a>
            <a href="${pageContext.request.contextPath}/cart">Giỏ hàng</a>
            <a href="${pageContext.request.contextPath}/products?sort=best_selling">Bán chạy</a>
        </div>

        <div class="footer-col">
            <h4>Tài khoản</h4>
            <% if (isLoggedIn) { %>
                <a href="<%= dashboardUrl %>">Trang của tôi</a>
                <a href="${pageContext.request.contextPath}/orders">Đơn hàng</a>
                <a href="${pageContext.request.contextPath}/address">Địa chỉ giao hàng</a>
                <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
            <% } else { %>
                <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
                <a href="${pageContext.request.contextPath}/register">Đăng ký</a>
            <% } %>
        </div>
    </div>

    <div class="footer-bottom">
        © 2025 Tiệm Bánh Kẹo Online – Thiết kế hiện đại, ngọt ngào và tinh tế.
    </div>
</footer>

<script>
    const contextPath = '${pageContext.request.contextPath}';
</script>
<script src="${pageContext.request.contextPath}/js/landing.js"></script>

</body>
</html>