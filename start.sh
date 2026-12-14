#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
BUILD_DIR="$PROJECT_DIR/dist"
OUTPUT_JSON="/home/runner/work/_temp/omgithub-web/deployment-output.json"
OUTPUT_DIR="${OUTPUT_JSON%/*}"

/usr/bin/time -p mkdir -p "$BUILD_DIR"

# Build a checked-in package when present; static projects are copied into dist.
if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    /usr/bin/time -p npm ci
  elif [[ ! -d "$PROJECT_DIR/node_modules" ]]; then
    /usr/bin/time -p npm install
  fi
  if /usr/bin/time -p node -e "const p=require('./package.json'); process.exit(p.scripts?.build ? 0 : 1)"; then
    /usr/bin/time -p npm run build
  elif [[ -f "$PROJECT_DIR/index.html" && "$PROJECT_DIR/index.html" != "$BUILD_DIR/index.html" ]]; then
    /usr/bin/time -p cp "$PROJECT_DIR/index.html" "$BUILD_DIR/index.html"
  fi
elif [[ -f "$PROJECT_DIR/index.html" && "$PROJECT_DIR/index.html" != "$BUILD_DIR/index.html" ]]; then
  /usr/bin/time -p cp "$PROJECT_DIR/index.html" "$BUILD_DIR/index.html"
fi

# This repository has no app source yet. Keep a self-contained playable fallback
# in the generated static directory so startup is deterministic in a clean checkout.
if [[ ! -s "$BUILD_DIR/index.html" ]]; then
  /usr/bin/time -p tee "$BUILD_DIR/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#101114">
<title>Squid 30 — Red Light</title>
<style>
:root{color-scheme:dark;--bg:#101114;--panel:#1b1c21;--muted:#a9a8b0;--pink:#f04478;--mint:#84efc1;--gold:#ffda8a}*{box-sizing:border-box}body{margin:0;min-height:100vh;background:radial-gradient(ellipse at 50% 0,#28212b 0,transparent 55%),var(--bg);color:#f6f2f3;font:16px/1.5 Inter,ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif;display:grid;place-items:center;padding:20px}.game{width:min(100%,760px)}.top{display:flex;justify-content:space-between;align-items:center;margin-bottom:18px}.brand{font-size:.77rem;letter-spacing:.23em;font-weight:800;color:#f8b4c6}.round{font-size:.73rem;letter-spacing:.16em;color:var(--muted);border:1px solid #ffffff20;border-radius:99px;padding:7px 12px}.card{border:1px solid #ffffff18;background:linear-gradient(145deg,#222329f2,#17181df5);border-radius:24px;padding:clamp(20px,5vw,42px);box-shadow:0 24px 80px #0007}.intro{text-align:center}.symbol{display:flex;gap:12px;justify-content:center;margin:8px 0 20px}.shape{width:26px;height:26px;border:3px solid var(--pink)}.shape.circle{border-radius:50%}.shape.triangle{width:0;height:0;border:0;border-left:16px solid transparent;border-right:16px solid transparent;border-bottom:29px solid var(--pink)}h1{font-size:clamp(2rem,7vw,4.1rem);line-height:1;letter-spacing:-.06em;margin:0 0 14px}.lead{max-width:490px;color:#c5c1c8;margin:0 auto 26px}.arena{position:relative;overflow:hidden;border-radius:18px;min-height:245px;background:linear-gradient(180deg,#292a30,#1b1c21 75%);display:flex;align-items:center;justify-content:center;margin:24px 0 20px}.arena:before{content:"";position:absolute;inset:auto 0 0;height:42px;background:repeating-linear-gradient(90deg,#f7e5d7 0 27px,transparent 27px 48px);opacity:.2}.light{position:absolute;top:17px;left:50%;transform:translateX(-50%);width:48px;height:48px;border-radius:50%;background:#49494c;box-shadow:0 0 0 8px #ffffff08;transition:.2s}.arena[data-state="green"] .light{background:#45d996;box-shadow:0 0 28px #45d996aa}.arena[data-state="red"] .light{background:#f04452;box-shadow:0 0 28px #f04452aa}.doll{font-size:76px;position:absolute;top:55px;right:13%;filter:drop-shadow(0 10px 12px #0008);transform-origin:50% 80%;transition:transform .25s}.arena[data-state="red"] .doll{transform:rotate(5deg)}.runner{position:absolute;bottom:40px;left:10%;font-size:37px;transition:left .2s ease;filter:drop-shadow(0 7px 5px #0007)}.lane{position:absolute;left:10%;right:10%;bottom:54px;height:2px;background:#ffffff20}.stats{display:grid;grid-template-columns:repeat(3,1fr);gap:10px}.stat{padding:12px 14px;border:1px solid #ffffff16;border-radius:13px;background:#ffffff05}.label{font-size:.68rem;color:var(--muted);letter-spacing:.13em;text-transform:uppercase}.value{font-size:1.35rem;font-variant-numeric:tabular-nums;font-weight:750;margin-top:3px}.status{text-align:center;min-height:28px;color:var(--gold);font-weight:650;margin:17px 0 12px}.controls{display:flex;gap:12px;justify-content:center;flex-wrap:wrap}.button{border:0;border-radius:12px;padding:14px 21px;min-height:50px;font-weight:800;font-size:.95rem;cursor:pointer;transition:transform .15s,filter .15s}.button:hover{filter:brightness(1.08);transform:translateY(-1px)}.button:active{transform:translateY(1px)}.primary{background:var(--pink);color:white;min-width:190px;box-shadow:0 8px 26px #f0447835}.secondary{background:#ffffff12;color:white;border:1px solid #ffffff20}.hint{text-align:center;color:#9997a0;font-size:.8rem;margin:14px 0 0}.hidden{display:none!important}.playing .intro{display:none}.playing .arena{min-height:300px}.playing .runner{left:var(--progress,10%)}@media(max-width:520px){body{padding:13px}.top{margin-bottom:12px}.card{border-radius:20px}.arena{min-height:215px}.playing .arena{min-height:250px}.stats{gap:7px}.stat{padding:10px}.label{font-size:.6rem}.value{font-size:1.12rem}.doll{right:10%;font-size:63px}.runner{font-size:32px}.button{flex:1}.primary{min-width:145px}}
</style>
</head>
<body>
<main class="game" id="game">
<div class="top"><div class="brand">THE SURVIVAL GAMES</div><div class="round">ROUND 01 / 06</div></div>
<section class="card">
<div class="intro"><div class="symbol" aria-hidden="true"><i class="shape circle"></i><i class="shape triangle"></i><i class="shape"></i></div><h1>Red Light,<br>Green Light.</h1><p class="lead">Make it across before the 30-second clock runs out. Move only when the light is green. Freeze when it turns red.</p></div>
<div class="arena" id="arena" data-state="waiting" aria-label="Game arena"><div class="light"></div><div class="doll" aria-hidden="true">🧍</div><div class="lane"></div><div class="runner" id="runner" aria-hidden="true">🏃</div></div>
<div class="stats"><div class="stat"><div class="label">Time left</div><div class="value" id="time">30.0s</div></div><div class="stat"><div class="label">Distance</div><div class="value" id="distance">0%</div></div><div class="stat"><div class="label">Best run</div><div class="value" id="best">0%</div></div></div>
<div class="status" id="status" role="status" aria-live="polite">Press start when you're ready.</div>
<div class="controls"><button class="button primary" id="start">Start round</button><button class="button secondary hidden" id="move">RUN · hold Space</button><button class="button secondary hidden" id="restart">Play again</button></div><p class="hint" id="hint">On mobile, press and hold RUN only while the light is green.</p>
</section>
</main>
<script>
(()=>{const $=s=>document.querySelector(s),game=$('#game'),arena=$('#arena'),timeEl=$('#time'),distanceEl=$('#distance'),bestEl=$('#best'),status=$('#status'),start=$('#start'),move=$('#move'),restart=$('#restart');let active=false,green=false,down=false,remaining=30,distance=0,tick,lightTimer,best=Number(localStorage.getItem('squid30-best')||0);bestEl.textContent=best+'%';
function render(){timeEl.textContent=remaining.toFixed(1)+'s';distanceEl.textContent=Math.floor(distance)+'%';game.style.setProperty('--progress',(10+Math.min(distance,100)*.78)+'%')}
function light(){if(!active)return;green=!green;arena.dataset.state=green?'green':'red';status.textContent=green?'GREEN LIGHT — move!':'RED LIGHT — freeze!';lightTimer=setTimeout(light,green?1000+Math.random()*1800:800+Math.random()*1800)}
function finish(win,msg){active=false;down=false;clearInterval(tick);clearTimeout(lightTimer);arena.dataset.state=win?'green':'red';move.classList.add('hidden');restart.classList.remove('hidden');status.textContent=msg;if(win){distance=100;render();if(best<100){best=100;localStorage.setItem('squid30-best',best);bestEl.textContent=best+'%'}}}
function begin(){active=true;remaining=30;distance=0;green=false;arena.dataset.state='waiting';game.classList.add('playing');start.classList.add('hidden');restart.classList.add('hidden');move.classList.remove('hidden');status.textContent='Listen for the signal…';render();light();tick=setInterval(()=>{remaining=Math.max(0,remaining-.1);if(down&&green)distance+=.75;render();if(remaining<=0){if(distance>=100)finish(true,'You made it across. You win.');else finish(false,'Time is up. The games are over.')}},100)}
function run(on){if(!active||down===on)return;down=on;if(on){if(!green){finish(false,'You moved on red. Eliminated.');return}status.textContent='GREEN LIGHT — keep moving!'}else if(green)status.textContent='Good. Stay ready.'}
start.addEventListener('click',begin);restart.addEventListener('click',()=>{game.classList.remove('playing');start.classList.remove('hidden');restart.classList.add('hidden');move.classList.add('hidden');remaining=30;distance=0;arena.dataset.state='waiting';status.textContent='Press start when you\'re ready.';render()});move.addEventListener('pointerdown',e=>{e.preventDefault();move.setPointerCapture(e.pointerId);run(true)});move.addEventListener('pointerup',()=>run(false));move.addEventListener('pointercancel',()=>run(false));window.addEventListener('keydown',e=>{if((e.code==='Space'||e.code==='ArrowRight')&&active){e.preventDefault();run(true)}});window.addEventListener('keyup',e=>{if(e.code==='Space'||e.code==='ArrowRight')run(false)});window.addEventListener('blur',()=>run(false));render()})();
</script>
</body></html>
HTML
fi

if [[ ! -s "$BUILD_DIR/index.html" ]]; then
  echo "Build did not produce $BUILD_DIR/index.html" >&2
  exit 1
fi
/usr/bin/time -p mkdir -p "$OUTPUT_DIR"
/usr/bin/time -p node - "$PROJECT_DIR" "$BUILD_DIR" "$OUTPUT_JSON" <<'NODE'
const fs = require('node:fs');
const [project, directory, output] = process.argv.slice(2);
fs.writeFileSync(output, JSON.stringify({ project, directory }, null, 2) + '\n');
NODE

# A single-process static server keeps the launcher-owned tmux pane alive.
/usr/bin/time -p node - "$BUILD_DIR" "$PORT" <<'NODE'
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[2]);
const port = Number(process.argv[3]);
const types = { '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.json': 'application/json; charset=utf-8', '.svg': 'image/svg+xml', '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp' };
http.createServer((req, res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); }
  catch { res.writeHead(400).end('Bad request'); return; }
  const target = path.resolve(root, '.' + pathname);
  if (!target.startsWith(root + path.sep) && target !== root) { res.writeHead(403).end('Forbidden'); return; }
  let file = target;
  try { if (fs.statSync(file).isDirectory()) file = path.join(file, 'index.html'); }
  catch { file = path.join(root, 'index.html'); }
  fs.readFile(file, (error, data) => {
    if (error) { res.writeHead(404, { 'content-type': 'text/plain; charset=utf-8' }).end('Not found'); return; }
    res.writeHead(200, { 'content-type': types[path.extname(file)] || 'application/octet-stream', 'cache-control': 'no-store' });
    res.end(data);
  });
}).listen(port, '0.0.0.0', () => console.log(`Serving ${root} on port ${port}`));
NODE
