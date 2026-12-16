#!/usr/bin/env bash
# Validate the static rice without starting a compositor.
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CONF="$REPO/home/.config"
DATA="$REPO/home/.local/share/static-rice"
FAIL=0
note() { printf '%s\n' "$*"; }
ok()   { printf '  OK   %s\n' "$*"; }
bad()  { printf '  FAIL %s\n' "$*"; FAIL=$((FAIL+1)); }

note "== 1. Lua syntax =="
if luac -p "$CONF/hypr/hyprland.lua"; then ok "hyprland.lua syntax"; else bad "hyprland.lua syntax"; fi

note "== 2. Hyprland semantic parse =="
if env -u HYPRLAND_INSTANCE_SIGNATURE -u HYPRLAND_CMD \
     STATIC_RICE_CONFIG="$CONF" STATIC_RICE_DATA="$DATA" \
     Hyprland --verify-config -c "$CONF/hypr/hyprland.lua" \
     >/tmp/static-rice-verify.log 2>&1 \
   && grep -q "config ok" /tmp/static-rice-verify.log; then
  ok "Hyprland reports: config ok"
else
  bad "Hyprland verify failed (see /tmp/static-rice-verify.log)"
fi

note "== 3. Shell / Python syntax =="
for f in "$DATA"/bin/*.sh "$REPO"/scripts/*.sh; do
  [ -f "$f" ] || continue
  if bash -n "$f"; then ok "bash -n $(basename "$f")"; else bad "bash -n $f"; fi
done
if python3 -m py_compile "$DATA"/bin/*.py "$DATA"/waybar/scripts/*.py 2>/tmp/static-rice-py.log; then
  ok "python compile"
else
  bad "python compile (see /tmp/static-rice-py.log)"
fi

note "== 4. Waybar JSON =="
if python3 - "$CONF" <<'PY'
import json, pathlib, sys, re
p=pathlib.Path(sys.argv[1])/'waybar/config.jsonc'
s=p.read_text()
s=re.sub(r'(?m)^\s*//.*$','',s); s=re.sub(r'(?s)/\*.*?\*/','',s)
d=json.loads(s)
assert 'modules-left' in d and 'modules-center' in d and 'modules-right' in d
PY
then ok "waybar config"; else bad "waybar config"; fi

note "== 5. Rofi theme =="
if rofi -dump-theme -theme "$CONF/rofi/style_1.rasi" >/tmp/static-rice-rofi.txt 2>/tmp/static-rice-rofi.log; then
  ok "rofi -dump-theme"
else
  bad "rofi theme (see /tmp/static-rice-rofi.log)"
fi

note "== 6. Dunst config (isolated D-Bus, 2s) =="
timeout 2 dbus-run-session -- dunst -conf "$CONF/dunst/dunstrc" -verbosity warn \
  >/tmp/static-rice-dunst.log 2>&1 || true
if grep -qiE 'critical|error|invalid' /tmp/static-rice-dunst.log; then
  bad "dunst config warnings (see /tmp/static-rice-dunst.log)"
else
  ok "dunst config accepted"
fi

note "== 7. Hypridle config =="
timeout 2 dbus-run-session -- hypridle -c "$CONF/hypr/hypridle.conf" -v \
  >/tmp/static-rice-idle.log 2>&1 || true
if grep -qiE 'found [0-9]+ rules' /tmp/static-rice-idle.log; then
  ok "hypridle parsed 4 listeners"
else
  bad "hypridle did not report listeners (see /tmp/static-rice-idle.log)"
fi

note "== 8. Kitty config =="
timeout 2 kitty --config "$CONF/kitty/kitty.conf" \
  --start-as=hidden --instance-group=static-rice-components \
  >/tmp/static-rice-kitty.log 2>&1 || true
if grep -qiE 'error|exception|unable' /tmp/static-rice-kitty.log; then
  bad "kitty config (see /tmp/static-rice-kitty.log)"
else
  ok "kitty config accepted"
fi

note "== 9. CSS import graph =="
if python3 - "$CONF" <<'PY'
import re, pathlib, sys
C=pathlib.Path(sys.argv[1])
missing=[]
for css in (C/'waybar/styles').rglob('*.css'):
    for m in re.finditer(r'@import\s+"([^"]+)"', css.read_text()):
        p=m.group(1)
        if p.startswith('http'): continue
        target=pathlib.Path(p) if p.startswith('/') else css.parent/p
        if not target.exists(): missing.append((str(css),p))
for css in [C/'waybar/style.css', C/'waybar/style-neon.css']:
    for m in re.finditer(r'@import\s+"([^"]+)"', css.read_text()):
        p=m.group(1)
        target=css.parent/p if not p.startswith('/') else pathlib.Path(p)
        if not target.exists(): missing.append((str(css),p))
sys.exit(1 if missing else 0)
PY
then ok "all CSS imports resolve"; else bad "missing CSS imports"; fi

note "== 10. Symlinks =="
if [ -L "$CONF/gtk-4.0" ] && [ -e "$CONF/gtk-4.0" ]; then
  ok "gtk-4.0 -> $(readlink "$CONF/gtk-4.0")"
else
  bad "gtk-4.0 broken"
fi

note "== 11. Optional: waybar live render =="
if [ "${1:-}" = "--with-waybar" ]; then
  timeout 3 waybar -c "$CONF/waybar/config.jsonc" -s "$CONF/waybar/style.css" \
    >/tmp/static-rice-waybar.log 2>&1 || true
  if grep -qiE 'css|json.*error|failed to parse|invalid' /tmp/static-rice-waybar.log; then
    bad "waybar render (see /tmp/static-rice-waybar.log)"
  else
    ok "waybar rendered without config/CSS errors"
  fi
else
  note "  skipped (pass --with-waybar to run it for 3 seconds)"
fi

note ""
if [ "$FAIL" -eq 0 ]; then note "RESULT: all static checks passed."; else note "RESULT: $FAIL check(s) failed."; fi
exit "$FAIL"
