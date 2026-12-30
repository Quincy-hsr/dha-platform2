/* DHA — Lien Vantage : si le lien affiche « page indisponible », l'ouvrir en navigation privée.
   Sous chaque grand bouton vers vantagemarkets.com : « Si le lien ne marche pas… » + étapes + copier le lien. */
(function () {
  if (window.__dhaPriv) return; window.__dhaPriv = true;
  var css = '.pv-note{margin:14px 0 12px;padding:14px 16px;border-radius:14px;border:1px solid rgba(255,184,0,.55);background:rgba(255,184,0,.08);color:#E8F4FF;font-size:14.5px;line-height:1.55;text-align:left}' +
    '.pv-note b{color:#FFD24A}.pv-det summary{cursor:pointer;margin-top:6px;color:#00D4FF;text-decoration:underline;font-size:14px;min-height:32px;display:inline-flex;align-items:center}.pv-det summary:focus-visible{outline:2px solid #00D4FF;outline-offset:2px}.pv-note ol{margin:8px 0 0 18px;padding:0}.pv-note li{margin:3px 0}' +
    '.pv-copy{display:inline-flex;align-items:center;gap:8px;margin-top:10px;padding:10px 14px;border-radius:10px;border:1px solid rgba(255,210,74,.6);background:rgba(255,210,74,.12);color:#FFD24A;font:inherit;font-weight:700;font-size:14px;cursor:pointer;min-height:44px}' +
    '.pv-copy:focus-visible,.pv-box button:focus-visible,.pv-box a:focus-visible{outline:2px solid #00D4FF;outline-offset:2px}' +
    '.pv-ov{position:fixed;inset:0;z-index:2147483000;display:flex;align-items:center;justify-content:center;padding:16px;background:rgba(3,6,15,.84);backdrop-filter:blur(6px);-webkit-backdrop-filter:blur(6px)}' +
    '.pv-box{width:min(440px,100%);max-height:calc(100dvh - 32px);overflow:auto;padding:24px 20px 20px;border-radius:22px;background:linear-gradient(160deg,#0f1c42,#070c1c);border:1px solid rgba(255,184,0,.5);color:#E8F4FF;font-size:15px;line-height:1.55;text-align:left}' +
    '.pv-box h2{margin:0 0 10px;font-size:20px;line-height:1.3}.pv-box ol{margin:10px 0 14px 18px;padding:0}.pv-box li{margin:6px 0}.pv-box b{color:#FFD24A}' +
    '.pv-ok{display:block;width:100%;padding:15px;border:0;border-radius:14px;background:linear-gradient(135deg,#00C46A,#00F07F);color:#02130a;font:inherit;font-weight:800;font-size:15px;cursor:pointer}' +
    '.pv-alt{display:block;text-align:center;margin-top:12px;color:rgba(232,244,255,.6);font-size:13.5px}' +
    '.pv-lien{margin:4px 0 0;padding:10px 12px;border-radius:10px;background:#050914;border:1px solid rgba(255,255,255,.14);font-size:12px;word-break:break-all;color:rgba(232,244,255,.7);user-select:all;-webkit-user-select:all}' +
    '.pv-ok-msg{color:#00F07F;font-weight:700}';
  var ETAPES = '<li><b>Copie le lien</b> avec le bouton.</li>' +
    '<li>Ouvre un <b>onglet de navigation privée</b> :<br>iPhone (Safari) : bouton onglets ▢▢ → <b>Privé</b> → <b>+</b><br>Android (Chrome) : <b>⋮</b> → <b>Nouvel onglet de navigation privée</b></li>' +
    '<li><b>Colle le lien</b> dans la barre d\'adresse et inscris-toi.</li>';

  function copier(lien, done) {
    function ok() { if (done) done(true); }
    function plan() {
      try { var t = document.createElement('textarea'); t.value = lien; t.setAttribute('readonly', ''); t.style.position = 'fixed'; t.style.opacity = '0'; document.body.appendChild(t); t.select(); var r = document.execCommand('copy'); t.remove(); if (done) done(r); } catch (e) { if (done) done(false); }
    }
    if (navigator.clipboard && window.isSecureContext) navigator.clipboard.writeText(lien).then(ok, plan); else plan();
  }

  function fenetre(lien) {
    if (document.querySelector('.pv-ov')) return;
    var last = document.activeElement;
    var ov = document.createElement('div'); ov.className = 'pv-ov';
    ov.setAttribute('role', 'dialog'); ov.setAttribute('aria-modal', 'true'); ov.setAttribute('aria-labelledby', 'pv-t');
    ov.innerHTML = '<div class="pv-box"><h2 id="pv-t">🕶️ Ouvre le lien en navigation privée</h2>' +
      '<p style="margin:0">Sinon Vantage affiche « page indisponible ». <span class="pv-ok-msg" id="pv-etat"></span></p><ol>' + ETAPES + '</ol>' +
      '<div class="pv-lien">' + lien.replace(/&/g, '&amp;').replace(/</g, '&lt;') + '</div>' +
      '<button type="button" class="pv-ok" id="pv-copy" style="margin-top:14px">📋 Copier le lien</button>' +
      '<a class="pv-alt" href="' + lien.replace(/"/g, '&quot;') + '" target="_blank" rel="noopener sponsored">Ouvrir quand même dans un onglet normal</a>' +
      '<button type="button" class="pv-alt" id="pv-close" style="border:0;background:none;width:100%;cursor:pointer;text-decoration:underline">Fermer</button></div>';
    document.body.appendChild(ov);
    var etat = ov.querySelector('#pv-etat'), bc = ov.querySelector('#pv-copy');
    function marquer(r) { etat.textContent = r ? '✅ Lien copié !' : ''; bc.textContent = r ? '✅ Lien copié, colle-le dans un onglet privé' : '📋 Copier le lien'; }
    copier(lien, marquer);
    bc.onclick = function () { copier(lien, marquer); };
    function fermer() { ov.remove(); document.removeEventListener('keydown', esc); if (last && last.focus) last.focus(); }
    function esc(e) { if (e.key === 'Escape') fermer(); }
    ov.querySelector('#pv-close').onclick = fermer;
    ov.addEventListener('click', function (e) { if (e.target === ov) fermer(); });
    document.addEventListener('keydown', esc);
    setTimeout(function () { bc.focus(); }, 50);
  }

  function preparer() {
    if (!document.getElementById('pv-css')) { var st = document.createElement('style'); st.id = 'pv-css'; st.textContent = css; document.head.appendChild(st); } cssOk = true;
    [].forEach.call(document.querySelectorAll('a[href*="vantagemarkets.com"]'), noter);
  }
  var cssOk = false;
  function noter(a) {
      if (!a || a.__pvNote || a.closest('.pv-box') || a.closest('.sticky')) return;
      if (!cssOk && !document.getElementById('pv-css')) { var st2 = document.createElement('style'); st2.id = 'pv-css'; st2.textContent = css; document.head.appendChild(st2); }
      cssOk = true; a.__pvNote = true;
      var lien = a.href;
      var n = document.createElement('div'); n.className = 'pv-note'; n.setAttribute('role', 'note');
      n.innerHTML = '🕶️ <b>Si le lien ne marche pas, ouvre-le en navigation privée.</b>' +
        '<details class="pv-det"><summary>Comment faire ?</summary><ol>' + ETAPES + '</ol>' +
        '<button type="button" class="pv-copy">📋 Copier le lien</button></details>';
      a.parentNode.insertBefore(n, a.nextSibling);
      var b = n.querySelector('.pv-copy');
      b.onclick = function () { copier(lien, function (r) { b.textContent = r ? '✅ Lien copié' : '📋 Copier le lien'; if (r) setTimeout(function () { b.textContent = '📋 Copier le lien'; }, 3000); }); };
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', preparer); else preparer();
  window.DHAPriv = { ouvrir: fenetre, noter: noter };
})();
