import AxeBuilder from "@axe-core/playwright";
import { expect, test } from "@playwright/test";

test("renders the scaffold without serious accessibility violations", async ({
  page,
}) => {
  const response = await page.goto("/");
  expect(response?.ok()).toBe(true);
  await expect(
    page.getByRole("heading", { name: "Engineering Co-Pilot" }),
  ).toBeVisible();

  const { violations } = await new AxeBuilder({ page }).analyze();
  expect(
    violations.filter(
      ({ impact }) => impact === "serious" || impact === "critical",
    ),
  ).toEqual([]);
});
