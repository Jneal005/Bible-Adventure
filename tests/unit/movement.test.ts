import { describe, expect, it } from "vitest";
import {
  clampDelta,
  DEFAULT_MOVEMENT,
  headingOf,
  horizontalVelocity,
  moveDirection,
  nextVerticalVelocity,
  turnToward,
} from "../../src/player/movement";

const close = (a: number, b: number) => expect(a).toBeCloseTo(b, 6);

describe("moveDirection", () => {
  it("is zero with no input", () => {
    expect(moveDirection(0, 0, { x: 0, z: 1 })).toEqual({ x: 0, z: 0 });
  });

  it("forward follows the camera's ground direction", () => {
    const d = moveDirection(1, 0, { x: 0, z: 5 });
    close(d.x, 0);
    close(d.z, 1);
  });

  it("right is to the right of the camera (left-handed, y up)", () => {
    const d = moveDirection(0, 1, { x: 0, z: 1 });
    close(d.x, 1);
    close(d.z, 0);
  });

  it("rotates with the camera", () => {
    const d = moveDirection(1, 0, { x: 1, z: 0 });
    close(d.x, 1);
    close(d.z, 0);
    const r = moveDirection(0, 1, { x: 1, z: 0 });
    close(r.x, 0);
    close(r.z, -1);
  });

  it("diagonals are normalised so they are not faster", () => {
    const d = moveDirection(1, 1, { x: 0, z: 1 });
    close(Math.hypot(d.x, d.z), 1);
  });

  it("handles a camera looking straight down", () => {
    expect(moveDirection(1, 0, { x: 0, z: 0 })).toEqual({ x: 0, z: 0 });
  });
});

describe("horizontalVelocity", () => {
  it("uses walk and run speeds", () => {
    expect(horizontalVelocity({ x: 0, z: 1 }, false).z).toBe(DEFAULT_MOVEMENT.walkSpeed);
    expect(horizontalVelocity({ x: 0, z: 1 }, true).z).toBe(DEFAULT_MOVEMENT.runSpeed);
  });
});

describe("nextVerticalVelocity", () => {
  it("jumps only when grounded", () => {
    expect(nextVerticalVelocity(0, true, true, 0.016)).toBe(DEFAULT_MOVEMENT.jumpSpeed);
    expect(nextVerticalVelocity(0, false, true, 0.016)).toBeLessThan(0);
  });

  it("rests at zero on the ground", () => {
    expect(nextVerticalVelocity(-3, true, false, 0.016)).toBe(0);
  });

  it("applies gravity in the air and caps fall speed", () => {
    close(nextVerticalVelocity(0, false, false, 0.1), DEFAULT_MOVEMENT.gravity * 0.1);
    expect(nextVerticalVelocity(-39.9, false, false, 1)).toBe(DEFAULT_MOVEMENT.maxFallSpeed);
  });

  it("a jump reaches a height that clears a 1 m ledge", () => {
    const { jumpSpeed, gravity } = DEFAULT_MOVEMENT;
    const peak = (jumpSpeed * jumpSpeed) / (2 * -gravity);
    expect(peak).toBeGreaterThan(1.0);
    expect(peak).toBeLessThan(1.6);
  });
});

describe("heading", () => {
  it("faces +z at 0 and +x at 90 degrees", () => {
    close(headingOf({ x: 0, z: 1 }), 0);
    close(headingOf({ x: 1, z: 0 }), Math.PI / 2);
  });

  it("turns the short way round and stops at the target", () => {
    close(turnToward(3, -3, 0.1), 3.1);
    expect(turnToward(0, 0.05, 0.1)).toBe(0.05);
  });
});

describe("clampDelta", () => {
  it("caps long frames and rejects bad values", () => {
    expect(clampDelta(2)).toBe(0.05);
    expect(clampDelta(-1)).toBe(0);
    expect(clampDelta(Number.NaN)).toBe(0);
    expect(clampDelta(0.016)).toBe(0.016);
  });
});
