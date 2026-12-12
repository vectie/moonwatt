// The catalog needs three stills, not three independent animation loops.
// Cache only the rendered canvases. The live viewport builds a pickable model.
export function libraryPreviews(engine, build, fit) {
  const cache = new Map();
  let requested = false;
  async function create() {
    let renderer;
    try {
      renderer = new engine.WebGLRenderer({alpha:true, antialias:true});
      renderer.setSize(800, 504, false);
      renderer.setClearColor(0x000000, 0);
      renderer.outputColorSpace = engine.SRGBColorSpace;
      renderer.toneMapping = engine.ACESFilmicToneMapping;
      const scene = new engine.Scene();
      const camera = new engine.PerspectiveCamera(30, 800/504, .05, 100);
      scene.add(new engine.HemisphereLight(0xffffff, 0x8da6c1, 2.6));
      const sun = new engine.DirectionalLight(0xfffcfa, 3.3);
      sun.position.set(-4, 11, 5);
      scene.add(sun);
      const elf = build('elf');
      const ready = new Promise(resolve => {
        function check() {
          if (!elf.userData.cadLoaded && !elf.userData.cadError) return;
          document.removeEventListener('elf-cad-status', check);
          resolve(elf);
        }
        document.addEventListener('elf-cad-status', check);
        check();
      });
      for (const id of ['s3','prx100','elf']) {
        await new Promise(resolve => requestAnimationFrame(resolve));
        const board = id === 'elf' ? await ready : build(id);
        if (board.userData.cadError) continue;
        scene.add(board);
        if (id === 'elf') board.userData.parts[7].visible = false;
        const items = id === 'elf' ? [board.userData.components.PCB, ...board.userData.parts.slice(0,7)] : [board];
        const axis = id === 's3' ? [0.53, 1.15, .09] : [.12, 1.1, .54];
        const view = fit(items, camera, new engine.Vector3(...axis).normalize(), 1, 1.08);
        camera.position.copy(view.position);
        camera.lookAt(view.target);
        renderer.render(scene, camera);
        const canvas = document.createElement('canvas');
        canvas.width = 800;
        canvas.height = 504;
        canvas.getContext('2d').drawImage(renderer.domElement, 0, 0);
        cache.set(id, canvas);
        scene.remove(board);
        mount();
      }
    } catch (error) {
      console.warn('Board preview unavailable', error);
    } finally {
      renderer?.dispose();
      for (const id of ['elf','s3','prx100']) {
        if (!cache.has(id)) cache.set(id,null);
      }
      mount();
    }
  }
  function mount() {
    const cards = document.querySelectorAll('[data-board-preview]');
    if (!cards.length) return;
    if (!requested) {
      requested = true;
      void create();
    }
    for (const card of cards) {
      const canvas = cache.get(card.dataset.boardPreview);
      if (canvas && canvas.parentNode !== card) card.appendChild(canvas);
      if (canvas === null) {
        const fallback = card.querySelector('.mw-preview-state');
        if (fallback && fallback.textContent !== 'Preview unavailable') fallback.textContent = 'Preview unavailable';
      }
    }
  }
  return mount;
}
