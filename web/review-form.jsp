<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Đánh giá sản phẩm</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/review-form.css">
<style>
*{box-sizing:border-box;}
body{
    margin:0;
    font-family:Arial,sans-serif;
    background:#f5f5f5;
    padding:30px 16px;
}
.box{
    max-width:560px;
    margin:0 auto;
    background:#fff;
    border:1px solid #e8e8e8;
    border-radius:8px;
    padding:24px;
}
h2{
    margin:0 0 18px;
    font-size:24px;
    color:#222;
}
.msg{
    padding:10px 12px;
    border-radius:4px;
    margin-bottom:14px;
    font-size:14px;
}
.msg-error{
    background:#fff1f0;
    color:#cf1322;
    border:1px solid #ffa39e;
}
label{
    display:block;
    margin:12px 0 6px;
    font-weight:600;
    color:#222;
}
select, textarea{
    width:100%;
    padding:10px 12px;
    border:1px solid #d9d9d9;
    border-radius:4px;
    font-size:14px;
    outline:none;
}
textarea{
    min-height:120px;
    resize:vertical;
}
.actions{
    display:flex;
    gap:10px;
    margin-top:18px;
    flex-wrap:wrap;
}
.btn{
    border:none;
    text-decoration:none;
    display:inline-block;
    padding:10px 16px;
    border-radius:4px;
    cursor:pointer;
    font-size:14px;
}
.btn-primary{
    background:#ee4d2d;
    color:#fff;
}
.btn-primary:hover{
    background:#c73e22;
}
.btn-secondary{
    background:#fff;
    color:#222;
    border:1px solid #d9d9d9;
}
</style>
</head>
<body>
    <div class="box">
        <h2>Đánh giá sản phẩm</h2>

        <c:if test="${param.reviewError == '1'}">
            <div class="msg msg-error">Số sao phải từ 1 đến 5.</div>
        </c:if>

        <form method="post" action="${pageContext.request.contextPath}/add-review">
            <input type="hidden" name="orderId" value="${param.orderId}">
            <input type="hidden" name="productId" value="${param.productId}">

            <label for="rating">Số sao</label>
            <select name="rating" id="rating" required>
                <option value="5">5 sao</option>
                <option value="4">4 sao</option>
                <option value="3">3 sao</option>
                <option value="2">2 sao</option>
                <option value="1">1 sao</option>
            </select>

            <label for="comment">Nhận xét</label>
            <textarea name="comment" id="comment" placeholder="Viết đánh giá của bạn..."></textarea>

            <div class="actions">
                <button class="btn btn-primary" type="submit">Gửi đánh giá</button>
                <a class="btn btn-secondary"
                   href="${pageContext.request.contextPath}/order-detail?orderId=${param.orderId}">
                    Quay lại
                </a>
            </div>
        </form>
    </div>
</body>
</html>