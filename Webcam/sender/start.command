#!/bin/zsh
# Double-click to start webcam pose -> OSC (/h:<Bone> x y z, UDP port 6161).
# First run asks for the main laptop's IP and saves it in target.txt.
# To change it: delete target.txt, or run:  ./start.command <new-ip>
cd "$(dirname "$0")"

[ -n "$1" ] && echo "$1" > target.txt
if [ ! -s target.txt ]; then
  read "ip?Main laptop IP (e.g. 192.168.1.20): "
  echo "$ip" > target.txt
fi
TARGET=$(cat target.txt)

pkill -f "perl [r]elay.pl" 2>/dev/null
perl relay.pl "$TARGET" 6161 &
RELAY=$!
trap 'kill $RELAY 2>/dev/null' EXIT INT TERM
sleep 1

# Chrome with its own profile; the flags let MediaPipe use WebGL on this old Iris Pro GPU.
open -na "/Applications/Google Chrome.app" --args \
  --user-data-dir="$PWD/.chrome-profile" --no-first-run --no-default-browser-check \
  --ignore-gpu-blocklist --enable-unsafe-swiftshader \
  --disable-backgrounding-occluded-windows --disable-renderer-backgrounding --disable-background-timer-throttling \
  --app="http://localhost:8765/${PAGE_QUERY:-}"

echo "Running. Close this window (or Ctrl+C) to stop sending."
wait $RELAY
