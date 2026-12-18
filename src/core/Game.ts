import { Engine, Scene } from "@babylonjs/core";
import { ThirdPersonCamera } from "../camera/ThirdPersonCamera";
import { InputState } from "../input/InputState";
import { PlayerController } from "../player/PlayerController";
import { Hud } from "../ui/hud";
import { createDaylight } from "../world/lighting";
import { buildTestArea, SPAWN_POINT } from "../world/testArea";

/** Read-only hooks used by automated browser tests and for debugging. */
export interface GameDebugApi {
  ready: boolean;
  playerPosition(): { x: number; y: number; z: number };
  isGrounded(): boolean;
  fps(): number;
  /**
   * Runs the game's own update for a fixed amount of game time with the given
   * keys held, independent of how fast this machine renders. Used by tests so
   * results don't depend on frame rate. Keys are released afterwards.
   */
  simulate(keys: string[], seconds: number): void;
}

export class Game {
  readonly engine: Engine;
  readonly scene: Scene;
  readonly input: InputState;
  readonly player: PlayerController;
  readonly camera: ThirdPersonCamera;
  private readonly hud: Hud;

  constructor(canvas: HTMLCanvasElement, hudRoot: HTMLElement) {
    this.engine = new Engine(canvas, true, { preserveDrawingBuffer: false, stencil: true }, true);
    // Render at the screen's real pixel density (capped) for crisp edges.
    this.engine.setHardwareScalingLevel(1 / Math.min(window.devicePixelRatio || 1, 2));
    this.scene = new Scene(this.engine);
    this.scene.collisionsEnabled = true;
    this.scene.gravity.set(0, 0, 0); // gravity is applied by the player controller

    this.input = new InputState(window);
    const shadows = createDaylight(this.scene);
    buildTestArea(this.scene, shadows);
    this.player = new PlayerController(this.scene, this.input, SPAWN_POINT);
    for (const m of this.player.body.getChildMeshes()) shadows.addShadowCaster(m);
    this.camera = new ThirdPersonCamera(this.scene, canvas, this.input);
    this.hud = new Hud(hudRoot, location.hash === "#debug");

    this.scene.onBeforeRenderObservable.add(() => this.tick());
    window.addEventListener("resize", () => this.engine.resize());
    canvas.focus();
  }

  start(): void {
    let frames = 0;
    this.engine.runRenderLoop(() => {
      this.scene.render();
      if (++frames % 30 === 0) this.hud.setFps(this.engine.getFps());
    });
  }

  debugApi(): GameDebugApi {
    return {
      ready: true,
      playerPosition: () => {
        const p = this.player.position;
        return { x: p.x, y: p.y, z: p.z };
      },
      isGrounded: () => this.player.isGrounded,
      fps: () => this.engine.getFps(),
      simulate: (keys, seconds) => {
        const step = 1 / 60;
        for (let t = 0; t < seconds; t += step) {
          this.input.setHeld(keys);
          this.step(step);
        }
        this.input.setHeld([]);
        this.input.endFrame();
      },
    };
  }

  private tick(): void {
    if (this.input.wasPressed(this.input.bindings.toggleHelp)) this.hud.toggleHelp();
    this.step(this.engine.getDeltaTime() / 1000);
  }

  private step(dt: number): void {
    this.player.update(dt, this.camera.groundForward());
    this.camera.update(dt, this.player.position);
    this.input.endFrame();
  }
}
