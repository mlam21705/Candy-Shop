const searchInput = document.getElementById('searchBox');
const suggestBox = document.getElementById('suggestBox');
let debounceTimer;

function doSearch() {
    const q = searchInput.value.trim();
    window.location.href = q
        ? contextPath + '/products?q=' + encodeURIComponent(q)
        : contextPath + '/products';
}

function goToProduct(id) {
    window.location.href = contextPath + '/product?id=' + id;
}

function escapeHtml(str) {
    return String(str)
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
}

function escapeRegExp(str) {
    return str.replace(/[-\/\\^$*+?.()|[\]{}]/g, '\\$&');
}

function highlightKeyword(text, keyword) {
    if (!keyword) return escapeHtml(text);
    const safeText = escapeHtml(text);
    const regex = new RegExp("(" + escapeRegExp(keyword) + ")", "gi");
    return safeText.replace(regex, "<span class='highlight-keyword'>$1</span>");
}

function formatPrice(value) {
    return Number(value || 0).toLocaleString('vi-VN') + '₫';
}

if (searchInput) {
    searchInput.addEventListener('keydown', function(e) {
        if (e.key === 'Enter') {
            e.preventDefault();
            doSearch();
        }
    });

    searchInput.addEventListener('input', function() {
        const keyword = this.value.trim();
        clearTimeout(debounceTimer);

        if (!keyword) {
            suggestBox.innerHTML = '';
            suggestBox.style.display = 'none';
            return;
        }

        debounceTimer = setTimeout(function() {
            fetch(contextPath + '/product-suggest?q=' + encodeURIComponent(keyword))
                .then(function(res) {
                    return res.json();
                })
                .then(function(data) {
                    if (!data || data.length === 0) {
                        suggestBox.innerHTML = '<div class="suggest-empty">Không tìm thấy sản phẩm</div>';
                        suggestBox.style.display = 'block';
                        return;
                    }

                    suggestBox.innerHTML = data.map(function(p) {
                        const imgSrc = p.image
                            ? (contextPath + '/' + p.image)
                            : (contextPath + '/images/no-image.png');

                        return ''
                            + '<div class="suggest-item" onclick="goToProduct(' + p.id + ')">'
                            +     '<img src="' + imgSrc + '"'
                            +          ' alt="' + escapeHtml(p.name || '') + '"'
                            +          ' onerror="this.onerror=null;this.src=\'' + contextPath + '/images/no-image.png\';">'
                            +     '<div class="suggest-info">'
                            +         '<div class="suggest-name">' + highlightKeyword(p.name || '', keyword) + '</div>'
                            +         '<div class="suggest-price">' + formatPrice(p.price) + '</div>'
                            +     '</div>'
                            + '</div>';
                    }).join('');

                    suggestBox.style.display = 'block';
                })
                .catch(function(err) {
                    console.error(err);
                    suggestBox.style.display = 'none';
                });
        }, 250);
    });
}

document.addEventListener('click', function(e) {
    if (searchInput && suggestBox && !suggestBox.contains(e.target) && e.target !== searchInput) {
        suggestBox.style.display = 'none';
    }
});