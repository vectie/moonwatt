// DOM adapters for the MoonBit workspace. No local file contents or
// circuit state are copied into navigation or persistent storage.
export function bindBoardViews(loadScene) {
  const app = document.getElementById('app');
  let dialog, opener, currentPage, selectedPin, activeRegion;
  let drawing;
  // Keep labels readable across a full carrier and tiny examples. Uploaded
  // geometry and the exported SVG keep their original scale and coordinates.
  const labels = new ResizeObserver(([entry]) => {
    if (entry.target !== drawing) return;
    const box = drawing.viewBox.baseVal;
    const scale = Math.min(entry.contentRect.width / box.width, entry.contentRect.height / box.height);
    if (scale > 0) drawing.style.setProperty('--net-label', 13 / scale + 'px');
  });
  const refresh = () => {
    const svg = app.querySelector('.mw-traces .pcb-diagram svg');
    if (svg !== drawing) {
      labels.disconnect();
      drawing = svg;
      if (svg) labels.observe(svg);
    }
    const page = app.querySelector('.mw-tab[aria-pressed=true]');
    if (page !== currentPage) {
      if (currentPage) window.scrollTo(0, 0);
      currentPage = page;
      if (page) document.title = page.textContent + ' · MoonWatt';
    }
    if (app.querySelector('#viewport')) loadScene();
    const popup = app.querySelector('.mw-dialog');
    if (popup !== dialog) {
      if (popup) {
        opener = document.activeElement;
        (popup.querySelector('#mw-find') || popup.querySelector('button'))?.focus();
      } else if (opener?.isConnected) {
        opener.focus({preventScroll:true});
      }
      dialog = popup;
    }
    const pin = app.querySelector('.mw-list .mw-pin[aria-pressed=true]');
    if (pin && pin !== selectedPin) {
      const list = pin.parentElement;
      const row = pin.getBoundingClientRect(), box = list.getBoundingClientRect();
      const heading = list.firstElementChild.offsetHeight;
      if (row.top < box.top + heading || row.bottom > box.bottom) {
        list.scrollTop += row.top - box.top - (box.height + heading - row.height) / 2;
      }
    }
    selectedPin = pin;
  };
  new MutationObserver(refresh).observe(app, {
    subtree:true, childList:true, attributes:true, attributeFilter:['aria-pressed']
  });
  refresh();

  app.addEventListener('keydown', event => {
    if (!dialog) return;
    if (event.key === 'Escape') {
      event.preventDefault();
      app.querySelector('.mw-dismiss').click();
    } else if (event.key === 'Tab') {
      const items = dialog.querySelectorAll('button:enabled,input:enabled,a[href]');
      const first = items[0], last = items[items.length-1];
      if (event.shiftKey ? event.target === first : event.target === last) {
        event.preventDefault();
        (event.shiftKey ? last : first).focus();
      }
    }
  });

  // Connect a contact record to the polygon on the specified layer only.
  function highlight(row) {
    activeRegion?.classList.remove('mw-hot');
    activeRegion = null;
    if (!row) return;
    const offset = CSS.escape(row.dataset.region), layer = CSS.escape(row.dataset.layer);
    activeRegion = app.querySelector(`.mw-traces [data-pcb-offset="${offset}"][data-pcb-layer="${layer}"]`);
    activeRegion?.classList.add('mw-hot');
  }
  for (const type of ['pointerover','focusin']) {
    app.addEventListener(type, e => {
      const row = e.target.closest('.mw-steps details');
      if (row) highlight(row);
    });
  }
  for (const type of ['pointerout','focusout']) {
    app.addEventListener(type, e => {
      if (e.target.closest('.mw-steps details')) highlight(null);
    });
  }
}
