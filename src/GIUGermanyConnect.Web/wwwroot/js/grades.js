(function () {
    'use strict';

    var root = document.getElementById('gr-root');
    if (!root) return;

    var rateUrl = root.getAttribute('data-rate-url');
    var tokenInput = root.querySelector('input[name="__RequestVerificationToken"]');
    var token = tokenInput ? tokenInput.value : '';
    var reduceMotion = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);

    var LABELS = ['Not rated yet', 'Struggled', 'Weak', 'OK', 'Good', 'Excellent'];
    var GENERIC_ERROR = 'The server did not answer as expected.';
    var GENERIC_HINT = 'Your login may have expired. Reload the page (log in again if asked) and try once more.';

    var rows = Array.prototype.slice.call(root.querySelectorAll('.grade-row'));

    function post(url, data) {
        var body = new URLSearchParams();
        Object.keys(data).forEach(function (key) { body.append(key, data[key]); });
        body.append('__RequestVerificationToken', token);
        return fetch(url, {
            method: 'POST',
            credentials: 'same-origin',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8', 'X-Requested-With': 'XMLHttpRequest' },
            body: body
        }).then(function (response) {
            var type = response.headers.get('content-type') || '';
            if (type.indexOf('application/json') === -1) throw new Error('not json');
            return response.json();
        });
    }

    function stars(group) { return Array.prototype.slice.call(group.querySelectorAll('.star')); }

    function paint(group, n) {
        stars(group).forEach(function (star, index) {
            star.classList.toggle('is-on', index < n);
            star.classList.remove('is-preview');
            star.setAttribute('aria-checked', (index + 1) === n ? 'true' : 'false');
        });
    }

    function levelOf(score) { return score >= 4 ? 'high' : score === 3 ? 'mid' : score > 0 ? 'low' : 'none'; }

    function showScore(row, score) {
        row.setAttribute('data-score', score);
        var bar = row.querySelector('.grade-bar');
        bar.setAttribute('data-level', levelOf(score));
        bar.style.setProperty('--w', (score * 20) + '%');
        row.querySelector('.grade-label').textContent = LABELS[score] || LABELS[0];
    }

    function setStatus(row, text, kind) {
        var box = row.querySelector('.rating-status');
        if (!box) return;
        box.textContent = text;
        box.className = 'rating-status small' + (kind ? ' ' + kind : '');
        if (row._statusTimer) clearTimeout(row._statusTimer);
        if (kind === 'ok') {
            row._statusTimer = setTimeout(function () { box.textContent = ''; box.className = 'rating-status small'; }, 3500);
        }
    }

    function celebrate(group, n, clickedStar) {
        if (reduceMotion) return;
        stars(group).forEach(function (star, index) {
            if (index >= n) return;
            star.classList.remove('is-pop');
            void star.offsetWidth;
            star.style.setProperty('--i', index);
            star.classList.add('is-pop');
            star.addEventListener('animationend', function done(e) {
                if (e.target !== star) return;
                star.classList.remove('is-pop');
                star.removeEventListener('animationend', done);
            });
        });
        for (var k = 0; k < 8; k++) {
            var angle = (Math.PI * 2 * k) / 8;
            var distance = 22 + Math.random() * 10;
            var dot = document.createElement('span');
            dot.className = 'sparkle';
            dot.style.setProperty('--dx', Math.round(Math.cos(angle) * distance) + 'px');
            dot.style.setProperty('--dy', Math.round(Math.sin(angle) * distance) + 'px');
            clickedStar.appendChild(dot);
            (function (element) { setTimeout(function () { element.remove(); }, 750); })(dot);
        }
    }

    function updateSummary() {
        var scored = rows
            .map(function (row) {
                return {
                    score: parseInt(row.getAttribute('data-score') || '0', 10),
                    code: row.querySelector('.course-code').textContent
                };
            })
            .filter(function (item) { return item.score > 0; });

        var avgBox = document.getElementById('gr-avg');
        var countBox = document.getElementById('gr-rated');
        var insight = document.getElementById('gr-insight');

        var sum = scored.reduce(function (total, item) { return total + item.score; }, 0);
        if (avgBox) avgBox.textContent = scored.length ? (sum / scored.length).toFixed(1) : '-';
        if (countBox) countBox.textContent = String(scored.length);
        if (!insight) return;

        if (scored.length === 0) {
            insight.textContent = '';
            return;
        }
        var best = Math.max.apply(null, scored.map(function (item) { return item.score; }));
        var worst = Math.min.apply(null, scored.map(function (item) { return item.score; }));
        var bestCodes = scored.filter(function (item) { return item.score === best; }).map(function (item) { return item.code; });
        var worstCodes = scored.filter(function (item) { return item.score === worst; }).map(function (item) { return item.code; });

        var text = 'Strongest: ' + bestCodes.join(', ') + ' (' + best + '★).';
        if (worst < best) text += ' Needs the most work: ' + worstCodes.join(', ') + ' (' + worst + '★).';
        insight.textContent = text;
    }

    window.requestAnimationFrame(function () {
        window.requestAnimationFrame(function () {
            rows.forEach(function (row, index) {
                var bar = row.querySelector('.grade-bar');
                if (reduceMotion) bar.classList.add('is-in');
                else setTimeout(function () { bar.classList.add('is-in'); }, index * 90);
            });
        });
    });
    updateSummary();

    var grSearch = document.getElementById('grSearch');
    var grCount = document.getElementById('grCount');
    if (grSearch) {
        var plain = function (text) {
            return String(text || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').trim();
        };
        var applyRowFilter = function () {
            var query = plain(grSearch.value);
            var shown = 0;
            rows.forEach(function (row) {
                var text = plain(row.querySelector('.course-code').textContent + ' ' + row.querySelector('.grade-title').textContent);
                var ok = !query || text.indexOf(query) !== -1;
                row.hidden = !ok;
                if (ok) shown++;
            });
            if (grCount) grCount.textContent = 'Showing ' + shown + ' of ' + rows.length;
        };
        grSearch.addEventListener('input', applyRowFilter);
        grSearch.addEventListener('keydown', function (event) { if (event.key === 'Escape') { grSearch.value = ''; applyRowFilter(); } });
        applyRowFilter();
    }

    rows.forEach(function (row) {
        var group = row.querySelector('.star-rating');
        var courseId = row.getAttribute('data-course-id');

        group.addEventListener('mouseover', function (event) {
            var star = event.target.closest('.star');
            if (!star) return;
            var value = parseInt(star.getAttribute('data-value'), 10);
            stars(group).forEach(function (s, index) { s.classList.toggle('is-preview', index < value); });
        });
        group.addEventListener('mouseleave', function () {
            stars(group).forEach(function (s) { s.classList.remove('is-preview'); });
        });

        group.addEventListener('click', function (event) {
            var star = event.target.closest('.star');
            if (!star || group.getAttribute('data-busy') === '1') return;

            var value = parseInt(star.getAttribute('data-value'), 10);
            var previous = parseInt(group.getAttribute('data-my') || '0', 10);

            group.setAttribute('data-busy', '1');
            paint(group, value);
            celebrate(group, value, star);
            showScore(row, value);
            updateSummary();
            setStatus(row, 'Saving…', '');

            post(rateUrl, { courseId: courseId, score: value })
                .then(function (result) {
                    if (result && result.ok) {
                        group.setAttribute('data-my', value);
                        setStatus(row, '✔ ' + result.message, 'ok');
                    } else {
                        paint(group, previous);
                        showScore(row, previous);
                        updateSummary();
                        var reason = (result && result.message) ? result.message : GENERIC_ERROR;
                        var how = (result && result.hint) ? result.hint : GENERIC_HINT;
                        setStatus(row, '✖ ' + reason + ' How to fix it: ' + how, 'err');
                    }
                })
                .catch(function () {
                    paint(group, previous);
                    showScore(row, previous);
                    updateSummary();
                    setStatus(row, '✖ ' + GENERIC_ERROR + ' How to fix it: ' + GENERIC_HINT, 'err');
                })
                .then(function () { group.setAttribute('data-busy', '0'); });
        });
    });
})();
