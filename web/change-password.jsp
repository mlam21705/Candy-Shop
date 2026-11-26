<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Đổi mật khẩu - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/change-password.css">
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
.main-head{padding:16px 22px;border-bottom:1px solid var(--border);}
.main-head h2{font-size:18px;font-weight:700;margin-bottom:4px;}
.main-head p{font-size:13px;color:var(--muted);}
.main-body{padding:24px;max-width:480px;}
.msg-ok{background:#f6ffed;border:1px solid #b7eb8f;color:#389e0d;padding:10px 14px;border-radius:2px;margin-bottom:16px;font-size:13px;}
.msg-err{background:#fff1f0;border:1px solid #ffa39e;color:#cf1322;padding:10px 14px;border-radius:2px;margin-bottom:16px;font-size:13px;}
.field{margin-bottom:16px;}
.field label{display:block;font-size:13px;font-weight:500;color:var(--text);margin-bottom:6px;}
.field input{
  width:100%;padding:10px 12px;border:1px solid var(--border);border-radius:2px;
  font-size:14px;font-family:'Roboto',sans-serif;outline:none;transition:.2s;
}
.field input:focus{border-color:var(--sp);}
.field .hint{font-size:12px;color:var(--muted);margin-top:4px;}
.btn-save{
  background:var(--sp);color:#fff;border:none;
  padding:11px 28px;border-radius:2px;font-size:14px;font-weight:500;
  cursor:pointer;font-family:'Roboto',sans-serif;margin-top:6px;
}
.btn-save:hover{background:var(--sp-dark);}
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
      <a class="menu-link" href="${pageContext.request.contextPath}/address">Địa chỉ</a>
      <a class="menu-link active" href="${pageContext.request.contextPath}/change-password">Đổi mật khẩu</a>
      <div class="menu-section">Đơn hàng</div>
      <a class="menu-link" href="${pageContext.request.contextPath}/orders">Đơn mua</a>
      <div class="menu-section">Khác</div>
      <a class="menu-link" href="${pageContext.request.contextPath}/logout.jsp">Đăng xuất</a>
    </div>
  </div>

  <div class="main">
    <div class="main-head">
      <h2>Đổi mật khẩu</h2>
      <p>Để bảo mật tài khoản, vui lòng không chia sẻ mật khẩu cho người khác</p>
    </div>
    <div class="main-body">
      <c:if test="${not empty sessionScope.errorPassword}">
        <div class="msg-err">${sessionScope.errorPassword}</div>
        <c:remove var="errorPassword" scope="session"/>
      </c:if>
      <c:if test="${not empty sessionScope.successPassword}">
        <div class="msg-ok">✓ ${sessionScope.successPassword}</div>
        <c:remove var="successPassword" scope="session"/>
      </c:if>

      <form method="post" action="${pageContext.request.contextPath}/change-password">
        <div class="field">
          <label>Mật khẩu hiện tại</label>
          <input type="password" name="oldPassword" placeholder="Nhập mật khẩu hiện tại" required/>
        </div>
        <div class="field">
          <label>Mật khẩu mới</label>
          <input type="password" name="newPassword" placeholder="Ít nhất 6 ký tự" required/>
          <div class="hint">Mật khẩu phải có ít nhất 6 ký tự</div>
        </div>
        <div class="field">
          <label>Xác nhận mật khẩu mới</label>
          <input type="password" name="confirmPassword" placeholder="Nhập lại mật khẩu mới" required/>
        </div>
        <button type="submit" class="btn-save">Xác nhận</button>
      </form>
    </div>
  </div>
</div>
</body>
</html>
