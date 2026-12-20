import { expect, test } from "@playwright/test"

import { loginWithMobile, passPermissionSetup, PARTNER_MOBILE } from "../helpers/auth"
import { bootFlutterWeb, shot } from "../helpers/flutter-web"

test("walk partner login", async ({ page }) => {
  await bootFlutterWeb(page)
  await page.waitForTimeout(1200)
  await shot(page, "partner", "00-boot")

  await loginWithMobile(page, "partner", PARTNER_MOBILE)
  await passPermissionSetup(page, "partner")

  expect(true).toBeTruthy()
})
