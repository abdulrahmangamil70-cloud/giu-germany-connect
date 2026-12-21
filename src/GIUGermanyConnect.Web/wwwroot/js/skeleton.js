(function () {
    var main = document.querySelector('main[role="main"]');
    if (!main) return;
    var timer = null;

    function block(cls) { return '<div class="sk ' + cls + '"></div>'; }

    function build() {
        var rows = '';
        for (var i = 0; i < 6; i++) rows += '<div class="sk-row">' + block('sk-cell sk-w1') + block('sk-cell sk-w2') + block('sk-cell sk-w3') + '</div>';
        return '<div class="skeleton-page" aria-hidden="true">' +
            block('sk-title') + block('sk-sub') +
            '<div class="sk-cards">' + block('sk-card') + block('sk-card') + block('sk-card') + '</div>' +
            '<div class="sk-table">' + rows + '</div>' +
            '</div>';
    }

    function show() {
        if (main.classList.contains('skel-on')) return;
        main.classList.add('skel-on');
        main.insertAdjacentHTML('beforeend', build());
        main.setAttribute('aria-busy', 'true');
    }

    function hide() {
        window.clearTimeout(timer);
        main.classList.remove('skel-on');
        main.removeAttribute('aria-busy');
        var s = main.querySelector('.skeleton-page');
        if (s) s.remove();
    }

    function later() {
        window.clearTimeout(timer);
        timer = window.setTimeout(show, 120);
    }

    document.addEventListener('click', function (e) {
        if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
        var a = e.target.closest && e.target.closest('a[href]');
        if (!a) return;
        if (a.target && a.target !== '_self') return;
        if (a.hasAttribute('download') || a.hasAttribute('data-bs-toggle') || a.hasAttribute('data-no-skeleton')) return;
        var href = a.getAttribute('href');
        if (!href || href.charAt(0) === '#' || /^(mailto:|tel:|javascript:)/i.test(href)) return;
        if (a.origin !== location.origin) return;
        if (a.pathname === location.pathname && a.search === location.search) return;
        later();
    });

    document.addEventListener('submit', function (e) {
        if (e.defaultPrevented) return;
        var f = e.target;
        if (!f || f.hasAttribute('data-no-skeleton') || (f.target && f.target !== '_self')) return;
        later();
    });

    window.addEventListener('pageshow', function (e) { if (e.persisted) hide(); });
})();
