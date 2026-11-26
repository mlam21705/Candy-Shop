<%@taglib prefix="c" uri="jakarta.tags.core"%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>Đăng ký - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/register.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;}
:root{--sp:#ee4d2d;--sp-dark:#c73e22;--bg:#f5f5f5;--border:#e8e8e8;--text:#222;--muted:#757575;}
body{font-family:'Roboto',sans-serif;background:var(--sp);min-height:100vh;display:flex;flex-direction:column;}
header{background:var(--sp);padding:14px 24px;display:flex;align-items:center;justify-content:space-between;}
.logo-h{color:#fff;font-size:26px;font-weight:700;text-decoration:none;letter-spacing:-0.5px;}
.header-right{color:rgba(255,255,255,.85);font-size:13px;}
.header-right a{color:#fff;text-decoration:none;margin-left:10px;}
.header-right a:hover{text-decoration:underline;}
.body-area{flex:1;display:flex;align-items:center;justify-content:center;padding:32px 16px;}
.card{background:#fff;border-radius:4px;padding:32px 40px;width:100%;max-width:440px;box-shadow:0 4px 16px rgba(0,0,0,.1);}
.card h1{font-size:20px;font-weight:500;color:var(--text);margin-bottom:20px;}
.form-group{margin-bottom:14px;position:relative;}
.form-group label{position:absolute;top:-9px;left:10px;background:#fff;padding:0 4px;font-size:12px;color:var(--muted);}
.form-group input{
  width:100%;padding:12px 14px;border:1px solid var(--border);border-radius:2px;
  font-size:14px;font-family:'Roboto',sans-serif;outline:none;transition:.2s;
}
.form-group input:focus{border-color:var(--sp);box-shadow:0 0 0 2px rgba(238,77,45,.15);}
.form-group input.error{border-color:#ff4d4f;}
.form-group input::placeholder{color:#bbb;}
.row{display:grid;grid-template-columns:1fr 1fr;gap:12px;}
.msg-err{background:#fff1f0;border:1px solid #ffa39e;color:#cf1322;padding:9px 12px;border-radius:2px;font-size:13px;margin-bottom:14px;}
.btn-submit{
  width:100%;padding:12px;border:none;border-radius:2px;
  background:var(--sp);color:#fff;font-size:15px;font-weight:500;
  cursor:pointer;transition:.15s;font-family:'Roboto',sans-serif;
}
.btn-submit:hover{background:var(--sp-dark);}
.terms{font-size:12px;color:var(--muted);text-align:center;margin-top:12px;line-height:1.5;}
.terms a{color:var(--sp);}
.login-link{text-align:center;margin-top:18px;font-size:14px;color:var(--muted);padding-top:18px;border-top:1px solid var(--border);}
.login-link a{color:var(--sp);text-decoration:none;font-weight:500;}
footer{background:#fff;padding:16px 24px;text-align:center;font-size:12px;color:var(--muted);}
footer a{color:var(--muted);text-decoration:none;margin:0 8px;}
</style>
</head>
<body>

<header>
  <a class="logo-h" href="${pageContext.request.contextPath}/">Bánh Kẹo</a>
  <div class="header-right">
    Đã có tài khoản?
    <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
  </div>
</header>

<div class="body-area">
  <div class="card">
    <h1>Đăng ký</h1>

    <c:if test="${not empty error}">
      <div class="msg-err">${error}</div>
    </c:if>

    <form action="${pageContext.request.contextPath}/register" method="post" autocomplete="on">
      <div class="form-group">
        <label>Họ và tên</label>
        <input type="text" name="fullName" placeholder="Nguyễn Văn A" required/>
      </div>
      <div class="row">
        <div class="form-group">
          <label>Tên đăng nhập</label>
          <input type="text" name="userName" placeholder="banhkeo123" required/>
        </div>
        <div class="form-group">
          <label>Email</label>
          <input type="email" name="email" placeholder="email@gmail.com" required/>
        </div>
      </div>
      <div class="form-group">
        <label>Mật khẩu</label>
        <input type="password" name="password" placeholder="Ít nhất 6 ký tự" required/>
      </div>
      <div class="form-group">
        <label>Xác nhận mật khẩu</label>
        <input type="password" name="confirm" placeholder="Nhập lại mật khẩu" required/>
      </div>

      <button class="btn-submit" type="submit">ĐĂNG KÝ</button>
    </form>

    <div class="terms">
      Bằng việc đăng ký, bạn đã đồng ý với
      <a href="#">Điều khoản dịch vụ</a> &amp; <a href="#">Chính sách bảo mật</a> của BánhKẹo.
    </div>

    <div class="login-link">
      Đã có tài khoản?
      <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
    </div>
  </div>
</div>

<footer>
  <a href="#">Chính sách bảo mật</a>
  <a href="#">Quy chế hoạt động</a>
  <a href="#">Chính sách vận chuyển</a>
  <div style="margin-top:8px;">© 2025 BánhKẹo. Tất cả các quyền được bảo lưu.</div>
</footer>
</body>
</html>
