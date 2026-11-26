(function(){
  function syncPayActive(){
    var labels = document.querySelectorAll('.pay-opt');
    labels.forEach(function(lb){
      var ip = lb.querySelector('input[type="radio"]');
      if(ip && ip.checked) lb.classList.add('active');
      else lb.classList.remove('active');
    });
  }

  document.querySelectorAll('.pay-opt input[type="radio"]').forEach(function(ip){
    ip.addEventListener('change', syncPayActive);
  });

  document.querySelectorAll('.pay-opt').forEach(function(lb){
    lb.addEventListener('click', function(){
      var ip = lb.querySelector('input[type="radio"]');
      if(ip){
        ip.checked = true;
        ip.dispatchEvent(new Event('change', {bubbles:true}));
      }
    });
  });

  syncPayActive();
})();

function selectVoucher(code){
  document.getElementById('voucherInput').value = code;
}

function submitCheckoutAction(actionName){
  var form = document.getElementById('checkoutForm');
  var actionField = document.getElementById('actionField');
  var btn = document.getElementById('placeOrderBtn');

  if(actionField){
    actionField.value = actionName;
  }

  if(actionName === 'placeOrder' && btn){
    btn.innerText = 'ĐANG XỬ LÝ...';
    btn.disabled = true;
  }

  form.submit();
}