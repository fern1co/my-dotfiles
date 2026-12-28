// tmux-style prefix key. keys.json binds ctrl-a to `mod.open:prefix`; this
// popup takes the next key and runs the command it names, then closes.
// Migrated from ~/.config/herdr/config.toml ([keys], prefix = ctrl+a).
//
//   c new tab      n/p next/prev tab    1..9 tab N     , rename tab   & close tab
//   - split down   _ split right        h/j/k/l focus pane
//   H/J/K/L resize pane (repeatable for a moment, like tmux -r)
//   x close pane   z zoom   d close window (terminals keep running)
//   s space/agent picker    S settings  ctrl-a literal ctrl-a      esc cancel

import { View, div } from "gpui-kit";
import { h_flex } from "gpui-base";
import { run, exec, focused, props, closeOverlay, nextCommand, theme, checking } from "herdr";

// How long the popup stays after a resize key, waiting for another one.
const REPEAT_MS = 700;

const DIRECTIONS = { h: "left", j: "down", k: "up", l: "right" };

// Typed character -> [command, args].
const ACTIONS = {
  c: ["tab.new"],
  n: ["tab.next"],
  p: ["tab.prev"],
  ",": ["tab.rename"],
  "&": ["tab.close"],
  "-": ["pane.split", { direction: "down" }],
  _: ["pane.split", { direction: "right" }],
  x: ["pane.close"],
  z: ["pane.zoom"],
  d: ["window.close"],
  s: ["mod.open", { name: "picker" }],
  S: ["app.settings"],
};
for (const [key, direction] of Object.entries(DIRECTIONS)) ACTIONS[key] = ["pane.go", { direction }];
for (let i = 1; i <= 9; i++) ACTIONS[String(i)] = ["tab.select", { index: i }];

const MODIFIER_KEYS = new Set(["shift", "control", "ctrl", "alt", "option", "cmd", "command", "platform", "meta", "super", "fn", "function", "capslock"]);

export default class Prefix extends View {
  init(_props, cx) {
    // The terminal that had the keyboard when the prefix was pressed.
    this.terminal = focused()?.terminal ?? null;
    this.done = false;
    // ctrl-a opened this, so ctrl starts out held; modifier changes update it.
    this.ctrl = true;
    this.repeat = 0;
    this.handle = cx.focus_handle();
    this.handle.focus();
    if (checking()) return;
    // keys.json "mod:prefix": { "ctrl-a": "prefix.literal" } arrives here.
    cx.spawn(async () => {
      for (;;) {
        const command = await nextCommand();
        if (command === "literal") this.literal();
      }
    });
  }

  // prefix twice: the program gets a real ctrl-a (start of line in a shell).
  literal() {
    if (this.done) return;
    this.dismiss();
    this.sendCtrlA();
  }

  sendCtrlA() {
    if (this.terminal && !checking()) return exec("hc", ["keys", this.terminal, "ctrl+a"]);
  }

  // A second ctrl-a reaches keys.json's global `mod.open:prefix` before this
  // view, and that closes the popup. So a close this view didn't ask for, with
  // ctrl held, is the second ctrl-a: send the literal one from here.
  async close_hook() {
    if (this.done || !this.ctrl) return;
    this.done = true;
    await this.sendCtrlA();
  }

  async close(_cx) {
    return this.close_hook();
  }

  dismiss() {
    this.done = true;
    closeOverlay(props().overlay);
  }

  key(e, cx) {
    if (this.done) return;
    const m = e.modifiers ?? {};
    this.ctrl = !!m.control;
    if (MODIFIER_KEYS.has(e.key)) return;
    cx.stop_propagation();
    if (m.control && !m.alt && !m.platform && e.key === "a") return this.literal();
    if (e.key === "escape" || m.control || m.alt || m.platform) return this.dismiss();

    // The character typed, so shifted keys (& _ H) work on any keyboard layout.
    let ch = e.key_char ?? e.key;
    if (m.shift && ch.length === 1 && ch === ch.toLowerCase()) ch = ch.toUpperCase();

    // H/J/K/L: resize, and stay a moment for another resize key.
    const resize = DIRECTIONS[ch.toLowerCase()];
    if (resize && ch !== ch.toLowerCase()) {
      run("pane.resize", { direction: resize });
      const turn = ++this.repeat;
      cx.timer.after(REPEAT_MS, () => { if (turn === this.repeat && !this.done) this.dismiss(); });
      cx.notify();
      return;
    }

    const action = ACTIONS[ch];
    this.dismiss();
    if (action) run(action[0], action[1] ?? {});
  }

  render(cx) {
    const t = theme();
    return h_flex()
      .id("prefix")
      .track_focus(this.handle)
      .on_key_down((e, cx) => this.key(e, cx))
      .on_modifiers_changed((e) => { this.ctrl = !!e.modifiers?.control; })
      .size_full()
      .px(14)
      .gap(10)
      .items_center()
      .bg(t.popover)
      .text_size(12)
      .child(div().px(7).py(2).rounded(5).bg(t.accent).text_color(t.accent_foreground).font_semibold().child("ctrl-a"))
      .child(div().flex_1().truncate().text_color(t.muted).child(this.repeat ? "resize: H J K L" : "waiting for a key…"))
      .child(div().text_size(11).text_color(t.dim).child("Esc"));
  }
}
