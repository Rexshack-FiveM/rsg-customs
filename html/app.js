(() => {
'use strict';
const app = document.getElementById('app');
let T = {}, S = null, P = null, group = null, section = null, busy = false, closeModal = null;
const GROUPS = ['performance', 'body', 'paint', 'wheels', 'lights', 'extras', 'interior'];

const t = (k, ...a) => { let i = 0; return (T[k] || k).replace(/%s/g, () => (a[i] !== undefined ? a[i++] : '')); };
const h = (tag, attrs, ...kids) => {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs || {})) {
    if (k === 'class') e.className = v; else if (k.startsWith('on')) e.addEventListener(k.slice(2), v);
    else if (v === true) e.setAttribute(k, ''); else if (v !== false && v != null) e.setAttribute(k, v);
  }
  for (const c of kids.flat()) if (c != null && c !== false) e.append(c.nodeType ? c : document.createTextNode(String(c)));
  return e;
};
const NS = 'http://www.w3.org/2000/svg';
const ICONS = { x: 'M6 6l12 12M18 6L6 18', check: 'M5 13l4 4L19 7', warn: 'M12 4l9 16H3zM12 10v4M12 17h.01',
  wrench: 'M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.4 2.4-2.6-.6-.6-2.6z', undo: 'M9 14L4 9l5-5M4 9h10a6 6 0 0 1 0 12h-3' };
const ico = (n, size = 16) => {
  const s = document.createElementNS(NS, 'svg');
  for (const [k, v] of Object.entries({ viewBox: '0 0 24 24', width: size, height: size, fill: 'none', stroke: 'currentColor', 'stroke-width': 2, 'stroke-linecap': 'round', 'stroke-linejoin': 'round', 'aria-hidden': 'true' })) s.setAttribute(k, v);
  const p = document.createElementNS(NS, 'path'); p.setAttribute('d', ICONS[n]); s.append(p); return s;
};
const post = (name, body) => fetch('https://' + GetParentResourceName() + '/' + name, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body || {}) }).then(r => r.json()).catch(() => ({ ok: false, err: 'err_generic' }));
const money = n => '$' + Math.floor(n || 0).toLocaleString('en-US');
const toast = (msg, err) => { const e = h('div', { class: 'toast' + (err ? ' err' : '') }, ico(err ? 'warn' : 'check'), msg); document.getElementById('toasts').append(e); setTimeout(() => e.remove(), 3500); };

// One request at a time. Returns the answer, or null when it was refused.
const ask = async (name, body) => {
  if (busy) return null;
  busy = true;
  const visit = S, r = await post(name, body);
  busy = false;
  if (S !== visit || !S) return null;
  if (r.cash !== undefined) { S.cash = r.cash; S.bank = r.bank; }
  if (name === 'repair' && r.repair) S.repair = r.repair;
  if (r.options) P = r; else if (r.ok && r.total !== undefined && P) Object.assign(P, { total: r.total, count: r.count });
  if (!r.ok) toast(t(r.err || 'err_generic'), true);
  draw();
  return r.ok ? r : null;
};
const open = async (id, tab) => { if (await ask('section', { id, tab })) { section = id; draw(); const m = app.querySelector('main'); if (m) { const on = m.querySelector('.on'); m.scrollTop = 0; if (on) on.scrollIntoView({ block: 'center' }); } } };
const inGroup = g => S.sections.filter(s => s.group === g);

const pay = async () => { const r = await ask('pay'); if (r) toast(r.paid > 0 ? t('paid', money(r.paid)) : t('saved')); };
const repair = async () => { const r = await ask('repair'); if (r) { S.damaged = false; toast(t('repaired', money(r.paid))); draw(); } };
const leave = () => {
  if (!S || closeModal) return;
  if (!P || !P.count) return post('close');
  const keep = h('button', { onclick: () => closeModal() }, t('stay'));
  const bg = h('div', { class: 'modalbg' }, h('div', { class: 'modal', role: 'dialog', 'aria-modal': 'true', 'aria-label': t('leave_title') },
    h('h2', null, t('leave_title')), h('p', null, t('leave_text')),
    h('div', { class: 'acts' }, keep, h('button', { onclick: () => { closeModal(); post('close'); } }, t('leave_yes')))));
  closeModal = () => { bg.remove(); closeModal = null; };
  document.body.append(bg); keep.focus();
};

const option = (o, i) => h('button', { class: 'opt' + (o.on ? ' on' : ''), 'aria-pressed': o.on ? 'true' : 'false', 'data-k': 'o' + i, onclick: () => ask('pick', { i: i + 1 }) },
  h('span', { class: 'dot' }), o.swatch ? h('span', { class: 'sw', style: 'background:#' + o.swatch }) : null, h('span', { class: 'nm' }, o.name),
  o.own ? h('span', { class: 'tag' }, ico('check', 12), t('installed')) : h('b', null, o.price ? money(o.price) : t('free')));

function draw() {
  if (!S) return;
  // Keep the place in the lists, and the keyboard's place, over a redraw.
  const old = app.querySelector('main'), oldS = app.querySelector('.sections'), at = old ? old.scrollTop : 0, atS = oldS ? oldS.scrollTop : 0;
  const focus = document.activeElement && document.activeElement.dataset ? document.activeElement.dataset.k : null;
  const total = P ? P.total : 0, count = P ? P.count : 0, short = total > Math.max(S.cash, S.bank);
  const sec = S.sections.find(s => s.id === section);
  app.querySelector('aside').replaceChildren(...[
    h('header', null, h('div', { class: 'who' }, h('h1', null, S.shop), h('div', null, h('span', { class: 'mut' }, S.car), h('span', { class: 'plate' }, S.plate))),
      h('button', { class: 'icon', title: t('close'), 'aria-label': t('close'), 'data-k': 'x', onclick: leave }, ico('x'))),
    h('nav', { 'aria-label': t('groups') }, GROUPS.filter(g => inGroup(g).length).map(g => h('button', { class: g === group ? 'on' : '', 'aria-pressed': String(g === group), 'data-k': 'g' + g, onclick: () => { if (busy) return; group = g; open(inGroup(g)[0].id); } }, t('group_' + g)))),
    h('div', { class: 'sections' }, inGroup(group).map(s => h('button', { class: s.id === section ? 'on' : '', 'aria-pressed': String(s.id === section), 'data-k': 's' + s.id, onclick: () => open(s.id) }, s.name))),
    h('div', { class: 'head' }, h('h3', null, sec ? sec.name : ''), P && P.note ? h('span', { class: 'mut small' }, P.note) : null),
    P && P.tabs ? h('div', { class: 'tabs' }, P.tabs.map(x => h('button', { class: x.id === P.tab ? 'on' : '', 'aria-pressed': String(x.id === P.tab), 'data-k': 't' + x.id, onclick: () => open(section, x.id) }, x.name))) : null,
    h('main', null, P ? P.options.map(option) : null),
    h('footer', null,
      h('div', { class: 'line small mut' }, h('span', null, t('cash') + ' ' + money(S.cash)), h('span', null, t('bank') + ' ' + money(S.bank))),
      h('div', { class: 'line' }, h('span', null, t('changes', count)), h('span', { class: 'big' + (short ? ' short' : '') }, money(total))),
      short ? h('div', { class: 'small short' }, t('err_funds')) : null,
      h('div', { class: 'acts' },
        h('button', { class: 'icon', title: t('undo'), 'aria-label': t('undo'), 'data-k': 'undo', disabled: !count, onclick: () => ask('reset') }, ico('undo')),
        h('button', { class: 'pri', 'data-k': 'pay', disabled: !count || short, onclick: pay }, total > 0 || !count ? t('pay', money(total)) : t('save'))),
      S.damaged && S.repair ? h('button', { 'data-k': 'fix', onclick: repair }, ico('wrench'), t('repair', money(S.repair))) : null)].filter(Boolean));
  const m = app.querySelector('main'); m.scrollTop = at; app.querySelector('.sections').scrollTop = atS;
  if (focus) { const f = app.querySelector('[data-k="' + focus + '"]'); if (f) f.focus({ preventScroll: true }); }
}

/* ---------- looking around: drag and scroll next to the panel ---------- */
let drag = null, turn = { dx: 0, dy: 0, zoom: 0 }, sending = false;
const flush = () => { if (sending) return; sending = true; requestAnimationFrame(() => { sending = false; const b = turn; turn = { dx: 0, dy: 0, zoom: 0 }; if (S) post('turn', b); }); };
app.addEventListener('mousedown', e => { if (e.target === app) { drag = [e.clientX, e.clientY]; app.classList.add('drag'); } });
window.addEventListener('mousemove', e => { if (!drag) return; turn.dx += e.clientX - drag[0]; turn.dy += e.clientY - drag[1]; drag = [e.clientX, e.clientY]; flush(); });
window.addEventListener('mouseup', () => { drag = null; app.classList.remove('drag'); });
app.addEventListener('wheel', e => { if (e.target !== app) return; turn.zoom += Math.sign(e.deltaY); flush(); }, { passive: true });

window.addEventListener('keydown', e => {
  if (!S) return;
  if (e.key === 'Escape') { if (closeModal) closeModal(); else leave(); return; }
  if (closeModal || document.activeElement && document.activeElement.tagName === 'BUTTON' && !e.key.startsWith('Arrow')) return;
  const d = { ArrowLeft: [20, 0], ArrowRight: [-20, 0], ArrowUp: [0, 12], ArrowDown: [0, -12] }[e.key];
  if (d) { e.preventDefault(); turn.dx += d[0]; turn.dy += d[1]; flush(); }
});

window.addEventListener('message', e => {
  const d = e.data || {};
  if (d.action === 'show') {
    T = d.labels; S = d; P = null; busy = false; section = null;
    app.replaceChildren(h('div', { class: 'hint' }, t('hint')), h('aside', null)); app.classList.remove('hidden');
    group = GROUPS.find(g => inGroup(g).length); draw();
    open(inGroup(group)[0].id);
  } else if (d.action === 'hide') { S = null; P = null; drag = null; if (closeModal) closeModal(); app.classList.add('hidden'); app.replaceChildren(); }
});
})();
