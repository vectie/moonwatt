import '../_build/js/release/build/main/main.js';
import './style.css';
import './refinements.css';
import { startR2Controls } from './console-r2.js';
import './console-r2.css';
import './pcb-inspector.js';
import './pcb-inspector.css';
import './board-views.css';
import './board-library.css';
import './board-schematic.css';
import { bindBoardViews } from './board-views.js';

let theme;
try { theme = localStorage.getItem('moonwatt.theme'); } catch {}
if (theme === 'dark') document.documentElement.dataset.theme = 'dark';
if (new URLSearchParams(location.search).get('console') === 'r2') {
  startR2Controls();
} else if (new URLSearchParams(location.search).get('inspect') !== 'pcb') {
  let scene;
  const loadScene = () => scene ||= import('./scene.js').then(({ startViewport }) => startViewport());
  if (document.querySelector('.mw-desk') || (!new URLSearchParams(location.search).has('lab') && !location.hash.includes('workspace='))) {
    bindBoardViews(loadScene);
  } else {
    loadScene();
  }
}

let audio, master, playing = false;
function toggleAudio(button) {
  if (!audio) {
    const Audio = window.AudioContext || window.webkitAudioContext;
    if (!Audio) { button.title = 'Audio is unavailable in this browser'; return; }
    audio = new Audio(); master = audio.createGain(); master.gain.value = 0; master.connect(audio.destination);
    // An original, quiet synthesized chord. No external tracks or network requests.
    [130.81, 196, 261.63, 329.63].forEach((frequency, i) => {
      const oscillator = audio.createOscillator(); oscillator.type = 'sine'; oscillator.frequency.value = frequency;
      const gain = audio.createGain(); gain.gain.value = .035 / (i + 1); oscillator.connect(gain); gain.connect(master); oscillator.start();
    });
  }
  audio.resume(); playing = !playing; master.gain.setTargetAtTime(playing ? 1 : 0, audio.currentTime, .3);
  button.setAttribute('aria-pressed', String(playing)); button.title = `Ambient sound ${playing ? 'on' : 'off'}`;
}

document.addEventListener('click', async event => {
  const button = event.target.closest('[data-action]');
  if (!button) return;
  switch (button.dataset.action) {
    case 'audio': toggleAudio(button); break;
    case 'theme': {
      const next = document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark';
      document.documentElement.dataset.theme = next;
      try { localStorage.setItem('moonwatt.theme', next); } catch {}
      break;
    }
    case 'fullscreen': {
      try {
        if (document.fullscreenElement) await document.exitFullscreen();
        else await document.querySelector('.bench-main, .explore-main')?.requestFullscreen();
      } catch { button.title = 'Full screen is unavailable in this browser'; }
      break;
    }
    case 'copy-code': {
      try {
        await navigator.clipboard.writeText(document.getElementById('reference-code')?.textContent || '');
        button.querySelector('span:last-child').textContent = 'Copied';
      } catch { button.title = 'Select the sketch text to copy it'; }
      break;
    }
  }
});

const keys = { w: 'forward', a: 'left', s: 'backward', d: 'right', Shift: 'run', ' ': 'jump', f: 'flip', q: 'punch', e: 'kungfu', r: 'idle' };
let lastTick = performance.now();
setInterval(() => {
  const now = performance.now(), dt = Math.min((now - lastTick) / 1000, .2); lastTick = now;
  if (document.hidden) return;
  const tick = document.getElementById('drive-tick');
  if (tick) { tick.value = String(dt); tick.dispatchEvent(new Event('input', {bubbles:true})); }
  const hardwareTick=document.getElementById('hardware-tick');
  if(hardwareTick&&!tick){hardwareTick.value=String(dt);hardwareTick.dispatchEvent(new Event('input',{bubbles:true}));}
}, 100);
document.addEventListener('keydown', event => {
  if (event.repeat || event.target.matches('input, textarea, select, button, a')) return;
  const drive = keys[event.key];
  const button = drive && document.querySelector(`[data-drive="${drive}"]`);
  if (button) { event.preventDefault(); button.click(); }
});
document.addEventListener('keyup', event => {
  if (['w', 'a', 's', 'd', 'Shift'].includes(event.key) && !event.target.matches('input, textarea')) {
    document.querySelector('[data-drive="hold"]')?.click();
  }
});
