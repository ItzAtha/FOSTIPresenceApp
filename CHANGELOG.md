# Attendance Management Changelog

## [1.0.0] - 2025-09-29

Initial release of Attendance Management.

### Features

- **Dashboard** — View an overview of the application's status.
- **Member Registration** — Register and manage attendance members.
- **Event Registration** — Create and manage attendance events.
- **Wi-Fi Configuration** — Configure the ESP32 Wi-Fi connection.
- **Bluetooth Configuration** — Configure and communicate with the attendance device via Bluetooth.
- **Attendance Management** — Manage member attendance records with different presence modes.
- **API Integration** — Integrate with external APIs for data exchange.
- **Settings** — Configure application settings.

### Notes

This is the initial release of Attendance Management.

Since a release changelog was not created when the APK was initially released, the source code and
repository files associated with this release may represent a later state of the project rather than
the exact state of the original `v1.0.0`
release.

## [1.1.0] - 2026-09-30

### Added

- Add total members count to the dashboard.
- Add animations to the Members and Events pages.
- Add member filtering when managing member data.
- Add a Quick Actions button to the Bottom Navigation.
- Add an auto-reconnect setting to automatically reconnect to the last connected Bluetooth device
  after an unexpected disconnection.

### Changed

#### UI/UX

- Move the theme mode toggle from the App Bar to the Settings page.
- Redesign the active event overview on the dashboard.
- Redesign the registration view with a simpler form.
- Redesign the attendance view with a simpler carousel-based presence selection.
- Redesign the Bottom Navigation with a glassmorphism style.
- Reorganize the Bottom Navigation items.
- Reorganize the Settings options into categories.
- Reposition action buttons on Member and Event cards.

#### Bluetooth

- Sort the Bluetooth device list by name.
- Improve Bluetooth device scanning.
- Improve Bluetooth connection status feedback.
- Improve Bluetooth received-data serialization and deserialization.

#### Data & Synchronization

- Improve pagination for member and event data.
- Improve member registration and attendance synchronization.
- Improve loading feedback during member registration and attendance operations.

#### Development & Toolchain

- Upgrade Java from 11 to 17.
- Upgrade Gradle from 8.12 to 9.5.0.
- Upgrade Flutter from 3.44.4 to 3.47.2.
- Upgrade dependencies to their latest compatible versions.

### Removed

- Remove the App Bar from the Members, Events, Bluetooth, and Settings page.
- Remove the ESP32 Wi-Fi and Bluetooth connection status from the dashboard.
- Remove ESP32 Wi-Fi configuration in favor of using the ESP32's cellular internet connection.

### Fixed

- Fix member data not being sorted properly by name.
- Fix an issue where Bluetooth received data could overlap.

## [1.2.0] - 2026-10-04

### Added

- Add notification to user when Bluetooth device that connect to ESP32 has been disconnected or
  reconnected.
- Add notification to user when ESP32 SIM card quota is about to be expired.
- Add no filtered members/events found card message.
- Add Bluetooth reconnecting max retries setting to Setting Page.
- Add member NIM validation to check whether the NIM is already registered in the database on
  Register page.
- Add notification when event members log is empty when user want to save event recap excel in Event
  page.
- Implement Frequently Asked Question Page to Settings Page.
- Re-added upload members Excel data with new feature and design.

### Changed

- Sort attendance recap file by role, information, and member name per its role and information.
- Change About Dialog to use custom App About Dialog for improved about dialog structure and
  styling.
- Change Indonesia and English language translation structures and messages.
- Improve design styling on all form field in Dialog.
- Improve localization for UI and Widgets for better user experience.
- Migration from string-based location route to use classes route for improved navigation structure.

### Fixed

#### Bluetooth

- Fix where if the user manually disconnects once, any subsequent connection will refuse to
  auto-reconnect if the device drops unexpectedly.
- Fix when user connect 2 bluetooth at the same time will cause error if one of the bluetooth not
  already bound and false detection on Bluetooth auto reconnect system.
- Fix when user change auto reconnect bluetooth setting after first time installed app, it's setting
  won't work and need restart an app.

#### UI/UX

- Fix event date and location in event card isn't correctly position in center.
- Fix Navbar Icons throws widget overflow warning when out of parent widget.
- Fix search bar not automatically unfocus when user no longer use search bar.

#### Forms & Filtering

- Fix fields on event form not clear properly when user close the dialog in Event page.
- Fix members filter not working properly when user pick 2 filter in the same time.

#### Attendance & Presence

- Fix when member failed to do attendance, screen will stick on loading attendance process.
- Fix error when showing member profile after doing an attendance caused by NIM field label
  translation path miss configuration in presence mode page.

## [1.3.0] - 2026-12-06

### Added

- Add notification when bluetooth failed to disconnect.
- Add attendance mode field when showing member data in attendance page.
- Add Attendance Mode and Manual Attendance Type Dropdown options to Manual Attendance Page.
- Add re-scan member card on Member Page (only for BPHI role).

### Changed

- Change message on card in each attendance page to use based on current attendance mode.

#### Development & Toolchain

- Migrate from Flutter Material to Material UI.
- Upgrade Kotlin from 2.3.20 to 2.4.21.
- Upgrade Flutter from 3.47.2 to 3.50.1.
- Upgrade dependencies to their latest compatible versions.

### Fixed

- Fix mismatch label text on member ID card field in attendance page when showing member data.
- Fix Divisions Dropdown on Member Page throws widget overflow warning when out of parent widget.

## [1.3.1] - 2026-12-12

### Fixed

#### UI/UX

- Fix mismatched search bar hint text on the Event page.
- Fix a color glitch when closing the Excel card options menu on the Excel page.
- Fix a glitch in attendance mode card selection when opening the Attendance Mode menu page.
- Fix text overflow in Navbar widgets and home page stats by automatically resizing the text.
- Fix mismatched icon button colors in the toolbar when selecting text in text or form fields.
- Fix mismatched open menu option states across card widgets, causing unopened cards to expand
  unexpectedly when item order changes on the Member, Event, and Excel pages.

#### Bluetooth & ESP32

- Fix Bluetooth disconnection notifications not appearing while the user is inside the app.
- Fix SIM card expiration notifications not appearing while the user is inside the app.

#### Forms & Events

- Fix duplicate event creation when rapidly tapping the "Create" button.