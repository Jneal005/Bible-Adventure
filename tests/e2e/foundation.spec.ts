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

async function hold(page: Page, key: string, ms: number) {
  await page.keyboard.down(key);
  await page.waitForTimeout(ms);
  await page.keyboard.up(key);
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

test("W moves the player forward and Shift runs faster", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  const a = await pos(page);
  await hold(page, "KeyW", 700);
  const b = await pos(page);
  expect(b.z - a.z).toBeGreaterThan(0.5);

  await page.keyboard.down("ShiftLeft");
  await hold(page, "KeyW", 700);
  await page.keyboard.up("ShiftLeft");
  const c = await pos(page);
  expect(c.z - b.z).toBeGreaterThan((b.z - a.z) * 1.4);
  expect(errors).toEqual([]);
});

test("Space jumps and the player lands again", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  const start = await pos(page);
  await page.keyboard.press("Space");
  await page.waitForTimeout(250);
  const mid = await pos(page);
  expect(mid.y - start.y).toBeGreaterThan(0.4);
  await page.waitForFunction(() => window.__game!.isGrounded(), null, { timeout: 5_000 });
  const end = await pos(page);
  expect(Math.abs(end.y - start.y)).toBeLessThan(0.2);
  expect(errors).toEqual([]);
});

test("boundary walls stop the player", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  await page.keyboard.down("ShiftLeft");
  await hold(page, "KeyS", 9000); // run backwards toward the south wall at z = -40
  await page.keyboard.up("ShiftLeft");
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
});

test("walks up the ramp onto the raised platform", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  await hold(page, "KeyD", 3100); // to x = 10, in line with the ramp
  await hold(page, "KeyW", 4800); // up the ramp onto the platform (top at y = 2)
  await page.waitForFunction(() => window.__game!.isGrounded(), null, { timeout: 5_000 });
  const p = await pos(page);
  expect(p.x).toBeGreaterThan(8.5);
  expect(p.x).toBeLessThan(11.5);
  expect(p.y).toBeGreaterThan(2.6);
  expect(errors).toEqual([]);
});

test("climbs the stairs", async ({ page }) => {
  const errors: string[] = [];
  await load(page, errors);
  await hold(page, "KeyA", 3100); // to x = -10, in line with the stairs
  await hold(page, "KeyW", 3600);
  const p = await pos(page);
  expect(p.x).toBeLessThan(-8.5);
  expect(p.y).toBeGreaterThan(1.5);
  expect(errors).toEqual([]);
});
