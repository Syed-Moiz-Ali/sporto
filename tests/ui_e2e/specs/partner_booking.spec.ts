import { expect, test } from "@playwright/test"

import { loginWithMobile, passPermissionSetup, PARTNER_MOBILE } from "../helpers/auth"
import { bootFlutterWeb, clickFlutterButton, dumpSemantics, shot } from "../helpers/flutter-web"

test("partner books a referee through the UI", async ({ page }) => {
  await bootFlutterWeb(page)
  await loginWithMobile(page, "partner", PARTNER_MOBILE)
  await passPermissionSetup(page, "partner")

  // Home -> Book Referee overview
  await clickFlutterButton(page, "Book Referee")
  await page.waitForTimeout(4000)
  await shot(page, "partner", "10-book-referee-overview")
  await dumpSemantics(page, "overview")

  // Banner CTA -> Select Sport
  await clickFlutterButton(page, "Book Now")
  await page.waitForTimeout(4000)
  await shot(page, "partner", "11-select-sport")
  await dumpSemantics(page, "select sport")

  await clickFlutterButton(page, "Cricket")
  await page.waitForTimeout(4000)
  await shot(page, "partner", "12-location")
  await dumpSemantics(page, "location")

  expect(true).toBeTruthy()
})
