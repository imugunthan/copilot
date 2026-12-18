---
name: midnight-ui
description: Use when building any UI: Reckonsys Midnight tokens, components and the custom components the product needs.
---
# Midnight UI

- Import components from the Midnight package (`@reckonsys/midnight`: to be published from the Reckonsys Midnight design-system bundle; confirm the name before sprint 1). React 18. Components: SideNav, TopBar, Card, StatCard, DataTable, Tabs (≤ 3 tabs), SegmentedControl, Banner, Meter, Dialog, Toast, TextField, Select, Checkbox, Switch, CopyField, Tag, LiveDot, Breadcrumb, Icon.
- Tokens: `var(--surface)`, `var(--text)`, `var(--text-muted)`, `var(--border)`, `var(--accent)`, `var(--space-1…8)`, `var(--radius-md|lg|pill)`. Themes switch with `data-theme="light"` on `<html>`.
- Custom components (from the UX references) live in `src/components/`: ChatDrawer, OpenQuestionRow, DocCard (equal height grid), DocumentViewer, VersionCompare, PrototypeFrame, ArtifactList, OpenApiView, ErdView, PipelineView, TaskCard, ImpactList. Build each from tokens, with a Storybook-style example in `src/components/__examples__/`.
- Match the prototype screenshots in `ux-screens/` at 1440 px; layouts must work from 1280 px.
- Focus is visible everywhere (`var(--focus-ring)`); drawers and dialogs trap focus and return it to the trigger.
