1. Project Overview

Project Name: Product Barcode Manager
Platform: Flutter Web ONLY
Project Type: Inventory & Barcode Printing System
Target Users: Store / warehouse operators

This application allows users to:

Add products
Update products
Select multiple products
Print barcode labels (single & bulk)

🏗 2. Technology Stack
Frontend
Framework: Flutter (Stable Channel)
Platform: Web only
Language: Dart

State Management

Provider (ChangeNotifier pattern)
No Riverpod
No Bloc
No GetX
AI MUST continue using Provider only.

🗄 3. Database Configuration

Database: Firebase Firestore
Authentication:  No
Storage: firestore

Rules:

Use cloud_firestore package
Do not change Firebase configuration
Do not modify firebase_options.dart
All DB calls must remain inside service layer


📂 4. Project Architecture

Structure:

lib/
├── models/
├── providers/
├── services/
├── screens/
├── widgets/

Architecture Pattern:

UI → Provider → Service → Database
Business logic must stay inside Provider
UI must remain clean (no heavy logic)

AI MUST NOT:

Move logic to UI
Break folder structure
Change architecture pattern

Printing Rules

Barcode format must not change
Printing logic must stay separate from UI
Bulk printing should reuse single print method internally


Coding Standards

AI MUST:
Not rewrite entire project
Modify only requested files
Keep null safety
Avoid unnecessary dependencies
Keep Flutter Web compatibility
Return only modified files unless asked