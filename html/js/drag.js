// ============================================================
//  Downtown Cab Co. — drag.js
//  Système de déplacement générique pour .draggable-widget
//  Chaque widget porte data-save-key et data-default-x/y (%)
// ============================================================

(function () {

    // ── Utilitaires ──────────────────────────────────────────

    function savePos(key, x, y) {
        try { localStorage.setItem(key, JSON.stringify({ x: x, y: y })); } catch (_) {}
    }

    function loadPos(key, defX, defY) {
        try {
            var raw = localStorage.getItem(key);
            if (raw) {
                var p = JSON.parse(raw);
                if (p && typeof p.x === 'number') return p;
            }
        } catch (_) {}
        return {
            x: window.innerWidth  * (defX / 100),
            y: window.innerHeight * (defY / 100),
        };
    }

    function clamp(val, min, max) {
        return Math.max(min, Math.min(max, val));
    }

    // Applique une position (centrage sur le point)
    function applyPos(el, x, y) {
        var hw = el.offsetWidth  / 2 || 160;
        var hh = el.offsetHeight / 2 || 200;
        x = clamp(x, hw, window.innerWidth  - hw);
        y = clamp(y, hh, window.innerHeight - hh);
        el.style.left      = x + 'px';
        el.style.top       = y + 'px';
        el.style.transform = 'translate(-50%, -50%)';
        return { x: x, y: y };
    }

    // ── Initialise un widget ─────────────────────────────────

    function initWidget(widget) {
        var key  = widget.dataset.saveKey   || ('dcc_pos_' + widget.id);
        var defX = parseFloat(widget.dataset.defaultX) || 50;
        var defY = parseFloat(widget.dataset.defaultY) || 50;

        // Handle = premier élément .widget-handle dans ce widget
        var handle = widget.querySelector('.widget-handle');
        if (!handle) return;

        var dragging     = false;
        var startMouseX  = 0, startMouseY  = 0;
        var startCenterX = 0, startCenterY = 0;
        var currentX     = 0, currentY     = 0;

        // Restaure la position sauvegardée (ou défaut)
        function restore() {
            var p   = loadPos(key, defX, defY);
            var res = applyPos(widget, p.x, p.y);
            currentX = res.x;
            currentY = res.y;
        }

        // Expose reset sur window pour ceux qui en ont besoin
        widget._resetPos = function () {
            var p   = {
                x: window.innerWidth  * (defX / 100),
                y: window.innerHeight * (defY / 100),
            };
            var res = applyPos(widget, p.x, p.y);
            currentX = res.x; currentY = res.y;
            savePos(key, currentX, currentY);
        };

        // ── Souris ──────────────────────────────────────────

        handle.addEventListener('mousedown', function (e) {
            // Ne déclenche pas si on clique sur le bouton fermer
            if (e.target.classList.contains('handle-close')) return;
            e.preventDefault();

            var rect = widget.getBoundingClientRect();
            startCenterX = rect.left + rect.width  / 2;
            startCenterY = rect.top  + rect.height / 2;
            startMouseX  = e.clientX;
            startMouseY  = e.clientY;
            dragging = true;

            widget.style.animation  = 'none';
            widget.style.transition = 'none';
            document.body.style.cursor = 'grabbing';
        });

        document.addEventListener('mousemove', function (e) {
            if (!dragging) return;
            var dx  = e.clientX - startMouseX;
            var dy  = e.clientY - startMouseY;
            var res = applyPos(widget, startCenterX + dx, startCenterY + dy);
            currentX = res.x; currentY = res.y;
        });

        document.addEventListener('mouseup', function () {
            if (!dragging) return;
            dragging = false;
            document.body.style.cursor = '';
            savePos(key, currentX, currentY);
        });

        // ── Tactile ─────────────────────────────────────────

        handle.addEventListener('touchstart', function (e) {
            if (e.target.classList.contains('handle-close')) return;
            var t    = e.touches[0];
            var rect = widget.getBoundingClientRect();
            startCenterX = rect.left + rect.width  / 2;
            startCenterY = rect.top  + rect.height / 2;
            startMouseX  = t.clientX;
            startMouseY  = t.clientY;
            dragging = true;
            widget.style.animation = 'none';
        }, { passive: true });

        document.addEventListener('touchmove', function (e) {
            if (!dragging) return;
            var t   = e.touches[0];
            var dx  = t.clientX - startMouseX;
            var dy  = t.clientY - startMouseY;
            var res = applyPos(widget, startCenterX + dx, startCenterY + dy);
            currentX = res.x; currentY = res.y;
        }, { passive: true });

        document.addEventListener('touchend', function () {
            if (!dragging) return;
            dragging = false;
            savePos(key, currentX, currentY);
        });

        // Recalcule les limites au resize
        window.addEventListener('resize', function () {
            var res = applyPos(widget, currentX, currentY);
            currentX = res.x; currentY = res.y;
        });

        // Init position
        restore();
    }

    // ── API publique ─────────────────────────────────────────

    // Appelé quand on affiche un widget (pour positionner correctement)
    window.showWidget = function (id) {
        var el = document.getElementById(id);
        if (!el) return;
        el.classList.remove('hidden');
        // Ré-applique la position après l'affichage (offsetWidth dispo)
        requestAnimationFrame(function () {
            if (el._resetPos && el.style.left === '') {
                el._resetPos();
            } else if (el._applyCurrentPos) {
                el._applyCurrentPos();
            }
        });
    };

    window.hideWidget = function (id) {
        var el = document.getElementById(id);
        if (el) el.classList.add('hidden');
    };

    // ── Initialisation au chargement ─────────────────────────

    document.addEventListener('DOMContentLoaded', function () {
        var widgets = document.querySelectorAll('.draggable-widget');
        widgets.forEach(function (w) { initWidget(w); });
    });

})();
