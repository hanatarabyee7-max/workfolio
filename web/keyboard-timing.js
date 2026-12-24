// Loaded only with ?perf=1. Timing counters stay in this tab.
(() => {
  const viewport = window.visualViewport;
  const height = () => viewport ? viewport.height : innerHeight;
  const panel = document.createElement('div');
  panel.style.cssText = 'position:fixed;top:3px;right:3px;z-index:2147483647;background:#0f357d;color:white;padding:4px 7px;font:11px/1.4 monospace;pointer-events:none;border-radius:5px;white-space:pre';
  document.body.appendChild(panel);
  let tap = -Infinity, startHeight = height(), focus, resize, render, active = false;
  const ms = x => x == null ? '--' : Math.round(x) + 'ms';
  const show = () => panel.textContent = 'Focus ' + ms(focus) + '  Resize ' + ms(resize) + '\nInput → frame ' + ms(render);
  show();
  window.addEventListener('pointerdown', () => {
    tap = performance.now();
    startHeight = height();
    active = false;
  }, {capture:true, passive:true});
  window.addEventListener('focusin', event => {
    const field = event.composedPath()[0];
    if (!field || !(field.matches?.('input,textarea') || field.isContentEditable)) return;
    const elapsed = performance.now() - tap;
    if (elapsed > 4000 || active) return;
    active = true;
    focus = elapsed;
    resize = render = undefined;
    show();
  }, true);
  (viewport || window).addEventListener('resize', () => {
    if (!active || resize != null || startHeight - height() < 100) return;
    resize = performance.now() - tap;
    show();
  }, {passive:true});
  window.addEventListener('input', () => {
    const at = performance.now();
    requestAnimationFrame(() => {
      render = performance.now() - at;
      show();
    });
  }, true);
})();
