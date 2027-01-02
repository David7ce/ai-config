---
name: modern-vanilla-web
description: Standard architecture and engineering specification for zero-dependency, modern Vanilla Web projects (HTML5, Modern CSS, ES2024+ with JSDoc). Use when refactoring single-file HTML artifacts into scalable multi-file architectures or building high-quality, maintainable web applications without frameworks or build tools.
---

# Modern Vanilla Web Architecture & Standards

## 1. Directory Architecture

Decompose single-file HTML artifacts into self-contained, domain-driven projects. Each project maintains its own design tokens while adhering to a uniform directory structure:

```text
project-root/
├── index.html              # Semantic entry point, <importmap>, and <template> definitions
├── jsconfig.json           # Mirrors the import map aliases so @ts-check resolves them
├── assets/                 # Static media (optimized SVG, WebP/AVIF, fonts)
├── styles/
│   ├── main.css            # Entry stylesheet defining @layer order and @import rules
│   ├── reset.css           # Modern box-sizing, margin reset, and media defaults
│   ├── tokens.css          # Design system variables (colors, fluid scales, spacing)
│   ├── layout.css          # Structural primitives (grid, flex wrappers, containers)
│   └── components/         # Scoped component styles (e.g., card.css, modal.css)
└── scripts/
    ├── main.js             # Application bootstrap and event orchestration
    ├── core/
    │   ├── state.js        # Reactive state store (Proxy / EventTarget)
    │   └── storage.js      # Safe localStorage/sessionStorage wrapper with schema validation
    ├── services/           # Data layer (mock adapters now; fetch/API clients later)
    ├── ui/                 # DOM rendering, <template> cloning, and UI controllers
    └── utils/              # Pure helper functions (formatting, DOM selectors, debounce)
```

Create only what the page needs: no empty folders and no placeholder modules (for example, no `services/` on a page without data).

**Local server required:** ES modules and import maps do not load from `file://`. Serve the folder over HTTP and say so in the README. Keep readable content in the HTML so it still shows without JavaScript.

---

## 2. HTML5 & Accessibility Standards

*   **Import Maps:** Define path aliases directly in `index.html` using `<script type="importmap">` so ES Modules use clean imports without bundlers:
    ```html
    <script type="importmap">
      {
        "imports": {
          "@core/": "./scripts/core/",
          "@services/": "./scripts/services/",
          "@ui/": "./scripts/ui/",
          "@utils/": "./scripts/utils/"
        }
      }
    </script>
    <script type="module" src="./scripts/main.js"></script>
    ```
*   **Native Primitives:** Prefer `<dialog>` for modals, `popover` attribute for tooltips/dropdowns, and `<details>`/`<summary>` for accordions over custom JS implementations.
*   **Templates:** Define repeatable HTML structures inside `<template id="tpl-item">` tags in `index.html` rather than constructing large HTML strings in JavaScript.
*   **Semantics & A11y:** Enforce landmark tags (`<main>`, `<header>`, `<nav>`, `<section>`), explicit `<label>` associations, keyboard navigation (`focus-visible`), and ARIA live regions (`aria-live="polite"`) for dynamic updates.

---

## 3. Modern CSS Specification

*   **Cascade Layers (`@layer`):** Declare layer priority at the top of `styles/main.css` to eliminate specificity wars and forbid `!important`:
    ```css
    @layer reset, tokens, base, layout, components, utilities;
    ```
*   **Design Tokens (`tokens.css`):**
    *   Use semantic custom properties (`--color-surface`, `--color-text-primary`, `--color-accent`).
    *   Implement fluid typography and spacing using `clamp()` (e.g., `--text-base: clamp(1rem, 0.95rem + 0.25vw, 1.125rem);`, `--space-m: clamp(1rem, 2vw, 1.5rem);`).
    *   Use logical properties (`margin-inline`, `padding-block`, `inset-inline-start`) for internationalization readiness.
*   **Modern Selectors & Layout:**
    *   Use native **CSS Nesting** (max 3 levels deep).
    *   Use `:has()`, `:is()`, and `:where()` for state-driven styling without extra JS classes.
    *   Use **Container Queries** (`container-type: inline-size` + `@container`) for component-level responsiveness.
    *   Use **CSS Grid** with `subgrid` for cross-component alignment.
*   **Motion & UX:** Use `@starting-style` and `transition-behavior: allow-discrete` for smooth entry/exit animations on `<dialog>` and `[popover]`. Respect `@media (prefers-reduced-motion: reduce)`.

---

## 4. JavaScript (ES2024+) & JSDoc Typing

*   **Strict Type Checking Without Build Steps:** Add `// @ts-check` at the top of every `.js` file and document types, parameters, and custom data shapes via **JSDoc** (`@typedef`, `@param`, `@returns`, `@type`).
*   **Alias resolution:** TypeScript does not read import maps. Declare the same aliases in `jsconfig.json` (`compilerOptions.paths`, `checkJs`, `strict`) and check with `npx -p typescript tsc -p jsconfig.json`.
*   **Separation of Concerns (API-Ready):**
    *   `services/` must expose async functions returning normalized data structures (e.g., `async function getItems()`). Initially backed by `core/storage.js` or static defaults, allowing seamless replacement with `fetch()` calls later without touching UI code.
*   **DOM Manipulation & Security:**
    *   Never use `innerHTML` with untrusted or dynamic user data; use `textContent`, `dataset`, or `<template>` cloning (`template.content.cloneNode(true)`).
    *   Use **Event Delegation** on parent containers (`container.addEventListener('click', ...)`) with `event.target.closest('[data-action]')` instead of attaching listeners to individual items.
*   **Reactive State:** Centralize application state in `core/state.js` using a lightweight `EventTarget` or `Proxy` publisher so UI modules subscribe to state changes declaratively.
*   **Code Quality:** Prefer small, pure functions, `const` over `let`, optional chaining (`?.`), nullish coalescing (`??`), and `AbortController` for cleaning up event listeners or async requests.

---

## 5. Refactoring Workflow (Single-File Artifact -> Modular Project)

1.  **Audit & Extract Tokens:** Identify hardcoded colors, font sizes, and spacing in the artifact; map them to semantic variables in `styles/tokens.css`.
2.  **Structure Styles:** Split CSS into `@layer` files (`reset`, `layout`, `components`) and upgrade legacy media queries to `@container` or fluid `clamp()` values where beneficial.
3.  **Extract Markup & Templates:** Clean up `index.html`, convert repeated JS template literals into `<template>` elements, and replace custom modals/dropdowns with `<dialog>` or `popover`.
4.  **Modularize Logic:** Separate data/persistence (`services/`, `core/storage.js`) from DOM updates (`ui/`) and state (`core/state.js`). Add `// @ts-check` and JSDoc annotations across all modules.
5.  **UX & Resilience Pass:** Verify keyboard navigation, focus states, empty/error states, and `prefers-reduced-motion` support.
