<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>${mode == 'edit' ? 'Cập nhật địa chỉ' : 'Thêm địa chỉ mới'} - BánhKẹo</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/address-form.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;}
:root{--sp:#ee4d2d;--sp-dark:#c73e22;--bg:#f5f5f5;--border:#e8e8e8;--text:#222;--muted:#757575;}
body{font-family:'Roboto',sans-serif;background:var(--bg);}
nav{background:var(--sp);padding:10px 0;}
.nav-inner{max-width:1200px;margin:0 auto;padding:0 16px;display:flex;align-items:center;gap:20px;}
.logo{color:#fff;font-size:24px;font-weight:700;text-decoration:none;}
.box{max-width:660px;margin:24px auto;padding:0 16px;}
.card{background:#fff;border:1px solid var(--border);border-radius:4px;overflow:hidden;}
.card-head{padding:16px 22px;border-bottom:1px solid var(--border);background:#fafafa;}
.card-head h2{font-size:16px;font-weight:700;}
.card-body{padding:22px;}
.msg-err{background:#fff1f0;border:1px solid #ffa39e;color:#cf1322;padding:10px 14px;border-radius:2px;margin-bottom:16px;font-size:13px;}
.field{margin-bottom:16px;}
.field label{display:block;font-size:13px;font-weight:500;color:var(--text);margin-bottom:6px;}
.field input[type=text],.field textarea{
  width:100%;padding:10px 12px;border:1px solid var(--border);border-radius:2px;
  font-size:14px;font-family:'Roboto',sans-serif;outline:none;transition:.2s;
}
.field input:focus,.field textarea:focus{border-color:var(--sp);}
.field textarea{min-height:90px;resize:vertical;}
.chk-row{display:flex;align-items:center;gap:8px;font-size:14px;cursor:pointer;}
input[type=checkbox]{accent-color:var(--sp);width:15px;height:15px;}
.btn-row{display:flex;justify-content:flex-end;gap:10px;margin-top:22px;padding-top:18px;border-top:1px solid var(--border);}
.btn-cancel{background:#fff;border:1px solid var(--border);padding:10px 22px;border-radius:2px;font-size:14px;cursor:pointer;text-decoration:none;color:var(--text);font-family:'Roboto',sans-serif;}
.btn-cancel:hover{border-color:#aaa;}
.btn-save{background:var(--sp);color:#fff;border:none;padding:10px 26px;border-radius:2px;font-size:14px;font-weight:500;cursor:pointer;font-family:'Roboto',sans-serif;}
.btn-save:hover{background:var(--sp-dark);}
</style>
</head>
<body>
<nav>
  <div class="nav-inner">
    <a class="logo" href="${pageContext.request.contextPath}/">Bánh Kẹo</a>
  </div>
</nav>

<div class="box">
  <div class="card">
    <div class="card-head">
      <h2>${mode == 'edit' ? 'Cập nhật địa chỉ' : 'Thêm địa chỉ mới'}</h2>
    </div>
    <div class="card-body">
      <c:if test="${not empty error}">
        <div class="msg-err">${error}</div>
      </c:if>

      <form method="post" action="${pageContext.request.contextPath}/address-form">
        <input type="hidden" name="mode" value="${mode}"/>
        <c:if test="${mode == 'edit'}">
          <input type="hidden" name="id" value="${addr.addressID}"/>
        </c:if>

        <div class="field">
          <label>Họ và tên người nhận <span style="color:var(--sp);">*</span></label>
          <input type="text" name="fullName"
                 value="${mode == 'edit' ? addr.fullName : ''}"
                 placeholder="Nguyễn Văn A" required/>
        </div>
        <div class="field">
          <label>Số điện thoại <span style="color:var(--sp);">*</span></label>
          <input type="text" name="phone"
                 value="${mode == 'edit' ? addr.phone : ''}"
                 placeholder="09xxxxxxxx" required/>
        </div>
        <div class="field">
          <label>Địa chỉ đầy đủ <span style="color:var(--sp);">*</span></label>
          <textarea name="addressLine"
                    placeholder="Số nhà, tên đường, phường/xã, quận/huyện, tỉnh/thành phố" required
          ><c:if test="${mode == 'edit'}">${addr.addressLine}</c:if></textarea>
        </div>
        <div class="field">
          <label class="chk-row">
            <input type="checkbox" name="makeDefault" value="1"
                   ${mode == 'edit' && addr.defaultAddr ? 'checked' : ''}/>
            Đặt làm địa chỉ mặc định
          </label>
        </div>

        <div class="btn-row">
          <a class="btn-cancel" href="${pageContext.request.contextPath}/address">Trở lại</a>
          <button class="btn-save" type="submit">
            ${mode == 'edit' ? 'Lưu thay đổi' : 'Hoàn thành'}
          </button>
        </div>
      </form>
    </div>
  </div>
</div>
</body>
</html>
