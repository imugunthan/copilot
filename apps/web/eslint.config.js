import { defineConfig, globalIgnores } from "eslint/config";
import reactHooks from "eslint-plugin-react-hooks";
import tseslint from "typescript-eslint";

export default defineConfig(
  globalIgnores(["dist", "coverage", "playwright-report", "test-results"]),
  {
    files: ["**/*.{ts,tsx}"],
    extends: [tseslint.configs.strict, reactHooks.configs.flat.recommended],
    rules: {
      "@typescript-eslint/no-explicit-any": "warn",
    },
  },
);
