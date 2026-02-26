CHANGE REQUEST ID: CR-004
🎯 Task Title

Delete Product Flow Only (No Add / No Update / No New Features)

📌 Objective

Implement product delete capability only.

Scope for this CR:

Add a Delete button in each product card.

Delete selected product from Firebase.

Remove deleted product from in-memory/provider list and visible UI list immediately.

Show confirmation popup before delete.

Move/organize dialogs under a unified `AppDialogs` class in `dialogs.dart` and call these dialogs from pages.

This is contract/instruction only for implementation.

🚫 Strict Restrictions

AI MUST NOT:

Change add-product behavior.

Change update-product behavior.

Change print behavior.

Change navigation flow.

Change Provider architecture.

Change service/database structure except required delete wiring.

Modify firebase_options.dart.

Modify pubspec.yaml.

Add/remove packages.

This CR is delete-only.

📂 Files Allowed To Modify

lib/*

❌ Files NOT Allowed To Modify

pubspec.yaml

firebase_options.dart

Any environment/configuration files

🧠 Functional Requirements

1️⃣ Delete Trigger

Every product card must have a Delete action button.

Delete button style must follow current theme.

In product cards, remove action icons from buttons and use text-only action labels.

2️⃣ Delete Confirmation Popup

On Delete click, show a confirmation popup.

Popup message should clearly confirm permanent delete.

Popup actions: Cancel / Confirm Delete.

Delete must execute only after user confirms.

3️⃣ Delete Persistence

On confirm:

UI calls Provider delete method.

Provider calls Service delete method.

Service deletes product document in Firestore.

No Firestore calls directly in UI.

4️⃣ UI Sync

After successful delete:

Product must be removed from provider memory list.

Product must disappear from current visible list immediately.

Search/filter view must remain consistent.

Show success/failure snackbar feedback.

🧩 Dialog Architecture Requirement

`dialogs.dart` must be organized with a class named `AppDialogs`.

All dialogs (copy count, delete confirm, and future dialogs) should be exposed via static methods in `AppDialogs`.

Required pages must call dialogs through `AppDialogs` methods only.

No inline duplicate dialog definitions in page files.

🎨 UI Requirements

Follow current CR-002 theme and spacing.

Use web-friendly layout and interactions.

Where hover is used, implement via `MouseRegion`.

Avoid mobile-only UI patterns.

🧪 Validation Checklist

After implementation:

App runs without errors.

Delete button appears on each product card.

Delete confirmation popup appears and works.

Cancel keeps product unchanged.

Confirm deletes from Firebase.

Deleted product is removed from visible list immediately.

No behavior changes to Add / Update / Print flows.

📦 Expected Output Format (when CR-004 is implemented)

Return full modified files only.

No explanation.

No summary.

No markdown formatting.

Only Dart files content.
