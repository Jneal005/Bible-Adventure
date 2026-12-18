/**
 * Keyboard bindings, kept as plain data so they can be remapped from a
 * settings screen later (accessibility requirement) and unit tested.
 * Keys use KeyboardEvent.code values, which ignore keyboard layout.
 */
export type Action =
  | "forward"
  | "back"
  | "left"
  | "right"
  | "run"
  | "jump"
  | "cameraLeft"
  | "cameraRight"
  | "toggleHelp";

export type KeyBindings = Record<Action, string[]>;

export const DEFAULT_BINDINGS: KeyBindings = {
  forward: ["KeyW", "ArrowUp"],
  back: ["KeyS", "ArrowDown"],
  left: ["KeyA", "ArrowLeft"],
  right: ["KeyD", "ArrowRight"],
  run: ["ShiftLeft", "ShiftRight"],
  jump: ["Space"],
  cameraLeft: ["KeyQ"],
  cameraRight: ["KeyE"],
  toggleHelp: ["KeyH"],
};

export function isActionActive(action: Action, pressed: ReadonlySet<string>, bindings: KeyBindings = DEFAULT_BINDINGS): boolean {
  return bindings[action].some((code) => pressed.has(code));
}

/** Movement axes in the range -1..1. forward is +1 for "forward", right is +1 for "right". */
export function movementAxes(pressed: ReadonlySet<string>, bindings: KeyBindings = DEFAULT_BINDINGS): { forward: number; right: number } {
  const f = (isActionActive("forward", pressed, bindings) ? 1 : 0) - (isActionActive("back", pressed, bindings) ? 1 : 0);
  const r = (isActionActive("right", pressed, bindings) ? 1 : 0) - (isActionActive("left", pressed, bindings) ? 1 : 0);
  return { forward: f, right: r };
}

/** Every key code that the game uses, so the browser's default action (page scroll) can be blocked for them only. */
export function boundCodes(bindings: KeyBindings = DEFAULT_BINDINGS): Set<string> {
  return new Set(Object.values(bindings).flat());
}
