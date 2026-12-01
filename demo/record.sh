#!/bin/sh
# Opens a second Herdr window on the demo (run demo/setup.sh first), fills it with invented spaces and agents, takes
# whole-window shots into demo/run/shots (one per README tour picture), then closes the window and stops the demo
# core. Your own window, home and terminals are not touched: HOME, the Herdr home and the core are the demo's, and
# gh is logged out (GH_CONFIG_DIR is an empty folder). The README's pictures are these shots framed on a backdrop.
# Typing is simulated: the goto-demo mod passes run/app/control/query.txt on as shared "goto.demo.query".
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
run="$here/run" user="$here/run/user" fx="$here/fixtures" out="$here/run/shots"
export HERDR_APP_HOME="$run/app"
mkdir -p "$out" "$run/gh"
# 1600 x 1000 at 90 % zoom: the whole window stays legible in a README picture.
printf '{ "state": "windowed", "bounds": [1800.0, 900.0, 1600.0, 1000.0] }\n' > "$run/app/window.json"

HOME="$user" HC_SESSION=goto-demo GH_CONFIG_DIR="$run/gh" SHELL=/bin/zsh PATH="$fx/bin:$PATH" DO_NOT_TRACK=1 HERDR_TELEMETRY=0 \
  /Applications/Herdr.app/Contents/MacOS/Herdr > "$run/herdr.log" 2>&1 &
until herdr-app status > /dev/null 2>&1; do sleep 1; done
sleep 2
do_() { herdr-app do "$@" > /dev/null; }
node -e 'const fs=require("fs"),[k,x]=process.argv.slice(1);const a=JSON.parse(fs.readFileSync(k));Object.assign(a.global,JSON.parse(fs.readFileSync(x)).global);fs.writeFileSync(k,JSON.stringify(a,null,2))' "$run/app/keys.json" "$root/keys.json"
# The provider mod needs a block to run in: a copy of the main layout with a 0 px block for it, and Go to's floating
# block, which records the tabs you visit (the "Back" row) and runs goto.hide-names.
do_ layout.clone --name main --as demo
node -e 'const fs=require("fs"),p=process.argv[1],l=JSON.parse(fs.readFileSync(p));l.children.find((c)=>c.id==="sidebar").children.splice(1,0,{id:"goto-demo",type:"block",size:{px:0},content:{mod:"goto-demo"}});l.floating=[{id:"goto",content:{mod:"goto"},edge:"bottom",align:"end"}];fs.writeFileSync(p,JSON.stringify(l,null,2))' "$run/app/layouts/demo.json"
do_ layout.switch --name demo

json() { node -e 'console.log(JSON.stringify(Object.fromEntries(process.argv.slice(1).map((a)=>{const i=a.indexOf("=");const v=a.slice(i+1);return [a.slice(0,i),v.startsWith("[")?JSON.parse(v):v]}))))' "$@"; }
agent() { printf '["/bin/sh","%s","%s","%s"]' "$fx/agent.sh" "$1" "$fx/screens/$2.txt"; }
term() { printf '["/bin/sh","%s","%s","%s"]' "$fx/term.sh" "$1" "$fx/screens/$2.txt"; }
space() { herdr-app do space.new "$(json name="$1" folder="$user/code/$1" tab="$2" argv="$3")" | node -pe 'JSON.parse(require("fs").readFileSync(0)).space'; }
s1=$(space bookshelf reminders "$(agent working reminders)")
do_ tab.new "$(json space="$s1" name=tests folder="$user/code/bookshelf" argv="$(term "npm test" tests)")"
s2=$(space orbit-sync login "$(agent blocked login)")
do_ tab.new "$(json space="$s2" name=dev folder="$user/code/orbit-sync" argv="$(term "npm run dev" dev)")"
space ledger export "$(agent idle export)" > /dev/null
do_ space.select --id "$s1"; do_ tab.select --index 1
sleep 3
# A fresh home greets with the welcome or what's-new screen: close whatever the app opened by itself.
overlays() { herdr-app status | node -pe 'JSON.parse(require("fs").readFileSync(0)).overlays.length'; }
for _ in 1 2 3; do [ "$(overlays)" = 0 ] || do_ overlay.close; done
[ "$(overlays)" = 0 ] || echo "warning: an overlay stays open: $(herdr-app status | tr -d "\n ")" >&2
do_ app.zoom_out

# A covered window draws only when resized, so every shot nudges it (maximize and back) first. Your mouse over the
# demo window can leave a hover highlight on a row: look at the shots and run again if one has it.
snap() { do_ window.maximize; sleep 0.8; do_ window.maximize; sleep 0.8; herdr-app shot "$out/$1.png" > /dev/null; }
query() { printf '%s' "$1" > "$run/app/control/query.txt"; sleep "${2:-2}"; }
is_open() { herdr-app status | grep -q '"goto"' || { echo "Go to did not open" >&2; do_ app.quit; HOME="$user" HC_SESSION=goto-demo hc server stop; exit 1; }; }
toggle() { do_ mod.open --name goto; sleep 1; } # opens or closes the box

# From the ledger space: an agent by its task, a PR link, repos, a folder, an instruction, commands.
do_ space.select --index 3; sleep 1
toggle; is_open
query "reminder mail"; snap agent
query "https://github.com/acme/bookshelf/pull/7" 3; snap pr
query "orbit" 3; snap repo
query "~/code/orbit-web" 3; snap folder
query "bookshelf: add retry to the mailer"; snap start
query "zoom"; snap commands
toggle; query "" 1
# Back in bookshelf: the floating block recorded the ledger tab, so the empty box has "Back". Then files, hidden names.
do_ space.select --index 1; sleep 2
toggle; is_open; sleep 0.5; snap empty
query "mailer tem:12" 3; snap files
toggle; query "" 1
do_ goto.hide-names; toggle; sleep 1; snap hidden
toggle; do_ goto.hide-names

[ -z "${KEEP:-}" ] || exit 0 # KEEP=1: leave the demo window open to try things
do_ app.quit || true
HOME="$user" HC_SESSION=goto-demo hc server stop > /dev/null || true
ls -l "$out"
