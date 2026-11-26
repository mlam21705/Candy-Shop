<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Đơn hàng của tôi - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/orders.css">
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
.nav-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;gap:20px;}
.logo{color:#fff;font-size:24px;font-weight:700;text-decoration:none;}
.nav-r{margin-left:auto;display:flex;gap:12px;}
.nav-r a{color:#fff;text-decoration:none;font-size:13px;}

.wrap{max-width:1200px;margin:16px auto;padding:0 16px;display:flex;gap:14px;}

/* SIDEBAR */
.sidebar{width:210px;flex-shrink:0;}
.user-box{
  background:#fff;border:1px solid var(--border);border-radius:4px;
  padding:16px;display:flex;align-items:center;gap:12px;margin-bottom:10px;
}
.avatar-sm{
  width:44px;height:44px;border-radius:50%;background:var(--sp);color:#fff;
  font-size:18px;font-weight:700;display:flex;align-items:center;justify-content:center;
}
.user-name{font-size:14px;font-weight:600;}
.user-edit{font-size:12px;color:var(--muted);}
.menu-box{background:#fff;border:1px solid var(--border);border-radius:4px;overflow:hidden;}
.menu-section{
  padding:12px 16px 4px;font-size:12px;color:var(--muted);
  font-weight:700;text-transform:uppercase;letter-spacing:.5px;
}
.menu-link{
  display:block;padding:10px 16px;color:var(--text);text-decoration:none;
  font-size:14px;border-left:3px solid transparent;transition:.15s;
}
.menu-link:hover{background:#fff5f3;color:var(--sp);}
.menu-link.active{border-left-color:var(--sp);color:var(--sp);background:#fff5f3;font-weight:500;}

/* MAIN */
.main{flex:1;}

/* TABS */
.tabs{
  background:#fff;border:1px solid var(--border);border-bottom:none;
  border-radius:4px 4px 0 0;display:flex;overflow-x:auto;
}
.tab{
  display:block;
  padding:14px 20px;
  font-size:14px;
  color:var(--muted);
  text-decoration:none;
  border-bottom:2px solid transparent;
  white-space:nowrap;
}
.tab:hover{color:var(--sp);background:#fffaf9;}
.tab.active{color:var(--sp);border-bottom-color:var(--sp);font-weight:600;}

/* SEARCH */
.search-form{
  background:#fff5f3;
  padding:12px 18px;
  border:1px solid var(--border);
  border-top:none;
  border-bottom:1px solid var(--border);
  display:flex;
  gap:10px;
  align-items:center;
  flex-wrap:wrap;
}
.search-icon{
  font-size:18px;
  color:var(--muted);
  line-height:1;
}
.search-input{
  flex:1;
  min-width:260px;
  border:none;
  outline:none;
  background:transparent;
  font-size:13px;
  font-family:'Roboto',sans-serif;
  color:var(--text);
}
.search-input::placeholder{
  color:#999;
}
.search-btn{
  background:#fff;
  border:1px solid var(--border);
  padding:8px 14px;
  border-radius:2px;
  cursor:pointer;
  font-size:13px;
}
.search-btn:hover{border-color:#aaa;}

/* ORDER CARD */
.order-card{
  background:#fff;border:1px solid var(--border);border-radius:4px;
  margin-bottom:10px;overflow:hidden;
}
.order-top{
  display:flex;justify-content:space-between;align-items:center;
  padding:14px 18px;border-bottom:1px solid #f5f5f5;
}
.order-id{font-size:13px;color:var(--muted);}
.order-id b{color:var(--text);}
.status-badge{
  font-size:12px;font-weight:700;padding:5px 12px;border-radius:20px;text-transform:uppercase;
}
.status-Pending{background:#fff7e6;color:#d46b08;}
.status-Processing{background:#e6f4ff;color:#1677ff;}
.status-Shipped{background:#e6fffb;color:#08979c;}
.status-Delivered{background:#f6ffed;color:#389e0d;}
.status-Cancelled{background:#fff1f0;color:#cf1322;}
.status-Bomb{background:#fff1f0;color:#cf1322;}

.order-meta{
  padding:12px 18px;background:#fafafa;font-size:13px;color:var(--muted);
  display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;
}
.order-desc{
  padding:10px 18px;font-size:13px;color:var(--muted);
  border-top:1px solid #f5f5f5;
}

/* ORDER ITEMS */
.order-items{
  border-top:1px solid #f0f0f0;
  border-bottom:1px solid #f0f0f0;
  background:#fff;
}
.order-item-row{
  display:flex;
  justify-content:space-between;
  align-items:center;
  gap:16px;
  padding:14px 18px;
  border-bottom:1px solid #f5f5f5;
}
.order-item-row:last-child{
  border-bottom:none;
}
.item-left{
  display:flex;
  align-items:center;
  gap:12px;
  flex:1;
  min-width:0;
}
.item-thumb{
  width:72px;
  height:72px;
  object-fit:cover;
  border:1px solid #eee;
  border-radius:6px;
  background:#fff;
  flex-shrink:0;
}
.item-info{
  min-width:0;
}
.item-name{
  font-size:15px;
  font-weight:500;
  color:var(--text);
  line-height:1.4;
  margin-bottom:4px;
}
.item-variant,
.item-qty,
.item-unit-price{
  font-size:13px;
  color:var(--muted);
  line-height:1.5;
}
.item-right{
  min-width:130px;
  text-align:right;
}
.item-subtotal{
  font-size:16px;
  font-weight:600;
  color:var(--sp);
}

.order-footer{
  display:flex;justify-content:space-between;align-items:center;
  padding:12px 18px;border-top:1px solid #f5f5f5;gap:12px;flex-wrap:wrap;
}
.order-total{font-size:14px;}
.order-total b{font-size:17px;color:var(--sp);}
.order-actions{display:flex;gap:8px;align-items:center;flex-wrap:wrap;}

.btn{
  padding:8px 18px;border-radius:2px;font-size:13px;font-weight:500;
  cursor:pointer;border:none;text-decoration:none;display:inline-block;
  font-family:'Roboto',sans-serif;
}
.btn-outline{background:#fff;border:1px solid var(--border);color:var(--text);}
.btn-outline:hover{border-color:#aaa;}
.btn-cancel{background:#fff;border:1px solid #d9534f;color:#d9534f;}
.btn-cancel:hover{background:#fff5f5;}
.btn-primary{background:var(--sp);color:#fff;}
.btn-primary:hover{background:var(--sp-dark);}

.empty-box{
  background:#fff;border:1px solid var(--border);border-radius:4px;
  padding:60px;text-align:center;
}

@media (max-width: 992px){
  .wrap{flex-direction:column;}
  .sidebar{width:100%;}
}

@media (max-width: 768px){
  .order-item-row{
    flex-direction:column;
    align-items:flex-start;
  }
  .item-right{
    width:100%;
    min-width:unset;
    text-align:left;
    padding-left:84px;
  }
}
</style>
</head>
<body>
<nav>
  <div class="nav-inner">
    <a class="logo" href="${pageContext.request.contextPath}/landing">Bánh Kẹo</a>
    <div class="nav-r">
      <a href="${pageContext.request.contextPath}/products">Mua sắm</a>
      <a href="${pageContext.request.contextPath}/cart">Giỏ hàng</a>
    </div>
  </div>
</nav>

<div class="wrap">
  <div class="sidebar">
    <div class="user-box">
      <div class="avatar-sm">U</div>
      <div>
        <div class="user-name">Tài khoản</div>
        <div class="user-edit">✏ Sửa hồ sơ</div>
      </div>
    </div>

    <div class="menu-box">
      <div class="menu-section">Quản lý tài khoản</div>
      <a class="menu-link" href="${pageContext.request.contextPath}/account">Hồ sơ của tôi</a>
      <a class="menu-link" href="${pageContext.request.contextPath}/address">Địa chỉ</a>
      <a class="menu-link" href="${pageContext.request.contextPath}/change-password">Đổi mật khẩu</a>

      <div class="menu-section">Đơn hàng</div>
      <a class="menu-link active" href="${pageContext.request.contextPath}/orders">Đơn mua</a>
      <a class="menu-link" href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
    </div>
  </div>

  <div class="main">
    <c:set var="selectedStatus" value="${empty selectedStatus ? 'all' : selectedStatus}" />
    <c:set var="keywordValue" value="${empty keyword ? '' : keyword}" />

    <div class="tabs">
      <a class="tab ${selectedStatus == 'all' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/orders?status=all&keyword=${keywordValue}">Tất cả</a>

      <a class="tab ${selectedStatus == 'pending' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/orders?status=pending&keyword=${keywordValue}">Chờ xác nhận</a>

      <a class="tab ${selectedStatus == 'processing' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/orders?status=processing&keyword=${keywordValue}">Đang xử lý</a>

      <a class="tab ${selectedStatus == 'shipping' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/orders?status=shipping&keyword=${keywordValue}">Đang giao</a>

      <a class="tab ${selectedStatus == 'delivered' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/orders?status=delivered&keyword=${keywordValue}">Đã giao</a>

      <a class="tab ${selectedStatus == 'cancelled' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/orders?status=cancelled&keyword=${keywordValue}">Đã hủy</a>
    </div>

    <form class="search-form" method="get" action="${pageContext.request.contextPath}/orders">
      <input type="hidden" name="status" value="${selectedStatus}" />
      <span class="search-icon">🔍</span>
      <input class="search-input"
             type="text"
             name="keyword"
             value="${keywordValue}"
             placeholder="Tìm theo mã đơn hoặc tên sản phẩm"/>
      <button class="search-btn" type="submit">Tìm</button>
    </form>

    <c:if test="${empty orders}">
      <div class="empty-box">
        <div style="font-size:60px;margin-bottom:16px;">📦</div>
        <h3 style="font-size:16px;margin-bottom:8px;">Không có đơn hàng phù hợp</h3>
        <p style="font-size:14px;color:var(--muted);margin-bottom:20px;">Thử đổi từ khóa tìm kiếm hoặc mua sắm thêm sản phẩm mới.</p>
        <a href="${pageContext.request.contextPath}/products"
           style="display:inline-block;background:var(--sp);color:#fff;padding:12px 28px;border-radius:2px;text-decoration:none;font-size:14px;font-weight:500;">
          Mua ngay
        </a>
      </div>
    </c:if>

    <c:forEach var="o" items="${orders}">
      <c:set var="st" value="${o.status}" />

      <div class="order-card">
        <div class="order-top">
          <span class="order-id">
            Mã đơn: <b>#${not empty o.orderCode ? o.orderCode : o.orderID}</b>
          </span>

          <span class="status-badge
            ${st == 'Pending' ? 'status-Pending' : ''}
            ${st == 'Processing' || st == 'Approved' || st == 'Confirmed' ? 'status-Processing' : ''}
            ${st == 'Shipped' ? 'status-Shipped' : ''}
            ${st == 'Delivered' || st == 'Completed' ? 'status-Delivered' : ''}
            ${st == 'Cancelled' ? 'status-Cancelled' : ''}
            ${st == 'Bomb' ? 'status-Bomb' : ''}">
            <c:choose>
              <c:when test="${st == 'Pending'}">Chờ xác nhận</c:when>
              <c:when test="${st == 'Processing' || st == 'Approved' || st == 'Confirmed'}">Đang xử lý</c:when>
              <c:when test="${st == 'Shipped'}">Đang giao</c:when>
              <c:when test="${st == 'Delivered'}">Đã giao</c:when>
              <c:when test="${st == 'Completed'}">Hoàn tất</c:when>
              <c:when test="${st == 'Cancelled'}">Đã hủy</c:when>
              <c:when test="${st == 'Bomb'}">Bom hàng</c:when>
              <c:otherwise>${st}</c:otherwise>
            </c:choose>
          </span>
        </div>

        <div class="order-meta">
          <span>
            📅 Ngày đặt:
            <fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy HH:mm"/>
          </span>
          <span>
            💳 Thanh toán:
            <c:choose>
              <c:when test="${o.paymentMethod == 'BANK_TRANSFER'}">Chuyển khoản</c:when>
              <c:when test="${not empty o.paymentMethod}">${o.paymentMethod}</c:when>
              <c:otherwise>COD</c:otherwise>
            </c:choose>
          </span>
        </div>

        <div class="order-desc">
          <c:choose>
            <c:when test="${st == 'Pending'}">Đơn hàng đang chờ shop xác nhận.</c:when>
            <c:when test="${st == 'Processing' || st == 'Approved' || st == 'Confirmed'}">Đơn hàng đang được chuẩn bị.</c:when>
            <c:when test="${st == 'Shipped'}">Đơn hàng đang trên đường giao đến bạn.</c:when>
            <c:when test="${st == 'Delivered' || st == 'Completed'}">Đơn hàng đã được giao thành công.</c:when>
            <c:when test="${st == 'Cancelled'}">Đơn hàng đã bị hủy.</c:when>
            <c:when test="${st == 'Bomb'}">Đơn hàng được đánh dấu bom hàng.</c:when>
            <c:otherwise>Trạng thái đơn hàng đang được cập nhật.</c:otherwise>
          </c:choose>
        </div>

        <c:if test="${not empty o.items}">
          <div class="order-items">
            <c:forEach var="item" items="${o.items}">
              <div class="order-item-row">
                <div class="item-left">
                  <img src="${pageContext.request.contextPath}/${item.image}"
                       alt="${item.productName}"
                       class="item-thumb"/>

                  <div class="item-info">
                    <div class="item-name">${item.productName}</div>

                    <div class="item-variant">
                      Phân loại:
                      <c:choose>
                        <c:when test="${not empty item.flavor}">${item.flavor}</c:when>
                        <c:otherwise>Mặc định</c:otherwise>
                      </c:choose>
                    </div>

                    <div class="item-qty">x${item.quantity}</div>

                    <div class="item-unit-price">
                      Đơn giá:
                      <fmt:formatNumber value="${item.unitPrice}" type="number" groupingUsed="true"/>₫
                    </div>
                  </div>
                </div>

                <div class="item-right">
                  <div class="item-subtotal">
                    <fmt:formatNumber value="${item.lineTotal}" type="number" groupingUsed="true"/>₫
                  </div>
                </div>
              </div>
            </c:forEach>
          </div>
        </c:if>

        <div class="order-footer">
          <div class="order-total">
            Thành tiền:
            <b><fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true"/>₫</b>
          </div>

          <div class="order-actions">
            <a class="btn btn-outline"
               href="${pageContext.request.contextPath}/order-detail?orderId=${o.orderID}">
              Chi tiết
            </a>

            <c:if test="${o.status == 'Pending'}">
              <form method="post" action="${pageContext.request.contextPath}/orders" style="display:inline">
                <input type="hidden" name="action" value="cancel"/>
                <input type="hidden" name="orderId" value="${o.orderID}"/>
                <button class="btn btn-cancel" type="submit"
                        onclick="return confirm('Hủy đơn hàng này?')">
                  Hủy đơn
                </button>
              </form>
            </c:if>

            <a class="btn btn-primary" href="${pageContext.request.contextPath}/products">
              Mua lại
            </a>
          </div>
        </div>
      </div>
    </c:forEach>
  </div>
</div>
</body>
</html>