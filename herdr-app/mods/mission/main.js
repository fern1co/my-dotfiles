import { View, div, svg, image } from "gpui-kit";
import { h_flex, v_flex } from "gpui-base";
import { agents, spaces, terminals, panes, props, run, setAgentOrder, shared, setShared, exec, appHome, nextCommand } from "herdr";

const GRID_KEY = "mission.grid.collapsed", GRID_OPEN_PX = 278, GRID_CLOSED_PX = 20;
const TOP_KEY = "mission.top.collapsed", TOP_OPEN_PX = 108, TOP_CLOSED_PX = 32;
const TELEMETRY_KEY = "mission.telemetry", TELEMETRY_EVERY_MS = 15000;

const C = { bg: "#00000000", panel: "#07150e60", line: "#234b32", green: "#99ffa9", muted: "#5d9270", text: "#b4c8b8", bright: "#d9ffe0", amber: "#ffd16a", red: "#ff6554" };
const URGENCY = { blocked: 0, done: 1, working: 2, idle: 3 };
const color = a => a.status === "blocked" ? C.red : a.status === "done" ? C.amber : a.status === "idle" ? C.muted : C.green;
const word = a => ({ working: "ACTIVE", blocked: "ATTENTION", done: "COMPLETE", idle: "STANDBY" })[a.status] ?? "STANDBY";
const label = (s, size = 11, c = C.muted) => div().flex_none().text_size(size).text_color(c).child(s);
const grow = (s, size = 11, c = C.muted) => div().min_w(0).flex_1().text_size(size).text_color(c).truncate().child(s);
const icon = a => !a.program.icon ? div().w(18) : (a.program.tint ? svg(a.program.icon).text_color(color(a)) : image(a.program.icon)).size(18);
const base = () => v_flex().size_full().font_family("JetBrains Mono").bg(C.bg).text_color(C.green).overflow_hidden();
const stop = (_e, cx) => cx.stop_propagation();

// ── formatting ───────────────────────────────────────────
const dur = s => {
  s = Math.max(0, Math.floor(s));
  if (s < 60) return `${s}s`;
  const m = Math.floor(s / 60);
  if (m < 60) return `${m}m`;
  const h = Math.floor(m / 60);
  return h < 24 ? `${h}h${String(m % 60).padStart(2, "0")}` : `${Math.floor(h / 24)}d${h % 24}h`;
};
const ago = ms => Number.isFinite(ms) && ms > 0 ? dur((Date.now() - ms) / 1000) : "";
const until = iso => { const t = Date.parse(iso ?? ""); return Number.isFinite(t) ? dur((t - Date.now()) / 1000) : ""; };
const pctColor = (p, warn = 60, crit = 85) => p == null ? C.muted : p >= crit ? C.red : p >= warn ? C.amber : C.green;
const isProd = s => /prod|prd/i.test(s ?? "");
const shortVpn = s => s.replace(/^n1co-/, "").replace(/^admin-/, "");

// Claude Code / other agents prefix the terminal title with spinner glyphs ("✳ fix login").
const clean = t => (t ?? "").replace(/^[^\p{L}\p{N}]+/u, "").trim();
const GENERIC = /^(claude( code)?|zsh|bash|fish|sh|node|codex|opencode|gemini|pi)$/i;
function sessionName(pane, a) {
  if (pane?.name) return pane.name;
  if (a?.pane_name) return a.pane_name;
  const t = clean(pane?.title ?? a?.title);
  if (t && !GENERIC.test(t)) return t;
  const tab = a?.tab_name;
  if (tab && !/^\d+$/.test(tab)) return tab;
  return a?.space_name ?? tab ?? "—";
}

// ── telemetry (collected by the footer copy, read by everyone) ──
const telemetry = () => shared(TELEMETRY_KEY) ?? null;
const agentTel = a => a ? telemetry()?.agents?.[a.address] ?? null : null;
const tabInfo = id => { for (const s of spaces()) { const t = s.tabs.find(t => t.id === id); if (t) return t; } return null; };
function since(a) {
  const tel = agentTel(a), tab = tabInfo(a.tab);
  if (Number.isFinite(tel?.status_ms)) return tel.status_ms;
  if (a.status === "working" && tab?.working_since) return tab.working_since;
  return tab?.changed_at ?? null;
}

const ctxChip = (tel, size = 11) => tel?.ctx_pct == null ? null : label(`CTX ${tel.ctx_pct}%`, size, pctColor(tel.ctx_pct));
function gitChip(tel, size = 11) {
  const g = tel?.git;
  if (!g) return null;
  const bits = [];
  if (g.dirty) bits.push(`±${g.dirty}`);
  if (g.ahead) bits.push(`↑${g.ahead}`);
  if (g.behind) bits.push(`↓${g.behind}`);
  return bits.length ? label(bits.join(" "), size, g.behind ? C.amber : C.text) : null;
}
function prChip(tel, key, size = 11) {
  const p = tel?.pr;
  if (!p?.number) return null;
  const ck = p.checks ?? {};
  const ci = ck.fail ? `✗${ck.fail}` : ck.pending ? `…${ck.pending}` : ck.pass ? "✓" : "";
  const done = p.state === "MERGED" || p.state === "CLOSED";
  const c = done ? C.muted : ck.fail ? C.red : ck.pending ? C.amber : p.review === "APPROVED" ? C.green : C.text;
  const st = p.state === "OPEN" ? (p.review === "APPROVED" ? "APPROVED" : p.review === "CHANGES_REQUESTED" ? "CHANGES" : "OPEN") : p.state;
  const e = div().id(`pr-${key}`).flex_none().text_size(size).text_color(c).child(`#${p.number} ${st} ${ci}`.trim());
  return p.url ? e.cursor_pointer().on_mouse_down("left", stop).on_click(() => { exec("open", [p.url]); }) : e;
}
const sep = () => label("·", 11, C.line);
const chips = list => list.filter(Boolean).flatMap((c, i) => i ? [sep(), c] : [c]);

function toggleTop() { const next = shared(TOP_KEY) === false; setShared(TOP_KEY, next); run("layout.resize", {id: "mission-top", px: next ? TOP_CLOSED_PX : TOP_OPEN_PX}); }
function toggleGrid() { const next = shared(GRID_KEY) !== true; setShared(GRID_KEY, next); run("layout.resize", {id: "mission-grid", px: next ? GRID_CLOSED_PX : GRID_OPEN_PX}); }

// ── grid tile ────────────────────────────────────────────
function tile(a) {
  const alert = a.status === "blocked";
  const tel = agentTel(a);
  const pane = panes().find(p => p.pane === a.pane);
  const where = `${a.space_name} / ${a.tab_name}${tel?.git?.branch ? ` · ${tel.git.branch}` : ""}`;
  const ctx = tel?.ctx_pct;
  const meta = chips([ctxChip(tel), tel?.rss_mb ? label(`${tel.rss_mb} MB`, 11, tel.rss_mb > 800 ? C.amber : C.muted) : null]);
  return v_flex().id(`mission-${a.address}`).relative().flex_1().min_w(0).h_full().p(10).gap(3)
    .bg(alert ? "#2a100d60" : C.panel).border(1).border_color(alert ? C.red : C.line)
    .on_click(() => run("agent.focus", {terminal: a.address}))
    .child(h_flex().items_center().gap(8).child(icon(a)).child(grow(sessionName(pane, a), 12, C.bright)).child(label(ago(since(a)), 11, color(a))))
    .child(h_flex().gap(6).items_center().child(grow(where, 11, C.muted)).children(chips([gitChip(tel), prChip(tel, `tile-${a.address}`)])))
    .child(div().min_w(0).text_size(11).text_color(C.text).truncate().child(tel?.msg ?? ""))
    .child(div().flex_1().min_h(0))
    .child(h_flex().items_end().gap(8).child(label(word(a), 18, color(a))).child(div().flex_1()).children(meta))
    .child(h_flex().h(3).w_full().flex_none().bg(C.line).child(div().h_full().bg(pctColor(ctx)).w(`${Math.min(100, ctx ?? 0)}%`)))
    .when(alert, e => e.child(div().absolute().inset(0).border(2).border_color(C.red).loop("opacity", {from: 0.2, to: 1, period: 900})));
}

// ── footer: operating context ────────────────────────────
const kv = (k, v, c) => h_flex().gap(6).child(label(k, 10)).child(label(v, 10, c));
function footer(list) {
  const t = telemetry(), env = t?.env ?? {};
  const kube = env.kube, vpn = env.vpn ?? [], aws = env.aws ?? [];
  const u = env.usage, mem = env.mem ?? {};
  const stale = !t?.ts || Date.now() - t.ts > 4 * TELEMETRY_EVERY_MS;
  const awsProd = aws.filter(isProd).length;
  const blocked = list.filter(a => a.status === "blocked").length;
  const left = [
    kube ? kv("KUBE", kube, isProd(kube) ? C.red : C.green) : null,
    kv("VPN", vpn.length ? vpn.map(shortVpn).join(" ") : "OFF", vpn.length ? C.green : C.amber),
    kv("LEAPP", aws.length ? `${aws.length} activas${awsProd ? ` (${awsProd} prod)` : ""}` : "0", awsProd ? C.amber : C.text),
  ];
  const right = [
    u?.five_hour?.pct != null ? kv("CLAUDE 5H", `${Math.round(u.five_hour.pct)}% ↻${until(u.five_hour.resets)}`, pctColor(u.five_hour.pct, 70, 90)) : null,
    u?.seven_day?.pct != null ? kv("7D", `${Math.round(u.seven_day.pct)}%`, pctColor(u.seven_day.pct, 70, 90)) : null,
    mem.used_pct != null ? kv("RAM", `${mem.used_pct}%${mem.swap_mb > 1024 ? ` swap ${(mem.swap_mb / 1024).toFixed(1)}G` : ""}`, pctColor(mem.used_pct, 75, 90)) : null,
    stale ? label("TELEMETRY STALE", 10, C.red) : blocked ? label(`${blocked} AWAITING`, 10, C.red) : null,
  ];
  return h_flex().size_full().font_family("JetBrains Mono").bg(C.bg).items_center().gap(14).border_t(1).border_color(C.line).px(24)
    .children(chips(left)).child(div().flex_1()).children(chips(right));
}

export default class Mission extends View {
  init(_p, cx) {
    this.started = Date.now();
    this.collecting = false;
    const role = props()?.role;
    if (role === "top") cx.timer.every(1000, cx => cx.notify());
    if (role === "grid" || role === "pane") cx.timer.every(30000, cx => cx.notify()); // keep "ago" fresh
    // `herdr-app do mission.toggle-grid` / `mission.toggle-top` (bindable in keys.json)
    if (role === "grid" || role === "top") cx.spawn(async () => {
      for (;;) {
        const c = await nextCommand();
        if (role === "grid" && c === "toggle-grid") toggleGrid();
        if (role === "top" && c === "toggle-top") toggleTop();
      }
    });
    if (role === "footer") {
      cx.timer.every(TELEMETRY_EVERY_MS, cx => this.collect(cx));
      this.collect(cx);
    }
  }
  collect(cx) {
    if (this.collecting) return;
    this.collecting = true;
    cx.spawn(async () => {
      try {
        const r = await exec("python3", ["-I", `${appHome()}/mods/mission/collect.py`], { timeout: 60000 });
        if (r.code === 0 && r.stdout.trim()) setShared(TELEMETRY_KEY, JSON.parse(r.stdout));
      } catch (_e) { /* keep last good telemetry; footer shows STALE */ }
      this.collecting = false;
    });
  }
  render() {
    const list = agents();
    const role = props()?.role;
    if (role === "top") {
      const known = terminals().filter(t => list.some(a => a.address === t.address)).map(t => t.created_ms).filter(n => Number.isFinite(n) && n > 0);
      if (known.length) this.started = Math.min(...known);
      const seconds = Math.max(0, Math.floor((Date.now() - this.started) / 1000));
      const clock = [Math.floor(seconds / 3600), Math.floor(seconds / 60) % 60, seconds % 60].map(n => String(n).padStart(2, "0")).join(":");
      const collapsed = shared(TOP_KEY) !== false;
      const toggle = toggleTop;
      const counts = [ ["working", "ACTIVE", C.green], ["blocked", "NEEDS YOU", C.red], ["done", "COMPLETE", C.amber] ];
      const chevron = div().id("mission-top-toggle").flex_none().px(6).cursor_pointer().on_mouse_down("left", stop).on_click(toggle)
        .child(label(collapsed ? "▸" : "▾", 13, C.green));
      const active = spaces().find(s => s.active);
      const shown = `${active?.name ?? ""} / ${active?.tabs.find(t => t.active)?.name ?? ""}`;
      if (collapsed) return h_flex().size_full().font_family("JetBrains Mono").bg(C.bg).pl(84).pr(16).items_center().gap(14).border_b(1).border_color(C.line)
        .child(chevron)
        .child(label("HERDR MISSION CONTROL", 12, C.bright))
        .child(label(`T+ ${clock}`, 12, C.green))
        .child(label(shown, 11, C.muted))
        .child(div().flex_1())
        .children(counts.map(([s,n,c]) => h_flex().gap(6).items_center().child(div().size(6).bg(c).rounded(3)).child(label(`${list.filter(a => a.status === s).length} ${n}`, 11, c))));
      return h_flex().size_full().font_family("JetBrains Mono").bg(C.bg).pl(84).pr(24).items_center().gap(28).border_b(1).border_color(C.line)
        .child(chevron)
        .child(v_flex().gap(1).child(label("MISSION ELAPSED", 10)).child(label(`T+ ${clock}`, 42, C.green)))
        .child(div().w(1).h(60).bg(C.line))
        .child(v_flex().gap(6).child(label("HERDR MISSION CONTROL", 26, C.bright)).child(label(`AUTONOMOUS OPERATIONS / ${shown}`, 11)))
        .child(div().flex_1())
        .child(v_flex().gap(12).children(counts.map(([s,n,c]) => h_flex().gap(8).items_center().child(div().size(7).bg(c).rounded(4)).child(label(`${list.filter(a => a.status === s).length} ${n}`, 11, c)))));
    }
    if (role === "feeds") return h_flex().size_full().font_family("JetBrains Mono").items_center().justify_between().px(2)
      .child(label("01 / LIVE COMMAND FEEDS", 12, C.green))
      .child(label(`${spaces().find(s => s.active)?.name ?? ""} / ${spaces().find(s => s.active)?.tabs.find(t => t.active)?.name ?? ""}`, 12));
    if (role === "pane") {
      const pane = panes().find(p => p.pane === props().pane);
      const a = list.find(a => a.address === pane?.terminal);
      const tel = agentTel(a);
      const where = a ? `${a.space_name} / ${a.tab_name}` : "";
      const branch = pane?.branch ?? tel?.git?.branch;
      return h_flex().size_full().font_family("JetBrains Mono").bg("#102719").px(14).items_center().gap(10)
        .when(Boolean(a), e => e.child(icon(a)))
        .child(div().min_w(0).flex_shrink_1().text_size(13).text_color(C.bright).truncate().child(sessionName(pane, a)))
        .child(grow(`${where}${branch ? ` · ${branch}` : ""}`, 11, C.muted))
        .children(chips([gitChip(tel), prChip(tel, `pane-${props().pane}`), ctxChip(tel), tel?.model ? label(tel.model, 11, C.muted) : null]))
        .child(label(a ? `${word(a)} ${ago(since(a))}`.trim() : "CONNECTED", 11, a ? color(a) : C.muted));
    }
    if (role === "grid") {
      const active = spaces().find(s => s.active)?.tabs.find(t => t.active)?.id;
      const rest = list.filter(a => a.tab !== active)
        .sort((x, y) => (URGENCY[x.status] ?? 9) - (URGENCY[y.status] ?? 9) || (since(x) ?? Infinity) - (since(y) ?? Infinity));
      setAgentOrder(list.map(a => a.address));
      const count = Math.max(1, Math.ceil(rest.length / 2));
      const collapsed = shared(GRID_KEY) === true;
      const blocked = list.filter(a => a.status === "blocked");
      const oldest = blocked.map(since).filter(Number.isFinite);
      const toggle = toggleGrid;
      const header = h_flex().id("mission-grid-toggle").h(20).flex_none().justify_between().items_center().cursor_pointer().on_click(toggle)
        .child(h_flex().gap(8).items_center().child(label(collapsed ? "▸" : "▾", 12, C.green)).child(label("DISTRIBUTED AGENT ARRAY", 12, C.green)))
        .child(label(`${list.length} AGENTS / ${spaces().length} WORKSPACES${blocked.length ? `  //  ${blocked.length} NEED YOU${oldest.length ? ` (oldest ${ago(Math.min(...oldest))})` : ""}` : ""}`, 11, blocked.length ? C.red : C.muted));
      if (collapsed) return base().child(header);
      return base().gap(9)
        .child(header)
        .children([rest.slice(0,count),rest.slice(count)].filter(r=>r.length).map(row => h_flex().flex_1().min_h(0).gap(10).children(row.map(tile))));
    }
    return footer(list);
  }
}
