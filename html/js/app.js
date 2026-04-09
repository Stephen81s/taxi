// ============================================================
//  Downtown Cab Co. — app.js  v1.3
// ============================================================

var isOnDuty  = false;
var tarifKm   = 150;
var forfait   = 5;
var meterOpen = false;  // compteur visible ou non

// ── NUI Message handler ──────────────────────────────────────

window.addEventListener('message', function (event) {
    var data = event.data;
    if (!data || !data.action) return;

    switch (data.action) {

        case 'openPDA':
            openPDA(data.tab || 'menu');
            break;

        case 'dutyState':
            isOnDuty = data.duty;
            tarifKm  = data.tarifKm || 150;
            forfait  = data.forfait  || 5;
            updateDutyBtn();
            var km = document.getElementById('inputTarifKm');
            var ff = document.getElementById('inputForfait');
            if (km) km.value = tarifKm;
            if (ff) ff.value = forfait;
            break;

        case 'updateHistory':
            renderHistory(data.history || []);
            break;

        case 'rideStarted':
            var s = document.getElementById('meterStatus');
            if (s) { s.textContent = 'HIRED'; s.classList.add('hired'); }
            break;

        case 'rideEnded':
            showBillToast(data.bill);
            break;

        case 'meterOn':
            setMeterOn(data.startPrice, data.rateKm);
            // Montre automatiquement le compteur si en cours de course
            if (!meterOpen) { meterOpen = true; showWidget('meterWidget'); }
            break;

        case 'meterOff':
            setMeterOff();
            break;

        case 'updateMeter':
            updateMeterDisplay(data.price, data.rateKm);
            break;

        case 'tarifApplied':
            tarifKm = data.tarifKm;
            forfait = data.forfait || forfait;
            break;
    }
});

// ── PDA ouvrir / fermer ──────────────────────────────────────

function openPDA(tab) {
    showWidget('pdaWidget');
    openPage('page-' + (tab || 'menu'));
    updateDutyBtn();
}

function closePDA() {
    hideWidget('pdaWidget');
    nuiFetch('closePDA', {});
}

// ── Compteur widget ──────────────────────────────────────────

function toggleMeterWidget() {
    meterOpen = !meterOpen;
    if (meterOpen) {
        showWidget('meterWidget');
    } else {
        hideWidget('meterWidget');
    }
}

function hideMeterWidget() {
    meterOpen = false;
    hideWidget('meterWidget');
}

// ── Escape ferme le PDA (pas le compteur) ───────────────────

document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') closePDA();
});

// ── Navigation pages ─────────────────────────────────────────

function openPage(pageId) {
    document.querySelectorAll('.pda-page').forEach(function (p) {
        p.classList.remove('active');
    });
    var page = document.getElementById(pageId);
    if (page) page.classList.add('active');

    var subtitles = {
        'page-menu':    'MENU EMPLOI',
        'page-tarif':   'TARIF : DISTANCE',
        'page-forfait': 'TARIF : FORFAIT',
        'page-history': 'HISTORIQUE',
    };
    var sub = document.getElementById('pdaSubtitle');
    if (sub) sub.textContent = subtitles[pageId] || 'DOWNTOWN CAB CO.';

    if (pageId === 'page-history') loadHistory();
}

// ── Service ──────────────────────────────────────────────────

function toggleDuty() {
    isOnDuty = !isOnDuty;
    updateDutyBtn();
    nuiFetch('setDuty', { duty: isOnDuty });
}

function updateDutyBtn() {
    var btn = document.getElementById('btnDuty');
    if (!btn) return;
    if (isOnDuty) {
        btn.textContent = '⏹ Terminer le service';
        btn.style.background = 'linear-gradient(135deg,#E74C3C,#C0392B)';
        btn.style.color = '#fff';
    } else {
        btn.textContent = '▶ Prendre le service';
        btn.style.background = '';
        btn.style.color = '';
    }
}

// ── Tarifs ───────────────────────────────────────────────────

function applyTarif() {
    var val = parseFloat(document.getElementById('inputTarifKm').value) || 150;
    tarifKm = val;
    nuiFetch('applyTarif', { tarifKm: val, forfait: forfait });
    openPage('page-menu');
    showToast('Tarif km : $' + val + '/km');
}

function applyForfait() {
    var val = parseFloat(document.getElementById('inputForfait').value) || 5;
    forfait = val;
    nuiFetch('applyTarif', { tarifKm: tarifKm, forfait: val });
    openPage('page-menu');
    showToast('Forfait : $' + val);
}

function resetTarif() {
    tarifKm = 150; forfait = 5;
    document.getElementById('inputTarifKm').value = 150;
    nuiFetch('resetTarif', {});
    showToast('Tarif réinitialisé : $150/km');
}

// ── Historique ───────────────────────────────────────────────

function loadHistory() {
    document.getElementById('historyList').innerHTML =
        '<div class="history-empty">Chargement…</div>';
    nuiFetch('getHistory', {});
}

function renderHistory(rows) {
    var list = document.getElementById('historyList');
    if (!rows || rows.length === 0) {
        list.innerHTML = '<div class="history-empty">Aucune course enregistrée.</div>';
        return;
    }
    list.innerHTML = rows.map(function (r) {
        return '<div class="history-item">' +
            '<div class="hi-top"><span>' + r.date + '</span><span>$' + parseFloat(r.total).toFixed(2) + '</span></div>' +
            '<div class="hi-client">👤 ' + r.client_name + ' → ' + r.destination + '</div>' +
            '<div class="hi-detail">' + parseFloat(r.km).toFixed(2) + ' km · Tarif: $' + r.fare + ' · Pourboire: $' + r.tip + '</div>' +
            '<div class="hi-pay">Votre part: $' + parseFloat(r.driver_share).toFixed(2) +
            ' · Société: $' + parseFloat(r.company_share).toFixed(2) +
            ' · ' + (r.payment_method === 'card' ? '💳 Carte' : '💵 Cash') +
            '<br>Chauffeur: ' + r.driver_name + '</div>' +
            '</div>';
    }).join('');
}

// ── Toast fin de course ──────────────────────────────────────

function showBillToast(bill) {
    if (!bill) return;
    showToast(
        'Course terminée !\n' +
        'Total: $' + bill.total.toFixed(2) + '\n' +
        'Pourboire: $' + bill.tip.toFixed(2) + '\n' +
        'Votre part: $' + bill.driverShare.toFixed(2)
    );
}

// ── Toast générique ──────────────────────────────────────────

function showToast(msg) {
    var t = document.getElementById('__toast');
    if (!t) {
        t = document.createElement('div');
        t.id = '__toast';
        Object.assign(t.style, {
            position: 'fixed', bottom: '30px', left: '50%',
            transform: 'translateX(-50%)',
            background: '#1A1208', color: '#F5C518',
            border: '2px solid #F5C518',
            fontFamily: "'Oswald',sans-serif", fontSize: '13px',
            letterSpacing: '1px', padding: '10px 18px',
            borderRadius: '6px', zIndex: '9999',
            boxShadow: '0 4px 16px rgba(0,0,0,.6)',
            textAlign: 'center', whiteSpace: 'pre-line',
            maxWidth: '280px', pointerEvents: 'none',
        });
        document.body.appendChild(t);
    }
    t.textContent = msg;
    t.style.display = 'block';
    clearTimeout(t._timer);
    t._timer = setTimeout(function () { t.style.display = 'none'; }, 4000);
}

// ── Fetch NUI helper ─────────────────────────────────────────

function nuiFetch(endpoint, data) {
    fetch('https://taxi_script/' + endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data || {}),
    }).catch(function () {});
}
