import { describe, expect, it } from "vitest";
import { boundCodes, DEFAULT_BINDINGS, isActionActive, movementAxes } from "../../src/input/keyBindings";

describe("key bindings", () => {
  it("maps WASD and arrows to movement", () => {
    expect(movementAxes(new Set(["KeyW"]))).toEqual({ forward: 1, right: 0 });
    expect(movementAxes(new Set(["ArrowDown", "ArrowRight"]))).toEqual({ forward: -1, right: 1 });
  });

  it("cancels opposite keys", () => {
    expect(movementAxes(new Set(["KeyW", "KeyS", "KeyA", "KeyD"]))).toEqual({ forward: 0, right: 0 });
  });

  it("supports remapped bindings", () => {
    const custom = { ...DEFAULT_BINDINGS, jump: ["KeyJ"] };
    expect(isActionActive("jump", new Set(["KeyJ"]), custom)).toBe(true);
    expect(isActionActive("jump", new Set(["Space"]), custom)).toBe(false);
  });

  it("lists every bound key once", () => {
    const codes = boundCodes();
    expect(codes.has("Space")).toBe(true);
    expect(codes.has("KeyH")).toBe(true);
    expect(codes.has("KeyZ")).toBe(false);
  });
});
