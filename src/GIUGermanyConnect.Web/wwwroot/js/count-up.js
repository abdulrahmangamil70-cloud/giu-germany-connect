(function () {
    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    function format(value, decimals) { return value.toFixed(decimals); }

    function countUp(el) {
        var target = parseFloat(el.getAttribute('data-count-to'));
        if (isNaN(target)) return;
        var decimals = parseInt(el.getAttribute('data-decimals') || '0', 10);
        if (reduce || target === 0) { el.textContent = format(target, decimals); return; }
        var duration = 1300, start = null;
        el.textContent = format(0, decimals);
        function step(now) {
            if (start === null) start = now;
            var p = Math.min(1, (now - start) / duration);
            var eased = 1 - Math.pow(1 - p, 3);
            el.textContent = format(target * eased, decimals);
            if (p < 1) requestAnimationFrame(step); else el.textContent = format(target, decimals);
        }
        requestAnimationFrame(step);
    }

    function fillBar(bar) {
        var to = parseFloat(bar.getAttribute('data-fill'));
        if (isNaN(to) || reduce) return;
        bar.style.transition = 'none';
        bar.style.width = '0%';
        void bar.offsetWidth;
        bar.style.transition = 'width 1.3s cubic-bezier(.22,.8,.3,1)';
        bar.style.width = to + '%';
    }

    function start() {
        document.querySelectorAll('[data-count-to]').forEach(countUp);
        document.querySelectorAll('[data-fill]').forEach(fillBar);
    }

    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start);
    else start();
})();
