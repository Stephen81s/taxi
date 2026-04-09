// ============================================================
//  Downtown Cab Co. — taximeter.js  v1.3
//  Affichage compteur Schmidt Model G4
// ============================================================

var meterActive = false;

// ── Toggle depuis le bouton "Tarif" du compteur ──────────────

function toggleMeter() {
    nuiFetch('toggleMeter', {});
}

// ── Activation (depuis NUI message ou course) ────────────────

function setMeterOn(startPrice, rateKm) {
    meterActive = true;

    var price = document.getElementById('meterPrice');
    if (price) price.textContent = '$' + parseFloat(startPrice || 0).toFixed(2);

    var rate = document.getElementById('meterRate');
    if (rate && rateKm) rate.textContent = '$' + rateKm + '/km';

    var ledOn  = document.getElementById('ledOn');
    var ledOff = document.getElementById('ledOff');
    if (ledOn)  ledOn.classList.add('active');
    if (ledOff) ledOff.classList.add('off');

    var status = document.getElementById('meterStatus');
    if (status) { status.textContent = 'HIRED'; status.classList.add('hired'); }
}

// ── Désactivation ────────────────────────────────────────────

function setMeterOff() {
    meterActive = false;

    var ledOn  = document.getElementById('ledOn');
    var ledOff = document.getElementById('ledOff');
    if (ledOn)  ledOn.classList.remove('active');
    if (ledOff) ledOff.classList.remove('off');

    var price = document.getElementById('meterPrice');
    if (price) price.textContent = '$0.00';

    var rate = document.getElementById('meterRate');
    if (rate) rate.textContent = '$--/km';

    var status = document.getElementById('meterStatus');
    if (status) { status.textContent = 'VACANT'; status.classList.remove('hired'); }
}

// ── Mise à jour affichage ────────────────────────────────────

function updateMeterDisplay(price, rateKm) {
    if (price !== undefined) {
        var el = document.getElementById('meterPrice');
        if (el) {
            var formatted = '$' + parseFloat(price).toFixed(2);
            if (el.textContent !== formatted) {
                el.textContent = formatted;
                // Flash LED vert
                el.style.color      = '#FFFFFF';
                el.style.textShadow = '0 0 18px #FFFFFF';
                setTimeout(function () {
                    el.style.color      = '';
                    el.style.textShadow = '';
                }, 120);
            }
        }
    }
    if (rateKm !== undefined && rateKm !== null) {
        var r = document.getElementById('meterRate');
        if (r) r.textContent = '$' + rateKm + '/km';
    }
}

// ── Reset (bouton Ext.Clr) ───────────────────────────────────

function resetMeter() {
    var price = document.getElementById('meterPrice');
    if (price) price.textContent = '$0.00';
    nuiFetch('resetTarif', {});
}
