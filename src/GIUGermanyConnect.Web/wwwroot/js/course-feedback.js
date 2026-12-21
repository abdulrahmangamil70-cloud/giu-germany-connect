(function () {
    'use strict';

    var root = document.getElementById('cf-root');
    if (!root) return;

    var rateUrl = root.getAttribute('data-rate-url');
    var reportUrl = root.getAttribute('data-report-url');
    var tokenInput = root.querySelector('input[name="__RequestVerificationToken"]');
    var token = tokenInput ? tokenInput.value : '';
    var reduceMotion = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);

    var GENERIC_ERROR = 'The server did not answer as expected.';
    var GENERIC_HINT = 'Your login may have expired. Reload the page (log in again if asked) and try once more.';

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
            var on = index < n;
            star.classList.toggle('is-on', on);
            star.classList.remove('is-preview');
            star.setAttribute('aria-checked', (index + 1) === n ? 'true' : 'false');
        });
    }

    function setStatus(card, text, kind) {
        var box = card.querySelector('.rating-status');
        if (!box) return;
        box.textContent = text;
        box.className = 'rating-status small' + (kind ? ' ' + kind : '');
        if (card._statusTimer) clearTimeout(card._statusTimer);
        if (kind === 'ok') {
            card._statusTimer = setTimeout(function () { box.textContent = ''; box.className = 'rating-status small'; }, 4000);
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

        var count = 8;
        for (var k = 0; k < count; k++) {
            var angle = (Math.PI * 2 * k) / count;
            var distance = 26 + Math.random() * 12;
            var dot = document.createElement('span');
            dot.className = 'sparkle';
            dot.style.setProperty('--dx', Math.round(Math.cos(angle) * distance) + 'px');
            dot.style.setProperty('--dy', Math.round(Math.sin(angle) * distance) + 'px');
            clickedStar.appendChild(dot);
            (function (element) { setTimeout(function () { element.remove(); }, 750); })(dot);
        }
    }

    function updateSummary(card, average, count) {
        var box = card.querySelector('.rating-summary');
        if (!box) return;
        box.setAttribute('data-avg', average);
        box.setAttribute('data-count', count);
        box.innerHTML = '';
        var strong = document.createElement('strong');
        strong.textContent = Number(average).toFixed(1);
        var rest = document.createElement('span');
        rest.className = 'text-muted';
        rest.textContent = ' average · ' + count + (count === 1 ? ' rating' : ' ratings');
        box.appendChild(strong);
        box.appendChild(rest);
        if (!reduceMotion) {
            box.classList.remove('is-bump');
            void box.offsetWidth;
            box.classList.add('is-bump');
        }
    }

    Array.prototype.forEach.call(root.querySelectorAll('.star-rating'), function (group) {
        var card = group.closest('.course-card');
        var courseId = card ? card.getAttribute('data-course-id') : null;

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
            if (!star || !card || group.getAttribute('data-busy') === '1') return;

            var value = parseInt(star.getAttribute('data-value'), 10);
            var previous = parseInt(group.getAttribute('data-my') || '0', 10);

            group.setAttribute('data-busy', '1');
            paint(group, value);
            celebrate(group, value, star);
            setStatus(card, 'Saving your rating…', '');

            post(rateUrl, { courseId: courseId, rating: value })
                .then(function (result) {
                    if (result && result.ok) {
                        group.setAttribute('data-my', value);
                        updateSummary(card, result.average, result.count);
                        setStatus(card, '✔ ' + result.message, 'ok');
                    } else {
                        paint(group, previous);
                        var reason = (result && result.message) ? result.message : GENERIC_ERROR;
                        var how = (result && result.hint) ? result.hint : GENERIC_HINT;
                        setStatus(card, '✖ ' + reason + ' How to fix it: ' + how, 'err');
                    }
                })
                .catch(function () {
                    paint(group, previous);
                    setStatus(card, '✖ ' + GENERIC_ERROR + ' How to fix it: ' + GENERIC_HINT, 'err');
                })
                .then(function () { group.setAttribute('data-busy', '0'); });
        });
    });

    var cfSearch = document.getElementById('cfSearch');
    var cfFilter = document.getElementById('cfFilter');
    var cfCount = document.getElementById('cfCount');
    var cfEmpty = document.getElementById('cfEmpty');
    if (cfSearch && cfFilter) {
        var cardBoxes = Array.prototype.slice.call(root.querySelectorAll('.course-card')).map(function (card) {
            return { box: card.parentNode, card: card };
        });
        var plain = function (text) {
            return String(text || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').trim();
        };
        var applyCourseFilter = function () {
            var query = plain(cfSearch.value);
            var mode = cfFilter.value;
            var shown = 0;
            cardBoxes.forEach(function (item) {
                var text = plain(item.card.querySelector('.course-code').textContent + ' ' + item.card.querySelector('.course-title').textContent);
                var mine = parseInt(item.card.querySelector('.star-rating').getAttribute('data-my') || '0', 10);
                var ok = (!query || text.indexOf(query) !== -1) &&
                         (mode === '' || (mode === 'rated' && mine > 0) || (mode === 'unrated' && mine === 0));
                item.box.hidden = !ok;
                if (ok) shown++;
            });
            if (cfCount) cfCount.textContent = 'Showing ' + shown + ' of ' + cardBoxes.length;
            if (cfEmpty) cfEmpty.classList.toggle('d-none', shown !== 0);
        };
        cfSearch.addEventListener('input', applyCourseFilter);
        cfSearch.addEventListener('keydown', function (event) { if (event.key === 'Escape') { cfSearch.value = ''; applyCourseFilter(); } });
        cfFilter.addEventListener('change', applyCourseFilter);
        applyCourseFilter();
    }

    var modalElement = document.getElementById('issueModal');
    var form = document.getElementById('issueForm');
    if (!modalElement || !form) return;

    var modal = window.bootstrap ? new window.bootstrap.Modal(modalElement) : null;
    var fieldCourse = document.getElementById('issueCourseId');
    var fieldTitle = document.getElementById('issueCourseTitle');
    var fieldCategory = document.getElementById('issueCategory');
    var fieldText = document.getElementById('issueText');
    var counter = document.getElementById('issueCount');
    var errorBox = document.getElementById('issueError');
    var submit = document.getElementById('issueSubmit');

    function showModalError(reason, how) {
        errorBox.innerHTML = '';
        var strong = document.createElement('strong');
        strong.textContent = '✖ That did not work. ';
        errorBox.appendChild(strong);
        errorBox.appendChild(document.createTextNode(reason));
        if (how) {
            var line = document.createElement('div');
            line.className = 'mt-1';
            var label = document.createElement('strong');
            label.textContent = 'How to fix it: ';
            line.appendChild(label);
            line.appendChild(document.createTextNode(how));
            errorBox.appendChild(line);
        }
        errorBox.classList.remove('d-none');
    }

    root.addEventListener('click', function (event) {
        var button = event.target.closest('.report-btn');
        if (!button || !modal) return;
        fieldCourse.value = button.getAttribute('data-course-id');
        fieldTitle.textContent = button.getAttribute('data-course-title');
        fieldCategory.value = '';
        fieldText.value = '';
        counter.textContent = '0';
        errorBox.classList.add('d-none');
        modal.show();
    });

    fieldText.addEventListener('input', function () { counter.textContent = String(fieldText.value.length); });

    form.addEventListener('submit', function (event) {
        event.preventDefault();
        errorBox.classList.add('d-none');
        submit.disabled = true;
        submit.textContent = 'Sending…';

        post(reportUrl, {
            courseId: fieldCourse.value,
            category: fieldCategory.value,
            description: fieldText.value
        })
            .then(function (result) {
                if (result && result.ok) {
                    modal.hide();
                    window.location.reload();
                } else {
                    showModalError((result && result.message) ? result.message : GENERIC_ERROR,
                                   (result && result.hint) ? result.hint : GENERIC_HINT);
                }
            })
            .catch(function () { showModalError(GENERIC_ERROR, GENERIC_HINT); })
            .then(function () {
                submit.disabled = false;
                submit.textContent = 'Send report';
            });
    });
})();
