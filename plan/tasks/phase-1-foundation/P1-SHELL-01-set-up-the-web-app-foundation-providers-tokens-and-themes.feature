# docs: 07-UX-references.md § Design system; 14-State-management.md § Zustand stores; 07b-Best-practices-frontend.md § UI and design system; 12-Package-dependency-check.md (Midnight note)
# paths: apps/web/src/main.tsx, apps/web/src/styles/tokens.css, apps/web/src/styles/app.css, apps/web/src/stores/ui.ts, apps/web/src/stores/toasts.ts, apps/web/src/test/renderWithProviders.tsx
# done: How to try it: open the web app on the compose stack, then do the first scenario by hand: "Dark is the default and light is remembered". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test.
# note: Midnight is not yet an npm package (name @reckonsys/midnight is a placeholder). Open point OP-08. Use a local vendored copy until published.
@task:P1-SHELL-01 @phase:1 @module:web-shell @feature:platform @area:frontend @size:M
@depends:P0-REPO-04 @nfr:NFR-11
@skills:react-feature-module,midnight-ui,vitest-rtl-cases
Feature: Set up the web app foundation: providers, tokens and themes
  As an engineer
  I want QueryClient, router, error boundary, Midnight tokens and the dark and light themes wired in
  So that every screen starts on the design system and remembers the theme

  @positive
  Scenario: Dark is the default and light is remembered
    Given a first visit with VITE_DEFAULT_THEME "dark"
    When I switch to light with the theme toggle and reload
    Then "data-theme" is "light" on the root and the choice is kept

  @negative
  Scenario: A render error shows the error boundary with Retry
    Given a component throws while rendering
    When the page renders
    Then I see the problem title and a "Retry" button instead of a blank page

  @negative
  Scenario: No raw colours or sizes outside the scale
    When ESLint runs on the styles
    Then a hex colour or a pixel value outside the spacing scale fails the lint

  @affected
  Scenario: Only theme and nav state are persisted
    When I collapse the side navigation and open a drawer
    Then local storage holds "theme" and "navCollapsed" and nothing else
