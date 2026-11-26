function doSearch(){
  var q = document.getElementById('searchBox').value.trim();
  if(q) window.location.href = window.contextPath + '/products?q=' + encodeURIComponent(q);
}

document.addEventListener('DOMContentLoaded', function(){
  var searchBox = document.getElementById('searchBox');
  if(searchBox){
    searchBox.addEventListener('keydown', function(e){
      if(e.key === 'Enter') doSearch();
    });
  }
});