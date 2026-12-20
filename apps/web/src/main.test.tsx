import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

describe("positive", () => {
  it("renders the Engineering Co-Pilot placeholder from the web entry point", async () => {
    const root = document.createElement("div");
    root.id = "root";
    document.body.append(root);

    await import("./main");

    expect(
      await screen.findByRole("heading", { name: "Engineering Co-Pilot" }),
    ).toBeInTheDocument();
  });
});
