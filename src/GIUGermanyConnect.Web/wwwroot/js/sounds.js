(function () {
    function rig(c) {
        if (c._giu) return c._giu;
        var master = c.createGain(); master.gain.value = 0.9;
        var lp = c.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = 7000;
        var delay = c.createDelay(0.5); delay.delayTime.value = 0.13;
        var feedback = c.createGain(); feedback.gain.value = 0.28;
        var wet = c.createGain(); wet.gain.value = 0.22;
        master.connect(lp); lp.connect(c.destination);
        lp.connect(delay); delay.connect(feedback); feedback.connect(delay); delay.connect(wet); wet.connect(c.destination);
        c._giu = master;
        return master;
    }

    function tone(c, out, freq, t, dur, vol, type, glideTo) {
        var o = c.createOscillator(), g = c.createGain();
        o.type = type || 'sine';
        o.frequency.setValueAtTime(freq, t);
        if (glideTo) o.frequency.exponentialRampToValueAtTime(glideTo, t + dur * 0.8);
        g.gain.setValueAtTime(0.0001, t);
        g.gain.exponentialRampToValueAtTime(vol, t + 0.008);
        g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
        o.connect(g); g.connect(out);
        o.start(t); o.stop(t + dur + 0.05);
    }

    function bell(c, out, freq, t, dur, vol) {
        var partials = [[1, 1], [2.01, 0.35], [3.0, 0.18], [4.17, 0.08]];
        partials.forEach(function (p, i) { tone(c, out, freq * p[0], t, dur / (1 + i * 0.5), vol * p[1], 'sine'); });
    }

    var designs = {
        notify: function (c, o, t) { bell(c, o, 784, t, 0.7, 0.16); bell(c, o, 1175, t + 0.13, 0.9, 0.16); },
        deadline: function (c, o, t) {
            tone(c, o, 1000, t, 0.09, 0.12, 'triangle'); tone(c, o, 1000, t + 0.16, 0.09, 0.12, 'triangle');
            bell(c, o, 660, t + 0.42, 0.9, 0.14);
        },
        status: function (c, o, t) { tone(c, o, 380, t, 0.28, 0.1, 'sine', 1100); bell(c, o, 1319, t + 0.26, 0.7, 0.14); },
        offer: function (c, o, t) { [1047, 1319, 1568, 2093].forEach(function (f, i) { bell(c, o, f, t + i * 0.07, 0.5, 0.1); }); },
        approval: function (c, o, t) { bell(c, o, 659, t, 0.5, 0.13); bell(c, o, 988, t + 0.12, 0.5, 0.13); bell(c, o, 1319, t + 0.24, 1.0, 0.14); },
        agenda: function (c, o, t) { [659, 523, 392].forEach(function (f, i) { bell(c, o, f, t + i * 0.13, 0.4, 0.14); }); },
        success: function (c, o, t) {
            [523, 659, 784].forEach(function (f, i) { tone(c, o, f, t + i * 0.08, 0.25, 0.12, 'triangle'); });
            bell(c, o, 1047, t + 0.24, 0.6, 0.1);
        },
        error: function (c, o, t) { tone(c, o, 196, t, 0.28, 0.2, 'sine', 150); tone(c, o, 147, t + 0.2, 0.4, 0.22, 'sine', 110); },
        warning: function (c, o, t) { tone(c, o, 740, t, 0.12, 0.14, 'triangle'); tone(c, o, 740, t + 0.2, 0.12, 0.14, 'triangle'); },
        pop: function (c, o, t) { tone(c, o, 500, t, 0.09, 0.2, 'sine', 1000); }
    };

    var categories = {
        'Deadline': 'deadline', 'Status Change': 'status', 'Offer': 'offer',
        'Approval': 'approval', 'Visit Agenda': 'agenda', 'General': 'notify'
    };

    function render(c, name, urgency) {
        var design = designs[name] || designs.notify;
        var out = rig(c);
        var t = c.currentTime + 0.03;
        if (urgency === 'High' || urgency === 'Urgent') {
            tone(c, out, 1568, t, 0.06, 0.1, 'triangle');
            t += 0.1;
        }
        design(c, out, t);
        if (urgency === 'Urgent') design(c, out, t + 1.1);
    }

    window.GiuSounds = {
        names: Object.keys(designs),
        forCategory: function (cat) { return categories[cat] || 'notify'; },
        render: render
    };
})();
