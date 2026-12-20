import type { Page } from "@playwright/test"

import { clickFlutterButton, dumpSemantics, shot } from "./flutter-web"

export const PARTNER_MOBILE = "8977904104"
export const REFEREE_MOBILE = "8977904104"
/** Backend test OTP in this environment. */
export const TEST_OTP = "1234"

/**
 * Logs into a Flutter web app from the welcome/onboarding screen through
 * mobile + OTP, up to the post-login permission setup.
 *
 * Verified with the partner build: Get Started -> Skip -> phone ->
 * Continue -> OTP 1234 -> Verify OTP.
 */
export async function loginWithMobile(
  page: Page,
  app: "partner" | "referee",
  mobile: string,
  opts: { skipOnboarding?: boolean } = {},
): Promise<void> {
  if (opts.skipOnboarding !== false) {
    // The welcome/onboarding sequence varies with timing: advance until a
    // text input is on screen (max 6 steps), clicking whichever control is
    // available at each stage.
    for (let step = 0; step < 6; step++) {
      if (await page.locator("input, textarea").first().isVisible().catch(() => false)) break
      const skip = page.getByText("Skip").first()
      const getStarted = page.getByText("Get Started").first()
      const seeHow = page.getByText("See How It Works").first()
      if (await skip.isVisible().catch(() => false)) {
        await skip.click()
      } else if (await getStarted.isVisible().catch(() => false)) {
        await getStarted.click()
      } else if (await seeHow.isVisible().catch(() => false)) {
        await seeHow.click()
      }
      await page.waitForTimeout(1500)
    }
  }

  const phoneInput = page.locator("input, textarea").first()
  await phoneInput.waitFor({ state: "visible", timeout: 60_000 })
  await phoneInput.click()
  await page.keyboard.type(mobile, { delay: 25 })
  await page.waitForTimeout(400)
  // Canvas fields can drop early keys; make sure the field really holds the
  // mobile before submitting, otherwise Continue sends an empty value (422).
  for (let attempt = 0; attempt < 3; attempt++) {
    const value = await phoneInput.inputValue().catch(() => "")
    if (value.replace(/\D/g, "").endsWith(mobile)) break
    await phoneInput.click()
    await page.keyboard.press("Control+A")
    await page.keyboard.type(mobile, { delay: 30 })
    await page.waitForTimeout(400)
  }
  await shot(page, app, "login-phone-typed")
  await clickFlutterButton(page, "Continue")
  // Wait for the OTP screen heading before touching the OTP boxes.
  await page
    .getByText("Verify Your Number", { exact: false })
    .first()
    .waitFor({ state: "visible", timeout: 30_000 })
    .catch(() => {})
  await page.waitForTimeout(1500)
  await shot(page, app, "login-otp-screen")

  await page.locator("input, textarea").first().click()
  // The OTP widget is four one-char boxes with async auto-advance: typing
  // the whole code at once scrambles digits (observed 1-4-3) and an atomic
  // insert only fills the first box. Click each box and type its digit.
  const otpInputs = page.locator("input, textarea")
  const boxCount = await otpInputs.count()
  const digits = TEST_OTP.split("")
  if (boxCount >= digits.length) {
    for (var i = 0; i < digits.length; i++) {
      await otpInputs.nth(i).click()
      await page.keyboard.type(digits[i])
      await page.waitForTimeout(150)
    }
  } else {
    await page.keyboard.type(TEST_OTP, { delay: 120 })
  }
  await page.waitForTimeout(800)
  await shot(page, app, "login-otp-typed")
  await clickFlutterButton(page, "Verify OTP")
  await page.waitForTimeout(5000)
  await shot(page, app, "login-after-verify")
  await dumpSemantics(page, `${app} after verify`)
}

/**
 * Dismisses the permission setup screen: both toggles are clicked (the
 * browser context pre-grants geolocation + notifications) and Continue
 * advances to the app shell.
 */
export async function passPermissionSetup(
  page: Page,
  app: "partner" | "referee",
): Promise<void> {
  const location = page
    .locator('[role="button"]')
    .filter({ hasText: "Location" })
    .first()
  if (await location.count()) {
    await location.click({ force: true })
    await page.waitForTimeout(1000)
    const notifications = page
      .locator('[role="button"]')
      .filter({ hasText: "Notifications" })
      .first()
    if (await notifications.count()) {
      await notifications.click({ force: true })
      await page.waitForTimeout(1000)
    }
    await shot(page, app, "permissions-on")
    await clickFlutterButton(page, "Continue")
    await page.waitForTimeout(5000)
  }
  await shot(page, app, "shell")
  await dumpSemantics(page, `${app} shell`)
}
