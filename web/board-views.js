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
    const svg = app.querySelector('.mw-traces .pcb-diagram svg:not(.mw-context)');
    if (svg !== drawing) {
      labels.disconnect();
      drawing = svg;
      if (svg) {
        // Keep pin labels inside the source frame in either orientation.
        const box = svg.viewBox.baseVal;
        for (const text of svg.querySelectorAll('g text[x]')) {
          if (Number(text.getAttribute('x')) > box.x + box.width / 2) text.setAttribute('text-anchor', 'end');
        }
        labels.observe(svg);
      }
    }
    const page = app.querySelector('.mw-desk')?.dataset.page;
    if (page !== currentPage) {
      if (currentPage) window.scrollTo(0, 0);
      currentPage = page;
      if (page) document.title = (app.querySelector('.mw-tab[aria-pressed=true], .mw-intro h1')?.textContent || 'Boards') + ' · MoonWatt';
    }
    if (app.querySelector('#viewport,[data-board-preview]')) loadScene();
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
    const pin = app.querySelector('.mw-pin[aria-pressed=true]');
    if (pin && pin !== selectedPin) {
      const list = pin.parentElement;
      const row = pin.getBoundingClientRect(), box = list.getBoundingClientRect();
      const heading = list.firstElementChild.offsetHeight;
      if (list.matches('.mw-bank')) {
        if (row.left < box.left || row.right > box.right) list.scrollLeft += row.left-box.left-(box.width-row.width)/2;
      } else if (row.top < box.top + heading || row.bottom > box.bottom) {
        list.scrollTop += row.top - box.top - (box.height + heading - row.height) / 2;
      }
    }
    selectedPin = pin;
  };
  new MutationObserver(refresh).observe(app, {
    subtree:true, childList:true, attributes:true, attributeFilter:['aria-pressed','data-page']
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

  // Each view owns one inspector. CSS uses the same clamped width for
  // the inspector and separator, even when a window becomes narrower.
  function resize(divider, x) {
    const work = divider.parentElement;
    const rect = work.getBoundingClientRect();
    const width = currentPage === 'circuit' ? x - rect.left : rect.right - x;
    const limit = Math.min(500, rect.width * .45);
    const next = Math.round(Math.min(limit, Math.max(290, width)));
    work.style.setProperty('--rail-width', next + 'px');
    divider.setAttribute('aria-valuenow', String(Math.round((next-290)*100/(limit-290))));
    divider.setAttribute('aria-valuetext', next + ' pixels');
  }
  app.addEventListener('pointerdown', e => {
    if (e.button === 0 && e.target.matches('.mw-divider')) e.target.setPointerCapture(e.pointerId);
  });
  app.addEventListener('pointermove', e => {
    if (e.target.matches('.mw-divider') && e.target.hasPointerCapture(e.pointerId)) resize(e.target,e.clientX);
  });
  app.addEventListener('keydown', e => {
    if (!e.target.matches('.mw-divider') || !['ArrowLeft','ArrowRight'].includes(e.key)) return;
    e.preventDefault();
    const rect = e.target.getBoundingClientRect();
    resize(e.target, rect.left + rect.width/2 + (e.key === 'ArrowLeft' ? -20 : 20));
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
      const row = e.target.closest('.mw-steps details[data-region]');
      if (row) highlight(row);
    });
  }
  for (const type of ['pointerout','focusout']) {
    app.addEventListener(type, e => {
      if (e.target.closest('.mw-steps details[data-region]')) highlight(null);
    });
  }
}
