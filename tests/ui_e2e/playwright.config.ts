import { defineConfig } from "@playwright/test"

/**
 * Flutter-web UI E2E for the two local release builds:
 *   partner app -> http://127.0.0.1:8080
 *   referee app -> http://127.0.0.1:8081
 * Phone viewport (390x844) with touch, per mobile-web-test.
 */
export default defineConfig({
  testDir: "./specs",
  timeout: 240_000,
  expect: { timeout: 30_000 },
  fullyParallel: false,
  workers: 1,
  retries: 0,
  reporter: [["list"]],
  use: {
    viewport: { width: 390, height: 844 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
    permissions: ["geolocation", "notifications"],
    geolocation: { latitude: 17.385, longitude: 78.4867 },
    screenshot: "off",
    trace: "retain-on-failure",
    video: "off",
  },
  projects: [
    { name: "partner", use: { baseURL: "http://127.0.0.1:8090" } },
    { name: "referee", use: { baseURL: "http://127.0.0.1:8091" } },
  ],
})
