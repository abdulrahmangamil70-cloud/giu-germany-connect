(function () {
    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var trackers = document.querySelectorAll('.app-tracker');
    if (!trackers.length) return;

    function read(key) { try { return localStorage.getItem(key); } catch (e) { return null; } }
    function write(key, value) { try { localStorage.setItem(key, value); } catch (e) { } }

    trackers.forEach(function (tr, index) {
        var id = tr.getAttribute('data-app');
        var status = tr.getAttribute('data-status');
        var key = 'giu.appstatus.' + id;
        var before = read(key);
        var changed = before !== null && before !== status;
        var steps = tr.querySelectorAll('.app-step');
        var fill = tr.querySelector('.app-bar-fill');
        var reach = status === 'Pending' ? 2 : 3;
        var pct = reach === 2 ? 50 : 100;

        function show() {
            steps.forEach(function (s, i) {
                if (i + 1 <= reach) s.classList.add('is-done');
                if (i + 1 === reach) s.classList.add('is-current');
            });
            if (fill) fill.style.width = pct + '%';
            if (changed) {
                var note = tr.querySelector('.app-changed');
                if (note) {
                    note.textContent = 'Update since your last visit: ' + before + ' → ' + status;
                    note.hidden = false;
                }
                tr.classList.add('is-changed');
                if (status === 'Accepted') tr.classList.add('is-accepted-burst');
            }
        }

        if (reduce) { show(); write(key, status); return; }

        if (fill) fill.style.width = '0%';
        steps.forEach(function (s, i) {
            window.setTimeout(function () {
                if (i + 1 <= reach) s.classList.add('is-done');
                if (i + 1 === reach) s.classList.add('is-current');
                if (fill && i + 1 === 2) fill.style.width = '50%';
                if (fill && i + 1 === reach && reach === 3) fill.style.width = '100%';
                if (i + 1 === reach && changed) show();
            }, 300 + index * 120 + i * 550);
        });
        write(key, status);
    });
})();
