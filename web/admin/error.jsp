<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Không có quyền truy cập</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/error.css">
</head>
<body>
<div class="card">
  <div class="icon">🚫</div>
  <h2>Không có quyền truy cập</h2>
  <p>Bạn không có quyền xem trang này. Vui lòng đăng nhập bằng tài khoản Admin hoặc Staff.</p>
  <a href="${pageContext.request.contextPath}/login">Đăng nhập lại</a>
</div>
</body>
</html>
