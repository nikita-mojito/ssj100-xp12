/* global EFBLogic, EFB_CHECKLISTS, EFB_CHECKLIST_SOURCE */
(function () {
  'use strict';

  const L = EFBLogic;
  const $ = id => document.getElementById(id);
  const pages = [
    ['home', 'Overview'], ['ofp', 'Flight plan'], ['perf', 'Performance'],
    ['wb', 'Weight & balance'], ['ground', 'Ground'], ['checklist', 'Checklist'],
    ['map', 'Airport map'], ['settings', 'Settings']
  ];
  const titles = {
    home: 'Overview', ofp: 'Flight plan', perf: 'Performance', wb: 'Weight & balance',
    ground: 'Ground services', checklist: 'Normal checklist', map: 'Airport map', settings: 'Settings'
  };
  const mock = {
    native: false, ready: true, gs: 0, lat: 59.273, lon: 38.015, hdg: 32, alt: 394,
    fuel: 6133, gw: 41279, emptyWeight: 30723, zulu: 44520, onGround: 1, parking: 1,
    load: 0, loadMsg: '', NumPas: 80, CargoWT: 1600, Distance: 900, Alternative: 250,
    Contingiency: 3, Taxi: 15, Apu: 20, NF: 6566, TF: 5629, CF: 169, PF: 768,
    PW: 7600, CW: 1600, TW: 41279, zfwCG: 22.39, towCG: 24, landingCG: 23.1,
    cgFwd: 12, cgAft: 32.3, cgTargetMet: 1, targetCG: 24, gpu1: 0, gpu2: 0,
    doorL: 1, doorR: 0, cargoFwd: 0, cargoAft: 0, ice: 0
  };
  const query = new URLSearchParams(window.location.search);
  const requestedPage = query.get('page');
  let sim = { ...mock };
  let ofpText = '';
  let mapData = null;
  let mapLoading = false;
  let toastTimer;

  function storedTheme() {
    try {
      const value = localStorage.getItem('ilabs-ssj-theme');
      if (value === 'dark' || value === 'light') return value;
    } catch (error) { /* Native file storage can be unavailable; dark remains the default. */ }
    return 'dark';
  }
  function runwayState() {
    return {
      airport: '', runways: [], runway: '', elevationFt: null, tora: 2500, lda: 2500,
      clearway: 0, stopway: 0, slope: null, slopeSource: 'Not measured', magVar: 0,
      windDir: 0, windKt: 0, oat: 15, qnh: 1013.25, surface: 'dry', mu: .6,
      bleed: 0, factor: 1.67, automatic: false, turbulence: false, probeToken: 0,
      message: 'Enter ICAO and load installed scenery.'
    };
  }
  const ui = {
    page: pages.some(p => p[0] === requestedPage) ? requestedPage : 'home',
    perfTab: query.get('mode') === 'landing' ? 'L' : 'T',
    theme: ['dark', 'light'].includes(query.get('theme')) ? query.get('theme') : storedTheme(),
    toFlap: 1, ldgFlap: 6,
    checkPage: 0, checks: new Set(), zoom: 0.12, follow: true, ofpPage: 0,
    perfOps: { T: runwayState(), L: runwayState() }
  };
  const checklists = Array.isArray(EFB_CHECKLISTS) ? EFB_CHECKLISTS : [];

  function esc(value) {
    return String(value ?? '').replace(/[&<>"']/g, c => ({
      '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
    }[c]));
  }
  function applyTheme() {
    document.documentElement.dataset.theme = ui.theme;
    document.querySelector('meta[name="color-scheme"]').content = ui.theme;
  }
  function toast(message) {
    const el = $('toast');
    el.textContent = message;
    el.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => el.classList.remove('show'), 3200);
  }
  async function call(name, args = {}) {
    if (window.xplane && typeof window.xplane[name] === 'function') return window.xplane[name](args);
    if (name === 'getState') return { ...sim, native: false };
    if (name === 'setData') { sim[args.name] = args.value; return { ok: true }; }
    if (name === 'command') {
      if (args.name === 'LOAD') sim.load = 1;
      if (args.name === 'CANCEL_LOAD') sim.load = 0;
      return { ok: true };
    }
    if (name === 'readData') {
      const paths = { ofp: 'ofp.txt', airports: 'airports.txt', airport: `airports/${args.id}.txt` };
      try {
        const response = await fetch(`/data/${paths[args.name]}`);
        if (!response.ok) throw new Error('Not found');
        return { ok: true, text: await response.text() };
      } catch (error) {
        return { ok: false, text: args.name === 'ofp' ? 'iLabs SSJ — FLIGHT PLAN\n\nNo OFP imported in preview.' : '' };
      }
    }
    if (name === 'probeTerrain') return { ok: false, error: 'Terrain probe requires X-Plane; enter slope manually.', magneticVariation: 11 };
    return { ok: false };
  }
  function ground() {
    return Number(sim.onGround) === 1 && Number(sim.parking) > 0.5;
  }
  function groundDetails() {
    return `Ground ${Number(sim.onGround) === 1 ? 'YES' : 'NO'} · GS ${L.fmt(Number(sim.gs) * 1.943844, 1)} kt · Parking ${Number(sim.parking) > 0.5 ? 'SET' : 'OFF'}`;
  }
  function interlockToast() {
    toast(`Aircraft must be on ground with parking brake set · ${groundDetails()}`);
  }
  async function setData(name, value) {
    if (!ground()) { interlockToast(); return false; }
    const r = await call('setData', { name, value });
    if (r && r.ok) sim[name] = value;
    if (!r || !r.ok) toast(r?.error || 'Dataref not available');
    return r?.ok === true;
  }
  function button(label, action, kind = '', extra = '') {
    return `<button class="button ${kind}" data-action="${action}" ${extra}>${label}</button>`;
  }
  function metric(label, value, unit) {
    return `<article class="card metric"><span class="metric-label">${label}</span><strong class="metric-value">${value}</strong><span class="metric-unit">${unit}</span></article>`;
  }
  function stepper(label, key, step, min, max, unit = '') {
    return `<div class="field"><label for="wb-${key}">${label}</label><div class="stepper"><button class="step" data-action="adjust" data-key="${key}" data-step="${step}" data-min="${min}" data-max="${max}" data-dir="-1" aria-label="Decrease ${label}">−</button><span class="wb-value"><input id="wb-${key}" class="field-value wb-number" data-wb-field="${key}" type="number" inputmode="decimal" step="${step}" min="${min}" max="${max}" value="${sim[key]}" aria-label="${label}"><span class="field-unit"> ${unit}</span></span><button class="step" data-action="adjust" data-key="${key}" data-step="${step}" data-min="${min}" data-max="${max}" data-dir="1" aria-label="Increase ${label}">+</button></div></div>`;
  }
  function nav() {
    $('navigation').innerHTML = pages.map((p, i) => `<button class="nav-button ${ui.page === p[0] ? 'active' : ''}" data-page="${p[0]}"><span class="nav-index">0${i + 1}</span>${p[1]}</button>`).join('');
  }
  function header() {
    $('page-title').textContent = titles[ui.page];
    $('section-label').textContent = ui.page === 'wb' ? 'AIRCRAFT LOADING' : 'iLABS SSJ 100–95B';
    const z = ((Math.floor(sim.zulu || 0) % 86400) + 86400) % 86400;
    $('clock').textContent = `${String(Math.floor(z / 3600)).padStart(2, '0')}:${String(Math.floor(z % 3600 / 60)).padStart(2, '0')}Z`;
    $('connection').textContent = sim.native === false ? 'Preview' : 'X-Plane';
  }
  function render() {
    header();
    nav();
    const views = { home, ofp, perf, wb, ground: services, checklist, map: mapPage, settings };
    $('view').innerHTML = views[ui.page]();
    if (ui.page === 'wb') requestAnimationFrame(drawCG);
    if (ui.page === 'map') requestAnimationFrame(drawMap);
  }

  function home() {
    return `<div class="grid"><article class="card hero"><div><p class="eyebrow">READY FOR YOUR NEXT FLIGHT</p><h2>Everything for the journey.<br>Nothing in the way.</h2><p>${mapData?.selected ? `Near ${mapData.selected.id} · ${esc(mapData.selected.name)}` : 'SSJ 100–95B · Electronic flight bag'}</p></div>${button('Airport map', 'open-map', 'primary')}</article><div class="grid four">${metric('GROUND SPEED', L.fmt(sim.gs * 1.943844), 'KT')}${metric('ALTITUDE', L.fmt(sim.alt), 'FT')}${metric('FUEL', L.fmt(sim.fuel), 'KG')}${metric('GROSS WEIGHT', L.fmt(sim.gw), 'KG')}</div><div class="grid two"><article class="card"><h2>Flight plan</h2><p class="caption">Your SimBrief OFP, ready offline.</p>${button('Open flight plan', 'open-ofp', 'subtle')}</article><article class="card"><h2>Aircraft loading</h2><p class="caption">Payload, fuel and CG–GW envelope.</p>${button('Weight & balance', 'open-wb', 'subtle')}</article></div></div>`;
  }
  async function loadOFP() {
    const r = await call('readData', { name: 'ofp' });
    ofpText = r?.text || 'No flight plan found. Import a SimBrief OFP with tools/efb_data.py.';
    if (ui.page === 'ofp') render();
  }
  function ofp() {
    const lines = (ofpText || 'Loading flight plan…').split('\n');
    const per = 28;
    const pagesCount = Math.max(1, Math.ceil(lines.length / per));
    const page = Math.min(ui.ofpPage, pagesCount - 1);
    ui.ofpPage = page;
    return `<article class="card"><div class="card-head"><div><h2>Operational flight plan</h2><p class="caption">Plain text · ${lines.length} lines</p></div>${button('Reload', 'reload-ofp', 'small subtle')}</div><pre class="ofp">${esc(lines.slice(page * per, (page + 1) * per).join('\n'))}</pre><div class="divider"></div><div class="actions">${button('Previous', 'ofp-prev', 'small subtle')}${button('Next', 'ofp-next', 'small subtle')}<span class="caption">Page ${page + 1} of ${pagesCount}</span></div></article>`;
  }

  function speedCard(label, value, unit = 'KT') {
    return `<article class="card speed-card"><span class="metric-label">${label}</span><strong class="metric-value">${value}</strong><span class="metric-unit">${unit}</span></article>`;
  }
  function currentRunway() { return currentOps().runways.find(r => r.id === currentOps().runway) || null; }
  function perfCalculation() {
    const ops = currentOps(), runway = currentRunway(), masses = L.masses(sim);
    if (!runway || !Number.isFinite(ops.elevationFt)) return { ops, runway, unavailable: 'Load an airport and select a runway direction.' };
    const wind = L.windComponents(ops.windDir + ops.magVar, runway.bearing, ops.windKt);
    const common = {
      mass: ui.perfTab === 'T' ? masses.tow : masses.ldw, oat: ops.oat,
      pressureAltitude: L.pressureAltitude(ops.elevationFt, ops.qnh),
      headwindKt: wind.headwindKt, headwindMs: wind.headwindKt * .514444,
      slope: ops.slope, friction: ops.surface === 'dry' ? .6 : ops.mu
    };
    if (!Number.isFinite(ops.slope)) return { ops, runway, wind, ...common, unavailable: 'Measure the runway slope with Auto or enter it manually.' };
    const result = ui.perfTab === 'T'
      ? L.takeoffPerformance({ ...common, flaps: ui.toFlap, cg: sim.towCG, tora: ops.tora, clearway: ops.clearway, stopway: ops.stopway, bleed: ops.bleed })
      : L.landingPerformance({ ...common, flaps: ui.ldgFlap, lda: ops.lda, factor: ops.factor, automatic: ops.automatic, turbulence: ops.turbulence });
    return { ops, runway, wind, ...common, result };
  }
  function distanceCard(label, value, detail) {
    return `<article class="card distance-card"><span class="metric-label">${label}</span><strong>${Number.isFinite(value) ? `${L.fmt(value)} <small>m</small>` : 'N/A'}</strong><span class="caption">${detail}</span></article>`;
  }
  function perfResults(calc = perfCalculation()) {
    if (calc.unavailable) return `<article class="card perf-unavailable"><p class="note warning">${esc(calc.unavailable)}</p></article>`;
    const r = calc.result;
    if (ui.perfTab === 'T') {
      const s = r.speeds;
      return `${speedCard('V1', s?.v1 ?? 'N/A')}${speedCard('VR', s?.vr ?? 'N/A')}${speedCard('V2', s?.v2 ?? 'N/A')}${speedCard('THS', s?.trim == null ? 'N/A' : L.fmt(s.trim, 1), 'DEG')}<div class="distance-results">${distanceCard('BALANCED AVAILABLE', r.balanced?.distance, `V1/VR ${r.balanced ? r.balanced.ratio.toFixed(3) : 'N/A'}`)}${distanceCard('AFM REQUIRED', r.required, r.margin == null ? 'Outside graph coverage' : `Margin ${L.fmt(r.margin)} m · not a GO/NO-GO decision`)}</div>`;
    }
    const a = r.approach;
    return `${speedCard('VREF', a?.vref ?? 'N/A')}${speedCard('VAPP', a?.vapp ?? 'N/A')}<article class="card speed-card"><span class="metric-label">VAPP CORRECTIONS</span><strong class="metric-value small-value">${a ? `+${L.fmt(a.windCorrection)} / +${a.referenceCorrection}` : 'N/A'}</strong><span class="metric-unit">WIND / AUTO OR TURB · KT</span></article>${distanceCard('REQUIRED LANDING DISTANCE', r.required?.distance, `LDA ${L.fmt(calc.ops.lda)} m · margin ${r.margin == null ? 'N/A' : `${L.fmt(r.margin)} m`}`)}`;
  }
  function currentOps() { return ui.perfOps[ui.perfTab]; }
  function distanceMeters(a, b, c, d) {
    const rad = Math.PI / 180;
    const x = (d - b) * Math.cos((a + c) * rad / 2);
    const y = c - a;
    return Math.sqrt(x * x + y * y) * 111195;
  }
  function runwayLength(row) { return Math.round(distanceMeters(row.a, row.b, row.c, row.d) / 10) * 10; }
  function expandRunways(rows) {
    const result = [];
    rows.forEach((row, index) => {
      const names = String(row.name).split('/');
      [0, 1].forEach(direction => {
        const forward = direction === 0, a = forward ? row.a : row.c, b = forward ? row.b : row.d;
        const c = forward ? row.c : row.a, d = forward ? row.d : row.b;
        result.push({ a, b, c, d, id: `${index}:${direction}`, name: names[direction] || names[0],
          reciprocal: names[1 - direction] || '', length: runwayLength(row),
          bearing: L.bearing(a, b, c, d), label: `${names[direction] || names[0]}${names[1 - direction] ? ` → ${names[1 - direction]}` : ''}` });
      });
    });
    return result;
  }
  function perfNumber(label, key, value, step = 1, min = 0, max = 10000, unit = '') {
    return `<div class="input-group"><label for="perf-${key}">${label}${unit ? ` · ${unit}` : ''}</label><div class="perf-number"><button class="step" data-action="perf-number" data-key="${key}" data-dir="-1" data-step="${step}" data-min="${min}" data-max="${max}" aria-label="Decrease ${label}">−</button><input id="perf-${key}" class="number-input" data-perf-field="${key}" type="number" step="${step}" min="${min}" max="${max}" value="${value ?? ''}" placeholder="Required"><button class="step" data-action="perf-number" data-key="${key}" data-dir="1" data-step="${step}" data-min="${min}" data-max="${max}" aria-label="Increase ${label}">+</button></div></div>`;
  }
  function perfRunway() {
    const ops = currentOps();
    const options = ops.runways.map(r => `<option value="${esc(r.id)}" ${ops.runway === r.id ? 'selected' : ''}>RWY ${esc(r.label)} · ${L.fmt(r.bearing)}°T · ≈${r.length} m</option>`).join('');
    const distance = ui.perfTab === 'T'
      ? `${perfNumber('TORA', 'tora', ops.tora, 50, 0, 6000, 'm')}${perfNumber('CLEARWAY', 'clearway', ops.clearway, 50, 0, 2000, 'm')}${perfNumber('STOPWAY', 'stopway', ops.stopway, 50, 0, 2000, 'm')}`
      : perfNumber('LDA', 'lda', ops.lda, 50, 0, 6000, 'm');
    return `<article class="card runway-card"><div class="runway-heading"><div><h2>Airport & runway</h2><p class="caption">Direction-specific wind and slope · official declared distances</p></div><span class="ops-badge">${ui.perfTab === 'T' ? 'TAKEOFF' : 'LANDING'}</span></div><div class="runway-grid"><div class="input-group"><label for="perfAirport">AIRPORT · ICAO</label><div class="input-with-button"><input id="perfAirport" class="text-input icao-input" data-perf-field="airport" value="${esc(ops.airport)}" maxlength="8" placeholder="UUWW" autocomplete="off" spellcheck="false">${button('Load', 'perf-airport-load', 'small primary')}</div></div><div class="input-group"><label for="perfRunway">RUNWAY DIRECTION</label><select id="perfRunway" class="text-input" data-perf-field="runway" ${ops.runways.length ? '' : 'disabled'}><option value="">${ops.runways.length ? 'Select direction' : 'Load airport first'}</option>${options}</select></div><div class="field compact-field"><label>AIRPORT ELEVATION · SCENERY</label><strong class="field-value">${ops.elevationFt == null ? 'N/A' : L.fmt(ops.elevationFt)}<span class="field-unit"> ft</span></strong></div>${distance}</div><p class="note ${ops.runways.length ? '' : 'warning'}">${esc(ops.message)} Geometry length is an estimate only. Confirm TORA/LDA and clearway/stopway against current airport data.</p></article>`;
  }
  function perf() {
    const take = ui.perfTab === 'T', ops = currentOps(), calc = perfCalculation(), mass = take ? L.masses(sim).tow : L.masses(sim).ldw;
    const windText = calc.wind ? `HW ${L.fmt(calc.wind.headwindKt, 1)} kt · XW ${L.fmt(calc.wind.crosswindKt, 1)} kt · positive HW = headwind` : 'Select a runway direction to resolve wind components.';
    const configuration = take
      ? `<div class="field"><label>TAKEOFF FLAPS</label><div class="actions">${button('1+F', 'to-flap-1', ui.toFlap === 1 ? 'active' : '')}${button('2', 'to-flap-2', ui.toFlap === 2 ? 'active' : '')}</div></div><div class="input-group"><label for="perf-bleed">ENGINE / AIRFRAME BLEED</label><select id="perf-bleed" class="text-input" data-perf-field="bleed">${['No bleed', 'ECS', 'ECS + wing anti-ice', 'ECS + wing + prop anti-ice'].map((n, i) => `<option value="${i}" ${ops.bleed === i ? 'selected' : ''}>${n}</option>`).join('')}</select></div><div class="field"><label>W&B TOW CG</label><strong class="field-value">${L.fmt(sim.towCG, 2)}<span class="field-unit"> % MAC</span></strong></div>`
      : `<div class="field"><label>LANDING FLAPS · DISTANCE CHARTS</label><div class="actions">${button('FLAPS 3', 'ldg-flap-5', ui.ldgFlap === 5 ? 'active' : '')}${button('FULL', 'ldg-flap-6', ui.ldgFlap === 6 ? 'active' : '')}</div></div><div class="input-group"><label for="perf-factor">LANDING DISTANCE FACTOR</label><select id="perf-factor" class="text-input" data-perf-field="factor"><option value="1.67" ${ops.factor === 1.67 ? 'selected' : ''}>1.67 · normal landing</option><option value="1.43" ${ops.factor === 1.43 ? 'selected' : ''}>1.43 · AFM chart reference</option></select></div><label class="check-toggle"><input type="checkbox" data-perf-field="automatic" ${ops.automatic ? 'checked' : ''}> Automatic approach · ΔVREF +5 kt</label><label class="check-toggle"><input type="checkbox" data-perf-field="turbulence" ${ops.turbulence ? 'checked' : ''}> Turbulence · ΔVREF +5 kt, not cumulative</label>`;
    return `<div class="mb"><div class="segmented">${button('Takeoff', 'perf-t', take ? 'active' : '')}${button('Landing', 'perf-l', !take ? 'active' : '')}</div></div>${perfRunway()}<div class="perf-layout"><div class="perf-inputs"><article class="card perf-form"><div class="card-head"><div><h2>Weather & runway state</h2><p class="caption">Manual weather · automatic terrain slope when available</p></div></div><div class="perf-field-grid">${perfNumber('WIND FROM', 'windDir', ops.windDir, 10, 0, 360, '°M')}${perfNumber('WIND SPEED', 'windKt', ops.windKt, 1, 0, 100, 'kt')}${perfNumber('OAT', 'oat', ops.oat, 1, -60, 60, '°C')}${perfNumber('QNH', 'qnh', ops.qnh, .01, 900, 1100, 'hPa')}</div><div class="perf-field-grid slope-grid"><div class="input-group"><label for="perf-slope">RUNWAY SLOPE · %</label><div class="input-with-button"><input id="perf-slope" class="text-input" data-perf-field="slope" type="number" min="-2" max="2" step="0.01" value="${ops.slope ?? ''}" placeholder="Required">${button('Auto', 'perf-probe', 'small subtle')}</div><p class="field-help">${esc(ops.slopeSource)} · positive = uphill in operating direction</p></div><div class="input-group"><label for="perf-surface">RUNWAY SURFACE</label><select id="perf-surface" class="text-input" data-perf-field="surface"><option value="dry" ${ops.surface === 'dry' ? 'selected' : ''}>DRY · μ 0.60</option><option value="manual" ${ops.surface === 'manual' ? 'selected' : ''}>Manual normalized μ</option></select></div>${ops.surface === 'manual' ? perfNumber('FRICTION μ', 'mu', ops.mu, .01, .3, .6) : ''}<div class="field compact-field"><label>PRESSURE ALTITUDE · ISA</label><strong class="field-value">${Number.isFinite(calc.pressureAltitude) ? L.fmt(calc.pressureAltitude) : 'N/A'}<span class="field-unit"> ft</span></strong></div></div><p class="note">${windText}</p></article><article class="card perf-form"><div class="card-head"><div><h2>${take ? 'Takeoff configuration' : 'Landing configuration'}</h2><p class="caption">Mass is linked to the current W&B plan</p></div></div><div class="field mass-field"><label>${take ? 'TAKEOFF MASS' : 'LANDING MASS'} · FROM W&B</label><strong class="field-value">${L.fmt(mass)}<span class="field-unit"> kg</span></strong></div>${configuration}</article></div><div><div id="perfResults" class="perf-results">${perfResults(calc)}</div><article class="card source-card"><p class="note">${take ? 'Corrected continued/rejected distances: AFM 4.10.07; balanced field and V1/VR: 4.10.08; required reduced takeoff distance: 4.10.09; VR/V2: 4.10.12; THS: 4.10.13.' : 'Required landing distance: AFM 4.15.05; VREF: 4.15.03. VAPP applies actual headwind increment above 10 kt, capped at 15 kt; automatic approach or turbulence adds 5 kt once.'} Values are vector-graph digitization with interpolation, not certified tables. Climb, obstacle, brake-energy, tyre-speed, crosswind-limit and go-around checks are not covered: N/A, never an overall GO.</p></article></div></div>`;
  }
  async function probeRunway() {
    const ops = currentOps(), runway = currentRunway();
    if (!runway) { toast('Load an airport and select a runway direction first.'); return; }
    const token = ++ops.probeToken;
    ops.slope = null; ops.slopeSource = 'Probing both thresholds…';
    render();
    const [near, far] = await Promise.all([
      call('probeTerrain', { lat: runway.a, lon: runway.b }),
      call('probeTerrain', { lat: runway.c, lon: runway.d })
    ]);
    if (token !== ops.probeToken || ops.runway !== runway.id) return;
    const variation = near?.magneticVariation ?? far?.magneticVariation;
    if (Number.isFinite(variation)) ops.magVar = variation;
    const valid = p => p?.ok && Number.isFinite(p.elevationFt) && !(Math.abs(p.elevationFt) < .01 && Math.abs(ops.elevationFt || 0) > 500);
    if (!valid(near) || !valid(far)) {
      ops.slopeSource = near?.error || far?.error || 'Terrain height unavailable; enter slope manually.';
    } else {
      ops.slope = Math.round(100 * (far.elevationFt - near.elevationFt) / runway.length * 100) / 100;
      ops.slopeSource = `Terrain probe · ${L.fmt(near.elevationFt)} / ${L.fmt(far.elevationFt)} ft threshold elevations`;
    }
    if (ui.page === 'perf') render();
  }
  function selectPerfRunway(id) {
    const ops = currentOps(), runway = ops.runways.find(r => r.id === id);
    if (!runway) return;
    ++ops.probeToken; ops.runway = id; ops.tora = runway.length; ops.lda = runway.length;
    ops.slope = null; ops.slopeSource = 'Not measured';
    render(); probeRunway();
  }
  async function loadPerfAirport() {
    const ops = currentOps();
    ops.airport = ops.airport.trim().toUpperCase();
    if (!/^[A-Z0-9]{1,8}$/.test(ops.airport)) {
      ops.message = 'Enter a valid ICAO identifier using letters and digits.';
      render(); return;
    }
    ++ops.probeToken; ops.message = 'Loading runway geometry…'; render();
    const result = await call('readData', { name: 'airport', id: ops.airport });
    const geometry = parseAirport(result?.text || '');
    ops.runways = expandRunways(geometry.runways); ops.elevationFt = geometry.elevationFt;
    if (!result?.ok || !ops.runways.length) {
      ops.runway = ''; ops.slope = null; ops.slopeSource = 'Not measured';
      ops.message = `No runway data for ${ops.airport}. Build the scenery cache with tools/efb_data.py.`;
      render(); return;
    }
    ops.message = `${ops.airport} · ${ops.runways.length} operating directions from installed scenery.`;
    selectPerfRunway(ops.runways[0].id);
  }

  const wbFields = [
    ['Passengers', 'NumPas', 1, 0, 108, ''], ['Cargo', 'CargoWT', 100, 0, 4200, 'kg'],
    ['Trip distance', 'Distance', 100, 0, 6000, 'km'], ['Alternate', 'Alternative', 50, 0, 2000, 'km'],
    ['Reserve', 'Contingiency', 1, 0, 10, '%'], ['Taxi time', 'Taxi', 5, 0, 60, 'min'],
    ['APU time', 'Apu', 5, 0, 60, 'min']
  ];
  function wb() {
    const m = L.masses(sim);
    const target = sim.targetCG < 0 ? sim.towCG : sim.targetCG;
    return `<div class="load-layout"><div class="grid"><article class="card"><div class="card-head"><div><h2>Payload & flight fuel</h2><p class="caption ${ground() ? 'text-green' : 'warning'}">${groundDetails()}</p></div></div><div class="form-grid">${wbFields.map(f => stepper(...f)).join('')}<div class="field"><label>Planned fuel</label><strong class="field-value">${L.fmt(sim.NF)}<span class="field-unit"> kg</span></strong></div></div><div class="range-block"><div class="range-head"><label>TARGET TOW CG</label><output id="cgTargetOutput">${target.toFixed(1)}%</output></div><input aria-label="Target takeoff CG" data-range="cg" type="range" min="12" max="36" step="0.1" value="${target}"><div class="range-scale"><span>12% MAC</span><span>36% MAC</span></div></div><div class="actions mt">${button('Auto CG', 'auto-cg', 'small subtle')}${button(sim.load === 1 ? 'Loading…' : 'Apply load settings', 'load', 'primary')}${button('Cancel', 'cancel-load', 'small subtle')}</div><p class="note ${sim.cgTargetMet ? '' : 'warning'}">${sim.loadMsg ? `${esc(sim.loadMsg)} · ` : ''}${sim.cgTargetMet ? 'Mass is preserved; passengers and cargo are redistributed.' : 'Closest achievable allocation is selected.'}</p></article><div class="summary-row">${[['ZFW', m.zfw], ['TOW', m.tow], ['LDW', m.ldw]].map(x => `<div class="summary-chip"><span>${x[0]} · KG</span><strong>${L.fmt(x[1])}</strong></div>`).join('')}</div></div><article class="card chart-card"><div class="card-head"><div><h2>CG–GW diagram</h2><p class="caption">AFM envelope · % MAC / kg</p></div><span class="text-blue">● Live plan</span></div><div class="chart-wrap"><canvas id="cgChart" aria-label="CG gross weight diagram"></canvas></div><div class="legend"><span><i class="legend-tow"></i>TOW envelope / point</span><span><i class="legend-zfw"></i>ZFW envelope / point</span><span><i class="legend-ldg"></i>Landing point</span></div><div class="summary-row mt">${[['ZFW CG', sim.zfwCG], ['TOW CG', sim.towCG], ['LDG CG', sim.landingCG]].map(x => `<div class="summary-chip"><span>${x[0]}</span><strong>${L.fmt(x[1], 2)}%</strong></div>`).join('')}</div><p class="note">108-seat station geometry remains a provisional engineering model. AFM mass and CG checks still apply.</p></article></div>`;
  }
  function drawEnvelope(ctx, size, fwd, aft, color, fill) {
    const x = cg => 52 + (cg - 10) / 28 * (size.width - 82);
    const y = m => size.height - 38 - (m - 26000) / 22000 * (size.height - 68);
    ctx.beginPath();
    fwd.forEach((p, i) => i ? ctx.lineTo(x(p[1]), y(p[0])) : ctx.moveTo(x(p[1]), y(p[0])));
    aft.slice().reverse().forEach(p => ctx.lineTo(x(p[1]), y(p[0])));
    ctx.closePath(); ctx.fillStyle = fill; ctx.fill(); ctx.strokeStyle = color; ctx.lineWidth = 2; ctx.stroke();
    return { x, y };
  }
  function drawCG() {
    const c = $('cgChart');
    if (!c) return;
    const rect = c.getBoundingClientRect();
    const dpr = window.devicePixelRatio || 1;
    c.width = Math.round(rect.width * dpr); c.height = Math.round(rect.height * dpr);
    const ctx = c.getContext('2d');
    const size = { width: rect.width, height: rect.height };
    const css = getComputedStyle(document.documentElement);
    ctx.scale(dpr, dpr); ctx.clearRect(0, 0, rect.width, rect.height);
    ctx.font = '10px -apple-system,Segoe UI,sans-serif'; ctx.strokeStyle = css.getPropertyValue('--chart-grid');
    ctx.fillStyle = css.getPropertyValue('--secondary'); ctx.lineWidth = 1;
    for (let cg = 10; cg <= 38; cg += 4) {
      const x = 52 + (cg - 10) / 28 * (rect.width - 82);
      ctx.beginPath(); ctx.moveTo(x, 16); ctx.lineTo(x, rect.height - 38); ctx.stroke(); ctx.fillText(`${cg}%`, x - 8, rect.height - 18);
    }
    for (let m = 26000; m <= 48000; m += 2000) {
      const y = rect.height - 38 - (m - 26000) / 22000 * (rect.height - 68);
      ctx.beginPath(); ctx.moveTo(52, y); ctx.lineTo(rect.width - 30, y); ctx.stroke(); ctx.fillText(`${m / 1000}`, 24, y + 3);
    }
    const map = drawEnvelope(ctx, size, L.FWD_CG, L.AFT_CG, '#0a84ff', 'rgba(10,132,255,.09)');
    drawEnvelope(ctx, size, L.FWD_CG, L.ZFW_AFT_CG, '#ff453a', 'rgba(255,69,58,.035)');
    const m = L.masses(sim);
    const points = [
      ['TOW', m.tow, sim.towCG, '#0a84ff', 8, -7],
      ['ZFW', m.zfw, sim.zfwCG, '#ff453a', -36, 14],
      ['LDG', m.ldw, sim.landingCG, '#30d158', 8, -7]
    ];
    points.forEach(p => {
      const x = map.x(p[2]); const y = map.y(p[1]);
      ctx.beginPath(); ctx.arc(x, y, 5, 0, Math.PI * 2); ctx.fillStyle = p[3]; ctx.fill();
      ctx.strokeStyle = css.getPropertyValue('--card'); ctx.lineWidth = 2; ctx.stroke();
      ctx.fillStyle = p[3]; ctx.font = '600 10px -apple-system,Segoe UI,sans-serif'; ctx.fillText(p[0], x + p[4], y + p[5]);
    });
  }

  function services() {
    const items = [['GPU 1', 'gpu1'], ['GPU 2', 'gpu2'], ['Passenger door L', 'doorL'], ['Passenger door R', 'doorR'], ['Forward cargo door', 'cargoFwd'], ['Aft cargo door', 'cargoAft'], ['De-icing', 'ice']];
    return `<div class="grid two">${items.map(x => `<article class="card service"><div><h3>${x[0]}</h3><p class="caption">Ground service</p></div>${button(sim[x[1]] > 0.5 ? 'ON' : 'OFF', `service-${x[1]}`, `small toggle ${sim[x[1]] > 0.5 ? 'on' : ''}`)}</article>`).join('')}<article class="card service"><div><h3>Legacy ground / pushback</h3><p class="caption">Open aircraft terminal</p></div>${button('Open', 'legacy-ground', 'small primary')}</article></div><p class="note">${groundDetails()}</p>`;
  }

  function checklist() {
    if (!checklists.length) return '<article class="card"><p class="note warning">Checklist data could not be loaded.</p></article>';
    const list = checklists[ui.checkPage];
    const completed = list.items.filter((item, i) => ui.checks.has(`${ui.checkPage}:${i}`)).length;
    const completionName = list.title === 'COCKPIT CREW CHECK' ? 'COCKPIT CREW' : list.title === 'BEFORE TAKE OFF' ? 'BEFORE TAKEOFF' : list.title;
    return `<div class="checklist-layout"><article class="card phase-card"><div><p class="eyebrow">NORMAL CHECKLIST</p><h2>RRJ-95</h2><p class="caption">${esc(EFB_CHECKLIST_SOURCE)}</p></div><div class="phase-list">${checklists.map((phase, i) => `<button class="phase-button ${i === ui.checkPage ? 'active' : ''}" data-action="check-phase" data-index="${i}"><span>${String(i + 1).padStart(2, '0')}</span>${esc(phase.title)}</button>`).join('')}</div></article><article class="card checklist-card"><div class="card-head"><div><p class="eyebrow">PAGE ${ui.checkPage < 5 ? '1' : '2'} OF 2</p><h2>${esc(list.title)}</h2><p class="caption">${completed} / ${list.items.length} items checked</p></div>${button('Reset', 'reset-checks', 'small subtle')}</div><div class="checklist-header"><span>ITEM</span><span>RESPONSE</span><span>ROLE</span></div><div class="checklist">${list.items.map((item, i) => {
      const key = `${ui.checkPage}:${i}`;
      const done = ui.checks.has(key);
      return `<button class="check-item ${done ? 'done' : ''} ${item[3] ? 'nested' : ''}" data-action="check" data-key="${key}"><span class="check-name"><span class="box">${done ? '✓' : ''}</span>${esc(item[0])}</span><span class="check-response">${esc(item[1])}</span><span class="check-role">${esc(item[2] || '—')}</span></button>`;
    }).join('')}</div><div class="checklist-complete ${completed === list.items.length ? 'complete' : ''}">${completed === list.items.length ? `${esc(completionName)} CHECK LIST COMPLETED` : 'COMPLETE ALL ITEMS TO CLOSE THIS CHECK LIST'}</div><div class="actions mt">${button('Previous', 'check-prev', 'small subtle')}${button('Next phase', 'check-next', 'small primary')}</div></article></div>`;
  }

  function mapPage() {
    const sel = mapData?.selected;
    return `<div class="map-layout"><div class="card-head"><div><h2>${sel ? `${sel.id} · ${esc(sel.name)}` : 'Airport map'}</h2><p class="caption">Installed scenery · offline geometry</p></div><div class="actions">${button('Follow', 'map-follow', ui.follow ? 'active' : ' small')}${button('+', 'map-zoom-in', 'small')}${button('−', 'map-zoom-out', 'small')}</div></div><article class="card map-card"><canvas id="mapCanvas" class="map-canvas"></canvas></article></div>`;
  }
  async function ensureMap() {
    if (mapLoading || mapData?.geometry) return;
    mapLoading = true;
    try {
      const list = await call('readData', { name: 'airports' });
      const rows = (list.text || '').split('\n');
      let best = Infinity; let selected = null;
      for (const row of rows) {
        const p = row.split('|'); if (p.length < 4) continue;
        const lat = Number(p[1]); const lon = Number(p[2]);
        const dx = (lon - sim.lon) * Math.cos(sim.lat * Math.PI / 180); const dy = lat - sim.lat;
        const d = dx * dx + dy * dy;
        if (d < best) { best = d; selected = { id: p[0], lat, lon, name: p[3] }; }
      }
      if (selected) {
        const file = await call('readData', { name: 'airport', id: selected.id });
        mapData = { selected, text: file.text || '', geometry: parseAirport(file.text || '') };
      }
    } finally {
      mapLoading = false;
      if (ui.page === 'map') render();
    }
  }
  function parseAirport(text) {
    const a = { lines: [], runways: [], elevationFt: null };
    for (const row of text.split('\n')) {
      const p = row.trim().split(/\s+/);
      if (p[0] === 'H' && p.length >= 2 && Number.isFinite(+p[1])) a.elevationFt = +p[1];
      if (['P', 'T'].includes(p[0]) && p.length >= 5) a.lines.push({ a: +p[1], b: +p[2], c: +p[3], d: +p[4], taxi: p[0] === 'T' });
      if (p[0] === 'R' && p.length >= 6) a.runways.push({ a: +p[1], b: +p[2], c: +p[3], d: +p[4], name: p[5] });
    }
    return a;
  }
  function drawMap() {
    const c = $('mapCanvas'); if (!c) return;
    const rect = c.getBoundingClientRect(); const dpr = window.devicePixelRatio || 1;
    c.width = Math.round(rect.width * dpr); c.height = Math.round(rect.height * dpr);
    const ctx = c.getContext('2d'); const css = getComputedStyle(document.documentElement);
    ctx.scale(dpr, dpr); ctx.fillStyle = css.getPropertyValue('--map-bg'); ctx.fillRect(0, 0, rect.width, rect.height);
    if (!mapData?.geometry) {
      ctx.fillStyle = css.getPropertyValue('--secondary'); ctx.font = '13px -apple-system,Segoe UI,sans-serif';
      ctx.fillText(mapLoading ? 'Loading airport geometry…' : 'No airport geometry found', 28, 42); return;
    }
    const center = ui.follow ? { lat: sim.lat, lon: sim.lon } : mapData.selected;
    const project = (lat, lon) => [rect.width / 2 + (lon - center.lon) * 111195 * Math.cos(center.lat * Math.PI / 180) * ui.zoom, rect.height / 2 - (lat - center.lat) * 111195 * ui.zoom];
    function lines(items, color, width) {
      ctx.strokeStyle = color; ctx.lineWidth = width;
      items.forEach(r => { const a = project(r.a, r.b); const b = project(r.c, r.d); ctx.beginPath(); ctx.moveTo(...a); ctx.lineTo(...b); ctx.stroke(); });
    }
    lines(mapData.geometry.lines, css.getPropertyValue('--map-line'), 1);
    lines(mapData.geometry.lines.filter(x => x.taxi), '#ff9f0a', 1.4);
    lines(mapData.geometry.runways, css.getPropertyValue('--map-runway'), 6);
    const p = project(sim.lat, sim.lon);
    ctx.save(); ctx.translate(...p); ctx.rotate(sim.hdg * Math.PI / 180); ctx.fillStyle = '#0a84ff';
    ctx.beginPath(); ctx.moveTo(0, -11); ctx.lineTo(7, 9); ctx.lineTo(0, 5); ctx.lineTo(-7, 9); ctx.closePath(); ctx.fill(); ctx.restore();
    ctx.fillStyle = css.getPropertyValue('--secondary'); ctx.font = '11px -apple-system,Segoe UI,sans-serif'; ctx.fillText(`NORTH UP · ${Math.round(100 / ui.zoom)} M / 100 PX`, 16, 22);
  }

  function settings() {
    return `<div class="grid two"><article class="card"><h2>Appearance</h2><p class="note">Dark appearance is the default. Your selection is saved locally when storage is available.</p><div class="segmented theme-picker">${button('Dark', 'theme-dark', ui.theme === 'dark' ? 'active' : '')}${button('Light', 'theme-light', ui.theme === 'light' ? 'active' : '')}</div><div class="divider"></div><p class="caption">System typography · responsive Bento layout · kilograms, metres, feet and knots.</p></article><article class="card"><h2>Checklist source</h2><p class="note">${esc(EFB_CHECKLIST_SOURCE)}. Transcribed from the supplied two-page normal checklist; item responses and PF/PNF roles are shown without simulator automation.</p><div class="divider"></div><h2>Data</h2><p class="note">Airport geometry and runway estimates come from the installed scenery cache. Official declared distances must be entered manually.</p><div class="divider"></div>${button('Reload flight plan', 'reload-ofp', 'subtle')}</article></div>`;
  }

  async function setPage(page) {
    ui.page = page; render();
    if (page === 'ofp' && !ofpText) loadOFP();
    if (page === 'map') ensureMap();
  }
  document.addEventListener('click', async e => {
    const el = e.target.closest('button'); if (!el) return;
    if (el.dataset.page) { setPage(el.dataset.page); return; }
    const a = el.dataset.action; if (!a) return;
    if (a === 'close') return call('command', { name: 'close' });
    if (a === 'open-map') return setPage('map');
    if (a === 'open-ofp') return setPage('ofp');
    if (a === 'open-wb') return setPage('wb');
    if (a === 'theme-dark' || a === 'theme-light') {
      ui.theme = a === 'theme-dark' ? 'dark' : 'light';
      try { localStorage.setItem('ilabs-ssj-theme', ui.theme); } catch (error) { /* Keep the selection for this session. */ }
      applyTheme(); render(); return;
    }
    if (a === 'adjust') {
      const key = el.dataset.key;
      const value = L.clamp((sim[key] || 0) + Number(el.dataset.step) * Number(el.dataset.dir), Number(el.dataset.min), Number(el.dataset.max));
      await setData(key, value); render(); return;
    }
    if (a === 'auto-cg') { await setData('targetCG', -1); render(); return; }
    if (a === 'load') {
      if (!ground()) return interlockToast();
      const r = await call('command', { name: 'LOAD' });
      if (!r?.ok) toast(r?.error || `Load command unavailable · ${groundDetails()}`);
      setTimeout(refresh, 300); return;
    }
    if (a === 'cancel-load') {
      if (sim.load === 1) {
        if (!ground()) return interlockToast();
        const r = await call('command', { name: 'CANCEL_LOAD' });
        if (!r?.ok) toast(r?.error || 'Unable to cancel loading');
      }
      render(); return;
    }
    if (a.startsWith('service-')) { const key = a.slice(8); await setData(key, sim[key] > 0.5 ? 0 : 1); render(); return; }
    if (a === 'legacy-ground') { await call('command', { name: 'COMP3' }); return; }
    if (a === 'perf-t' || a === 'perf-l') { ui.perfTab = a.endsWith('t') ? 'T' : 'L'; render(); return; }
    if (a === 'perf-airport-load') return loadPerfAirport();
    if (a === 'perf-probe') return probeRunway();
    if (a === 'perf-number') {
      const ops = currentOps(), key = el.dataset.key;
      ops[key] = L.clamp((Number(ops[key]) || 0) + Number(el.dataset.step) * Number(el.dataset.dir), Number(el.dataset.min), Number(el.dataset.max));
      if (key === 'slope') ops.slopeSource = 'Manual pilot input';
      render(); return;
    }
    if (a.startsWith('to-flap-')) { ui.toFlap = Number(a.slice(-1)); render(); return; }
    if (a.startsWith('ldg-flap-')) { ui.ldgFlap = Number(a.split('-').pop()); render(); return; }
    if (a === 'reload-ofp') { ofpText = ''; if (ui.page !== 'ofp') setPage('ofp'); else { render(); loadOFP(); } return; }
    if (a === 'ofp-prev' || a === 'ofp-next') { ui.ofpPage = Math.max(0, ui.ofpPage + (a === 'ofp-next' ? 1 : -1)); render(); return; }
    if (a === 'check') { const key = el.dataset.key; ui.checks.has(key) ? ui.checks.delete(key) : ui.checks.add(key); render(); return; }
    if (a === 'reset-checks') {
      for (let i = 0; i < checklists[ui.checkPage].items.length; i++) ui.checks.delete(`${ui.checkPage}:${i}`);
      render(); return;
    }
    if (a === 'check-phase') { ui.checkPage = Number(el.dataset.index); render(); return; }
    if (a === 'check-prev' || a === 'check-next') { ui.checkPage = L.clamp(ui.checkPage + (a === 'check-next' ? 1 : -1), 0, checklists.length - 1); render(); return; }
    if (a === 'map-follow') { ui.follow = true; drawMap(); return; }
    if (a === 'map-zoom-in' || a === 'map-zoom-out') { ui.zoom = L.clamp(ui.zoom * (a === 'map-zoom-in' ? 1.5 : 1 / 1.5), 0.008, 1.5); drawMap(); }
  });
  async function updateWbField(target) {
    const key = target.dataset.wbField;
    if (!key) return;
    const value = Number(target.value);
    if (target.value.trim() === '' || !Number.isFinite(value)) { target.value = sim[key]; return; }
    const bounded = L.clamp(value, Number(target.min), Number(target.max));
    await setData(key, key === 'NumPas' ? Math.floor(bounded) : bounded);
    render();
  }
  function updatePerfField(target, finalize) {
    const field = target.dataset.perfField, ops = currentOps();
    if (!field) return;
    if (field === 'airport') {
      ops.airport = target.value.toUpperCase(); target.value = ops.airport; return;
    }
    if (field === 'slope') {
      ops.slope = target.value === '' ? null : Number(target.value);
      ops.slopeSource = 'Manual pilot input';
    } else if (['automatic', 'turbulence'].includes(field)) ops[field] = target.checked;
    else if (field === 'surface') ops.surface = target.value;
    else if (['bleed', 'factor'].includes(field)) ops[field] = Number(target.value);
    else if (['tora', 'lda', 'clearway', 'stopway', 'windDir', 'windKt', 'oat', 'qnh', 'mu'].includes(field)) {
      let value = Number(target.value);
      if (finalize) {
        value = Number.isFinite(value) ? value : 0;
        if (field === 'windDir') value = Math.round(value / 10) * 10;
        value = L.clamp(value, Number(target.min), Number(target.max));
      }
      ops[field] = value;
      if (finalize) target.value = value;
    }
    if (finalize) render();
  }
  document.addEventListener('input', e => {
    const kind = e.target.dataset.range;
    if (kind === 'cg') { $('cgTargetOutput').textContent = `${Number(e.target.value).toFixed(1)}%`; return; }
    if (e.target.dataset.perfField) updatePerfField(e.target, false);
  });
  document.addEventListener('change', async e => {
    if (e.target.dataset.wbField) { await updateWbField(e.target); return; }
    if (e.target.dataset.range === 'cg') { await setData('targetCG', Number(e.target.value)); render(); return; }
    const field = e.target.dataset.perfField;
    if (field === 'runway') { selectPerfRunway(e.target.value); return; }
    if (field === 'slope' && e.target.value !== '') {
      const ops = currentOps(); ops.slope = L.clamp(Number(e.target.value), -2, 2); e.target.value = ops.slope;
    }
    updatePerfField(e.target, true);
  });
  document.addEventListener('keydown', e => {
    if (e.key !== 'Enter') return;
    if (e.target.dataset.wbField) { e.preventDefault(); e.target.blur(); }
    else if (e.target.dataset.perfField === 'airport') { e.preventDefault(); loadPerfAirport(); }
    else if (e.target.dataset.perfField) { e.preventDefault(); e.target.blur(); }
  });
  async function refresh() {
    const next = await call('getState');
    if (!next) return;
    sim = { ...sim, ...next };
    const active = document.activeElement;
    if (!active || !['INPUT', 'SELECT', 'TEXTAREA'].includes(active.tagName)) render();
  }

  applyTheme();
  render();
  refresh();
  if (ui.page === 'perf' && query.get('airport')) {
    currentOps().airport = query.get('airport').toUpperCase();
    loadPerfAirport();
  }
  setInterval(refresh, 1500);
})();
