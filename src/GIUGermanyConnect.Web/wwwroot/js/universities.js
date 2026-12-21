(function () {
    'use strict';

    var grid = document.getElementById('uniGrid');
    var photoBase = (grid && grid.getAttribute('data-photo-base')) || '/img/universities/';

    function norm(text) {
        return String(text || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').trim();
    }
    function slugOf(name) {
        return String(name || '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
    }
    function esc(text) {
        return String(text).replace(/[&<>"']/g, function (ch) {
            return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[ch];
        });
    }
    function hashOf(text) {
        var h = 2166136261;
        for (var i = 0; i < text.length; i++) { h ^= text.charCodeAt(i); h = Math.imul(h, 16777619); }
        return h >>> 0;
    }
    function random(seed) {
        var a = seed >>> 0;
        return function () {
            a = (a + 0x6D2B79F5) >>> 0;
            var t = a;
            t = Math.imul(t ^ (t >>> 15), t | 1);
            t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
            return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
        };
    }
    function initialsOf(name) {
        var skip = /^(the|of|and|for|und|der|die|fur|de|la|le)$/i;
        var words = String(name).split(/\s+/).filter(function (w) { return w.length > 2 && /^[A-Za-z\u00C0-\u00FF]/.test(w) && !skip.test(w); });
        return words.slice(0, 3).map(function (w) { return w.charAt(0).toUpperCase(); }).join('') || '?';
    }

    var SKIES = [['#1f3a5f', '#9ec5e8'], ['#7a1f2b', '#f2b6a0'], ['#1d5c4a', '#b8e0c8'], ['#4a3a7a', '#cfc2f0'], ['#8a5a12', '#f6d9a0'], ['#274b6d', '#bcd9ef'], ['#5b2a4a', '#f0bfd8']];

    function rect(x, y, w, h, fill, extra) {
        return '<rect x="' + x + '" y="' + y + '" width="' + w + '" height="' + h + '" fill="' + fill + '"' + (extra || '') + '/>';
    }
    function windows(x, y, cols, rows, gapX, gapY, rnd) {
        var out = '';
        for (var r = 0; r < rows; r++) {
            for (var c = 0; c < cols; c++) {
                out += rect(x + c * gapX, y + r * gapY, 7, 10, rnd() < 0.55 ? '#ffce00' : '#3b4a5e');
            }
        }
        return out;
    }

    function campusSvg(name, city) {
        var h = hashOf(name), rnd = random(h);
        var sky = SKIES[h % SKIES.length];
        var kind = (h >>> 3) % 3;
        var wall = '#f3ead7', roof = '#2b2b2b', ground = '#2f2a24';
        var parts = '';

        parts += '<circle cx="' + Math.round(40 + rnd() * 240) + '" cy="' + Math.round(26 + rnd() * 22) + '" r="16" fill="#ffce00" opacity=".9"/>';
        parts += '<path d="M0 138 Q60 96 130 130 T260 120 T320 134 V180 H0Z" fill="#000" opacity=".12"/>';

        if (kind === 0) {
            parts += rect(40, 112, 70, 38, wall) + rect(210, 112, 70, 38, wall);
            parts += windows(48, 120, 4, 2, 15, 16, rnd) + windows(218, 120, 4, 2, 15, 16, rnd);
            parts += rect(100, 84, 120, 66, wall);
            parts += '<polygon points="92,86 160,50 228,86" fill="' + roof + '"/>';
            for (var i = 0; i < 6; i++) parts += rect(108 + i * 19, 90, 7, 58, '#d9ccb0');
            parts += rect(150, 116, 20, 34, '#5a3b22');
        } else if (kind === 1) {
            parts += rect(60, 80, 56, 70, '#dfe6ee') + rect(124, 52, 64, 98, '#c9d4e0') + rect(196, 92, 60, 58, '#dfe6ee');
            parts += windows(68, 90, 4, 5, 12, 12, rnd) + windows(133, 62, 5, 7, 11, 12, rnd) + windows(204, 100, 4, 4, 13, 12, rnd);
            parts += rect(124, 46, 64, 6, roof);
        } else {
            parts += rect(60, 104, 200, 46, wall) + windows(130, 114, 9, 2, 14, 16, rnd);
            parts += rect(62, 52, 40, 98, '#e6d9bd');
            parts += '<polygon points="58,54 82,20 106,54" fill="' + roof + '"/>';
            parts += '<circle cx="82" cy="74" r="10" fill="#fff" stroke="#111" stroke-width="2"/><path d="M82 74 V68 M82 74 L87 76" stroke="#111" stroke-width="2" fill="none"/>';
            parts += rect(74, 120, 16, 30, '#5a3b22');
        }

        parts += rect(0, 150, 320, 30, ground);
        parts += rect(0, 150, 320, 4, '#ffce00');

        var initials = initialsOf(name);
        return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 180" preserveAspectRatio="xMidYMid slice" role="img" aria-label="Illustration of ' + esc(name) + '">' +
            '<defs><linearGradient id="sky' + h + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + sky[0] + '"/><stop offset="1" stop-color="' + sky[1] + '"/></linearGradient></defs>' +
            '<rect width="320" height="180" fill="url(#sky' + h + ')"/>' + parts +
            '<g><circle cx="34" cy="150" r="22" fill="#fff" stroke="#111" stroke-width="3"/>' +
            '<text x="34" y="156" text-anchor="middle" font-family="Arial Black, Arial, sans-serif" font-weight="900" font-size="' + (initials.length > 2 ? 14 : 17) + '" fill="#111">' + esc(initials) + '</text></g>' +
            (city ? '<text x="308" y="171" text-anchor="end" font-family="Arial, sans-serif" font-weight="700" font-size="12" fill="#fff">' + esc(city) + '</text>' : '') +
            '</svg>';
    }

    if (grid) {
        Array.prototype.forEach.call(grid.querySelectorAll('.uni-art'), function (box) {
            var name = box.getAttribute('data-uni-name') || '';
            var city = box.getAttribute('data-uni-city') || '';
            var slug = slugOf(name);
            box.innerHTML = campusSvg(name, city);
            box.setAttribute('title', 'Real photo: put ' + slug + '.jpg in wwwroot/img/universities/');

            var probe = new Image();
            probe.onload = function () {
                box.innerHTML = '';
                probe.alt = name;
                probe.className = 'uni-photo';
                box.appendChild(probe);
            };
            probe.src = photoBase + slug + '.jpg';
        });
    }

    // ---- Search & Filters ----
    var search = document.getElementById('uniSearch');
    var country = document.getElementById('uniCountry');
    var status = document.getElementById('uniStatus');
    var count = document.getElementById('uniCount');
    var clear = document.getElementById('uniClear');
    var empty = document.getElementById('uniEmpty');
    var cards = grid ? Array.prototype.slice.call(grid.querySelectorAll('.uni-col')) : [];

    function apply() {
        if (!search || !grid) return;
        var query = norm(search.value);
        var shown = 0;
        cards.forEach(function (card) {
            var ok = (!query || norm(card.getAttribute('data-text')).indexOf(query) !== -1) &&
                (!country.value || card.getAttribute('data-country') === country.value) &&
                (!status.value || card.getAttribute('data-status') === status.value);
            card.hidden = !ok;
            if (ok) shown++;
        });
        count.textContent = 'Showing ' + shown + ' of ' + cards.length;
        empty.classList.toggle('d-none', shown !== 0 || cards.length === 0);
        clear.hidden = !(query || country.value || status.value);
    }

    if (search) {
        search.addEventListener('input', apply);
        country.addEventListener('change', apply);
        status.addEventListener('change', apply);
        clear.addEventListener('click', function () { search.value = ''; country.value = ''; status.value = ''; apply(); search.focus(); });
        search.addEventListener('keydown', function (event) { if (event.key === 'Escape') { search.value = ''; apply(); } });
        apply();
    }

    // ---- Interactive Campus Locations Map ----
    var mapIframe = document.getElementById('uniMapIframe');
    var mapExt = document.getElementById('uniMapExternal');
    var mapActiveName = document.getElementById('uniMapActiveName');
    var mapActiveAddr = document.getElementById('uniMapActiveAddress');
    var mapActiveLoc = document.getElementById('uniMapActiveLoc');
    var mapChips = Array.prototype.slice.call(document.querySelectorAll('.uni-pin-chip'));

    function selectOnMap(name, loc, address, embedUrl, mapsUrl, id) {
        if (mapIframe && embedUrl) {
            mapIframe.src = embedUrl;
            mapIframe.title = 'Map location of ' + name;
        }
        if (mapExt && mapsUrl) mapExt.href = mapsUrl;
        if (mapActiveName) mapActiveName.textContent = name || '';
        if (mapActiveAddr) mapActiveAddr.textContent = address || '';
        if (mapActiveLoc) mapActiveLoc.textContent = loc || '';
        mapChips.forEach(function (chip) {
            var match = (id != null && chip.getAttribute('data-map-select') === String(id)) ||
                (chip.getAttribute('data-uni-name') === name);
            chip.classList.toggle('is-selected', match);
        });
    }

    mapChips.forEach(function (chip) {
        chip.addEventListener('click', function () {
            selectOnMap(
                chip.getAttribute('data-uni-name'),
                chip.getAttribute('data-uni-loc'),
                chip.getAttribute('data-uni-address'),
                chip.getAttribute('data-embed-url'),
                chip.getAttribute('data-maps-url'),
                chip.getAttribute('data-map-select')
            );
        });
    });

    // ---- University "Know more" & "Location" Modal ----
    var modalEl = document.getElementById('uniDetailModal');
    var bsModal = (modalEl && window.bootstrap && bootstrap.Modal) ? new bootstrap.Modal(modalEl) : null;

    function openUniModal(uni, focusMap) {
        if (!uni) return;
        selectOnMap(uni.name, uni.locationLabel, uni.address, uni.embedMapUrl, uni.googleMapsUrl, uni.id);

        if (!modalEl || !bsModal) {
            var mapSection = document.getElementById('uniMapSection');
            if (mapSection) mapSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
            return;
        }

        document.getElementById('uniModalTitle').textContent = uni.name || 'University';
        document.getElementById('uniModalStatus').textContent = uni.status || 'Partner';
        document.getElementById('uniModalHighlights').textContent = uni.highlights || uni.description || '';
        document.getElementById('uniModalLocation').textContent = uni.locationLabel || uni.country || '-';
        document.getElementById('uniModalAddress').textContent = uni.address || '-';
        document.getElementById('uniModalContact').textContent = uni.contact || 'Available via GIU Cooperation Office';

        var deptsEl = document.getElementById('uniModalDepts');
        var depts = Array.isArray(uni.departments) ? uni.departments : [];
        if (depts.length === 0) {
            deptsEl.innerHTML = '<li class="list-group-item px-0 text-muted fst-italic">Contact the GIU Cooperation Office for partner department details.</li>';
        } else {
            deptsEl.innerHTML = depts.map(function (d) {
                return '<li class="list-group-item px-0">' + esc(d) + '</li>';
            }).join('');
        }

        var modalMap = document.getElementById('uniModalMap');
        if (modalMap) modalMap.src = uni.embedMapUrl || 'about:blank';
        var mapsLink = document.getElementById('uniModalMapsLink');
        if (mapsLink) mapsLink.href = uni.googleMapsUrl || '#';

        bsModal.show();

        if (focusMap && modalMap) {
            setTimeout(function () {
                modalMap.scrollIntoView({ behavior: 'smooth', block: 'center' });
            }, 220);
        }
    }

    document.querySelectorAll('.uni-know-btn').forEach(function (btn) {
        btn.addEventListener('click', function () {
            try {
                var data = JSON.parse(btn.getAttribute('data-uni-json'));
                openUniModal(data, false);
            } catch (e) { }
        });
    });

    document.querySelectorAll('.uni-loc-btn').forEach(function (btn) {
        btn.addEventListener('click', function () {
            try {
                var data = JSON.parse(btn.getAttribute('data-uni-json'));
                openUniModal(data, true);
            } catch (e) { }
        });
    });
})();
