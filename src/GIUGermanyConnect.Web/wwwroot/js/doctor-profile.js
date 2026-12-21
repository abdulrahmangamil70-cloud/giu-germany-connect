(function () {
    'use strict';

    var root = document.getElementById('dr-root');
    if (!root) return;

    var rateUrl = root.getAttribute('data-rate-url');
    var doctorId = root.getAttribute('data-doctor-id');
    var doctorName = root.getAttribute('data-doctor-name');
    var initials = root.getAttribute('data-initials');
    var hasEgg = root.getAttribute('data-egg') === 'true';
    var tokenInput = root.querySelector('input[name="__RequestVerificationToken"]');
    var token = tokenInput ? tokenInput.value : '';
    var reduceMotion = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);

    var group = document.getElementById('drStars');
    var statusBox = document.getElementById('drStatus');
    var summary = document.getElementById('drSummary');
    var myBadge = document.getElementById('drMyBadge');
    var photo = document.getElementById('drPhoto');
    var statusTimer = null;

    var GENERIC_ERROR = 'The server did not answer as expected.';
    var GENERIC_HINT = 'Your login may have expired. Reload the page (log in again if asked) and try once more.';

    function photoWorks() { return !!(photo && photo.complete && photo.naturalWidth > 0); }
    if (photo) {
        photo.addEventListener('error', function () { photo.parentElement.classList.add('no-photo'); });
        if (photo.complete && photo.naturalWidth === 0) photo.parentElement.classList.add('no-photo');
    }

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

    function stars() { return Array.prototype.slice.call(group.querySelectorAll('.star')); }

    function paint(n) {
        stars().forEach(function (star, index) {
            star.classList.toggle('is-on', index < n);
            star.classList.remove('is-preview');
            star.setAttribute('aria-checked', (index + 1) === n ? 'true' : 'false');
        });
    }

    function setStatus(text, kind) {
        statusBox.textContent = text;
        statusBox.className = 'rating-status small' + (kind ? ' ' + kind : '');
        if (statusTimer) clearTimeout(statusTimer);
        if (kind === 'ok') {
            statusTimer = setTimeout(function () { statusBox.textContent = ''; statusBox.className = 'rating-status small'; }, 4000);
        }
    }

    function pop(n, clickedStar) {
        if (reduceMotion) return;
        stars().forEach(function (star, index) {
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
            var distance = 26 + Math.random() * 12;
            var dot = document.createElement('span');
            dot.className = 'sparkle';
            dot.style.setProperty('--dx', Math.round(Math.cos(angle) * distance) + 'px');
            dot.style.setProperty('--dy', Math.round(Math.sin(angle) * distance) + 'px');
            clickedStar.appendChild(dot);
            (function (element) { setTimeout(function () { element.remove(); }, 750); })(dot);
        }
    }

    function updateSummary(average, count, mine) {
        if (myBadge && mine > 0) {
            myBadge.innerHTML = '';
            var b = document.createElement('span');
            b.className = 'badge text-bg-warning text-dark';
            b.textContent = 'Your rating: ' + mine + ' / 5 ★';
            myBadge.appendChild(b);
        }
        summary.innerHTML = '';
        var lead = document.createElement('span');
        lead.textContent = 'Class average: ';
        var strong = document.createElement('strong');
        strong.textContent = Number(average).toFixed(1);
        var star = document.createElement('span');
        star.className = 'text-warning';
        star.textContent = ' ★ ';
        var rest = document.createElement('span');
        rest.className = 'text-muted';
        rest.textContent = '· ' + count + (count === 1 ? ' student' : ' students');
        summary.appendChild(lead);
        summary.appendChild(strong);
        summary.appendChild(star);
        summary.appendChild(rest);
    }

    function startCelebration() {
        if (!window.GiuCelebration) return;
        var template = document.getElementById('teamMessage');
        window.GiuCelebration.play({
            name: doctorName,
            photoUrl: photoWorks() ? photo.currentSrc || photo.src : '',
            initials: initials,
            messageHtml: template ? template.innerHTML : ''
        });
    }

    group.addEventListener('mouseover', function (event) {
        var star = event.target.closest('.star');
        if (!star) return;
        var value = parseInt(star.getAttribute('data-value'), 10);
        stars().forEach(function (s, index) { s.classList.toggle('is-preview', index < value); });
    });
    group.addEventListener('mouseleave', function () {
        stars().forEach(function (s) { s.classList.remove('is-preview'); });
    });

    group.addEventListener('click', function (event) {
        var star = event.target.closest('.star');
        if (!star || group.getAttribute('data-busy') === '1') return;

        var value = parseInt(star.getAttribute('data-value'), 10);
        var previous = parseInt(group.getAttribute('data-my') || '0', 10);

        if (hasEgg && value === 5 && window.GiuCelebration) window.GiuCelebration.prepare();

        group.setAttribute('data-busy', '1');
        paint(value);
        pop(value, star);
        setStatus('Saving your rating…', '');

        post(rateUrl, { id: doctorId, rating: value })
            .then(function (result) {
                if (result && result.ok) {
                    group.setAttribute('data-my', value);
                    updateSummary(result.average, result.count, value);
                    setStatus('✔ ' + result.message, 'ok');
                    if (hasEgg && value === 5) setTimeout(startCelebration, reduceMotion ? 0 : 450);
                } else {
                    paint(previous);
                    var reason = (result && result.message) ? result.message : GENERIC_ERROR;
                    var how = (result && result.hint) ? result.hint : GENERIC_HINT;
                    setStatus('✖ ' + reason + ' How to fix it: ' + how, 'err');
                }
            })
            .catch(function () {
                paint(previous);
                setStatus('✖ ' + GENERIC_ERROR + ' How to fix it: ' + GENERIC_HINT, 'err');
            })
            .then(function () { group.setAttribute('data-busy', '0'); });
    });
})();
