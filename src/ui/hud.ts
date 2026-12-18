/** Small HTML overlay: control help, and a frame-rate readout in debug mode (#debug). */
export class Hud {
  private readonly help: HTMLDivElement;
  private readonly fps: HTMLDivElement;

  constructor(root: HTMLElement, showFps: boolean) {
    this.help = document.createElement("div");
    this.help.className = "hud-help";
    const rows: Array<[string, string]> = [
      ["Move", "W A S D / arrows"],
      ["Run", "Shift"],
      ["Jump", "Space"],
      ["Camera", "Q / E or drag"],
      ["Zoom", "Mouse wheel"],
      ["Hide help", "H"],
    ];
    for (const [action, keys] of rows) {
      const row = document.createElement("div");
      const a = document.createElement("span");
      a.textContent = action;
      const k = document.createElement("kbd");
      k.textContent = keys;
      row.append(a, k);
      this.help.append(row);
    }
    this.fps = document.createElement("div");
    this.fps.className = "hud-fps";
    this.fps.hidden = !showFps;
    root.append(this.help, this.fps);
  }

  toggleHelp(): void {
    this.help.hidden = !this.help.hidden;
  }

  setFps(value: number): void {
    if (!this.fps.hidden) this.fps.textContent = `${Math.round(value)} fps`;
  }
}
