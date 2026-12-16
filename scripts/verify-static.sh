#!/usr/bin/env bash
# Audit the publishable tree: no private paths, no HyDE runtime calls, no broken links.
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CONF="$REPO/home/.config"
DATA="$REPO/home/.local/share/static-rice"
FAIL=0
bad() { printf '  FAIL %s\n' "$*"; FAIL=$((FAIL+1)); }
ok()  { printf '  OK   %s\n' "$*"; }

echo "== Forbidden runtime calls (comments ignored) =="
python3 - "$CONF" "$DATA" <<'PY'
import pathlib, re, sys
C,D=map(pathlib.Path,sys.argv[1:3])
patterns=[r'hyde-shell',r'hyde\.sh',r'wallbashtoggle',r'theme\.switch',r'waybar\.py',
          r'wallpaper\.sh',r'rofilaunch',r'keybinds_hint',r'cliphist\.sh',
          r'\$XDG_CACHE_HOME/hyde',r'\$XDG_STATE_HOME/hyde',r'\.config/hyde',r'\.cache/hyde',
          r'\.local/share/hyde',r'lua_state',r'HYDE_']
hits=[]
for root in (C,D):
    for p in root.rglob('*'):
        if not p.is_file() or p.is_symlink(): continue
        if 'run' in p.parts or '__pycache__' in p.parts or p.suffix in {'.png','.jpg','.jpeg','.svg','.pyc','.blob','.log','.pid'}: continue
        try: lines=p.read_text(errors='ignore').splitlines()
        except Exception: continue
        for i,line in enumerate(lines,1):
            t=line.strip()
            if t.startswith(('#','--','//','*','/*',';','<!--')): continue
            for pat in patterns:
                if re.search(pat,line): hits.append((p.relative_to(REPO),i,pat,line.strip()[:100]))
for p,i,pat,line in hits: print(f'  FAIL {p}:{i} [{pat}] {line}')
print(f'  {len(hits)} runtime hit(s)')
sys.exit(1 if hits else 0)
PY
[ $? -eq 0 ] && ok "no HyDE/switcher runtime calls" || FAIL=$((FAIL+1))

echo "== Private absolute paths =="
python3 - "$REPO" <<'PY'
import pathlib,re,sys
R=pathlib.Path(sys.argv[1]); hits=[]
for root in (R/'home', R/'scripts'):
    for p in root.rglob('*'):
        if not p.is_file() or p.is_symlink(): continue
        if p == R/'scripts/verify-static.sh': continue
        if 'run' in p.parts or '__pycache__' in p.parts or p.suffix in {'.png','.jpg','.jpeg','.svg','.pyc','.blob','.log','.pid'}: continue
        try: s=p.read_text(errors='ignore')
        except Exception: continue
        private_prefix = r'/home/' + 'lunaprism'
        for m in re.finditer(private_prefix,s):
            hits.append(str(p.relative_to(R)))
            break
for h in sorted(set(hits)): print('  FAIL private path:',h)
print(f'  {len(set(hits))} file(s)')
sys.exit(1 if hits else 0)
PY
[ $? -eq 0 ] && ok "no private home paths" || FAIL=$((FAIL+1))

echo "== Symlinks =="
while IFS= read -r l; do
  [ -n "$l" ] || continue
  if [ -e "$l" ]; then ok "${l#$REPO/}"; else bad "broken symlink: $l"; fi
done < <(find "$REPO/home" -type l)

echo "== Required files =="
for f in \
  home/.config/hypr/hyprland.lua home/.config/hypr/hyprlock.conf home/.config/hypr/hypridle.conf \
  home/.config/waybar/config.jsonc home/.config/waybar/style.css \
  home/.config/kitty/kitty.conf home/.config/rofi/style_1.rasi home/.config/dunst/dunstrc \
  home/.config/gtk-3.0/settings.ini home/.config/wlogout/layout_1 \
  home/.local/share/static-rice/assets/wallpaper.jpg \
  home/.local/share/static-rice/bin/keybinds.txt \
  install.sh README.md LICENSE .gitignore; do
  if [ -e "$REPO/$f" ]; then ok "$f"; else bad "missing $f"; fi
done

echo
if [ "$FAIL" -eq 0 ]; then echo "AUDIT: clean"; else echo "AUDIT: $FAIL problem(s)"; fi
exit "$FAIL"
