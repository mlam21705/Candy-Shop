<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="model.User"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>

<%
    User loginUser = (User) session.getAttribute("user");
    if (loginUser != null) {
        int r = loginUser.getRoleID();
        if (r == 1) {
            response.sendRedirect(request.getContextPath() + "/admin-control");
            return;
        }
        if (r == 3) {
            response.sendRedirect(request.getContextPath() + "/staff");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/landing");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>Đăng nhập - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/login.css?v=3">
</head>
<body>

<header>
  <a class="logo-h" href="${pageContext.request.contextPath}/landing">Bánh Kẹo</a>
  <div class="header-right">
    Bạn mới biết đến Bánh Kẹo?
    <a href="${pageContext.request.contextPath}/register">Đăng ký</a>
  </div>
</header>

<div class="body-area">
  <div class="card">
    <h1>Đăng nhập</h1>

    <c:if test="${param.registered == '1'}">
      <div class="msg-ok">Đăng ký thành công! Vui lòng đăng nhập.</div>
    </c:if>
    <c:if test="${not empty error}">
      <div class="msg-err">${error}</div>
    </c:if>

    <form action="${pageContext.request.contextPath}/login" method="post" autocomplete="on">
      <div class="form-group">
        <label>Tên đăng nhập / Email</label>
        <input type="text" name="usernameOrEmail"
               placeholder="Nhập tên đăng nhập hoặc email" required autofocus/>
      </div>
      <div class="form-group">
        <label>Mật khẩu</label>
        <input type="password" name="password" placeholder="Nhập mật khẩu" required/>
      </div>
      <button class="btn-submit" type="submit">ĐĂNG NHẬP</button>
    </form>

    <div class="form-footer">
      <a href="#">Quên mật khẩu</a>
      <span class="sep">|</span>
      <a href="#">Đăng nhập bằng SMS</a>
    </div>

    <div class="register-link">
      Bạn mới biết đến Bánh Kẹo?
      <a href="${pageContext.request.contextPath}/register">Đăng ký</a>
    </div>
  </div>
</div>

<footer>
  <a href="#">Chính sách bảo mật</a>
  <a href="#">Quy chế hoạt động</a>
  <a href="#">Chính sách vận chuyển</a>
  <a href="#">Chính sách trả hàng</a>
  <br/>
  <div style="margin-top:8px;">© 2025 BánhKẹo. Tất cả các quyền được bảo lưu.</div>
</footer>

</body>
</html>