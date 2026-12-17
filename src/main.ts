import { Game, type GameDebugApi } from "./core/Game";

declare global {
  interface Window {
    __game?: GameDebugApi;
  }
}

const canvas = document.getElementById("game") as HTMLCanvasElement | null;
const hud = document.getElementById("hud");

function showError(message: string): void {
  const el = document.createElement("div");
  el.className = "error";
  el.textContent = message;
  document.body.append(el);
}

if (!canvas || !hud) {
  showError("The game could not start: page elements are missing.");
} else {
  try {
    const game = new Game(canvas, hud);
    game.start();
    window.__game = game.debugApi();
  } catch (err) {
    console.error(err);
    showError("This browser could not start 3D graphics (WebGL). Please try an up-to-date Chrome, Edge, Firefox or Safari.");
  }
}
