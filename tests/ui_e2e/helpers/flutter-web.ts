/**
 * Flutter web helpers for Playwright.
 *
 * Flutter paints to canvas, so nothing is queryable until the engine's semantics
 * tree is enabled. These helpers boot the app, turn semantics on, and expose
 * role/label locators that behave like normal Playwright locators afterwards.
 */
import { expect, type Locator, type Page } from "@playwright/test"

const APP_ROOT = "flutter-view, flt-glass-pane, flt-scene-host"
const SEMANTICS_HOST = "flt-semantics-host"
const SEMANTICS_PLACEHOLDER = "flt-semantics-placeholder"

export type BootOptions = {
  path?: string
  /** Extra wait for a specific semantic label that proves first paint finished. */
  readyLabel?: string
}

/**
 * Navigate to a Flutter web build and enable the semantics tree.
 * After this resolves, `page.getByRole/getByLabel` work on Semantics nodes.
 */
export async function bootFlutterWeb(page: Page, opts: BootOptions = {}): Promise<void> {
  await page.goto(opts.path ?? "/", { waitUntil: "domcontentloaded" })
  await expect(page.locator(APP_ROOT).first(), "Flutter app shell never mounted").toBeVisible({
    timeout: 90_000,
  })

  await enableSemantics(page)

  await expect(page.locator(SEMANTICS_HOST).first(), "semantics tree did not enable").toBeAttached({
    timeout: 90_000,
  })

  if (opts.readyLabel) {
    await expect(page.getByLabel(opts.readyLabel, { exact: false }).first()).toBeVisible({ timeout: 90_000 })
  }
}

/**
 * Flutter renders a hidden "Enable accessibility" button. Clicking it (real or
 * synthetic) flips the semantics tree on. Both paths are attempted because the
 * element is zero-sized and occasionally covered by the glass pane.
 */
export async function enableSemantics(page: Page): Promise<void> {
  const placeholder = page.locator(SEMANTICS_PLACEHOLDER)
  if (await placeholder.count()) {
    await placeholder.first().click({ force: true, timeout: 5_000 }).catch(() => {
      /* fall through to the synthetic click */
    })
  }

  await page
    .evaluate((sel) => {
      const el = document.querySelector<HTMLElement>(sel)
      el?.click()
    }, SEMANTICS_PLACEHOLDER)
    .catch(() => {
      /* older engines have no placeholder; semantics may already be on */
    })
}

/** Semantic node by accessibility label (from a Flutter `Semantics(label:)` or button text). */
export function byFlutterLabel(page: Page, label: string | RegExp): Locator {
  return typeof label === "string"
    ? page.getByLabel(label, { exact: false }).first()
    : page.locator(`[aria-label]`).filter({ hasText: label }).first()
}

/** Semantic node by role + accessible name. */
export function byFlutterRole(
  page: Page,
  role: "button" | "textbox" | "checkbox" | "switch" | "link" | "tab" | "heading",
  name: string | RegExp,
): Locator {
  return page.getByRole(role, { name }).first()
}

/**
 * Capture console + page errors so a widget overflow or framework exception
 * fails the test instead of scrolling past in the log.
 *
 * Only debug/profile web builds report RenderFlex overflow; a release build
 * strips it. Run one CI job against `flutter build web --profile` for this.
 */
export function collectFlutterErrors(page: Page): string[] {
  const errors: string[] = []
  page.on("console", (msg) => {
    if (msg.type() === "error") errors.push(msg.text())
  })
  page.on("pageerror", (err) => errors.push(err.message))
  return errors
}

export function expectNoFlutterErrors(errors: string[]): void {
  const relevant = errors.filter(
    (e) => /overflowed|RenderFlex|Exception|Unhandled|Failed assertion/i.test(e) && !/favicon|ResizeObserver/i.test(e),
  )
  expect(relevant, "Flutter reported runtime errors").toEqual([])
}

/**
 * Types into a Flutter text field. `fill()` silently does nothing on canvas
 * fields, so click the semantics node first, then type with the keyboard.
 */
export async function flutterType(page: Page, locator: Locator, text: string): Promise<void> {
  await locator.click()
  await page.keyboard.type(text, { delay: 30 })
}

/** A semantics node with role=button whose text (or label) matches [name]. */
export function flutterButton(page: Page, name: string | RegExp): Locator {
  const sem = page.locator('flt-semantics[role="button"], [role="button"]')
  return typeof name === "string"
    ? sem.filter({ hasText: name }).first()
    : sem.filter({ hasText: name }).first()
}

/**
 * Clicks a Flutter button by its visible text, preferring role=button nodes so
 * headings with the same copy are never hit. Falls back to plain text.
 */
export async function clickFlutterButton(page: Page, name: string): Promise<void> {
  const button = flutterButton(page, name)
  if (await button.count()) {
    await button.click({ force: true })
    return
  }
  await page.getByText(name, { exact: true }).first().click()
}

/** Screenshot helper: artifacts/screenshots/<app>/<nn-name>.png */
export async function shot(page: Page, app: string, name: string): Promise<void> {
  await page.screenshot({ path: `artifacts/screenshots/${app}/${name}.png` })
}

/** Dumps role/label/text of every semantics node (for scripting new flows). */
export async function dumpSemantics(page: Page, tag: string): Promise<void> {
  const rows = await page
    .locator("flt-semantics-host flt-semantics, flt-semantics-host [role]")
    .evaluateAll((nodes) =>
      nodes
        .map((n) => {
          const role = n.getAttribute("role") ?? "-"
          const label = n.getAttribute("aria-label") ?? ""
          const text = (n as HTMLElement).innerText?.replace(/\s+/g, " ").trim() ?? ""
          return { role, label, text }
        })
        .filter((r) => (r.label || r.text) && r.role !== "-"),
    )
  console.log(`--- ${tag} ---`)
  for (const r of rows) console.log(`${r.role} | label=${r.label} | text=${r.text.slice(0, 90)}`)
}
