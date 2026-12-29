#!/bin/zsh
# App mein ✕ dabane par page "MYCAMERA-DELETE <photo>" likhta hai; ye use padhkar photo ko Bin mein daalta hai.
# My Camera band hote hi ruk jaata hai.
PHOTOS=$1 PROFILE=$2 RUNNING=$3
PIDFILE="$PROFILE/helper.pid" LOG="$PROFILE/console.log"
PATTERN="MacOS/Google Chrome --user-data-dir=$PROFILE "   # argument mein nahi, warna helper khud match hota hai
zmodload zsh/zselect
setopt null_glob
if [[ -f $PIDFILE ]] && ps -p "$(<$PIDFILE)" -o command= 2>/dev/null | grep -q helper.sh; then
  [[ $RUNNING == 1 ]] && exit
  kill "$(<$PIDFILE)"   # pichhli baar wala
fi
echo $$ > "$PIDFILE"

discard() { /usr/bin/trash "$1" 2>/dev/null || rm -f "$1"; }

delete() {
  local id=$1 file
  if [[ $id =~ '^photo-[0-9]+\.(png|mp4|webm)$' ]]; then       # sirf app ki apni files
    [[ -f "$PHOTOS/$id" ]] && discard "$PHOTOS/$id"
  elif [[ $id =~ '^[0-9a-f]{64}$' ]]; then                      # purani photo: content se pehchan
    for file in "$PHOTOS"/photo-<->.(png|mp4|webm); do
      [[ $(shasum -a 256 < "$file") == $id* ]] && { discard "$file"; break; }
    done
  fi
}

repeat 100; do [[ -f $LOG ]] && break; zselect -t 20; done
exec {log}<"$LOG" || exit
# Chrome pehle se chal raha tha: purane messages dobara nahi maante
[[ $RUNNING == 1 ]] && while read -r -u $log line; do :; done

while pgrep -f "$PATTERN" >/dev/null; do
  repeat 10; do
    while read -r -u $log line; do
      [[ $line =~ 'CONSOLE.*"MYCAMERA-DELETE ([a-z0-9.-]+)", source: file://' ]] && delete "$match[1]"
    done
    zselect -t 30
  done
done
[[ "$(<$PIDFILE)" == $$ ]] && rm -f "$PIDFILE"
