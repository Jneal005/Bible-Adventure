import { Color3, Mesh, MeshBuilder, Scene, ShadowGenerator, Vector3 } from "@babylonjs/core";
import { flatMaterial, PALETTE } from "./palette";

/**
 * Phase 1 test area (Gameplay addition, not a biblical location).
 * Flat ground, walls, a ramp, stairs, ledges to jump to, and simple
 * placeholder trees and a well, to exercise movement and collisions.
 */
export const TEST_AREA_SIZE = 80;
export const SPAWN_POINT = new Vector3(0, 2, -6);

export function buildTestArea(scene: Scene, shadows: ShadowGenerator): Mesh[] {
  const solids: Mesh[] = [];
  const sand = flatMaterial(scene, "ground", 0.12);
  const stone = flatMaterial(scene, "stone");
  const mudBrick = flatMaterial(scene, "brick");
  const wood = flatMaterial(scene, "wood");
  const leaf = flatMaterial(scene, "leaf");
  const ink = Color3.FromHexString(PALETTE.outline);

  /** Bold, thin outline: the clean cartoon edge from ART_DIRECTION.md. */
  const outline = (m: Mesh, width = 0.04) => {
    m.renderOutline = true;
    m.outlineColor = ink;
    m.outlineWidth = width;
  };

  const solid = (m: Mesh, castShadow = true) => {
    m.checkCollisions = true;
    m.receiveShadows = true;
    if (castShadow) {
      shadows.addShadowCaster(m);
      outline(m);
    }
    solids.push(m);
    return m;
  };

  const ground = MeshBuilder.CreateGround("ground", { width: TEST_AREA_SIZE, height: TEST_AREA_SIZE, subdivisions: 4 }, scene);
  ground.material = sand;
  solid(ground, false);

  // Boundary walls keep the player inside the test area.
  const half = TEST_AREA_SIZE / 2;
  const wallSpecs: Array<[number, number, number, number]> = [
    [0, half, TEST_AREA_SIZE, 1],
    [0, -half, TEST_AREA_SIZE, 1],
    [half, 0, 1, TEST_AREA_SIZE],
    [-half, 0, 1, TEST_AREA_SIZE],
  ];
  wallSpecs.forEach(([x, z, w, d], i) => {
    const wall = MeshBuilder.CreateBox(`boundary-${i}`, { width: w, height: 3, depth: d }, scene);
    wall.position.set(x, 1.5, z);
    wall.material = mudBrick;
    solid(wall);
  });

  // Ramp up to a platform.
  const platform = MeshBuilder.CreateBox("platform", { width: 6, height: 2, depth: 6 }, scene);
  platform.position.set(10, 1, 8);
  platform.material = stone;
  solid(platform);
  const ramp = MeshBuilder.CreateBox("ramp", { width: 3, height: 0.3, depth: 7 }, scene);
  ramp.position.set(10, 0.9, 1.9);
  ramp.rotation.x = -Math.atan2(2, 6.6);
  ramp.material = stone;
  solid(ramp);

  // Stairs.
  for (let i = 0; i < 6; i++) {
    const step = MeshBuilder.CreateBox(`step-${i}`, { width: 3, height: 0.3 * (i + 1), depth: 1 }, scene);
    step.position.set(-10, 0.15 * (i + 1), 2 + i);
    step.material = stone;
    solid(step);
  }

  // Ledges at rising heights to test jumping.
  [0.6, 1.0, 1.4].forEach((h, i) => {
    const ledge = MeshBuilder.CreateBox(`ledge-${i}`, { width: 2.5, height: h, depth: 2.5 }, scene);
    ledge.position.set(-4 + i * 4, h / 2, 14);
    ledge.material = mudBrick;
    solid(ledge);
  });

  // Placeholder olive trees.
  const treeSpots: Array<[number, number]> = [[-18, -12], [-14, 18], [18, -16], [22, 14], [-24, 4], [4, -20]];
  treeSpots.forEach(([x, z], i) => {
    const trunk = MeshBuilder.CreateCylinder(`trunk-${i}`, { height: 2.4, diameterTop: 0.35, diameterBottom: 0.55, tessellation: 24 }, scene);
    trunk.position.set(x, 1.2, z);
    trunk.material = wood;
    solid(trunk);
    const crown = MeshBuilder.CreateSphere(`crown-${i}`, { diameter: 3.2, segments: 24 }, scene);
    crown.position.set(x, 3.3, z);
    crown.scaling.y = 0.75;
    crown.material = leaf;
    crown.isPickable = false;
    crown.receiveShadows = true;
    shadows.addShadowCaster(crown);
    outline(crown, 0.035);
  });

  // Placeholder well.
  const well = MeshBuilder.CreateCylinder("well", { height: 0.9, diameter: 2.2, tessellation: 40 }, scene);
  well.position.set(-6, 0.45, -10);
  well.material = stone;
  solid(well);

  return solids;
}
