# Project Changes

This file tracks technical cleanup, upgrades, and follow-up work for the project.

## 2026-03-28

### Completed

- Scoped Android emulator-targeted debug builds to the `x86_64` ABI when Flutter passes `target-platform=android-x64`, which avoids rebuilding unused native ABIs from transitive plugins like Sentry's `jni` dependency during local emulator runs.

## 2026-03-10

### Completed

- Fixed disposable income so savings are deducted consistently in the model, summary dialog, and PDF export flow.
- Made `FinanceModel` the single source of truth for totals and loading state.
- Removed duplicate startup loading by loading financial data once from provider setup.
- Hardened `FinanceModel.loadAllData()` so it can recover from typed objects and raw JSON-like maps.
- Replaced deprecated share APIs with `SharePlus.instance.share(...)`.
- Improved biometric capability detection so device credentials are accepted, not just enrolled biometrics.
- Enabled background-persistent local authentication retries.
- Replaced debug `print` calls in auth with `debugPrint`.
- Fixed reminder scheduling so reminder offsets are applied once and recurring reminders roll forward to the next valid cycle.
- Added reminder updates for edited recurring income items.
- Switched the app to the shared theme definitions in `AppThemes`.
- Updated Android biometric permission to `USE_BIOMETRIC`.
- Updated Android launch themes to `Theme.AppCompat.DayNight.NoActionBar` for `local_auth` compatibility.
- Cleaned the duplicate iOS plist key.
- Ignored `.sentry-native/` runtime artifacts in git.
- Added local development and quality-check instructions to the README.
- Moved recurring income reminder settings behind `LocalStorageService` so settings and scheduling use the same storage boundary.
- Removed direct reminder preference reads from `NotificationService` by passing the configured lead time from the app layer.
- Bundled Noto Sans PDF fonts in `assets/fonts/` and switched report generation to offline asset loading.
- Added a GitHub Actions workflow for `flutter analyze`, `flutter test`, and an integration smoke test.
- Added an integration smoke test covering first-launch navigation, reminder-setting persistence, and adding an income item.
- Normalized invalid desktop locales like `C` to a safe fallback so currency formatting works on Linux test and runtime environments.
- Removed unused Firebase, `get_it`, `logging`, `printing`, and test-only `http` dependencies from the project.
- Deleted orphaned files that were not part of the runtime app flow: `auth_wrapper.dart`, `category_selection_dialog.dart`, and the unused logger helpers.
- Centralized app metadata like name, version, legal text, and store listing configuration in `lib/core/config/app_metadata.dart`.
- Rewired the About dialog, app title, and store-listing service to use shared metadata instead of inline constants and placeholders.
- Added persisted preferred currency storage to `LocalStorageService` and threaded explicit currency overrides through formatting, summary cards, dialogs, panels, and PDF export.
- Replaced the placeholder currency setting with a real picker that stores user preference and falls back cleanly to the system locale currency.
- Expanded localization coverage across high-traffic flows, including settings, authentication, deleted-item history, reminder messaging, savings goal copy, and report sharing feedback.
- Updated dialog and panel formatting so savings calculations and entry forms respect the selected currency and locale-aware number patterns.
- Extended widget, service, and integration tests to cover persisted currency selection and localized first-launch settings behavior.
- Added a versioned app backup model that captures finance data plus key user settings like theme, currency, auth preference, and reminder lead time.
- Added `BackupService` for exporting JSON backups and restoring them from a selected file while keeping file access logic out of the settings UI.
- Added backup export and restore actions to Settings, including destructive-action confirmation before restore.
- Added `FinanceModel.replaceAllData(...)` so restore can replace persisted state without triggering review prompts.
- Re-applied recurring income reminder scheduling after backup restore and cleared stale notifications first.
- Added `file_selector` for desktop/mobile backup file selection and enabled macOS user-selected file access entitlements.
- Added backup service tests for payload round-tripping, schema validation, and restore behavior.
- Added optional encrypted backup support using a versioned envelope around backup JSON with AES-GCM and PBKDF2-derived keys.
- Kept plain JSON backups compatible while teaching restore flow to detect encrypted backups and request a passphrase only when needed.
- Added passphrase validation UX for backup export and restore in Settings, including confirmation on export and decryption failure feedback on restore.
- Added encrypted backup tests covering round-tripping, missing-passphrase detection, and invalid passphrase rejection.
- Introduced backup schema version 2 with explicit metadata and a normalized `deletedItems` data key for future migrations.
- Added automatic migration from legacy schema version 1 backups so older plain and encrypted backup files restore into the current model cleanly.
- Added migration-focused tests for legacy schema version 1 payloads and encrypted legacy backup round-tripping.
- Added a typed backup preview model and restore-preview flow so users can inspect backup metadata, counts, and key settings before replacing current data.
- Improved restore feedback to reference the specific backup timestamp and active item count instead of a generic success message.
- Added preview-focused backup service tests for plain and encrypted backup inspection.

## 2026-03-11

### Completed

- Localized all remaining PDF export strings (headers, tables, summary rows, and deleted-item labels).
- Threaded `AppLocalizations` into `PdfService` and updated tests accordingly.
- Localized recurring income notification title/body text and removed hard-coded English from `NotificationService`.
- Reapplied localized notification content when rescheduling reminders during backup restore.
- Added new localization keys for PDF/report labels and notification messaging.
- Added explicit report export empty-state and failure dialogs, plus platform-unavailable messaging.
- Replaced notification failure snackbars with dialogs and kept success confirmations.
- Added a richer empty-state for the deleted-items history with a return action.
- Expanded Settings backup widget tests to cover empty passphrase, minimum length validation, and required passphrase prompts.
- Added backup schema v3 migration scaffolding and legacy v2 migration coverage.
- Switched backup restore failure handling to explicit error dialogs.
- Applied a glassmorphism UI treatment across the main finance panels, result card, auth, settings, and history screens.
- Wrapped primary screens in a glass background layer and made scaffolds transparent to surface the new gradient/orb backdrop.
- Restyled income, expense, and savings panels to use translucent glass containers and updated amount badges.
- Updated the disposable income summary card to a glass gradient design and refreshed its widget tests.
- Refined the glass styling with layered highlights, crisper app bar glass, and softened background gradients.
- Replaced all AlertDialogs with glass dialogs for a consistent frosted look across add/edit flows and settings.
- Themed popup menus to align with the glass UI palette.
- Increased light-mode panel opacity and borders for better visibility.
- Added a subtle inner shadow layer to glass containers for extra depth.
- Split expenses into monthly and payoff sections within the expenses panel.
- Introduced a shared action icon style for clearer, more tappable icon buttons.
- Added expense categories with specialized icons and a category selector in the expense dialog.
- Standardized amount input formatting and parsing across finance dialogs.

### Code Review Phases (2026-03-11)

#### Completed

- Phase 1: Prevented recurring-income date picker crashes when editing items with past dates.
- Phase 2: Replaced notification IDs derived from `hashCode` with a stable, deterministic ID generator.
- Phase 3: Normalized payoff expense totals to monthly equivalents and clarified payoff amount labeling.
- Phase 4: Hardened local storage decoding to skip only invalid entries instead of dropping entire lists.
- Made the integration test currency assertion locale-agnostic.

#### Verification

- `flutter test`
- `flutter test integration_test`
- `flutter analyze` (59 info warnings: `withOpacity` deprecations, `use_build_context_synchronously` in settings)

### Verification Target

- `flutter analyze`
- `flutter test`
- `flutter test integration_test`

### Follow-up Candidates

- Finish localizing the remaining secondary dialogs and any residual hard-coded English labels outside the main app flows.
- Add explicit empty and failure states for report export, notifications, and history actions where user feedback is still snackbar-only.
- Add widget coverage for the settings backup dialogs once file-picker and dialog flows are abstracted enough for stable UI testing.
- Extend the backup migrator when a future schema version is introduced instead of relying on direct parsing changes.
- Decide whether Sentry define names and related startup config should also move behind a dedicated config layer.
