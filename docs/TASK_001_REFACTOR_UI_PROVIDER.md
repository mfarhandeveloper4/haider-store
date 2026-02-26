CHANGE REQUEST ID: CR-001
🎯 Task Title

Refactor Code to Properly Separate UI and Business Logic Using Provider

📌 Objective

Review the entire project and refactor it to properly follow the defined architecture:

UI → Provider → Service → Database

The goal is to:

Move business logic out of UI files

Ensure Provider handles all state & business logic

Keep Services responsible only for Firestore communication

Maintain 100% existing functionality

Improve clean architecture

Prepare project for future feature expansion

🚫 Strict Restrictions

AI MUST NOT:

Change any functionality

Change database structure

Modify Firebase configuration

Modify firebase_options.dart

Add or remove any packages

Update pubspec.yaml

Change barcode format

Change UI design/layout

Change routing/navigation logic

Convert to another state management solution

Introduce new architecture patterns

This is a pure internal refactor only.

📂 Files Allowed To Modify

lib/*


❌ Files NOT Allowed To Modify

main.dart (unless absolutely required for Provider injection fix only)

pubspec.yaml

firebase_options.dart

Any configuration files

🧠 Required Architecture Rules
1️⃣ UI Layer (screens / widgets)

UI must:

Only contain layout code

Only call provider methods

Not contain:

Firestore queries

Business calculations

Direct database calls

Complex logic

Allowed in UI:

context.read()

context.watch()

Consumer widgets

2️⃣ Provider Layer

Provider must:

Extend ChangeNotifier

Contain:

State variables

Business logic

Validation logic

Selection logic

Printing triggers

Call notifyListeners() properly

Communicate with Service layer

Provider must NOT:

Directly contain Firestore instance initialization if already in Service

Contain UI code

3️⃣ Service Layer

Service must:

Contain all Firestore operations

Handle:

add product

update product

delete product

fetch products

Return models

Not contain UI logic

Not contain Provider logic

🔍 Refactoring Scope

AI must:

Review all screens and widgets

Identify business logic inside UI

Move logic into appropriate Provider

If Firestore is used inside UI → move to Service

Ensure UI only calls Provider methods

Keep same behavior & user flow

🧪 Validation Checklist (Must Pass)

After refactor:

App runs without errors

Adding product works

Updating product works

Selecting products works

Printing single works

Printing bulk works

No UI behavior changes

No visual design changes

📦 Expected Output Format

For each modified file:

Return full updated file

Do not return explanation

Do not summarize changes

Only output modified files

🧩 Refactor Strategy

AI should proceed in this order:

Identify logic inside screens

Move logic into existing Provider

If Provider missing logic → extend it

Move Firestore code to Service

Keep method signatures clean

Ensure notifyListeners() is used correctly

⚠️ Important Principle

This is an INTERNAL CLEANUP task.

It is NOT a feature update task.

No new features.
No UI redesign.
No behavior change.
No dependency updates.

Only architecture correction.