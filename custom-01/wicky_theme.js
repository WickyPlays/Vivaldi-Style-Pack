(() => {
  "use strict";

  const SPAWN_INTERVAL_MS = 280;
  const MAX_STARS_PER_TAB = 12;
  const LAYER_CLASS = "audio-stars-layer";
  const activeTabs = new Set();

  function getOrCreateLayer(tab) {
    let layer = tab.querySelector(`:scope > .${LAYER_CLASS}`);
    if (!layer) {
      layer = document.createElement("div");
      layer.className = LAYER_CLASS;
      tab.appendChild(layer);
    }
    return layer;
  }

  function spawnStar(tab) {
    const layer = getOrCreateLayer(tab);
    if (layer.childElementCount >= MAX_STARS_PER_TAB) return;

    const star = document.createElement("span");
    const isSparkle = Math.random() < 0.45;
    star.className = isSparkle ? "audio-star audio-star--sparkle" : "audio-star";

    const size = isSparkle
      ? 5 + Math.random() * 5 // 5px - 10px 4-point star
      : 1.5 + Math.random() * 2; // 1.5px - 3.5px mini dot star
    const left = 6 + Math.random() * 88; // keep slightly inside edges
    const top = 12 + Math.random() * 76;
    const duration = 1200 + Math.random() * 1200; // 1.2s - 2.4s
    const driftX = (Math.random() - 0.5) * 14; // -7px to +7px
    const driftY = -(4 + Math.random() * 10); // float slightly up

    star.style.width = `${size}px`;
    star.style.height = `${size}px`;
    star.style.left = `${left}%`;
    star.style.top = `${top}%`;
    star.style.setProperty("--star-dx", `${driftX.toFixed(1)}px`);
    star.style.setProperty("--star-dy", `${driftY.toFixed(1)}px`);
    star.style.animationDuration = `${duration.toFixed(0)}ms`;

    const cleanup = () => {
      if (star.isConnected) star.remove();
    };
    star.addEventListener("animationend", cleanup, { once: true });
    setTimeout(cleanup, duration + 200);

    layer.appendChild(star);
  }

  function tick() {
    const currentTabs = new Set(document.querySelectorAll(".tab.audio-on"));

    for (const tab of activeTabs) {
      if (!currentTabs.has(tab)) {
        if (tab.isConnected) {
          const layer = tab.querySelector(`:scope > .${LAYER_CLASS}`);
          if (layer) layer.remove();
        }
        activeTabs.delete(tab);
      }
    }

    for (const tab of currentTabs) {
      activeTabs.add(tab);
      spawnStar(tab);
    }
  }

  function init() {
    if (!document.querySelector("#browser")) {
      setTimeout(init, 500);
      return;
    }
    setInterval(tick, SPAWN_INTERVAL_MS);
  }

  init();
})();
