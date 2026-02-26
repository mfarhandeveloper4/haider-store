CHANGE REQUEST ID: CR-003
🎯 Task Title

Update Product Flow Only (No Add / No New Features)

📌 Objective

Implement product update capability only.

Scope for this CR:

Add an Edit button in product list/cards

Allow updating selected product fields

Persist updated product to Firebase

Reflect updated product immediately in UI list

Do not change any other existing behavior

🚫 Strict Restrictions

AI MUST NOT:

Add new features beyond product update

Change add-product behavior

Change print behavior

Change navigation flow

Change Provider architecture

Change service/database structure

Modify firebase_options.dart

Modify pubspec.yaml

Add or remove packages

This CR is update-only.

📂 Files Allowed To Modify

lib/*

❌ Files NOT Allowed To Modify

pubspec.yaml

firebase_options.dart

Any environment/configuration files

🧠 Functional Requirements

1️⃣ Edit Trigger

Every product item in list/cards must have an Edit action button.

Button style must follow current app theme.

Use consistent web UI style and spacing.

2️⃣ Edit Behavior

On Edit click:

Open update input flow (dialog/sheet/page using current UX pattern)

Pre-fill existing product values

Allow user to modify required editable fields

Validate fields before submit

3️⃣ Update Persistence

On submit:

Call Provider update method

Provider calls Service update method

Service updates Firestore product document

Do not perform Firestore calls directly in UI

4️⃣ UI Sync

After successful update:

Update in-memory/provider list

Update visible products list immediately (without manual refresh)

Keep current filtering/search behavior intact

Show success/failure feedback using existing snackbar style

🎨 UI Requirements

Follow current CR-002 visual style.

Edit button must include web hover effect using MouseRegion.

Maintain responsive web layout.

Avoid mobile-only patterns.

🧪 Validation Checklist

After implementation:

App runs without errors

Product edit button appears in product list

Existing product can be updated

Firebase data updates correctly

List reflects updated values immediately

No change to add-product flow

No change to print flow

No change to routing/navigation

📦 Expected Output Format (when CR-003 is implemented)

Return full modified files only

No explanation

No summary

No markdown formatting

Only Dart files content
