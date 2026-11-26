<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Quản lý người dùng – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/users.css">
</head>
<body>
<div class="main-wrap">
  <div class="topbar"><h1>👥 Quản lý người dùng</h1></div>
  <div class="content">

    <c:if test="${not empty sessionScope.msg}">
      <div class="msg-box msg-success">${sessionScope.msg}</div>
      <c:remove var="msg" scope="session"/>
    </c:if>

    <table>
      <thead>
        <tr>
          <th>ID</th><th>Họ tên</th><th>Username</th><th>Email</th>
          <th>Phone</th><th>Role</th><th>Trạng thái</th><th>Hành động</th>
        </tr>
      </thead>
      <tbody>
        <c:forEach var="u" items="${userList}">
          <tr>
            <td>${u.userID}</td>
            <td><strong>${u.fullName}</strong></td>
            <td>${u.userName}</td>
            <td>${u.email}</td>
            <td>${u.phone}</td>
            <td>
              <span class="badge ${u.roleID==1?'badge-admin':u.roleID==3?'badge-staff':'badge-cust'}">
                ${u.roleName}
              </span>
            </td>
            <td>
              <span class="badge ${u.banned?'badge-banned':'badge-active'}">
                ${u.banned?'Bị khóa':'Hoạt động'}
              </span>
              <c:if test="${u.banned && not empty u.banReason}">
                <br/><small style="color:#999;font-size:11px;">${u.banReason}</small>
              </c:if>
            </td>
            <td>
              <!-- Update role form -->
              <form method="post" action="${pageContext.request.contextPath}/admin-control" style="display:inline;">
                <input type="hidden" name="action" value="updateRole"/>
                <input type="hidden" name="userID" value="${u.userID}"/>
                <select name="roleID" class="role-sel" onchange="this.form.submit()">
                  <option value="1" ${u.roleID==1?'selected':''}>Admin</option>
                  <option value="2" ${u.roleID==2?'selected':''}>Customer</option>
                  <option value="3" ${u.roleID==3?'selected':''}>Staff</option>
                </select>
              </form>
              &nbsp;
              <!-- Ban / Unban -->
              <c:choose>
                <c:when test="${u.banned}">
                  <form method="post" action="${pageContext.request.contextPath}/admin-control" style="display:inline;">
                    <input type="hidden" name="action" value="unbanUser"/>
                    <input type="hidden" name="userID" value="${u.userID}"/>
                    <button type="submit" class="btn btn-unban">Mở khóa</button>
                  </form>
                </c:when>
                <c:otherwise>
                  <form method="post" action="${pageContext.request.contextPath}/admin-control" style="display:inline;">
                    <input type="hidden" name="action" value="banUser"/>
                    <input type="hidden" name="userID" value="${u.userID}"/>
                    <button type="submit" class="btn btn-ban" onclick="return confirm('Khóa tài khoản này?')">Khóa</button>
                  </form>
                </c:otherwise>
              </c:choose>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty userList}">
          <tr><td colspan="8" style="text-align:center;padding:32px;color:#999;">Không có người dùng nào.</td></tr>
        </c:if>
      </tbody>
    </table>

    <!-- Pagination -->
    <div class="pagination">
      <c:forEach begin="1" end="${totalPages}" var="i">
        <a class="page-btn ${i==page?'active':''}"
           href="${pageContext.request.contextPath}/admin-control?action=listUser&page=${i}">${i}</a>
      </c:forEach>
      <span style="font-size:12px;color:#999;margin-left:8px;">Trang ${page}/${totalPages}</span>
    </div>

  </div>
</div>
</body>
</html>
