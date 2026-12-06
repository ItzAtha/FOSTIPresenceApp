# 🤝 Contributing Guide — FOSTIPresenceApp

[![Bahasa Indonesia](https://img.shields.io/badge/Bahasa-Indonesia-red?style=flat-square)](CONTRIBUTING.md)
[![English](https://img.shields.io/badge/Language-English-blue?style=flat-square)](CONTRIBUTING_EN.md)

Thank you for your interest in contributing to **FOSTIPresenceApp**! This guide ensures all contributors follow consistent architectural patterns, naming conventions, and workflows.

---

## 📑 Table of Contents
* [Contribution Workflow (Git Flow)](#-contribution-workflow-git-flow)
* [File Placement Guide (Architecture)](#-file-placement-guide-architecture)
* [Coding & Asset Standards](#-coding--asset-standards)
* [Commit Message Format](#-commit-message-format)
* [Pull Request Checklist](#-pull-request-checklist)

---

## 🔀 Contribution Workflow (Git Flow)

1. **Fork** this repository (for external contributors) or create a new branch directly from `main`/`develop`.
2. **Use clear branch naming:**
   * New feature: `feat/feature-name` (e.g., `feat/export-pdf-recap`)
   * Bug fix: `fix/bug-name` (e.g., `fix/ble-reconnect-timeout`)
   * Documentation: `docs/doc-name` (e.g., `docs/update-contributing`)
   * Refactoring: `refactor/module-name` (e.g., `refactor/database-manager`)
3. **Sync your Flutter SDK version** by running `fvm use` before making changes.
4. **Open a Pull Request (PR)** with a clear summary of your changes, screenshots for UI updates, and references to any related issues.

---

## 📂 File Placement Guide (Architecture)

Use the table below as a reference when adding new files or modules to keep the codebase clean and modular:

| Contribution Type                                   | Target Directory                                     | Naming Convention & Notes                                                                                            |
|:----------------------------------------------------|:-----------------------------------------------------|:---------------------------------------------------------------------------------------------------------------------|
| **Global services** (BLE, API, storage, background) | `lib/shared/service/`                                | End with `*_service.dart` (e.g., `ble_service.dart`, `preferences_service.dart`)                                     |
| **Database / core orchestrator managers**           | `lib/manager/`                                       | End with `*_manager.dart` (e.g., `database_manager.dart`)                                                            |
| **Global data models** (shared across features)     | `lib/shared/models/`                                 | End with `*_model.dart` (e.g., `member_model.dart`, `event_model.dart`)                                              |
| **Feature-specific models** (local filters/DTOs)    | `lib/features/<feature>/models/`                     | Example: `lib/features/dashboard/models/member_filter.dart`                                                          |
| **State management / Notifiers**                    | `lib/shared/provider/`                               | End with `*_notifier.dart` (e.g., `events_notifier.dart`, `members_notifier.dart`)                                   |
| **New pages (Screens/Views)**                       | `lib/features/<feature>/views/`                      | End with `*_page.dart`; for dashboard pages, export them in `lib/features/dashboard_pages_views.dart`                |
| **Reusable feature UI components**                  | `lib/features/<feature>/widgets/`                    | End with `*_widget.dart` (e.g., `event_card_widget.dart`, `member_card_widget.dart`)                                 |
| **Feature-specific enums**                          | `lib/features/<feature>/enum/`                       | Example: `dialog_acceptance.dart`                                                                                    |
| **New routes & navigation**                         | `lib/core/constants/app_routes.dart` & `lib/routes/` | Add the route path constant in `app_routes.dart`, then register it under `lib/routes/branches/` or `app_router.dart` |
| **Utilities, helpers, or factories**                | `lib/core/utils/`                                    | Example: `debouncer.dart`, `events_recap_factory.dart`, `members_data_factory.dart`                                  |
| **Colors, sizes, and themes**                       | `lib/core/constants/` & `lib/core/theme/`            | Ensure color updates support both themes (`light_mode.dart` and `dark_mode.dart`)                                    |
| **New UI strings (Localization)**                   | `assets/translations/`                               | **Must** add matching keys to both `id.json` **and** `en.json`                                                       |
| **New FAQ content**                                 | `assets/faq/` & `lib/features/dashboard/views/faq/`  | Create paired Markdown files (`*_ID.md` and `*_EN.md`) along with their viewer page                                  |
| **Unit & Widget tests**                             | `test/core/utils/`, `test/models/`, `test/widgets/`  | Mirror the `lib/` structure and end filenames with `*_test.dart`                                                     |

---

## 📏 Coding & Asset Standards

* **Linter & Formatting:** Follow all rules defined in `analysis_options.yaml`. Always run `fvm dart format .` before committing.
* **No Hardcoded UI Strings:** All user-facing text must use the localization system in `assets/translations/`.
* **Theme Support:** Avoid hardcoding static colors (such as `Colors.white` or `Colors.black`) directly in widgets; use `Theme.of(context)` or `lib/core/constants/app_colors.dart` to maintain Light and Dark mode compatibility.
* **Testing:** Any new model, utility, or complex widget should be accompanied by unit or widget tests in the `test/` directory.

---

## 💬 Commit Message Format

This repository follows **[Conventional Commits](https://www.conventionalcommits.org/)** to keep the Git history clean and simplify `CHANGELOG.md` updates:

```text
<type>(<optional scope>): <short description>
```

**Common types:**
* `feat`: A new feature (e.g., `feat(ble): add esp32 auto-reconnect`)
* `fix`: A bug fix (e.g., `fix(excel): handle empty column parsing`)
* `docs`: Documentation-only changes (e.g., `docs: add contributing guide`)
* `refactor`: Code restructuring without changing external behavior
* `test`: Adding or updating tests
* `chore`: Build, dependency, or config maintenance (e.g., `chore: bump flutter version in .fvmrc`)

---

## ✅ Pull Request Checklist

Before submitting your PR, please verify the following:

- [ ] New files follow the [File Placement Guide](#-file-placement-guide-architecture).
- [ ] Code is properly formatted (`fvm dart format .`).
- [ ] Static analysis passes with no warnings or errors (`fvm flutter analyze`).
- [ ] All unit and widget tests pass (`fvm flutter test`).
- [ ] Any new UI strings or FAQ documents are updated in both Indonesian (`id`) and English (`en`).
- [ ] UI changes have been verified in both **Light Mode** and **Dark Mode**.