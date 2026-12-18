import { Color3, Scene, StandardMaterial } from "@babylonjs/core";

/**
 * One small, consistent palette for the placeholder world, so the scene reads
 * as clean flat colour fields (ART_DIRECTION.md) rather than mixed shades.
 */
export const PALETTE = {
  sky: "#9fd3f5",
  ground: "#efd9a7", // warm sand
  stone: "#d9cbb3", // pale limestone
  brick: "#c98a5b", // sun-dried mud brick
  wood: "#8a5a36",
  leaf: "#8fb35a", // olive green
  outline: "#4a3424", // warm dark brown, never pure black
  cloth: "#f3ead6", // undyed wool
  red: "#b9473a", // madder
  indigo: "#3f5f9a",
  skin: "#b07a52",
  leather: "#6e4a2e",
} as const;

export type PaletteKey = keyof typeof PALETTE;

/**
 * A flat-looking material: no shine, and a little self-light so shaded sides
 * stay the same colour family instead of going muddy.
 */
export function flatMaterial(scene: Scene, key: PaletteKey, selfLight = 0.18): StandardMaterial {
  const name = `flat-${key}`;
  const existing = scene.getMaterialByName(name);
  if (existing instanceof StandardMaterial) return existing;
  const m = new StandardMaterial(name, scene);
  const c = Color3.FromHexString(PALETTE[key]);
  m.diffuseColor = c;
  m.emissiveColor = c.scale(selfLight);
  m.specularColor = Color3.Black();
  return m;
}
