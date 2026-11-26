var itemData = window.itemData || {};

var submitTimer = null;
function debouncedSubmit(ms){
  clearTimeout(submitTimer);
  submitTimer = setTimeout(()=>document.getElementById('cartForm').submit(), ms||300);
}
function doCheckout(){
  var f=document.getElementById('cartForm');
  var inp=document.createElement('input');
  inp.type='hidden';inp.name='goCheckout';inp.value='1';
  f.appendChild(inp);f.submit();
}
function toggleShop(cb){
  document.querySelectorAll('.itemCheck').forEach(c=>c.checked=cb.checked);
  syncAll();calcTotal();debouncedSubmit(200);
}
function deleteSelected(){
  if(!confirm('Xóa các sản phẩm đã chọn?'))return;
  // Add delete logic as needed
}
function calcTotal(){
  var total=0,count=0;
  document.querySelectorAll('.itemCheck').forEach(cb=>{
    if(!cb.checked)return;
    var key=cb.value;
    var inp=document.querySelector('input[name="qty_'+key+'"]');
    var qty=inp?parseInt(inp.value)||1:1;
    var price=(itemData[key]||{}).price||0;
    total+=price*qty;count++;
  });
  document.getElementById('totalDisplay').textContent=new Intl.NumberFormat('vi-VN').format(Math.round(total));
  document.getElementById('selectedCount').textContent=count;
  document.getElementById('checkoutBtn').disabled=(count===0);
}
function syncAll(){
  var items=document.querySelectorAll('.itemCheck');
  var chk=Array.from(items).filter(i=>i.checked).length;
  var sa=document.getElementById('selectAll');
  var sat=document.getElementById('selectAllTop');
  sa.checked=(chk===items.length&&items.length>0);
  sa.indeterminate=(chk>0&&chk<items.length);
  if(sat){sat.checked=sa.checked;sat.indeterminate=sa.indeterminate;}
}

document.addEventListener('DOMContentLoaded', function () {
  document.querySelectorAll('.itemCheck').forEach(cb=>{
    cb.addEventListener('change',()=>{syncAll();calcTotal();debouncedSubmit(200);});
  });
  ['selectAll','selectAllTop'].forEach(id=>{
    var el=document.getElementById(id);
    if(el) el.addEventListener('change',function(){
      document.querySelectorAll('.itemCheck').forEach(cb=>cb.checked=this.checked);
      syncAll();calcTotal();debouncedSubmit(200);
    });
  });
  document.querySelectorAll('.qty-inp').forEach(inp=>{
    inp.addEventListener('change',()=>{
      var v=parseInt(inp.value)||1;if(v<1)v=1;inp.value=v;
      var key=inp.name.replace('qty_','');
      if(itemData[key])itemData[key].qty=v;
      calcTotal();debouncedSubmit(300);
    });
  });
  document.querySelectorAll('.qty-btn').forEach(btn=>{
    btn.addEventListener('click',()=>{
      var delta=btn.classList.contains('minus')?-1:1;
      var inp=btn.parentElement.querySelector('.qty-inp');
      var v=parseInt(inp.value)||1;v+=delta;if(v<1)v=1;inp.value=v;
      var key=inp.name.replace('qty_','');
      if(itemData[key])itemData[key].qty=v;
      calcTotal();debouncedSubmit(300);
    });
  });
  syncAll();calcTotal();
});