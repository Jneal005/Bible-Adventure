import { ArcRotateCamera, Scene, Vector3 } from "@babylonjs/core";
import type { InputState } from "../input/InputState";
import { isActionActive } from "../input/keyBindings";
import type { Vec2 } from "../player/movement";

const TARGET_HEIGHT = 0.7; // look at the upper body, not the feet
const KEY_TURN_SPEED = 2.2; // radians per second for Q / E

/** Orbit camera that follows the player. Mouse drag orbits, wheel zooms, Q/E turn. */
export class ThirdPersonCamera {
  readonly camera: ArcRotateCamera;

  constructor(scene: Scene, canvas: HTMLCanvasElement, private readonly input: InputState) {
    this.camera = new ArcRotateCamera("third-person", -Math.PI / 2, 1.15, 7, Vector3.Zero(), scene);
    this.camera.lowerRadiusLimit = 3;
    this.camera.upperRadiusLimit = 14;
    this.camera.lowerBetaLimit = 0.25;
    this.camera.upperBetaLimit = 1.48; // never below the horizon
    this.camera.wheelDeltaPercentage = 0.02;
    this.camera.panningSensibility = 0; // no panning away from the player
    this.camera.minZ = 0.1;
    this.camera.checkCollisions = true; // pulls in instead of passing through walls
    this.camera.collisionRadius = new Vector3(0.3, 0.3, 0.3);
    // Arrow keys move the player, so the camera must not also listen to them.
    this.camera.inputs.removeByType("ArcRotateCameraKeyboardMoveInput");
    this.camera.attachControl(canvas, true);
  }

  update(dtSeconds: number, playerPosition: Vector3): void {
    const turn = (isActionActive("cameraRight", this.input.pressed, this.input.bindings) ? 1 : 0) - (isActionActive("cameraLeft", this.input.pressed, this.input.bindings) ? 1 : 0);
    this.camera.alpha += turn * KEY_TURN_SPEED * dtSeconds;
    this.camera.target.set(playerPosition.x, playerPosition.y + TARGET_HEIGHT, playerPosition.z);
  }

  /** Direction the camera faces, flattened onto the ground. */
  groundForward(): Vec2 {
    // Computed from the orbit angle, not the camera's position, which Babylon
    // only refreshes when it renders. An ArcRotateCamera sits at
    // target + (cos alpha, _, sin alpha) * radius, so it looks along the opposite.
    return { x: -Math.cos(this.camera.alpha), z: -Math.sin(this.camera.alpha) };
  }
}
