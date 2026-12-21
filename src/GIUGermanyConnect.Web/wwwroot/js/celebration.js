(function () {
    'use strict';

    var reduceMotion = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
    var prepared = null;
    var active = null;

    function esc(text) {
        return String(text).replace(/[&<>"']/g, function (ch) {
            return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[ch];
        });
    }

    function createAudio() {
        var Ctx = window.AudioContext || window.webkitAudioContext;
        var kit = { muted: false };
        var ctx = null, master = null, wetBus = null, noiseBuffer = null;

        try {
            if (Ctx) {
                ctx = new Ctx();
                if (ctx.state === 'suspended' && ctx.resume) ctx.resume();

                master = ctx.createGain();
                master.gain.value = 0.62;
                master.connect(ctx.destination);

                // Warm hall echo / reverb bus
                var lp = ctx.createBiquadFilter();
                lp.type = 'lowpass';
                lp.frequency.value = 6500;
                var delay = ctx.createDelay(0.6);
                delay.delayTime.value = 0.16;
                var fb = ctx.createGain();
                fb.gain.value = 0.34;
                var wetGain = ctx.createGain();
                wetGain.gain.value = 0.28;

                wetBus = ctx.createGain();
                wetBus.connect(lp);
                lp.connect(master);
                lp.connect(delay);
                delay.connect(fb);
                fb.connect(delay);
                delay.connect(wetGain);
                wetGain.connect(master);

                var length = Math.floor(ctx.sampleRate * 2.0);
                noiseBuffer = ctx.createBuffer(1, length, ctx.sampleRate);
                var data = noiseBuffer.getChannelData(0);
                for (var i = 0; i < length; i++) data[i] = Math.random() * 2 - 1;
            }
        } catch (e) { ctx = null; }

        function noise(delay, dur, type, f0, f1, vol, q, toWet) {
            if (!ctx || !noiseBuffer) return;
            var t = ctx.currentTime + delay;
            var src = ctx.createBufferSource();
            src.buffer = noiseBuffer;
            var filter = ctx.createBiquadFilter();
            filter.type = type;
            filter.Q.value = q || 1;
            filter.frequency.setValueAtTime(f0, t);
            filter.frequency.exponentialRampToValueAtTime(Math.max(40, f1), t + dur);
            var gain = ctx.createGain();
            gain.gain.setValueAtTime(0.0001, t);
            gain.gain.linearRampToValueAtTime(vol, t + 0.015);
            gain.gain.exponentialRampToValueAtTime(0.0008, t + dur);
            src.connect(filter);
            filter.connect(gain);
            gain.connect(toWet && wetBus ? wetBus : master);
            src.start(t, Math.random() * 0.4, dur + 0.05);
        }

        function tone(delay, f0, f1, dur, wave, vol, toWet) {
            if (!ctx) return;
            var t = ctx.currentTime + delay;
            var osc = ctx.createOscillator();
            osc.type = wave || 'sine';
            osc.frequency.setValueAtTime(f0, t);
            if (f1 !== f0) osc.frequency.exponentialRampToValueAtTime(f1, t + dur);
            var gain = ctx.createGain();
            gain.gain.setValueAtTime(0.0001, t);
            gain.gain.exponentialRampToValueAtTime(vol, t + 0.02);
            gain.gain.exponentialRampToValueAtTime(0.0005, t + dur);
            osc.connect(gain);
            gain.connect(toWet && wetBus ? wetBus : master);
            osc.start(t);
            osc.stop(t + dur + 0.06);
        }

        function bell(delay, freq, dur, vol) {
            tone(delay, freq, freq, dur, 'sine', vol, true);
            tone(delay, freq * 2.0, freq * 2.0, dur * 0.6, 'triangle', vol * 0.35, true);
            tone(delay, freq * 3.01, freq * 3.01, dur * 0.35, 'sine', vol * 0.14, true);
        }

        kit.launch = function () {
            noise(0, 0.55, 'bandpass', 360, 2600, 0.14, 2.4, true);
            tone(0, 280, 960, 0.42, 'sine', 0.05, true);
        };

        kit.boom = function (size, crackle) {
            var s = size || 0.9;
            noise(0, 1.25, 'lowpass', 1400, 75, 0.48 * s, 0.8, true);
            tone(0, 145, 36, 0.55, 'sine', 0.44 * s, false);
            tone(0.02, 220, 65, 0.35, 'triangle', 0.18 * s, true);
            var pops = crackle ? 12 : 6;
            for (var k = 0; k < pops; k++) {
                var d = 0.12 + Math.random() * 0.75;
                noise(d, 0.045, 'highpass', 4200 + Math.random() * 2500, 7800, 0.11, 1.2, true);
            }
        };

        kit.fanfare = function () {
            if (!ctx) return;
            // Warm bass foundation
            tone(0.0, 130.81, 130.81, 1.4, 'triangle', 0.16, true);   // C3
            tone(0.45, 196.00, 196.00, 1.2, 'triangle', 0.14, true);  // G3
            tone(0.9, 261.63, 261.63, 2.2, 'triangle', 0.18, true);   // C4

            // Triumphant ascending brass/bell fanfare
            var notes = [
                [0.00, 523.25, 0.35, 0.16], // C5
                [0.14, 659.25, 0.35, 0.16], // E5
                [0.28, 783.99, 0.42, 0.18], // G5
                [0.44, 1046.5, 0.65, 0.22], // C6
                [0.64, 783.99, 0.30, 0.14], // G5
                [0.80, 1046.5, 0.90, 0.22], // C6
                [0.98, 1318.5, 1.15, 0.20], // E6
                [1.16, 1567.98, 1.4, 0.18]  // G6
            ];
            notes.forEach(function (n) { bell(n[0], n[1], n[2], n[3]); });

            // Sparkling glockenspiel cascade
            [1046.5, 1174.66, 1318.5, 1567.98, 2093.0].forEach(function (f, i) {
                bell(1.45 + i * 0.08, f, 0.85, 0.11);
            });

            // Soft celebratory applause swell when message enters (~2.1s)
            noise(2.0, 1.8, 'bandpass', 1200, 2400, 0.11, 0.7, true);
        };

        kit.setMuted = function (muted) {
            kit.muted = muted;
            if (master) master.gain.value = muted ? 0 : 0.62;
        };
        kit.close = function () {
            try { if (ctx && ctx.close) ctx.close(); } catch (e) { }
        };
        return kit;
    }

    function createFireworks(canvas, audio) {
        var ctx = canvas.getContext('2d');
        var w = 0, h = 0;
        var rockets = [], sparks = [], confetti = [], timers = [];
        var running = true, frameId = 0, last = 0, startTime = 0, nextLaunch = 0;
        var DURATION = 13500;
        var HUES = [48, 0, 12, 198, 145, 290, 32, 340];
        var CONFETTI = ['#ffce00', '#dd0000', '#111111', '#ffffff', '#ff7aa8', '#6ee7b7', '#7dd3fc'];

        function resize() {
            var dpr = Math.min(window.devicePixelRatio || 1, 2);
            w = window.innerWidth;
            h = window.innerHeight;
            canvas.width = Math.floor(w * dpr);
            canvas.height = Math.floor(h * dpr);
            ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        }
        resize();
        window.addEventListener('resize', resize);

        function launchAt(xRatio, targetYRatio, forcedStyle) {
            rockets.push({
                x: w * (xRatio != null ? xRatio : (0.12 + Math.random() * 0.76)),
                y: h + 10,
                vx: (Math.random() - 0.5) * 1.4,
                vy: -(9.5 + Math.random() * 3.8),
                ty: h * (targetYRatio != null ? targetYRatio : (0.11 + Math.random() * 0.32)),
                hue: HUES[Math.floor(Math.random() * HUES.length)],
                style: forcedStyle || null,
                trail: []
            });
            audio.launch();
        }

        function addSpark(x, y, vx, vy, hue, light, size, twinkle, decay) {
            sparks.push({
                x: x, y: y, vx: vx, vy: vy,
                alpha: 1,
                decay: decay || (0.0075 + Math.random() * 0.011),
                hue: hue,
                light: light,
                size: size,
                twinkle: !!twinkle,
                phase: Math.random() * Math.PI * 2
            });
        }

        function burst(x, y, hue, forcedStyle) {
            var roll = Math.random();
            var style = forcedStyle || (roll < 0.2 ? 'heart' : roll < 0.42 ? 'german' : roll < 0.65 ? 'ring' : 'peony');

            if (style === 'heart') {
                var pts = 72;
                for (var i = 0; i < pts; i++) {
                    var t = (Math.PI * 2 * i) / pts;
                    var hx = 16 * Math.pow(Math.sin(t), 3);
                    var hy = -(13 * Math.cos(t) - 5 * Math.cos(2 * t) - 2 * Math.cos(3 * t) - Math.cos(4 * t));
                    addSpark(x, y, hx * 0.27, hy * 0.27, 342 + (Math.random() * 16 - 8), 68, 2.2, true, 0.0085);
                }
                audio.boom(1.05, true);
            } else if (style === 'german') {
                var bands = [
                    { hue: 220, light: 88, speed: 1.9 }, // silver/white core
                    { hue: 0,   light: 56, speed: 3.4 }, // red middle
                    { hue: 48,  light: 62, speed: 4.9 }  // gold outer ring
                ];
                bands.forEach(function (b) {
                    for (var i = 0; i < 42; i++) {
                        var a = (Math.PI * 2 * i) / 42 + Math.random() * 0.05;
                        var sp = b.speed + Math.random() * 0.45;
                        addSpark(x, y, Math.cos(a) * sp, Math.sin(a) * sp, b.hue, b.light, 2.1, b.hue === 48, 0.0085);
                    }
                });
                audio.boom(1.1, true);
            } else if (style === 'ring') {
                var count = 90;
                for (var j = 0; j < count; j++) {
                    var angle = (Math.PI * 2 * j) / count + Math.random() * 0.04;
                    addSpark(x, y, Math.cos(angle) * 4.5, Math.sin(angle) * 4.5, hue, 65, 2.0, true, 0.008);
                    if (j % 2 === 0) {
                        addSpark(x, y, Math.cos(angle) * 2.1, Math.sin(angle) * 2.1, 48, 75, 1.8, false, 0.01);
                    }
                }
                audio.boom(1.0, false);
            } else {
                var n = 100 + Math.floor(Math.random() * 45);
                for (var k = 0; k < n; k++) {
                    var ang = Math.random() * Math.PI * 2;
                    var spd = 1.3 + Math.random() * 4.9;
                    var isWhite = Math.random() < 0.25;
                    addSpark(
                        x, y,
                        Math.cos(ang) * spd, Math.sin(ang) * spd,
                        isWhite ? 48 : hue + (Math.random() * 26 - 13),
                        isWhite ? 88 : 60,
                        1.5 + Math.random() * 1.8,
                        Math.random() < 0.45,
                        0.0075 + Math.random() * 0.011
                    );
                }
                audio.boom(0.85, Math.random() < 0.5);
            }
            if (sparks.length > 2600) sparks.splice(0, sparks.length - 2600);
        }

        function spawnConfetti(count) {
            for (var i = 0; i < count; i++) {
                confetti.push({
                    x: Math.random() * w,
                    y: -20 - Math.random() * h * 0.45,
                    vx: (Math.random() - 0.5) * 1.4,
                    vy: 1.6 + Math.random() * 2.6,
                    rot: Math.random() * Math.PI * 2,
                    vr: (Math.random() - 0.5) * 0.25,
                    sw: 6 + Math.random() * 6,
                    sh: 3 + Math.random() * 4,
                    sway: Math.random() * Math.PI * 2,
                    color: CONFETTI[Math.floor(Math.random() * CONFETTI.length)]
                });
            }
        }

        function openingSalvo() {
            spawnConfetti(140);
            timers.push(setTimeout(function () { launchAt(0.22, 0.24, 'german'); }, 120));
            timers.push(setTimeout(function () { launchAt(0.78, 0.24, 'german'); }, 240));
            timers.push(setTimeout(function () { launchAt(0.50, 0.16, 'heart'); }, 450));
        }

        function frame(now) {
            if (!running) return;
            if (!last) { last = now; startTime = now; }
            var dt = Math.min(3, (now - last) / 16.667);
            last = now;
            var elapsed = now - startTime;

            ctx.globalCompositeOperation = 'destination-out';
            ctx.fillStyle = 'rgba(0,0,0,0.18)';
            ctx.fillRect(0, 0, w, h);
            ctx.globalCompositeOperation = 'lighter';

            if (elapsed < DURATION && elapsed >= nextLaunch) {
                launchAt();
                nextLaunch = elapsed + 260 + Math.random() * 460;
            }

            for (var r = rockets.length - 1; r >= 0; r--) {
                var rocket = rockets[r];
                rocket.trail.push([rocket.x, rocket.y]);
                if (rocket.trail.length > 7) rocket.trail.shift();
                rocket.x += rocket.vx * dt;
                rocket.y += rocket.vy * dt;

                for (var t = 0; t < rocket.trail.length; t++) {
                    var tp = rocket.trail[t];
                    ctx.fillStyle = 'hsla(48,100%,72%,' + ((t + 1) / rocket.trail.length * 0.55) + ')';
                    ctx.beginPath();
                    ctx.arc(tp[0], tp[1], 1.6, 0, Math.PI * 2);
                    ctx.fill();
                }

                ctx.fillStyle = 'hsla(' + rocket.hue + ',100%,78%,1)';
                ctx.beginPath();
                ctx.arc(rocket.x, rocket.y, 2.5, 0, Math.PI * 2);
                ctx.fill();
                if (rocket.y <= rocket.ty) {
                    burst(rocket.x, rocket.y, rocket.hue, rocket.style);
                    rockets.splice(r, 1);
                }
            }

            for (var s = sparks.length - 1; s >= 0; s--) {
                var spark = sparks[s];
                spark.vx *= Math.pow(0.985, dt);
                spark.vy = spark.vy * Math.pow(0.985, dt) + 0.042 * dt;
                spark.x += spark.vx * dt;
                spark.y += spark.vy * dt;
                spark.alpha -= spark.decay * dt;
                if (spark.alpha <= 0) { sparks.splice(s, 1); continue; }
                var a = spark.alpha;
                if (spark.twinkle) {
                    spark.phase += 0.35 * dt;
                    a *= 0.55 + 0.45 * Math.sin(spark.phase);
                }
                ctx.fillStyle = 'hsla(' + spark.hue + ',100%,' + spark.light + '%,' + Math.max(0, a) + ')';
                ctx.beginPath();
                ctx.arc(spark.x, spark.y, spark.size, 0, Math.PI * 2);
                ctx.fill();
            }

            ctx.globalCompositeOperation = 'source-over';
            for (var c = confetti.length - 1; c >= 0; c--) {
                var piece = confetti[c];
                piece.sway += 0.05 * dt;
                piece.x += (piece.vx + Math.sin(piece.sway) * 0.8) * dt;
                piece.y += piece.vy * dt;
                piece.rot += piece.vr * dt;
                if (piece.y > h + 30) { confetti.splice(c, 1); continue; }
                ctx.save();
                ctx.translate(piece.x, piece.y);
                ctx.rotate(piece.rot);
                ctx.fillStyle = piece.color;
                ctx.fillRect(-piece.sw / 2, -piece.sh / 2, piece.sw, piece.sh);
                ctx.restore();
            }

            frameId = window.requestAnimationFrame(frame);
        }

        openingSalvo();
        timers.push(setTimeout(function () { spawnConfetti(100); }, 4500));
        timers.push(setTimeout(function () { spawnConfetti(90); }, 9000));
        frameId = window.requestAnimationFrame(frame);

        return {
            replay: function () {
                startTime = performance.now();
                nextLaunch = 400;
                openingSalvo();
            },
            stop: function () {
                running = false;
                window.cancelAnimationFrame(frameId);
                timers.forEach(clearTimeout);
                window.removeEventListener('resize', resize);
            }
        };
    }

    function play(opts) {
        if (active) active.close();

        var audio = prepared || createAudio();
        prepared = null;

        var previousFocus = document.activeElement;
        var avatar = opts.photoUrl
            ? '<img src="' + esc(opts.photoUrl) + '" alt="' + esc(opts.name) + '">'
            : '<span class="dr-initials">' + esc(opts.initials || '') + '</span>';

        var overlay = document.createElement('div');
        overlay.className = 'celebration-overlay';
        overlay.setAttribute('role', 'dialog');
        overlay.setAttribute('aria-modal', 'true');
        overlay.setAttribute('aria-labelledby', 'celebTitle');
        overlay.innerHTML =
            '<canvas class="celebration-canvas" aria-hidden="true"></canvas>' +
            '<button type="button" class="celebration-mute" aria-label="Mute the sound" title="Sound on / off">🔊</button>' +
            '<div class="celebration-card">' +
                '<div class="celebration-halo" aria-hidden="true"></div>' +
                '<div class="celebration-avatar">' + avatar + '</div>' +
                '<div class="celebration-stars" aria-hidden="true"><span>★</span><span>★</span><span>★</span><span>★</span><span>★</span></div>' +
                '<h2 id="celebTitle" class="celebration-title">Thank you, ' + esc(opts.name) + '!</h2>' +
                '<div class="celebration-message">' + (opts.messageHtml || '') + '</div>' +
                '<div class="celebration-actions">' +
                    '<button type="button" class="btn btn-outline-primary celebration-replay">Replay fireworks 🎆</button>' +
                    '<button type="button" class="btn btn-warning celebration-close">Thank you ❤</button>' +
                '</div>' +
            '</div>';
        document.body.appendChild(overlay);
        document.body.classList.add('celebration-open');

        var closeButton = overlay.querySelector('.celebration-close');
        var replayButton = overlay.querySelector('.celebration-replay');
        var muteButton = overlay.querySelector('.celebration-mute');
        var fireworks = null;
        var closed = false;

        audio.fanfare();
        if (!reduceMotion) fireworks = createFireworks(overlay.querySelector('.celebration-canvas'), audio);
        else { overlay.classList.add('is-calm'); if (replayButton) replayButton.hidden = true; }

        function close() {
            if (closed) return;
            closed = true;
            if (fireworks) fireworks.stop();
            audio.close();
            document.removeEventListener('keydown', onKey);
            overlay.remove();
            document.body.classList.remove('celebration-open');
            active = null;
            if (previousFocus && previousFocus.focus) previousFocus.focus();
            if (typeof opts.onClose === 'function') opts.onClose();
        }
        function onKey(event) { if (event.key === 'Escape') close(); }

        if (replayButton) {
            replayButton.addEventListener('click', function () {
                audio.fanfare();
                if (fireworks) fireworks.replay();
            });
        }
        closeButton.addEventListener('click', close);
        muteButton.addEventListener('click', function () {
            audio.setMuted(!audio.muted);
            muteButton.textContent = audio.muted ? '🔇' : '🔊';
            muteButton.setAttribute('aria-label', audio.muted ? 'Turn the sound on' : 'Mute the sound');
        });
        document.addEventListener('keydown', onKey);
        closeButton.focus({ preventScroll: true });

        active = { close: close };
    }

    window.GiuCelebration = {
        prepare: function () { if (!prepared) prepared = createAudio(); },
        play: play
    };
})();
