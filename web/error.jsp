<%@ page contentType="text/html; charset=UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Lỗi hệ thống</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/error.css">
<style>
body{margin:0;font-family:'Segoe UI',sans-serif;background:#f0f2f5;display:flex;align-items:center;justify-content:center;min-height:100vh;}
.card{background:#fff;border-radius:8px;padding:48px 56px;text-align:center;box-shadow:0 4px 24px rgba(0,0,0,.08);max-width:480px;}
.icon{font-size:64px;margin-bottom:16px;}
h2{font-size:22px;color:#c62828;margin-bottom:10px;}
p{font-size:13px;color:#666;margin-bottom:8px;}
.err-detail{background:#fff5f5;border:1px solid #ffcdd2;border-radius:4px;padding:10px 14px;font-size:12px;color:#b71c1c;text-align:left;margin-bottom:20px;word-break:break-all;}
a{display:inline-block;padding:10px 24px;background:#1a1a2e;color:#fff;text-decoration:none;border-radius:4px;font-size:14px;}
a:hover{background:#e94560;}
</style>
</head>
<body>
<div class="card">
  <div class="icon">⚠️</div>
  <h2>Có lỗi xảy ra</h2>
  <p>Hệ thống gặp sự cố. Vui lòng thử lại sau.</p>
  <% if (exception != null) { %>
    <div class="err-detail">${pageContext.exception.message}</div>
  <% } %>
  <a href="${pageContext.request.contextPath}/products">← Về trang chủ</a>
</div>
</body>
</html>
