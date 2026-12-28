# ID=.. KLIP=.. OUT=.. bash foto.sh [i]
cd /home/claude/kerja/tld2/client; G=/home/claude/tools/Godot_v4.7.2-stable_linux.x86_64
[ "$1" = i ] && flock /tmp/impor.lock timeout 500 $G --headless --path . --import 2>&1 | grep -iE "error|monster" | grep -v "^$" | tail -8
flock /tmp/berat.lock timeout 200 xvfb-run -a $G --path . --rendering-driver opengl3 -s /home/claude/kerja/tld2/tools/tld_aset/monster/lihat.gd 2>&1 | grep -iE "error|TIDAK|at:" | head -8
