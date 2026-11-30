// Browser event plumbing for the MoonBit console reducer.
export function startR2Controls() {
  const send = (...fields) => {
    const target = document.getElementById('t1-r2-event');
    if (!target) return;
    target.value = fields.join(':');
    target.dispatchEvent(new Event('input', { bubbles: true }));
  };
  const buttonKeys = new Map([
    ['Space', 11], ['ArrowUp', 0], ['ArrowDown', 1], ['ArrowLeft', 2], ['ArrowRight', 3],
    ['KeyP', 8], ['KeyZ', 5], ['KeyC', 6], ['Enter', 10],
  ]);
  const axisKeys = [['KeyA', 'KeyD', 'KeyW', 'KeyS'], ['KeyJ', 'KeyL', 'KeyI', 'KeyK']];
  const activeKeys = new Set();
  const pointers = new Map();
  const keyboardStick = index => {
    const [left, right, up, down] = axisKeys[index].map(key => Number(activeKeys.has(key)));
    send('axis', index, (right - left) * 750, (down - up) * 750);
  };
  const moveStick = (pointer, event) => {
    const bounds = pointer.bounds;
    const rawX = (event.clientX - bounds.left - bounds.width / 2) / (bounds.width / 2);
    const rawY = (event.clientY - bounds.top - bounds.height / 2) / (bounds.height / 2);
    const scale = Math.max(1, Math.hypot(rawX, rawY));
    send('axis', pointer.stick, Math.round(1000 * rawX / scale), Math.round(1000 * rawY / scale));
  };
  document.addEventListener('pointerdown', event => {
    const target = event.target.closest('[data-r2-key], [data-r2-stick]');
    if (!target || event.button !== 0) return;
    target.setPointerCapture(event.pointerId);
    const button = target.dataset.r2Key;
    const stick = target.dataset.r2Stick;
    const pointer = { button, stick, bounds: target.getBoundingClientRect() };
    pointers.set(event.pointerId, pointer);
    if (button !== undefined) send('down', button);
    else moveStick(pointer, event);
  });
  document.addEventListener('pointermove', event => {
    const pointer = pointers.get(event.pointerId);
    if (pointer?.stick !== undefined) moveStick(pointer, event);
  });
  function endPointer(event) {
    const pointer = pointers.get(event.pointerId);
    if (!pointer) return;
    pointers.delete(event.pointerId);
    if (pointer.button !== undefined) send('up', pointer.button);
    else if (pointer.stick !== undefined) send('axis', pointer.stick, 0, 0);
  }
  for (const event of ['pointerup', 'pointercancel', 'lostpointercapture']) {
    document.addEventListener(event, endPointer);
  }
  document.addEventListener('click', event => {
    const command = event.target.closest('[data-r2-command]')?.dataset.r2Command;
    if (command) {
      pointers.clear();
      activeKeys.clear();
      send(command);
      return;
    }
    const key = event.target.closest('[data-r2-key]')?.dataset.r2Key;
    if (key !== undefined && event.detail === 0 && key !== '11') send('pulse', key);
  });
  function keyEvent(event, pressed) {
    if (event.ctrlKey || event.metaKey || event.altKey || event.target.matches('input,textarea,select')) return;
    const focused = event.target.closest('button');
    const enableFocused = focused?.dataset.r2Key === '11';
    const button = enableFocused && event.code === 'Enter' ? 11 : buttonKeys.get(event.code);
    // Space and Enter activate other focused native buttons normally.
    if (pressed && focused && ['Space', 'Enter'].includes(event.code) && !enableFocused) return;
    const stick = axisKeys.findIndex(keys => keys.includes(event.code));
    if (button === undefined && stick < 0) return;
    if (!pressed && !activeKeys.has(event.code)) return;
    event.preventDefault();
    if (event.repeat) return;
    if (pressed) activeKeys.add(event.code);
    else activeKeys.delete(event.code);
    if (button !== undefined) send(pressed ? 'down' : 'up', button);
    else keyboardStick(stick);
  }
  document.addEventListener('keydown', event => keyEvent(event, true));
  document.addEventListener('keyup', event => keyEvent(event, false));
  const lost = () => {
    activeKeys.clear();
    pointers.clear();
    send('lost');
  };
  window.addEventListener('blur', lost);
  document.addEventListener('visibilitychange', () => { if (document.hidden) lost(); });
  const timer = setInterval(() => {
    if (!document.hidden) send('tick', Math.trunc(performance.now()));
  }, 20);
  window.addEventListener('pagehide', () => clearInterval(timer), { once: true });
}
