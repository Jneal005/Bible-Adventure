import { expect, test, type Page } from "@playwright/test";

type Pos = { x: number; y: number; z: number };

async function load(page: Page, errors: string[]) {
  page.on("pageerror", (e) => errors.push(String(e)));
  page.on("console", (m) => {
    if (m.type() === "error") errors.push(m.text());
  });
  await page.goto("/");
  await page.waitForFunction(() => window.__game?.ready === true, null, { timeout: 30_000 });
  // Let the player fall from the spawn point and land.
  await page.waitForFunction(() => window.__game!.isGrounded(), null, { timeout: 15_000 });
  await page.locator("#game").click({ position: { x: 640, y: 600 } });
}

const pos = (page: Page) => page.evaluate(() => window.__game!.playerPosition()) as Promise<Pos>;

/** Runs the game's update for a fixed amount of game time with keys held, so results don't depend on frame rate. */
async function simulate(page: Page, keys: string[], seconds: number) {
  await page.evaluate(([k, s]) => window.__game!.simulate(k as string[], s as number), [keys, seconds] as const);
}

test("loads with a rendered 3D view and no errors", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  const p = await pos(page);
  expect(p.y).toBeGreaterThan(0.5);
  expect(p.y).toBeLessThan(1.3); // standing on the ground, not fallen through
  await page.screenshot({ path: "test-results/test-area.png" });
  expect(errors).toEqual([]);
});

test("the keyboard moves the player forward", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  const a = await pos(page);
  await page.keyboard.down("KeyW");
  await page.waitForFunction((z0) => window.__game!.playerPosition().z > z0 + 0.5, a.z, { timeout: 10_000 });
  await page.keyboard.up("KeyW");
  expect(errors).toEqual([]);
});

test("running covers about twice the walking distance", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  const a = await pos(page);
  await simulate(page, ["KeyW"], 1);
  const b = await pos(page);
  await simulate(page, ["KeyW", "ShiftLeft"], 1);
  const c = await pos(page);
  const walk = b.z - a.z;
  const run = c.z - b.z;
  expect(walk).toBeGreaterThan(2.5);
  expect(run).toBeGreaterThan(walk * 1.6);
  expect(errors).toEqual([]);
});

test("Space jumps and the player lands again", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  const start = await pos(page);
  await page.keyboard.press("Space");
  await page.waitForFunction((y0) => window.__game!.playerPosition().y > y0 + 0.4, start.y, { timeout: 10_000 });
  await page.waitForFunction(() => window.__game!.isGrounded(), null, { timeout: 10_000 });
  const end = await pos(page);
  expect(Math.abs(end.y - start.y)).toBeLessThan(0.2);
  expect(errors).toEqual([]);
});

test("boundary walls stop the player", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  await simulate(page, ["KeyS", "ShiftLeft"], 8); // run backwards toward the south wall at z = -40
  const p = await pos(page);
  expect(p.z).toBeGreaterThan(-40);
  expect(p.z).toBeLessThan(-37);
  expect(p.y).toBeGreaterThan(0.5);
  expect(errors).toEqual([]);
});

test("H hides and shows the controls help", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  const help = page.locator(".hud-help");
  await expect(help).toBeVisible();
  await page.keyboard.press("KeyH");
  await expect(help).toBeHidden();
  await page.keyboard.press("KeyH");
  await expect(help).toBeVisible();
  expect(errors).toEqual([]);
});

test("walks up the ramp onto the raised platform", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  await simulate(page, ["KeyD"], 3.1); // to x = 10, in line with the ramp
  await simulate(page, ["KeyW"], 4.8); // up the ramp onto the platform (top at y = 2)
  await simulate(page, [], 0.5);
  const p = await pos(page);
  expect(p.x).toBeGreaterThan(8.5);
  expect(p.x).toBeLessThan(11.5);
  expect(p.y).toBeGreaterThan(2.6);
  expect(errors).toEqual([]);
});

test("climbs the stairs", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  await simulate(page, ["KeyA"], 3.1); // to x = -10, in line with the stairs
  await simulate(page, ["KeyW"], 3.6);
  const p = await pos(page);
  expect(p.x).toBeLessThan(-8.5);
  expect(p.y).toBeGreaterThan(1.5);
  expect(errors).toEqual([]);
});
