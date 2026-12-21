(function () {
    var dataEl = document.getElementById('gr-data');
    var root = document.getElementById('ga-root');
    if (!dataEl || !root) return;

    var rows;
    try { rows = JSON.parse(dataEl.textContent); } catch (e) { return; }
    if (!rows || !rows.length) return;

    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var NS = 'http://www.w3.org/2000/svg';
    var BANDS = [
        { name: 'Excellent', range: '1.0 - 1.5', max: 1.5, color: '#24b47e', label: 'Sehr gut' },
        { name: 'Good', range: '1.6 - 2.5', max: 2.5, color: '#3b82f6', label: 'Gut' },
        { name: 'Satisfactory', range: '2.6 - 3.5', max: 3.5, color: '#ffce00', label: 'Befriedigend' },
        { name: 'Pass', range: '3.6 - 4.0', max: 4.0, color: '#f97316', label: 'Ausreichend' },
        { name: 'Failed', range: 'above 4.0', max: 99, color: '#e11d48', label: 'Nicht bestanden' }
    ];

    function bandOf(g) {
        for (var i = 0; i < BANDS.length; i++) if (g <= BANDS[i].max + 0.0001) return BANDS[i];
        return BANDS[BANDS.length - 1];
    }
    function el(tag, attrs, parent) {
        var n = document.createElementNS(NS, tag);
        for (var k in attrs) n.setAttribute(k, attrs[k]);
        if (parent) parent.appendChild(n);
        return n;
    }
    function esc(s) {
        return String(s || '').replace(/[&<>"']/g, function (c) {
            return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
        });
    }
    function weighted(list) {
        var cr = 0, sum = 0;
        list.forEach(function (r) { sum += r.grade * r.credits; cr += r.credits; });
        return cr ? sum / cr : 0;
    }
    function fmt(n) { return n.toFixed(2); }
    function setText(id, text) { var n = document.getElementById(id); if (n) n.textContent = text; }

    function countTo(id, value) {
        var n = document.getElementById(id);
        if (!n) return;
        if (reduce) { n.textContent = fmt(value); return; }
        var start = null;
        function step(t) {
            if (start === null) start = t;
            var p = Math.min(1, (t - start) / 1200);
            n.textContent = fmt(value * (1 - Math.pow(1 - p, 3)));
            if (p < 1) requestAnimationFrame(step); else n.textContent = fmt(value);
        }
        requestAnimationFrame(step);
    }

    function tooltip(host) {
        var tip = document.createElement('div');
        tip.className = 'ga-tip';
        tip.hidden = true;
        host.appendChild(tip);
        return {
            show: function (html, x, y) {
                tip.innerHTML = html;
                tip.hidden = false;
                var w = host.clientWidth;
                tip.style.left = Math.min(Math.max(x, 85), w - 85) + 'px';
                tip.style.top = Math.max(y - 12, 0) + 'px';
            },
            hide: function () { tip.hidden = true; }
        };
    }

    var bySemester = {};
    rows.forEach(function (r) { (bySemester[r.semester] = bySemester[r.semester] || []).push(r); });
    var semesters = Object.keys(bySemester).map(Number).sort(function (a, b) { return a - b; });
    var series = semesters.map(function (s) {
        return {
            semester: s,
            avg: weighted(bySemester[s]),
            credits: bySemester[s].reduce(function (acc, x) { return acc + x.credits; }, 0),
            list: bySemester[s]
        };
    });

    var overall = weighted(rows);
    var overallBand = bandOf(overall);
    var totalCredits = rows.reduce(function (acc, r) { return acc + r.credits; }, 0);
    var passedCount = rows.filter(function (r) { return r.grade <= 4.0; }).length;
    var passRate = Math.round((passedCount * 100) / rows.length);
    var sorted = rows.slice().sort(function (a, b) { return a.grade - b.grade; });
    var best = sorted[0], worst = sorted[sorted.length - 1];

    countTo('ga-avg', overall);
    setText('ga-avg-note', overallBand.name + ' (' + overallBand.label + ') · ' + totalCredits + ' CH');
    setText('ga-standing', overallBand.name + ' · ' + fmt(overall));
    setText('ga-best', best.code); setText('ga-best-note', fmt(best.grade) + ' - ' + best.title);
    setText('ga-worst', worst.code); setText('ga-worst-note', fmt(worst.grade) + ' - ' + worst.title);
    setText('ga-pass', passRate + '%');
    setText('ga-pass-note', passedCount + ' of ' + rows.length + ' courses passed (' + totalCredits + ' CH)');
    setText('ga-sem-count', semesters.length + (semesters.length === 1 ? ' semester' : ' semesters'));
    setText('ga-sem-note', 'Sem ' + semesters[0] + (semesters.length > 1 ? ' - Sem ' + semesters[semesters.length - 1] : '') + ' · ' + rows.length + ' graded');

    if (series.length >= 2) {
        var diff = series[series.length - 1].avg - series[series.length - 2].avg;
        var label = diff < -0.05 ? 'Improving' : diff > 0.05 ? 'Declining' : 'Steady';
        setText('ga-trend', (diff < -0.05 ? '▲ ' : diff > 0.05 ? '▼ ' : '▬ ') + label);
        setText('ga-trend-note', 'Sem ' + series[series.length - 2].semester + ' → Sem ' + series[series.length - 1].semester + ': ' + (diff > 0 ? '+' : '') + fmt(diff));
        var tr = document.getElementById('ga-trend');
        if (tr) tr.setAttribute('data-trend', label.toLowerCase());
    } else {
        setText('ga-trend', 'Single sem');
        setText('ga-trend-note', 'needs 2+ semesters for trend');
    }

    function drawLine() {
        var host = document.getElementById('ga-line');
        if (!host) return;
        var W = 640, H = 250, L = 44, R = 18, T = 22, B = 34;
        var vals = series.map(function (s) { return s.avg; });
        var lo = Math.max(1.0, Math.floor((Math.min.apply(null, vals) - 0.1) * 2) / 2);
        var hi = Math.min(5.0, Math.ceil((Math.max.apply(null, vals) + 0.1) * 2) / 2);
        if (hi - lo < 1) { hi = lo + 1; }
        var steps = Math.round((hi - lo) / 0.5);
        var svg = el('svg', { viewBox: '0 0 ' + W + ' ' + H, role: 'img', 'aria-label': 'Average grade per semester' }, host);
        var defs = el('defs', {}, svg);
        var grad = el('linearGradient', { id: 'gaGrad', x1: 0, y1: 0, x2: 0, y2: 1 }, defs);
        el('stop', { offset: '0%', 'stop-color': '#3b82f6', 'stop-opacity': '.38' }, grad);
        el('stop', { offset: '100%', 'stop-color': '#3b82f6', 'stop-opacity': '0' }, grad);
        var pw = W - L - R, ph = H - T - B;
        function x(i) { return series.length === 1 ? L + pw / 2 : L + pw * i / (series.length - 1); }
        function y(v) { return T + (v - lo) / (hi - lo) * ph; }
        for (var t = 0; t <= steps; t++) {
            var v = lo + (hi - lo) * t / steps, gy = y(v);
            el('line', { x1: L, x2: W - R, y1: gy, y2: gy, class: 'ga-grid-line' }, svg);
            var tx = el('text', { x: L - 8, y: gy + 4, 'text-anchor': 'end', class: 'ga-axis' }, svg);
            tx.textContent = v.toFixed(1);
        }
        // Overall weighted average reference line
        if (overall >= lo && overall <= hi) {
            var ay = y(overall);
            el('line', { x1: L, x2: W - R, y1: ay, y2: ay, stroke: '#ffce00', 'stroke-width': 1.5, 'stroke-dasharray': '5 4' }, svg);
        }
        series.forEach(function (s, i) {
            var tx = el('text', { x: x(i), y: H - 10, 'text-anchor': 'middle', class: 'ga-axis' }, svg);
            tx.textContent = 'Sem ' + s.semester;
        });
        var pts = series.map(function (s, i) { return [x(i), y(s.avg)]; });
        var d = 'M' + pts[0][0] + ',' + pts[0][1];
        for (var i = 0; i < pts.length - 1; i++) {
            var p0 = pts[i - 1] || pts[i], p1 = pts[i], p2 = pts[i + 1], p3 = pts[i + 2] || p2;
            d += ' C' + (p1[0] + (p2[0] - p0[0]) / 6) + ',' + (p1[1] + (p2[1] - p0[1]) / 6) + ' ' +
                (p2[0] - (p3[0] - p1[0]) / 6) + ',' + (p2[1] - (p3[1] - p1[1]) / 6) + ' ' + p2[0] + ',' + p2[1];
        }
        if (pts.length > 1) {
            el('path', { d: d + ' L' + pts[pts.length - 1][0] + ',' + (H - B) + ' L' + pts[0][0] + ',' + (H - B) + ' Z', fill: 'url(#gaGrad)', class: 'ga-area' }, svg);
        }
        var line = el('path', { d: d, class: 'ga-line', fill: 'none' }, svg);
        var tip = tooltip(host);
        pts.forEach(function (p, i) {
            var s = series[i];
            var dot = el('circle', { cx: p[0], cy: p[1], r: 5.5, class: 'ga-dot' }, svg);
            var lbl = el('text', { x: p[0], y: p[1] - 11, 'text-anchor': 'middle', class: 'ga-val' }, svg);
            lbl.textContent = fmt(s.avg);
            var hit = el('circle', { cx: p[0], cy: p[1], r: 18, fill: 'transparent', style: 'cursor:pointer' }, svg);
            hit.addEventListener('mouseenter', function () {
                var scale = host.clientWidth / W;
                var courseList = s.list.map(function (c) { return esc(c.code) + ' (' + fmt(c.grade) + ')'; }).join(', ');
                tip.show('<b>Semester ' + s.semester + '</b> · Avg ' + fmt(s.avg) + '<br>' + s.credits + ' CH · ' + courseList, p[0] * scale, p[1] * scale);
                dot.setAttribute('r', 8);
            });
            hit.addEventListener('mouseleave', function () { tip.hide(); dot.setAttribute('r', 5.5); });
        });
        if (!reduce && line.getTotalLength) {
            var len = line.getTotalLength();
            line.style.strokeDasharray = len;
            line.style.strokeDashoffset = len;
            void line.getBoundingClientRect();
            line.style.transition = 'stroke-dashoffset 1.6s cubic-bezier(.22,.8,.3,1)';
            line.style.strokeDashoffset = 0;
            svg.classList.add('ga-animate');
        }
    }

    function drawBars() {
        var host = document.getElementById('ga-bars');
        if (!host) return;
        var list = rows.slice().sort(function (a, b) { return a.semester - b.semester || a.code.localeCompare(b.code); });
        var W = 420, H = 250, L = 10, R = 10, T = 26, B = list.length > 6 ? 62 : 40;
        var svg = el('svg', { viewBox: '0 0 ' + W + ' ' + H, role: 'img', 'aria-label': 'Grade of each course' }, host);
        var ph = H - T - B, slot = (W - L - R) / list.length, bw = Math.min(46, slot * 0.62);
        var tip = tooltip(host);
        list.forEach(function (r, i) {
            var h = Math.max(8, Math.min(1, (4.6 - r.grade) / 3.6) * ph);
            var cx = L + slot * i + slot / 2, band = bandOf(r.grade);
            var rect = el('rect', { x: cx - bw / 2, y: T + ph - h, width: bw, height: h, rx: 4, fill: band.color, class: 'ga-bar' }, svg);
            rect.style.setProperty('--d', (i * 70) + 'ms');
            var val = el('text', { x: cx, y: T + ph - h - 6, 'text-anchor': 'middle', class: 'ga-val' }, svg);
            val.textContent = r.grade.toFixed(1);
            var lab = el('text', { x: cx, y: H - B + 16, 'text-anchor': list.length > 6 ? 'end' : 'middle', class: 'ga-axis' }, svg);
            if (list.length > 6) lab.setAttribute('transform', 'rotate(-38 ' + cx + ' ' + (H - B + 16) + ')');
            lab.textContent = r.code;
            rect.addEventListener('mouseenter', function () {
                var scale = host.clientWidth / W;
                var diff = r.grade - overall;
                var vsAvg = Math.abs(diff) < 0.05 ? 'At your average' : (diff < 0 ? fmt(-diff) + ' better than avg' : fmt(diff) + ' below avg');
                tip.show('<b>' + esc(r.code) + '</b> ' + esc(r.title) + '<br>Grade ' + fmt(r.grade) + ' (' + band.name + ') · ' + vsAvg + '<br>Semester ' + r.semester + ', ' + r.credits + ' CH', cx * scale, (T + ph - h) * scale);
            });
            rect.addEventListener('mouseleave', tip.hide);
        });
        if (!reduce) svg.classList.add('ga-animate');
    }

    function drawDonut() {
        var host = document.getElementById('ga-donut');
        if (!host) return;
        var counts = BANDS.map(function () { return 0; });
        var creditsByBand = BANDS.map(function () { return 0; });
        rows.forEach(function (r) {
            var idx = BANDS.indexOf(bandOf(r.grade));
            counts[idx]++;
            creditsByBand[idx] += r.credits;
        });
        var total = rows.length, R = 62, C = 2 * Math.PI * R;
        var wrap = document.createElement('div'); wrap.className = 'ga-donut-wrap'; host.appendChild(wrap);
        var svg = el('svg', { viewBox: '0 0 180 180', role: 'img', 'aria-label': 'Grades by band' }, wrap);
        el('circle', { cx: 90, cy: 90, r: R, fill: 'none', 'stroke-width': 22, class: 'ga-donut-track' }, svg);
        var tip = tooltip(host);
        var offset = 0;
        counts.forEach(function (n, i) {
            if (!n) return;
            var len = C * n / total;
            var pct = Math.round((n * 100) / total);
            var seg = el('circle', { cx: 90, cy: 90, r: R, fill: 'none', stroke: BANDS[i].color, 'stroke-width': 22, transform: 'rotate(-90 90 90)', class: 'ga-seg' }, svg);
            seg.setAttribute('stroke-dasharray', len + ' ' + (C - len));
            seg.setAttribute('stroke-dashoffset', -offset);
            seg.style.setProperty('--d', (i * 150) + 'ms');
            seg.addEventListener('mouseenter', function () {
                tip.show('<b>' + BANDS[i].name + '</b> (' + BANDS[i].range + ')<br>' + n + ' course' + (n === 1 ? '' : 's') + ' (' + pct + '%) · ' + creditsByBand[i] + ' CH', 90, 45);
            });
            seg.addEventListener('mouseleave', tip.hide);
            offset += len;
        });
        var t1 = el('text', { x: 90, y: 92, 'text-anchor': 'middle', class: 'ga-donut-num' }, svg); t1.textContent = total;
        var t2 = el('text', { x: 90, y: 110, 'text-anchor': 'middle', class: 'ga-axis' }, svg); t2.textContent = total === 1 ? 'course' : 'courses';
        var legend = document.createElement('ul'); legend.className = 'ga-legend';
        BANDS.forEach(function (b, i) {
            if (!counts[i]) return;
            var pct = Math.round((counts[i] * 100) / total);
            var li = document.createElement('li');
            li.innerHTML = '<i style="background:' + b.color + '"></i><span>' + b.name + ' <small>' + b.range + '</small></span><b>' + counts[i] + ' (' + pct + '%)</b>';
            legend.appendChild(li);
        });
        wrap.appendChild(legend);
        if (!reduce) svg.classList.add('ga-animate');
    }

    function drawBreakdown() {
        var tbody = document.getElementById('ga-table-body');
        if (!tbody) return;
        var list = rows.slice().sort(function (a, b) { return a.semester - b.semester || a.code.localeCompare(b.code); });
        tbody.innerHTML = list.map(function (r) {
            var band = bandOf(r.grade);
            var diff = r.grade - overall;
            var diffHtml = Math.abs(diff) < 0.05
                ? '<span class="ga-diff-eq">On avg</span>'
                : (diff < 0
                    ? '<span class="ga-diff-up">▲ ' + fmt(-diff) + ' better</span>'
                    : '<span class="ga-diff-down">▼ ' + fmt(diff) + ' lower</span>');
            return '<tr>' +
                '<td><strong>' + esc(r.code) + '</strong> <span class="text-muted small">' + esc(r.title) + '</span></td>' +
                '<td class="text-center">Sem ' + r.semester + '</td>' +
                '<td class="text-center">' + r.credits + '</td>' +
                '<td class="text-center"><span class="badge text-bg-light" style="border:1.5px solid var(--ga-border); background:' + band.color + ' !important; color:#111 !important;">' + fmt(r.grade) + ' · ' + band.name + '</span></td>' +
                '<td class="text-end small">' + diffHtml + '</td>' +
                '</tr>';
        }).join('');
    }

    drawLine();
    drawBars();
    drawDonut();
    drawBreakdown();
})();
