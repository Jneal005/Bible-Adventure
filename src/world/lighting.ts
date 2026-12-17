import { Color3, Color4, DirectionalLight, HemisphericLight, Scene, ShadowGenerator, Vector3 } from "@babylonjs/core";

/** Warm daylight: soft sky fill plus a low sun that casts shadows. */
export function createDaylight(scene: Scene): ShadowGenerator {
  scene.clearColor = new Color4(0.55, 0.78, 0.95, 1);
  scene.fogMode = Scene.FOGMODE_EXP2;
  scene.fogDensity = 0.006;
  scene.fogColor = new Color3(0.72, 0.84, 0.94);

  const sky = new HemisphericLight("sky", new Vector3(0, 1, 0), scene);
  sky.intensity = 0.5;
  sky.groundColor = new Color3(0.55, 0.45, 0.32); // warm bounce from sand

  const sun = new DirectionalLight("sun", new Vector3(-0.5, -1, 0.35), scene);
  sun.position = new Vector3(30, 60, -20);
  sun.intensity = 0.9;
  sun.diffuse = new Color3(1, 0.95, 0.85);
  sun.autoCalcShadowZBounds = true;

  const shadows = new ShadowGenerator(2048, sun);
  shadows.usePercentageCloserFiltering = true;
  shadows.bias = 0.004;
  shadows.normalBias = 0.02;
  return shadows;
}
