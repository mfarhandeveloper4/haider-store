CHANGE REQUEST ID: CR-005
🎯 Task Title

Bulk Print with Multi-Selection and Per-Product Copy Count

📌 Objective

Current behavior prints one product at a time.

New required behavior (for future implementation under this CR):

Allow selecting multiple products.

For each selected product, user can add copy count.

Build a selected print list showing products with their copy counts.

Print all selected products in one print action (single run), not one-by-one manually.

This task file is contract/instruction only. No implementation now.

🚫 Strict Restrictions

AI MUST NOT:

Change add-product flow.

Change update-product flow.

Change delete-product flow.

Change Firebase configuration.

Modify firebase_options.dart.

Modify pubspec.yaml.

Add/remove packages.

Change routing/navigation flow.

Change barcode format.

Change unrelated UI behavior.

Only add bulk print selection flow for products.

📂 Files Allowed To Modify (when implementing CR-005)

lib/*

❌ Files NOT Allowed To Modify

pubspec.yaml

firebase_options.dart

Any configuration/environment files

🧠 Functional Requirements

1️⃣ Multi-Select Products

User can select multiple products from product list.

Selection must be visible in UI.

2️⃣ Add Copy Count Per Selected Product

When product is added to print selection, ask for copy count.

Copy count must be stored against that specific product.

Validation: minimum 1 copy.

3️⃣ Selected Print List

Display selected products with:

Product name

Barcode

Assigned copy count

Allow removing from selected print list before print.

4️⃣ One-Time Bulk Print

On bulk print action:

Print all selected products in one print process.

Each product must print according to its assigned copy count.

Do not require user to trigger print individually per product.

5️⃣ Architecture Rule

Follow existing architecture:

UI → Provider → Service/Utility

No business logic in UI.

No Firestore calls in UI.

Use existing Provider pattern only.

🎨 UI Requirements

Follow current theme and web style.

Use MouseRegion for hover states where applicable.

Maintain responsive web behavior.

Avoid mobile-only patterns.

🧪 Validation Checklist (for later implementation)

After implementation:

App runs without errors.

Multi-select works.

Copy count is captured per selected product.

Selected print list shows correct products and counts.

Bulk print prints all selected products in one action.

No changes to add/update/delete behavior.

No unrelated feature regressions.

📦 Expected Output Format (when CR-005 is implemented)

Return full modified files only.

No explanation.

No summary.

No markdown formatting.

Only Dart files content.
