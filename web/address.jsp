<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Địa chỉ của tôi - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/address.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;}
:root{--sp:#ee4d2d;--sp-dark:#c73e22;--bg:#f5f5f5;--border:#e8e8e8;--text:#222;--muted:#757575;}
body{font-family:'Roboto',sans-serif;background:var(--bg);}
nav{background:var(--sp);padding:10px 0;}
.nav-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;gap:20px;}
.logo{color:#fff;font-size:24px;font-weight:700;text-decoration:none;}
.wrap{max-width:1200px;margin:16px auto;padding:0 16px;display:flex;gap:14px;}
.sidebar{width:210px;flex-shrink:0;}
.menu-box{background:#fff;border:1px solid var(--border);border-radius:4px;overflow:hidden;}
.menu-section{padding:12px 16px 4px;font-size:12px;color:var(--muted);font-weight:700;text-transform:uppercase;}
.menu-link{display:block;padding:10px 16px;color:var(--text);text-decoration:none;font-size:14px;border-left:3px solid transparent;transition:.1s;}
.menu-link:hover{background:#fff5f3;color:var(--sp);}
.menu-link.active{border-left-color:var(--sp);color:var(--sp);background:#fff5f3;font-weight:500;}
.main{flex:1;background:#fff;border:1px solid var(--border);border-radius:4px;overflow:hidden;}
.main-head{padding:16px 22px;border-bottom:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;}
.main-head h2{font-size:17px;font-weight:700;color:var(--text);}
.btn-add{background:var(--sp);color:#fff;text-decoration:none;padding:9px 18px;border-radius:2px;font-size:13px;font-weight:500;}
.btn-add:hover{background:var(--sp-dark);}
.main-body{padding:0;}
.msg-ok{background:#f6ffed;border:1px solid #b7eb8f;color:#389e0d;padding:10px 14px;font-size:13px;border-bottom:1px solid var(--border);}
.msg-err{background:#fff1f0;border:1px solid #ffa39e;color:#cf1322;padding:10px 14px;font-size:13px;border-bottom:1px solid var(--border);}
.empty{text-align:center;padding:48px;color:var(--muted);}
.addr-item{display:flex;align-items:flex-start;gap:20px;padding:18px 22px;border-bottom:1px solid var(--border);}
.addr-item:last-child{border-bottom:none;}
.addr-info{flex:1;}
.addr-name{font-size:15px;font-weight:600;color:var(--text);margin-bottom:4px;display:flex;align-items:center;gap:10px;}
.addr-phone{font-size:13px;color:var(--muted);margin-bottom:6px;}
.addr-line{font-size:14px;color:#555;line-height:1.5;}
.badge-default{display:inline-block;border:1px solid var(--sp);color:var(--sp);font-size:11px;font-weight:600;padding:2px 8px;border-radius:2px;}
.addr-actions{display:flex;flex-direction:column;align-items:flex-end;gap:10px;min-width:180px;}
.action-links{display:flex;gap:6px;align-items:center;}
.action-links a,.action-links button{font-size:13px;color:var(--sp);background:none;border:none;cursor:pointer;text-decoration:none;padding:0;font-family:'Roboto',sans-serif;}
.action-links a:hover,.action-links button:hover{text-decoration:underline;}
.action-links .sep{color:var(--border);}
.btn-default{background:#fff;border:1px solid var(--border);padding:7px 14px;border-radius:2px;font-size:13px;cursor:pointer;font-family:'Roboto',sans-serif;color:var(--text);transition:.1s;}
.btn-default:hover{border-color:var(--sp);color:var(--sp);}
.btn-default:disabled{opacity:.4;cursor:not-allowed;}
</style>
</head>
<body>
<nav>
  <div class="nav-inner">
    <a class="logo" href="${pageContext.request.contextPath}/">Bánh Kẹo</a>
  </div>
</nav>

<div class="wrap">
  <div class="sidebar">
    <div class="menu-box">
      <div class="menu-section">Quản lý tài khoản</div>
      <a class="menu-link" href="${pageContext.request.contextPath}/account">Hồ sơ của tôi</a>
      <a class="menu-link active" href="${pageContext.request.contextPath}/address">Địa chỉ</a>
      <a class="menu-link" href="${pageContext.request.contextPath}/change-password">Đổi mật khẩu</a>
      <div class="menu-section">Đơn hàng</div>
      <a class="menu-link" href="${pageContext.request.contextPath}/orders">Đơn mua</a>
      <div class="menu-section">Khác</div>
      <a class="menu-link" href="${pageContext.request.contextPath}/logout.jsp">Đăng xuất</a>
    </div>
  </div>

  <div class="main">
    <div class="main-head">
      <h2>Địa chỉ của tôi</h2>
      <a class="btn-add" href="${pageContext.request.contextPath}/address-form?mode=add">+ Thêm địa chỉ mới</a>
    </div>
    <div class="main-body">
      <c:if test="${not empty sessionScope.errorAddress}">
        <div class="msg-err">${sessionScope.errorAddress}</div>
        <c:remove var="errorAddress" scope="session"/>
      </c:if>
      <c:if test="${not empty sessionScope.successAddress}">
        <div class="msg-ok">✓ ${sessionScope.successAddress}</div>
        <c:remove var="successAddress" scope="session"/>
      </c:if>

      <c:if test="${empty addresses}">
        <div class="empty">
          <div style="font-size:44px;margin-bottom:12px;">📍</div>
          <p>Bạn chưa có địa chỉ nào. Hãy thêm địa chỉ mới!</p>
        </div>
      </c:if>

      <c:forEach var="a" items="${addresses}">
        <div class="addr-item">
          <div class="addr-info">
            <div class="addr-name">
              ${a.fullName}
              <c:if test="${a.defaultAddr}">
                <span class="badge-default">Mặc định</span>
              </c:if>
            </div>
            <div class="addr-phone">${a.phone}</div>
            <div class="addr-line">${a.addressLine}</div>
          </div>
          <div class="addr-actions">
            <div class="action-links">
              <a href="${pageContext.request.contextPath}/address-form?mode=edit&id=${a.addressID}">Cập nhật</a>
              <span class="sep">|</span>
              <form method="post" action="${pageContext.request.contextPath}/address" style="display:inline"
                    onsubmit="return confirm('Xóa địa chỉ này?')">
                <input type="hidden" name="action" value="delete"/>
                <input type="hidden" name="id" value="${a.addressID}"/>
                <button type="submit">Xóa</button>
              </form>
            </div>
            <c:choose>
              <c:when test="${a.defaultAddr}">
                <button class="btn-default" disabled>Địa chỉ mặc định</button>
              </c:when>
              <c:otherwise>
                <form method="post" action="${pageContext.request.contextPath}/address">
                  <input type="hidden" name="action" value="setDefault"/>
                  <input type="hidden" name="id" value="${a.addressID}"/>
                  <button class="btn-default" type="submit">Thiết lập mặc định</button>
                </form>
              </c:otherwise>
            </c:choose>
          </div>
        </div>
      </c:forEach>
    </div>
  </div>
</div>
</body>
</html>
