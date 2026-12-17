/** Small HTML overlay: control help and a frame-rate readout. */
export class Hud {
  private readonly help: HTMLDivElement;
  private readonly fps: HTMLDivElement;

  constructor(root: HTMLElement) {
    this.help = document.createElement("div");
    this.help.className = "hud-help";
    this.help.innerHTML = `
      <strong>Controls</strong>
      <span>Move: W A S D or arrow keys</span>
      <span>Run: hold Shift</span>
      <span>Jump: Space</span>
      <span>Turn camera: Q / E, or drag the mouse</span>
      <span>Zoom: mouse wheel</span>
      <span>Show or hide this help: H</span>`;
    this.fps = document.createElement("div");
    this.fps.className = "hud-fps";
    this.fps.setAttribute("aria-live", "off");
    root.append(this.help, this.fps);
  }

  toggleHelp(): void {
    this.help.hidden = !this.help.hidden;
  }

  setFps(value: number): void {
    this.fps.textContent = `${Math.round(value)} fps`;
  }
}
