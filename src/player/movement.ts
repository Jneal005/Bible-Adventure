/**
 * Pure movement maths, free of Babylon.js so it can be unit tested.
 * Coordinates follow Babylon.js: x right, y up, z forward (left-handed).
 */

export interface MovementConfig {
  walkSpeed: number; // metres per second
  runSpeed: number;
  jumpSpeed: number; // initial upward speed
  gravity: number; // negative, metres per second squared
  maxFallSpeed: number; // negative
  turnRate: number; // radians per second for the body to face its direction
}

export const DEFAULT_MOVEMENT: MovementConfig = {
  walkSpeed: 3.2,
  runSpeed: 6.5,
  jumpSpeed: 7.5,
  gravity: -22,
  maxFallSpeed: -40,
  turnRate: 12,
};

export interface Vec2 {
  x: number;
  z: number;
}

/**
 * Turns input axes into a world direction on the ground plane, relative to
 * where the camera looks. Returns a unit vector, or zero when there is no input.
 */
export function moveDirection(forwardAxis: number, rightAxis: number, cameraForward: Vec2): Vec2 {
  const len = Math.hypot(cameraForward.x, cameraForward.z);
  if (len < 1e-6 || (forwardAxis === 0 && rightAxis === 0)) return { x: 0, z: 0 };
  const fx = cameraForward.x / len;
  const fz = cameraForward.z / len;
  // Right of forward (fx, fz) in a left-handed, y-up system is (fz, -fx).
  const x = fx * forwardAxis + fz * rightAxis;
  const z = fz * forwardAxis - fx * rightAxis;
  const d = Math.hypot(x, z);
  return d < 1e-6 ? { x: 0, z: 0 } : { x: x / d, z: z / d };
}

export function horizontalVelocity(direction: Vec2, running: boolean, cfg: MovementConfig = DEFAULT_MOVEMENT): Vec2 {
  const speed = running ? cfg.runSpeed : cfg.walkSpeed;
  return { x: direction.x * speed, z: direction.z * speed };
}

/** Next vertical speed: jump when grounded and asked, otherwise apply gravity. */
export function nextVerticalVelocity(
  vy: number,
  grounded: boolean,
  jumpRequested: boolean,
  dt: number,
  cfg: MovementConfig = DEFAULT_MOVEMENT,
): number {
  if (grounded && jumpRequested) return cfg.jumpSpeed;
  if (grounded && vy <= 0) return 0;
  return Math.max(cfg.maxFallSpeed, vy + cfg.gravity * dt);
}

/** Heading angle (radians, around y) that faces a ground direction. 0 faces +z. */
export function headingOf(direction: Vec2): number {
  return Math.atan2(direction.x, direction.z);
}

/** Rotates current heading toward target by at most maxStep, the short way round. */
export function turnToward(current: number, target: number, maxStep: number): number {
  let diff = target - current;
  while (diff > Math.PI) diff -= Math.PI * 2;
  while (diff < -Math.PI) diff += Math.PI * 2;
  if (Math.abs(diff) <= maxStep) return target;
  return current + Math.sign(diff) * maxStep;
}

/** Clamp frame time so a paused tab doesn't launch the player through walls. */
export function clampDelta(dtSeconds: number): number {
  if (!Number.isFinite(dtSeconds) || dtSeconds <= 0) return 0;
  return Math.min(dtSeconds, 1 / 20);
}
