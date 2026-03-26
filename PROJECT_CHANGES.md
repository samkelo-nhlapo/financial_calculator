# Project Changes

This file tracks technical cleanup, upgrades, and follow-up work for the project.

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

## 2026-03-25

### Stage Tracking

- Stage 1: Fix recurring-income reminder lifecycle across add, edit, and delete flows.
- Stage 2: Correct monthly reminder rollover for month-end dates and one-off reminder repeat behavior.
- Stage 3: Align Sentry runtime configuration with the README and remove the hard-coded DSN.
- Stage 4 target: Clear analyzer-only issues (`withOpacity` deprecations and async `BuildContext` lints).

### Completed

- Centralized recurring-income reminder orchestration in `ExpenseScreen` so add, edit, and delete use one scheduling/cancellation path.
- Removed duplicate reminder side effects from `AddItemDialog` so the dialog is responsible only for collecting form input.
- Canceled recurring-income reminders when income items are deleted.
- Added widget coverage for recurring-income reminder scheduling on add, rescheduling on edit, and cancellation on delete.
- Reworked monthly income reminders in `NotificationService` to schedule a bounded series of exact future notifications instead of relying on a single repeating monthly trigger.
- Preserved original month-end anchor days when rolling monthly due dates forward so reminders no longer skip February and drift into March.
- Switched non-recurring income reminders to exact one-off scheduling so they do not repeat yearly.
- Added focused notification-service tests for month-end rollover, past-reminder skipping, exact scheduling semantics, and stable monthly series IDs.
- Added a dedicated `SentryConfig` runtime config helper so Sentry DSN and trace sampling are read from `--dart-define` values instead of source.
- Removed the hard-coded Sentry DSN from app startup and routed `main.dart` through the shared runtime config helper.
- Added focused tests for DSN presence detection and trace sample-rate parsing/clamping behavior.

### Verification

- `flutter analyze lib/features/finance/screens/expense_screen.dart lib/features/finance/widgets/dialogs/add_item_dialog.dart test/features/finance/widget/screens/expense_screen_test.dart`
- `flutter test test/features/finance/widget/screens/expense_screen_test.dart test/features/finance/widget/dialogs/add_item_dialog_test.dart`
- `flutter analyze lib/core/services/notification_service.dart test/core/services/notification_service_test.dart`
- `flutter test test/core/services/notification_service_test.dart test/core/services/backup_service_test.dart test/features/finance/widget/screens/expense_screen_test.dart`
- `flutter analyze lib/core/config/sentry_config.dart lib/main.dart test/core/config/sentry_config_test.dart`
- `flutter test test/core/config/sentry_config_test.dart`
- `flutter test`
- `flutter test integration_test -d linux`

## 2026-03-26

### Stage Tracking

- Stage 4: Clear analyzer-only issues (`withOpacity` deprecations and async `BuildContext` lints) and verify the full project is clean.
- Stage 5: Harden recurring-income reminder edge cases for failed scheduling/cancellation and editing recurring income back to non-recurring.
- Stage 6: Add concrete `NotificationService` channel coverage for monthly-series scheduling and cancellation IDs.
- Stage 7: Add month-to-month history with a calendar view so recurring income, expenses, and savings carry into later months.
- Stage 8: Persist sealed monthly history snapshots so previous months stay stable after recurring items are edited or deleted later.
- Stage 9: Add direct month jumping and month-level activity filters to the history screen for faster browsing across older months.
- Stage 10: Add an explicit month-closing flow with a persisted active finance month so users can lock a month and move forward early.

### Completed

- Verified the current worktree is analyzer-clean; `flutter analyze` reports no issues across the full project.
- Added widget coverage for recurring-income add flows when reminder scheduling returns `false`.
- Added widget coverage for recurring-income add flows when reminder scheduling throws and the app surfaces the failure dialog.
- Added widget coverage for editing recurring income back to non-recurring so the existing reminder is canceled instead of rescheduled.
- Added widget coverage for delete-income flows when reminder cancellation throws after the income has already been removed from the model.
- Added concrete `NotificationService` coverage against the local-notifications channel to verify monthly-series reminder IDs and scheduled trigger dates.
- Added direct cancellation coverage to ensure `cancelNotification(...)` removes the base reminder plus every derived monthly-series ID.
- Added typed monthly-history projection models so the app can describe per-month activity as dated entries with totals.
- Added `FinanceModel.monthlyHistoryFor(...)` and month-range helpers so recurring income, expenses, and savings project into later months while deleted items stop after their deletion date.
- Rebuilt `HistoryScreen` into a two-view history hub with a month navigator, calendar grid, monthly totals, and a detailed activity list alongside the existing deleted-items restore flow.
- Added model coverage for recurring month-to-month overlap and deleted-item cutoffs, plus widget coverage for the new history calendar and previous-month navigation.
- Added JSON serialization for monthly-history entries and snapshots so completed months can be stored as durable records.
- Added `LocalStorageService` support for saving and loading sealed monthly-history snapshots alongside the rest of the finance state.
- Updated `FinanceModel` to seal completed months, return stored snapshots for past months when available, and include snapshot months in the available history range.
- Extended backup schema version 4 to export, migrate, and restore monthly-history snapshots with the rest of the app data.
- Added focused tests for monthly-history snapshot persistence, stable past-month history after recurring-item edits, and snapshot-aware backup round-tripping.
- Added a direct month picker dialog to `HistoryScreen` so users can jump straight to older months without stepping one month at a time.
- Added month-level activity filters to the history view so totals, the calendar grid, and the activity list can focus on income, expenses, or savings for the selected month.
- Added localization for the new history controls and expanded widget coverage for direct month picking and filtered month activity rendering.
- Added a persisted active-finance-month state in `FinanceModel` and `LocalStorageService` so the app can advance month cycles independently of the device calendar.
- Added `FinanceModel.closeActiveMonth()` to snapshot the current active month, preserve it in history, and open the next month immediately without triggering review prompts.
- Extended `HistoryScreen` with an active-month status card, close-month confirmation flow, and success feedback so users can close the current month from the history experience.
- Extended backup schema version 5 to export and restore the active finance month alongside monthly history snapshots and the rest of the finance state.
- Added focused tests for active-finance-month persistence, close-month model behavior, backup round-tripping of the active month, and the close-month history UI flow.

### Verification

- `flutter analyze`
- `flutter analyze test/core/services/notification_service_test.dart`
- `flutter test test/core/services/notification_service_test.dart`
- `flutter test test/features/finance/widget/screens/expense_screen_test.dart test/core/services/notification_service_test.dart test/core/config/sentry_config_test.dart`
- `flutter analyze lib/features/finance/models/monthly_history.dart lib/features/finance/models/financial_model.dart lib/features/finance/screens/history_screen.dart test/features/finance/models/financial_model_test.dart test/features/finance/widget/screens/history_screen_test.dart`
- `flutter test test/features/finance/models/financial_model_test.dart test/features/finance/widget/screens/history_screen_test.dart`
- `flutter analyze lib/features/finance/models/monthly_history.dart lib/features/finance/models/financial_model.dart lib/core/services/local_storage_service.dart lib/core/models/app_backup.dart lib/core/services/backup_service.dart test/core/services/local_storage_service_test.dart test/features/finance/models/financial_model_test.dart test/core/services/backup_service_test.dart test/features/settings/screens/settings_screen_test.dart`
- `flutter test test/core/services/local_storage_service_test.dart test/features/finance/models/financial_model_test.dart test/core/services/backup_service_test.dart test/features/settings/screens/settings_screen_test.dart`
- `flutter analyze lib/features/finance/screens/history_screen.dart test/features/finance/widget/screens/history_screen_test.dart`
- `flutter test test/features/finance/widget/screens/history_screen_test.dart`
- `flutter analyze lib/features/finance/models/financial_model.dart lib/core/services/local_storage_service.dart lib/core/models/app_backup.dart lib/core/services/backup_service.dart lib/features/finance/screens/history_screen.dart test/features/finance/models/financial_model_test.dart test/core/services/local_storage_service_test.dart test/core/services/backup_service_test.dart test/features/finance/widget/screens/history_screen_test.dart test/test_helpers/mock_services.dart`
- `flutter test test/features/finance/models/financial_model_test.dart test/core/services/local_storage_service_test.dart test/core/services/backup_service_test.dart test/features/finance/widget/screens/history_screen_test.dart`
- `flutter test`
