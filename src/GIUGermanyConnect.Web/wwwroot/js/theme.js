(function () {
    var root = document.documentElement;
    var btn = document.getElementById('themeToggle');

    function current() { return root.getAttribute('data-theme') === 'dark' ? 'dark' : 'light'; }

    function paint() {
        if (!btn) return;
        var dark = current() === 'dark';
        btn.setAttribute('aria-pressed', dark ? 'true' : 'false');
        btn.setAttribute('title', dark ? 'Switch to light mode' : 'Switch to dark mode');
        btn.setAttribute('aria-label', dark ? 'Switch to light mode' : 'Switch to dark mode');
    }

    function apply(theme) {
        root.classList.add('theme-fade');
        root.setAttribute('data-theme', theme);
        try { localStorage.setItem('giu.theme', theme); } catch (e) { }
        paint();
        window.setTimeout(function () { root.classList.remove('theme-fade'); }, 700);
    }

    if (btn) btn.addEventListener('click', function () { apply(current() === 'dark' ? 'light' : 'dark'); });
    paint();
})();
