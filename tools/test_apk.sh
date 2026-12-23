#!/usr/bin/env bash
# Runs inside apk-test.yml, against a running emulator.
set -u
APP=com.kyeill.doodlepad; OUT=test-output; mkdir -p $OUT; FAIL=0
shot() { adb exec-out screencap -p > "$OUT/$1.png"; }
front() { adb shell dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity'; }
check() { if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; FAIL=1; fi | tee -a $OUT/results.txt; }
tap_text() { # a WebView only lists its buttons from the second look on, so retry
  local i; for i in 1 2 3 4; do tap_once "$@" && return 0; sleep 2; done; return 1
}
tap_once() { # tap the first thing on screen whose text matches
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb pull /sdcard/ui.xml $OUT/ui-$2.xml >/dev/null 2>&1
  python3 - "$OUT/ui-$2.xml" "$1" <<'P'
import re,subprocess,sys
s=open(sys.argv[1],encoding='utf-8').read()
for n in re.findall(r'<node [^>]*>',s):
    if re.search(r'(?:text|content-desc)="(?:%s)"'%sys.argv[2],n,re.I):
        a,b,c,d=map(int,re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',n).groups())
        subprocess.run(['adb','shell','input','tap',str((a+c)//2),str((b+d)//2)]); print('tapped',n[:200]); sys.exit()
print('not found:',sys.argv[2]); sys.exit(1)
P
}
adb install "$1"
adb shell cmd connectivity airplane-mode enable; sleep 3
check "no internet" '! adb shell ping -c1 -W2 8.8.8.8 >/dev/null 2>&1'
# Android's one-time "Viewing full screen" hint would cover the buttons this test taps
adb shell settings put secure immersive_mode_confirmations confirmed
adb logcat -c
adb shell am start -W -n $APP/.MainActivity; sleep 12
shot 1-first-open
# The "App is pinned" prompt is a system window uiautomator can't see, so its buttons are
# tapped by position (pixel_tablet, 2560x1600)
adb shell input tap 1512 1530; sleep 3   # Got it
check "pinned" 'adb shell dumpsys activity activities | grep -q "mLockTaskModeState=PINNED"'
read W H < <(adb shell wm size | tail -1 | grep -oE '[0-9]+x[0-9]+' | tr x ' ')
[ "$W" -lt "$H" ] && { T=$W; W=$H; H=$T; }
adb shell input swipe $((W*35/100)) $((H*30/100)) $((W*60/100)) $((H*65/100)) 600; sleep 3
shot 2-drawn
for i in 1 2 3 4 5; do adb shell input keyevent BACK; done; sleep 2
check "Back x5 stays in the app" 'front | grep -q $APP'
adb shell input keyevent HOME; sleep 2
check "Home stays in the app while pinned" 'front | grep -q $APP'
adb shell am task lock stop; sleep 1
adb shell am force-stop $APP; sleep 1
adb shell am start -W -n $APP/.MainActivity; sleep 8
adb shell input tap 1328 1530; sleep 3   # No thanks
check "No thanks leaves it unpinned" '! adb shell dumpsys activity activities | grep -q "mLockTaskModeState=PINNED"'
shot 3-reopened-drawing-kept
check "Pictures opens" 'tap_text "Pictures" gallery'; sleep 3
shot 4-pictures
check "share button found" 'tap_text "Share.*|Save.*" share'; sleep 5
shot 5-share
front | tee $OUT/share-front.txt
check "share sheet opens" 'grep -qiE "chooser|resolver" $OUT/share-front.txt'
adb logcat -d > $OUT/logcat.txt
check "no crash" '! grep -qE "FATAL EXCEPTION" $OUT/logcat.txt || ! grep -A2 "FATAL EXCEPTION" $OUT/logcat.txt | grep -q $APP'
cat $OUT/results.txt
! grep -q FAIL $OUT/results.txt
