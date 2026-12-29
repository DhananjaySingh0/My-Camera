#!/bin/zsh
# My Camera kholta hai: photos seedha "My Photo" folder mein, aur app mein delete karne par wahan se bhi delete.
RES=${0:A:h}
DIR=${RES:h:h:h}                 # jis folder mein My Camera.app hai
# App ki copy kahin aur ho (jaise Desktop) to asli Camera folder hi use karte hain
[[ -f "$DIR/index.html" ]] || DIR="$HOME/Desktop/Project /Camera"
PHOTOS="$DIR/My Photo"
PROFILE="$HOME/Library/Application Support/My Camera"
PATTERN="MacOS/Google Chrome --user-data-dir=$PROFILE "
mkdir -p "$PHOTOS" "$PROFILE/Default"

LOG="$PROFILE/console.log"        # page ke messages, helper inhe padhta hai

# Purani setting wala Chrome peeche chal raha ho to use band karke naya kholte hain (recording chal rahi ho to nahi)
pid=$(pgrep -f "$PATTERN" | head -1)
if [[ -n $pid ]] && ! ps -p $pid -o command= | grep -qF -- "--log-file=$LOG" \
   && ! pmset -g assertions | grep -q audio-in; then
  kill $pid
  repeat 40; do pgrep -f "$PATTERN" >/dev/null || break; sleep 0.25; done
fi

running=0; pgrep -f "$PATTERN" >/dev/null && running=1
[[ $running == 0 ]] && rm -f "$LOG"

# Chrome band ho tabhi setting badal sakte hain; chalte hue wo use wapas likh deta hai
URL=$(osascript -l JavaScript "$RES/setup.js" "$PROFILE/Default/Preferences" "$PHOTOS" "$DIR/index.html" $running)

/bin/zsh "$RES/helper.sh" "$PHOTOS" "$PROFILE" $running >/dev/null 2>&1 </dev/null &!

# Window pehle se khuli ho to wahi saamne laate hain, nayi nahi kholte
if [[ $running == 1 ]]; then
  pid=$(pgrep -f "$PATTERN" | head -1)
  [[ $(osascript -l JavaScript "$RES/focus.js" "$pid" 2>/dev/null) == focused ]] && exit 0
fi

# Hamesha Default profile: "My Photo" folder ki setting usi mein hai. Warna Chrome aakhri use hui profile kholta hai
# aur doosri profile (sign-in se bani) mein photo Downloads mein jaati hai
open -na "Google Chrome" --args --user-data-dir="$PROFILE" --profile-directory=Default --no-first-run --no-default-browser-check \
  --enable-logging --log-file="$LOG" -NSWindowResizeTime 0.001 --window-size=1155,862 --window-position=157,34 --app="$URL"
