(function () {
    'use strict';

    var MIN_ROWS = 6;
    var MAX_OPTIONS = 8;
    var MAX_LENGTH = 28;

    function norm(text) {
        return String(text || '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/\s+/g, ' ').trim();
    }
    function clean(text) { return String(text || '').replace(/\s+/g, ' ').trim(); }

    function setup(table, index) {
        if (table.hasAttribute('data-no-filter') || table.closest('[data-no-filter]') || table.getAttribute('data-tf') === '1') return;
        var body = table.tBodies[0];
        if (!body) return;
        var rows = Array.prototype.slice.call(body.rows);
        if (rows.length < MIN_ROWS) return;
        table.setAttribute('data-tf', '1');

        var texts = rows.map(function (row) { return norm(row.textContent); });

        var headCells = table.tHead && table.tHead.rows.length ? Array.prototype.slice.call(table.tHead.rows[table.tHead.rows.length - 1].cells) : [];

        var selects = [];
        headCells.forEach(function (th, col) {
            var label = clean(th.textContent);
            if (!label || /^(id|#|actions?)$/i.test(label)) return;
            var values = {}, distinct = 0, tooLong = false;
            rows.forEach(function (row) {
                var cell = row.cells[col];
                var value = cell ? clean(cell.textContent) : '';
                if (value.length > MAX_LENGTH) tooLong = true;
                if (value && !Object.prototype.hasOwnProperty.call(values, value)) { values[value] = true; distinct++; }
            });
            if (tooLong || distinct < 2 || distinct > MAX_OPTIONS) return;

            var select = document.createElement('select');
            select.className = 'form-select form-select-sm';
            select.setAttribute('aria-label', 'Filter by ' + label);
            var all = document.createElement('option');
            all.value = '';
            all.textContent = label + ': all';
            select.appendChild(all);
            Object.keys(values).sort(function (a, b) { return a.localeCompare(b, undefined, { numeric: true }); }).forEach(function (value) {
                var option = document.createElement('option');
                option.value = value;
                option.textContent = value;
                select.appendChild(option);
            });
            selects.push({ col: col, select: select });
        });

        var bar = document.createElement('div');
        bar.className = 'table-filter-bar';
        var input = document.createElement('input');
        input.type = 'search';
        input.className = 'form-control form-control-sm';
        input.placeholder = 'Search this table…';
        input.setAttribute('aria-label', 'Search this table');
        bar.appendChild(input);
        selects.forEach(function (item) { bar.appendChild(item.select); });
        var counter = document.createElement('span');
        counter.className = 'tf-count';
        counter.setAttribute('aria-live', 'polite');
        bar.appendChild(counter);
        var clearButton = document.createElement('button');
        clearButton.type = 'button';
        clearButton.className = 'btn btn-sm btn-link tf-clear';
        clearButton.textContent = 'Clear';
        clearButton.hidden = true;
        bar.appendChild(clearButton);

        var empty = document.createElement('div');
        empty.className = 'tf-empty';
        empty.hidden = true;
        empty.textContent = 'No row matches your search or filters.';

        var wrapper = table.closest('.table-responsive') || table;
        wrapper.parentNode.insertBefore(bar, wrapper);
        wrapper.parentNode.insertBefore(empty, wrapper.nextSibling);

        function apply() {
            var query = norm(input.value);
            var shown = 0;
            rows.forEach(function (row, i) {
                var ok = !query || texts[i].indexOf(query) !== -1;
                for (var s = 0; ok && s < selects.length; s++) {
                    var wanted = selects[s].select.value;
                    if (!wanted) continue;
                    var cell = row.cells[selects[s].col];
                    if (!cell || clean(cell.textContent) !== wanted) ok = false;
                }
                row.hidden = !ok;
                if (ok) shown++;
            });
            counter.textContent = 'Showing ' + shown + ' of ' + rows.length;
            empty.hidden = shown !== 0;
            clearButton.hidden = !(query || selects.some(function (item) { return item.select.value; }));
        }

        input.addEventListener('input', apply);
        input.addEventListener('keydown', function (event) { if (event.key === 'Escape') { input.value = ''; apply(); } });
        selects.forEach(function (item) { item.select.addEventListener('change', apply); });
        clearButton.addEventListener('click', function () {
            input.value = '';
            selects.forEach(function (item) { item.select.value = ''; });
            apply();
            input.focus();
        });
        apply();
    }

    function run() {
        Array.prototype.forEach.call(document.querySelectorAll('table.table'), setup);
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', run);
    else run();
})();
