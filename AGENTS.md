# Repository Guidelines

## Project Structure & Module Organization
- Source (ArkTS/eTS): `entry/src/main/ets/`
  - Pages: `pages/` (UI screens)
  - Components: `components/`
  - Services: `services/` (API, storage, AI)
  - Store: `store/` (state, auth)
  - Models/Utils: `models/`, `utils/`
- Resources: `entry/src/main/resources/` (strings, media, colors).
- Tests (ArkTS): `entry/src/ohosTest/ets/test/` and `entry/src/test/`.
- Node E2E/diagnostics: repo root (`run-e2e-tests.js`, `e2e-test-framework.js`, `api_*test.js`).
- Build/config: `build-profile.json5`, `hvigorfile.ts`, `entry/build/` outputs (HAPs).

## Build, Test, and Development Commands
- Prerequisites: DevEco Studio 5.x + HarmonyOS SDK, Node.js 18+.
- Build (debug): `npx hvigorw clean && npx hvigorw assembleHap --mode debug`
  - Output: `entry/build/default/outputs/default/entry-default-unsigned.hap`.
- Install to device: `hdc install -r entry/build/default/outputs/default/entry-default-unsigned.hap` (use signed HAP in release).
- ArkTS tests (Hypium): run from DevEco Studio for target `entry_test` (files under `entry/src/ohosTest/ets/test`).
- Node E2E tests (ES modules): add a `package.json` with `{ "type": "module" }`, then `node run-e2e-tests.js` (or run individual scripts like `node api_deep_test.js`). Reports land in `test-results/`.
- Linting: follow `code-linter.json5` (enable the DevEco code linter).

## Coding Style & Naming Conventions
- Language: ArkTS/eTS. Indentation: 2 spaces. Max line ~120 chars.
- Naming: PascalCase for components/builders (`Index.ets`, `StatsCard.ets`), camelCase for methods/fields, UPPER_SNAKE_CASE for constants (`StyleConstants.ets`).
- File layout: keep pages/components/services/store/models in their respective folders. Avoid editing anything under `entry/build/`.

## Testing Guidelines
- Unit/integration (Hypium): name files `*.test.ets`; keep tests deterministic and device‑agnostic.
- E2E (Node): use provided framework; mock API/auth/storage via helpers; commit reports (JSON) only if useful.
- Aim for coverage of data flow: API → Store → Page UI (e.g., `ItemStore`, `Index` page stats).

## Commit & Pull Request Guidelines
- Use Conventional Commits: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`. Keep subject ≤72 chars; body explains why/impact. Chinese or English is fine—be consistent.
- PRs: focused change, clear description, linked issues, before/after screenshots or logs (e.g., test output), and steps to validate. Do not commit build artifacts under `entry/build/`.

## Security & Configuration Tips
- Runtime endpoints: `entry/src/main/ets/services/APIConfig.ets` (switch `IS_PRODUCTION`, edit `ENDPOINTS`).
- Never commit secrets. Auth tokens persist via `StorageService` keys: `auth_token`, `refresh_token`, `user_info`.
