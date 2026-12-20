---
name: ui-ux-pro-max
title: ui-ux-pro-max
description: Use for web and mobile UI design systems, layout, color, typography, interaction patterns, accessibility and pre-delivery checks. Skip nonvisual work.
category: design
audience: codex-project
tags: [ui, ux, react, vue, tailwind, design]
status: active
score: 10.0
---

# UI/UX Pro Max

## Design decisions

Identify the product, audience, main task, device constraints and existing stack. Inspect existing components and tokens before introducing new ones. For new pages specify layout, hierarchy, type scale, spacing, color roles, responsive changes and necessary interaction states. For a focused fix, keep unrelated decisions intact.

## Optional local search

This package includes the checklist below. Use a trusted local search installation only if its `scripts/search.py` and data are available. Check its own `--help` for supported options. Never install or execute another version solely because its name matches.

- For a new system, use `--design-system` with the product, industry and visual goals if supported. Save files only when the project calls for it.
- For a focused question, use the relevant `--domain` or detected `--stack`. Retry an empty search once with broader terms.
- If the tool is missing, fails or finds nothing, use the project's conventions and the checklist directly. Separate local recommendations from actual search results.

## Priority checklist

| Priority | Category | Impact | Domain | Key Checks (Must Have) | Anti-Patterns (Avoid) |
|----------|----------|--------|--------|------------------------|------------------------|
| 1 | Accessibility | CRITICAL | `ux` | Contrast 4.5:1, Alt text, Keyboard nav, Aria-labels | Removing focus rings, Icon-only buttons without labels |
| 2 | Touch & Interaction | CRITICAL | `ux` | Min size 44×44px, 8px+ spacing, Loading feedback | Reliance on hover only, Instant state changes (0ms) |
| 3 | Performance | HIGH | `ux` | WebP/AVIF, Lazy loading, Reserve space (CLS < 0.1) | Layout thrashing, Cumulative Layout Shift |
| 4 | Style Selection | HIGH | `style`, `product` | Match product type, Consistency, SVG icons (no emoji) | Mixing flat & skeuomorphic randomly, Emoji as icons |
| 5 | Layout & Responsive | HIGH | `ux` | Mobile-first breakpoints, Viewport meta, No horizontal scroll | Horizontal scroll, Fixed px container widths, Disable zoom |
| 6 | Typography & Color | MEDIUM | `typography`, `color` | Base 16px, Line-height 1.5, Semantic color tokens | Text < 12px body, Gray-on-gray, Raw hex in components |
| 7 | Animation | MEDIUM | `ux`, `gsap` | Duration 150–300ms, Motion conveys meaning, Spatial continuity | Decorative-only animation, Animating width/height, No reduced-motion |
| 8 | Forms & Feedback | MEDIUM | `ux` | Visible labels, Error near field, Helper text, Progressive disclosure | Placeholder-only label, Errors only at top, Overwhelm upfront |
| 9 | Navigation Patterns | HIGH | `ux` | Predictable back, Bottom nav ≤5, Deep linking | Overloaded nav, Broken back behavior, No deep links |
| 10 | Charts & Data | LOW | `chart` | Legends, Tooltips, Accessible colors | Relying on color alone to convey meaning |

## Delivery

Hand off design decisions and constraints to implementation. Verify real content at small and large viewport sizes, keyboard traversal, focus, disabled controls, loading, empty and error states, contrast in each supported theme, and reduced motion where relevant. Use browser acceptance checks for changed flows. Report observed failures and any checks that could not run.
