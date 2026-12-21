(function () {
    'use strict';

    var input = document.getElementById('globalSearchInput');
    var box = document.getElementById('globalSearchResults');
    var wrap = document.getElementById('globalSearchWrap');
    if (!input || !box || !wrap) return;

    var searchUrl = wrap.getAttribute('data-search-url') || '/Home/QuickSearch';
    var timer = null;
    var activeIdx = -1;
    var lastItems = [];

    function norm(s) {
        return String(s || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').trim();
    }

    function esc(s) {
        return String(s || '').replace(/[&<>"']/g, function (c) {
            return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
        });
    }

    function collectNavPages() {
        var seen = {};
        var pages = [];
        document.querySelectorAll('.app-navbar a.nav-link[href], .app-navbar a.dropdown-item[href]').forEach(function (a) {
            var href = a.getAttribute('href');
            if (!href || href === '#' || a.classList.contains('dropdown-toggle')) return;
            if (seen[href]) return;
            seen[href] = true;
            var label = a.textContent.replace(/\s+/g, ' ').trim();
            if (!label) return;
            var group = '';
            var dd = a.closest('.dropdown');
            if (dd) {
                var t = dd.querySelector('.dropdown-toggle');
                if (t) group = t.textContent.replace(/\s+/g, ' ').trim();
            }
            pages.push({
                kind: group ? 'Page · ' + group : 'Page',
                title: label,
                subtitle: href,
                url: href
            });
        });
        return pages;
    }

    function render(items) {
        lastItems = items;
        activeIdx = -1;
        if (!items.length) {
            box.innerHTML = '<div class="gs-empty">No matches found. Try another keyword.</div>';
            box.hidden = false;
            input.setAttribute('aria-expanded', 'true');
            return;
        }
        box.innerHTML = items.map(function (item, idx) {
            return '<a class="gs-item" href="' + esc(item.url) + '" data-idx="' + idx + '" role="option">' +
                '<span class="gs-badge">' + esc(item.kind) + '</span>' +
                '<span class="gs-main"><strong>' + esc(item.title) + '</strong>' +
                (item.subtitle ? '<small>' + esc(item.subtitle) + '</small>' : '') +
                '</span></a>';
        }).join('');
        box.hidden = false;
        input.setAttribute('aria-expanded', 'true');
    }

    function close() {
        box.hidden = true;
        input.setAttribute('aria-expanded', 'false');
        activeIdx = -1;
    }

    function highlight(idx) {
        var links = box.querySelectorAll('.gs-item');
        links.forEach(function (el, i) { el.classList.toggle('is-active', i === idx); });
    }

    function runSearch() {
        var raw = input.value.trim();
        var q = norm(raw);
        if (!q) {
            close();
            return;
        }
        var pages = collectNavPages().filter(function (p) {
            return norm(p.title + ' ' + p.kind).indexOf(q) !== -1;
        }).slice(0, 5);

        render(pages);

        if (raw.length < 2) return;
        clearTimeout(timer);
        timer = setTimeout(function () {
            fetch(searchUrl + '?q=' + encodeURIComponent(raw), { credentials: 'same-origin' })
                .then(function (r) { return r.ok ? r.json() : []; })
                .then(function (remote) {
                    if (input.value.trim() !== raw) return;
                    var seen = {};
                    var merged = [];
                    pages.concat(Array.isArray(remote) ? remote : []).forEach(function (item) {
                        var key = (item.url || '') + '|' + (item.title || '');
                        if (seen[key]) return;
                        seen[key] = true;
                        merged.push(item);
                    });
                    render(merged.slice(0, 10));
                })
                .catch(function () { });
        }, 160);
    }

    input.addEventListener('input', runSearch);
    input.addEventListener('focus', function () {
        if (input.value.trim()) runSearch();
    });

    input.addEventListener('keydown', function (e) {
        var links = box.querySelectorAll('.gs-item');
        if (e.key === 'Escape') {
            close();
            input.blur();
            return;
        }
        if (box.hidden || !links.length) return;
        if (e.key === 'ArrowDown') {
            e.preventDefault();
            activeIdx = (activeIdx + 1) % links.length;
            highlight(activeIdx);
        } else if (e.key === 'ArrowUp') {
            e.preventDefault();
            activeIdx = (activeIdx - 1 + links.length) % links.length;
            highlight(activeIdx);
        } else if (e.key === 'Enter') {
            e.preventDefault();
            var target = links[activeIdx >= 0 ? activeIdx : 0];
            if (target) window.location.href = target.getAttribute('href');
        }
    });

    document.addEventListener('click', function (e) {
        if (!wrap.contains(e.target)) close();
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === '/' && !e.ctrlKey && !e.metaKey && !e.altKey) {
            var tag = (document.activeElement && document.activeElement.tagName) || '';
            if (/^(INPUT|TEXTAREA|SELECT)$/.test(tag) || (document.activeElement && document.activeElement.isContentEditable)) return;
            e.preventDefault();
            input.focus();
            input.select();
        }
    });
})();
