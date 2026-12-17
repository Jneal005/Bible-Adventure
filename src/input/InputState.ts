import { boundCodes, DEFAULT_BINDINGS, type KeyBindings } from "./keyBindings";

/** Tracks which keys are held, plus keys pressed since the last frame. */
export class InputState {
  readonly pressed = new Set<string>();
  private readonly justPressed = new Set<string>();
  private readonly bound: Set<string>;

  constructor(private readonly target: Window, readonly bindings: KeyBindings = DEFAULT_BINDINGS) {
    this.bound = boundCodes(bindings);
    target.addEventListener("keydown", this.onDown);
    target.addEventListener("keyup", this.onUp);
    target.addEventListener("blur", this.onBlur);
  }

  /** True once per key press, then cleared by endFrame(). */
  wasPressed(codes: string[]): boolean {
    return codes.some((c) => this.justPressed.has(c));
  }

  /** Test hook: replace the held keys, as if exactly these were down. */
  setHeld(codes: string[]): void {
    for (const c of codes) if (!this.pressed.has(c)) this.justPressed.add(c);
    this.pressed.clear();
    for (const c of codes) this.pressed.add(c);
  }

  endFrame(): void {
    this.justPressed.clear();
  }

  dispose(): void {
    this.target.removeEventListener("keydown", this.onDown);
    this.target.removeEventListener("keyup", this.onUp);
    this.target.removeEventListener("blur", this.onBlur);
  }

  private onDown = (e: KeyboardEvent): void => {
    if (this.bound.has(e.code)) e.preventDefault();
    if (!this.pressed.has(e.code)) this.justPressed.add(e.code);
    this.pressed.add(e.code);
  };

  private onUp = (e: KeyboardEvent): void => {
    this.pressed.delete(e.code);
  };

  // Releasing focus (alt-tab) would otherwise leave keys stuck down.
  private onBlur = (): void => {
    this.pressed.clear();
  };
}
