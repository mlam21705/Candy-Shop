function doSearch(){
  var q = document.getElementById('searchBox').value || '';
  window.location.href = window.contextPath + '/products?q=' + encodeURIComponent(q);
}

function formatPriceVN(value){
  var num = Number(value);
  if(isNaN(num)) return value + '₫';
  return num.toLocaleString('vi-VN') + '₫';
}

function setActiveThumbBySrc(src){
  var thumbs = document.querySelectorAll('.thumb-item');
  thumbs.forEach(function(item){
    item.classList.remove('active');
    var img = item.querySelector('img');
    if(img && img.src === src){
      item.classList.add('active');
    }
  });
}

function changeMainImage(src, el){
  var mainImg = document.getElementById('mainImg');
  if(mainImg){
    mainImg.src = src;
  }
  document.querySelectorAll('.thumb-item').forEach(function(item){
    item.classList.remove('active');
  });
  if(el){
    el.classList.add('active');
  }else{
    setActiveThumbBySrc(src);
  }
}

var selectedStock = 0;

function updateStockText(stock){
  var stockText = document.getElementById('stockText');
  if(!stockText) return;
  stock = parseInt(stock, 10);
  if(isNaN(stock)){
    stockText.textContent = 'Vui lòng chọn vị';
    return;
  }
  if(stock <= 0){
    stockText.textContent = 'Hết hàng';
  } else {
    stockText.textContent = stock + ' sản phẩm có sẵn';
  }
}

function choose(variantId, price, flavor, imageUrl, stock){
  document.getElementById('variantId').value = variantId;
  document.getElementById('priceText').textContent = formatPriceVN(price);
  document.getElementById('flavorText').textContent = flavor;
  document.querySelectorAll('.variant-btn').forEach(function(b){
    b.classList.remove('selected');
  });
  var btn = document.getElementById('vbtn_' + variantId);
  if(btn) btn.classList.add('selected');
  document.getElementById('alertBox').style.display = 'none';
  selectedStock = parseInt(stock, 10);
  if(isNaN(selectedStock)) selectedStock = 0;
  updateStockText(selectedStock);
  var qtyInput = document.getElementById('qtyInput');
  var currentQty = parseInt(qtyInput.value || '1', 10);
  if(isNaN(currentQty)) currentQty = 1;
  if(selectedStock <= 0){
    qtyInput.value = 1;
  } else if(currentQty > selectedStock){
    qtyInput.value = selectedStock;
  } else if(currentQty < 1){
    qtyInput.value = 1;
  }
  if(imageUrl && imageUrl.indexOf('null') === -1){
    changeMainImage(imageUrl, null);
  }
}

function selectByThumbnail(el){
  var src = el.getAttribute('data-img');
  var variantId = el.getAttribute('data-variant-id');
  changeMainImage(src, el);
  if(variantId && variantId !== 'null' && variantId !== ''){
    var btn = document.getElementById('vbtn_' + variantId);
    if(btn){
      btn.click();
    }
  }
}

function changeQty(delta){
  var inp = document.getElementById('qtyInput');
  var v = parseInt(inp.value || '1', 10);
  if(isNaN(v)) v = 1;
  v += delta;
  if(v < 1) v = 1;
  if(selectedStock > 0 && v > selectedStock){
    v = selectedStock;
  }
  inp.value = v;
}

document.addEventListener('DOMContentLoaded', function(){
  var hasVariants = document.getElementById('variantList') !== null;
  var pdForm = document.getElementById('pdForm');

  if(pdForm){
    pdForm.addEventListener('submit', function(e){
      if(hasVariants && !document.getElementById('variantId').value){
        e.preventDefault();
        var a = document.getElementById('alertBox');
        a.style.display = 'block';
        a.scrollIntoView({behavior:'smooth', block:'nearest'});
        return;
      }
      if(hasVariants && selectedStock > 0){
        var qty = parseInt(document.getElementById('qtyInput').value || '1', 10);
        if(qty > selectedStock){
          e.preventDefault();
          document.getElementById('qtyInput').value = selectedStock;
          alert('Số lượng vượt quá tồn kho hiện có.');
        }
      }
    });
  }
});