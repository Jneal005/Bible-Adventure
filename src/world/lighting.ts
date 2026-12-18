import { Color3, Color4, DirectionalLight, HemisphericLight, Scene, ShadowGenerator, Vector3 } from "@babylonjs/core";
import { PALETTE } from "./palette";

/** Clean daylight: even sky fill, a soft sun, light shadows, gentle haze. */
export function createDaylight(scene: Scene): ShadowGenerator {
  const sky = Color3.FromHexString(PALETTE.sky);
  scene.clearColor = new Color4(sky.r, sky.g, sky.b, 1);
  scene.fogMode = Scene.FOGMODE_LINEAR;
  scene.fogStart = 45;
  scene.fogEnd = 110;
  scene.fogColor = sky;

  const fill = new HemisphericLight("sky", new Vector3(0, 1, 0), scene);
  fill.intensity = 0.5;
  fill.diffuse = new Color3(1, 1, 1);
  fill.groundColor = new Color3(0.78, 0.72, 0.62);

  const sun = new DirectionalLight("sun", new Vector3(-0.45, -1, 0.3), scene);
  sun.position = new Vector3(30, 60, -20);
  sun.intensity = 0.5;
  sun.diffuse = new Color3(1, 0.97, 0.9);
  sun.autoCalcShadowZBounds = true;

  const shadows = new ShadowGenerator(2048, sun);
  shadows.usePercentageCloserFiltering = true;
  shadows.filteringQuality = ShadowGenerator.QUALITY_HIGH;
  shadows.bias = 0.005;
  shadows.normalBias = 0.03;
  shadows.setDarkness(0.35); // light, clean shadows rather than heavy dark patches
  return shadows;
}
