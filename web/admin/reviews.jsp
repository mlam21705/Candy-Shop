<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<title>Quản lý đánh giá – Admin</title>
<%@ include file="_nav.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/reviews.css">
</head>
<body>
<div class="main-wrap">
  <div class="topbar"><h1>⭐ Quản lý đánh giá</h1></div>
  <div class="content">

    <c:if test="${not empty sessionScope.msg}">
      <div class="msg-box msg-success">${sessionScope.msg}</div>
      <c:remove var="msg" scope="session"/>
    </c:if>

    <c:choose>
      <c:when test="${empty reviewList}">
        <div style="text-align:center;padding:48px;background:#fff;border-radius:8px;color:#999;">
          Chưa có đánh giá nào.
        </div>
      </c:when>
      <c:otherwise>
        <c:forEach var="r" items="${reviewList}">
          <div class="review-card">
            <div class="review-meta">
              <strong>${r.fullName}</strong>
              <small>#${r.reviewID}</small>
              <div class="stars">
                <c:forEach begin="1" end="${r.rating}" var="i">⭐</c:forEach>
              </div>
              <small style="color:#999;">${r.createTime}</small>
              <div class="review-product">${r.productID}</div>
            </div>
            <div class="review-body">
              <div class="review-comment">${r.comment}</div>

              <c:if test="${r.replied}">
                <div class="reply-box">
                  <strong>Phản hồi của Admin:</strong> ${r.adminReply}
                  <span class="reply-time">${r.replyTime}</span>
                </div>
              </c:if>

              <div class="actions">
                <!-- Reply form -->
                <form method="post" action="${pageContext.request.contextPath}/admin-control" style="display:flex;gap:6px;align-items:flex-start;flex-wrap:wrap;">
                  <input type="hidden" name="action" value="replyReview"/>
                  <input type="hidden" name="reviewID" value="${r.reviewID}"/>
                  <textarea name="reply" placeholder="Nhập phản hồi..." style="width:300px;min-height:36px;padding:6px 8px;border:1px solid #ddd;border-radius:4px;font-size:12px;resize:none;">${r.adminReply}</textarea>
                  <button type="submit" class="btn btn-reply">Gửi phản hồi</button>
                </form>

                <c:if test="${r.replied}">
                  <form method="post" action="${pageContext.request.contextPath}/admin-control">
                    <input type="hidden" name="action" value="clearReply"/>
                    <input type="hidden" name="reviewID" value="${r.reviewID}"/>
                    <button type="submit" class="btn btn-clear">Xóa phản hồi</button>
                  </form>
                </c:if>

                <form method="post" action="${pageContext.request.contextPath}/admin-control">
                  <input type="hidden" name="action" value="deleteReview"/>
                  <input type="hidden" name="reviewID" value="${r.reviewID}"/>
                  <button type="submit" class="btn btn-del" onclick="return confirm('Xóa đánh giá này?')">🗑️ Xóa</button>
                </form>
              </div>
            </div>
          </div>
        </c:forEach>
      </c:otherwise>
    </c:choose>

    <div class="pagination">
      <c:forEach begin="1" end="${totalPages}" var="i">
        <a class="page-btn ${i==page?'active':''}"
           href="${pageContext.request.contextPath}/admin-control?action=listReview&page=${i}">${i}</a>
      </c:forEach>
    </div>

  </div>
</div>
</body>
</html>
