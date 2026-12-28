cd /home/claude/kerja/tld2/client; G=/home/claude/tools/Godot_v4.7.2-stable_linux.x86_64
[ "$1" = i ] && flock /tmp/impor.lock timeout 500 $G --headless --path . --import >/dev/null 2>&1
flock /tmp/berat.lock timeout 200 xvfb-run -a -s "-screen 0 1280x800x24" $G --path . --rendering-driver opengl3 --resolution 1280x760 -s /home/claude/kerja/tld2/tools/tld_aset/monster/arena.gd 2>&1 | grep -E "SCRIPT ERROR|Parse" | head -5
