# docs: 13-Router-design.md § Route tree, § Guards, § Navigation shell; 09-Screen-flow-and-navigation.md § Navigation structure; 07-UX-references.md § Interaction rules; 07b-Best-practices-frontend.md § UI and design system
# paths: apps/web/src/routes/__root.tsx, apps/web/src/routes/w.$workspaceSlug/route.tsx, apps/web/src/routes/w.$workspaceSlug/admin/route.tsx, apps/web/src/components/SideNav.tsx, apps/web/src/components/TopBar.tsx, apps/web/src/components/states/
# done: How to try it: open the web app on the compose stack, then do the first scenario by hand: "The side navigation groups Workspace, the project and Administration". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/components/SideNav.tsx.
# note: Search (Ctrl K) and the Filters button show in the prototype but no search API exists in the contract. Open point OP-07. Render them disabled with a reason.
@task:P1-SHELL-03 @phase:1 @module:web-shell @feature:platform @area:frontend @size:M
@depends:P1-SHELL-02,P1-AUTH-04 @nfr:NFR-11
@skills:react-feature-module,midnight-ui,vitest-rtl-cases
Feature: Build the shell, route guards and shared data states
  As a product owner
  I want a side navigation, top bar, breadcrumbs, guards and consistent loading, empty, error and stale states
  So that I always know where I am and why an action is unavailable

  Background:
    Given I am signed in as a member of "Reckonsys" on a viewport 1440 px wide

  @positive
  Scenario: The side navigation groups Workspace, the project and Administration
    When I open "/w/reckonsys/projects"
    Then I see "WORKSPACE" with "Projects", "TRACKONOMY STAFFING" with its nine items and "ADMINISTRATION" with "Skills" and "LLM providers"

  @negative
  Scenario: A workspace I am not in renders Not found
    When I open "/w/acme/projects"
    Then I see the Not found page and no sign that "acme" exists

  @negative
  Scenario: A member cannot open an admin route
    Given I am a member without the admin role
    When I open "/w/reckonsys/admin/llm-providers"
    Then I see the Not found page

  @negative
  Scenario: A data view shows skeleton, empty and error states
    When a query is pending, empty or fails
    Then I see a skeleton of the final layout, one line with the next action, or the problem title with "Retry"

  @affected
  Scenario: Project switcher keeps the current sub-route
    Given I am on Tasks of "Trackonomy staffing"
    When I pick "Field service scheduling" in the project switcher
    Then I land on Tasks of that project

  @a11y
  Scenario: The shell is keyboard operable
    When I tab through the shell
    Then focus is visible, order is logical and axe reports no serious violations
