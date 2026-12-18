import { Color3, Mesh, MeshBuilder, Ray, Scene, TransformNode, Vector3 } from "@babylonjs/core";
import { flatMaterial, PALETTE } from "../world/palette";
import type { InputState } from "../input/InputState";
import { isActionActive, movementAxes } from "../input/keyBindings";
import {
  clampDelta,
  DEFAULT_MOVEMENT,
  headingOf,
  horizontalVelocity,
  moveDirection,
  nextVerticalVelocity,
  turnToward,
  type MovementConfig,
  type Vec2,
} from "./movement";

const HALF_HEIGHT = 0.9;
const RADIUS = 0.35;
const GROUND_PROBE = 0.12; // extra distance below the feet that still counts as standing
const FALL_RESET_Y = -25;

/**
 * Third-person character: an invisible collider capsule that moves with
 * Babylon's built-in collision system, carrying a simple placeholder body.
 * The body will be replaced by an original toon-shaded model in Phase 3.
 */
export class PlayerController {
  readonly collider: Mesh;
  readonly body: TransformNode;
  private velocityY = 0;
  private heading = 0;
  private grounded = false;
  private readonly spawn: Vector3;

  constructor(private readonly scene: Scene, private readonly input: InputState, spawn: Vector3, private readonly cfg: MovementConfig = DEFAULT_MOVEMENT) {
    this.spawn = spawn.clone();
    this.collider = MeshBuilder.CreateCapsule("player-collider", { height: HALF_HEIGHT * 2, radius: RADIUS }, scene);
    this.collider.isVisible = false;
    this.collider.isPickable = false;
    this.collider.checkCollisions = false; // the player moves with collisions; nothing collides against it yet
    this.collider.ellipsoid = new Vector3(RADIUS, HALF_HEIGHT, RADIUS);
    this.collider.position.copyFrom(spawn);
    this.body = this.buildPlaceholderBody();
    this.body.parent = this.collider;
  }

  get position(): Vector3 {
    return this.collider.position;
  }

  get isGrounded(): boolean {
    return this.grounded;
  }

  update(dtSeconds: number, cameraForward: Vec2): void {
    const dt = clampDelta(dtSeconds);
    if (dt === 0) return;
    const pressed = this.input.pressed;
    const axes = movementAxes(pressed, this.input.bindings);
    const dir = moveDirection(axes.forward, axes.right, cameraForward);
    const running = isActionActive("run", pressed, this.input.bindings);
    const vel = horizontalVelocity(dir, running, this.cfg);

    this.grounded = this.probeGround();
    const jump = this.input.wasPressed(this.input.bindings.jump);
    this.velocityY = nextVerticalVelocity(this.velocityY, this.grounded, jump, dt, this.cfg);

    // A small downward push while grounded keeps the player stuck to ramps.
    const dy = this.grounded && this.velocityY === 0 ? -0.05 : this.velocityY * dt;
    const before = this.collider.position.y;
    // Babylon caches world matrices per rendered frame; force a refresh so a
    // second update in the same frame (tests, catch-up) starts from the true spot.
    this.collider.computeWorldMatrix(true);
    this.collider.moveWithCollisions(new Vector3(vel.x * dt, dy, vel.z * dt));

    // Hitting a ceiling stops upward speed.
    if (this.velocityY > 0 && this.collider.position.y - before < this.velocityY * dt * 0.5) this.velocityY = 0;

    if (dir.x !== 0 || dir.z !== 0) {
      this.heading = turnToward(this.heading, headingOf(dir), this.cfg.turnRate * dt);
      this.body.rotation.y = this.heading;
    }

    if (this.collider.position.y < FALL_RESET_Y) this.respawn();
  }

  respawn(): void {
    this.collider.position.copyFrom(this.spawn);
    this.velocityY = 0;
  }

  private probeGround(): boolean {
    if (this.velocityY > 0) return false;
    const origin = this.collider.position.clone();
    const ray = new Ray(origin, new Vector3(0, -1, 0), HALF_HEIGHT + GROUND_PROBE);
    const hit = this.scene.pickWithRay(ray, (m) => m.checkCollisions && m.isEnabled() && m !== this.collider);
    return !!hit?.hit;
  }

  /** Placeholder figure: tunic, sash, head, head covering, sandals. Natural-dye colours, outlined. */
  private buildPlaceholderBody(): TransformNode {
    const root = new TransformNode("player-body", this.scene);
    const ink = Color3.FromHexString(PALETTE.outline);
    const tunic = MeshBuilder.CreateCylinder("player-tunic", { height: 1.15, diameterTop: 0.46, diameterBottom: 0.72, tessellation: 32 }, this.scene);
    tunic.position.y = -0.3;
    tunic.material = flatMaterial(this.scene, "cloth");
    const sash = MeshBuilder.CreateCylinder("player-sash", { height: 0.14, diameter: 0.62, tessellation: 32 }, this.scene);
    sash.position.y = -0.04;
    sash.material = flatMaterial(this.scene, "red");
    const head = MeshBuilder.CreateSphere("player-head", { diameter: 0.5, segments: 24 }, this.scene);
    head.position.y = 0.55;
    head.material = flatMaterial(this.scene, "skin");
    const cover = MeshBuilder.CreateSphere("player-cover", { diameter: 0.56, segments: 24, slice: 0.55 }, this.scene);
    cover.position.y = 0.58;
    cover.material = flatMaterial(this.scene, "indigo");
    const nose = MeshBuilder.CreateSphere("player-facing", { diameter: 0.1, segments: 12 }, this.scene);
    nose.position.set(0, 0.53, 0.25);
    nose.material = head.material;
    const feet = MeshBuilder.CreateBox("player-feet", { width: 0.42, height: 0.1, depth: 0.32 }, this.scene);
    feet.position.set(0, -0.85, 0.05);
    feet.material = flatMaterial(this.scene, "leather");
    for (const m of [tunic, sash, head, cover, nose, feet]) {
      m.parent = root;
      m.isPickable = false;
      if (m === sash || m === nose) continue; // small details read cleaner without an outline
      m.renderOutline = true;
      m.outlineColor = ink;
      m.outlineWidth = 0.02;
    }
    return root;
  }
}
