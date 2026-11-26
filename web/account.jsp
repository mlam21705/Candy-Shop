<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<%@taglib prefix="fn" uri="jakarta.tags.functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Hồ sơ của tôi - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/account.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;}
:root{--sp:#ee4d2d;--sp-dark:#c73e22;--bg:#f5f5f5;--border:#e8e8e8;--text:#222;--muted:#757575;}
body{font-family:'Roboto',sans-serif;background:var(--bg);}
nav{background:var(--sp);padding:10px 0;}
.nav-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;gap:20px;}
.logo{color:#fff;font-size:24px;font-weight:700;text-decoration:none;}
.nav-r{margin-left:auto;display:flex;gap:12px;}
.nav-r a{color:#fff;text-decoration:none;font-size:13px;}
.wrap{max-width:1200px;margin:16px auto;padding:0 16px;display:flex;gap:14px;}
/* SIDEBAR */
.sidebar{width:210px;flex-shrink:0;}
.user-box{background:#fff;border:1px solid var(--border);border-radius:4px;padding:16px;display:flex;align-items:center;gap:12px;margin-bottom:10px;}
.avatar-lg{
  width:52px;height:52px;border-radius:50%;
  background:linear-gradient(135deg,var(--sp),#f08c6c);
  color:#fff;font-size:20px;font-weight:700;
  display:flex;align-items:center;justify-content:center;flex-shrink:0;
}
.user-name{font-size:14px;font-weight:600;margin-bottom:2px;}
.user-edit{font-size:12px;color:var(--muted);}
.menu-box{background:#fff;border:1px solid var(--border);border-radius:4px;overflow:hidden;}
.menu-section{padding:12px 16px 4px;font-size:12px;color:var(--muted);font-weight:700;text-transform:uppercase;letter-spacing:.5px;}
.menu-link{display:block;padding:10px 16px;color:var(--text);text-decoration:none;font-size:14px;border-left:3px solid transparent;transition:.1s;}
.menu-link:hover{background:#fff5f3;color:var(--sp);}
.menu-link.active{border-left-color:var(--sp);color:var(--sp);background:#fff5f3;font-weight:500;}
/* MAIN */
.main{flex:1;background:#fff;border:1px solid var(--border);border-radius:4px;overflow:hidden;}
.main-head{padding:16px 22px;border-bottom:1px solid var(--border);}
.main-head h2{font-size:18px;font-weight:700;color:var(--text);margin-bottom:4px;}
.main-head p{font-size:13px;color:var(--muted);}
.main-body{padding:22px;}
.msg-ok{background:#f6ffed;border:1px solid #b7eb8f;color:#389e0d;padding:10px 14px;border-radius:2px;margin-bottom:16px;font-size:13px;}
.msg-err{background:#fff1f0;border:1px solid #ffa39e;color:#cf1322;padding:10px 14px;border-radius:2px;margin-bottom:16px;font-size:13px;}
/* FORM */
.form-grid{display:grid;grid-template-columns:1fr 1fr;gap:18px 24px;margin-bottom:22px;}
.field-group{display:flex;flex-direction:column;gap:6px;}
.field-group label{font-size:13px;font-weight:500;color:var(--text);}
.field-group input{
  padding:10px 12px;border:1px solid var(--border);border-radius:2px;
  font-size:14px;font-family:'Roboto',sans-serif;outline:none;transition:.2s;
}
.field-group input:focus{border-color:var(--sp);}
.field-group input[readonly]{background:#fafafa;color:var(--muted);cursor:not-allowed;}
.btn-save{
  background:var(--sp);color:#fff;border:none;
  padding:10px 28px;border-radius:2px;font-size:14px;font-weight:500;
  cursor:pointer;font-family:'Roboto',sans-serif;transition:.15s;
}
.btn-save:hover{background:var(--sp-dark);}
</style>
</head>
<body>
<nav>
  <div class="nav-inner">
    <a class="logo" href="${pageContext.request.contextPath}/">Bánh Kẹo</a>
    <div class="nav-r">
      <a href="${pageContext.request.contextPath}/products">Mua sắm</a>
      <a href="${pageContext.request.contextPath}/cart">Giỏ hàng</a>
    </div>
  </div>
</nav>

<div class="wrap">
  <!-- SIDEBAR -->
  <div class="sidebar">
    <div class="user-box">
      <div class="avatar-lg">
        <c:choose>
          <c:when test="${not empty user.fullName}">${fn:toUpperCase(fn:substring(user.fullName,0,1))}</c:when>
          <c:otherwise>U</c:otherwise>
        </c:choose>
      </div>
      <div>
        <div class="user-name">${user.fullName}</div>
        <div class="user-edit">${user.email}</div>
      </div>
    </div>
    <div class="menu-box">
      <div class="menu-section">Quản lý tài khoản</div>
      <a class="menu-link active" href="${pageContext.request.contextPath}/account">Hồ sơ của tôi</a>
      <a class="menu-link" href="${pageContext.request.contextPath}/address">Địa chỉ</a>
      <a class="menu-link" href="${pageContext.request.contextPath}/change-password">Đổi mật khẩu</a>
      <div class="menu-section">Đơn hàng</div>
      <a class="menu-link" href="${pageContext.request.contextPath}/orders">Đơn mua</a>
      <div class="menu-section">Khác</div>
      <a class="menu-link" href="${pageContext.request.contextPath}/logout.jsp">Đăng xuất</a>
    </div>
  </div>

  <!-- MAIN -->
  <div class="main">
    <div class="main-head">
      <h2>Hồ sơ của tôi</h2>
      <p>Quản lý thông tin hồ sơ để bảo mật tài khoản</p>
    </div>
    <div class="main-body">
      <c:if test="${not empty sessionScope.errorProfile}">
        <div class="msg-err">${sessionScope.errorProfile}</div>
        <c:remove var="errorProfile" scope="session"/>
      </c:if>
      <c:if test="${not empty sessionScope.successProfile}">
        <div class="msg-ok">✓ ${sessionScope.successProfile}</div>
        <c:remove var="successProfile" scope="session"/>
      </c:if>

      <form method="post" action="${pageContext.request.contextPath}/account-update">
        <div class="form-grid">
          <div class="field-group">
            <label>Họ và tên</label>
            <input type="text" name="fullName" value="${user.fullName}" placeholder="Nhập họ tên"/>
          </div>
          <div class="field-group">
            <label>Tên đăng nhập</label>
            <input type="text" name="username" value="${user.userName}" readonly title="Không thể thay đổi"/>
          </div>
          <div class="field-group">
            <label>Email</label>
            <input type="email" name="email" value="${user.email}" readonly title="Không thể thay đổi"/>
          </div>
          <div class="field-group">
            <label>Số điện thoại</label>
            <input type="text" name="phone" value="${user.phone}" placeholder="09xxxxxxxx"/>
          </div>
        </div>
        <button type="submit" class="btn-save">Lưu thay đổi</button>
      </form>
    </div>
  </div>
</div>
</body>
</html>
