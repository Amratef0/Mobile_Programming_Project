# Inventory Manager

A simple Android inventory app built with **Flutter** and a local **SQLite** relational database. It lets a store administrator manage products, categories, and suppliers, track stock levels, and see a quick summary of the inventory. No account or login is needed: the person holding the device is the administrator.

Course project for *Mobile Programming*.

---

## Features

- **Products**: add, view, edit, and delete products, each linked to a category and a supplier.
- **Categories**: full CRUD, with unique category names.
- **Suppliers**: full CRUD, with phone number validation.
- **Stock control**: increase or decrease a product's quantity directly from its details screen (it never goes below zero).
- **Search and filters**: search products by name, filter by category, and show only low-stock products.
- **Low-stock alerts**: a product is flagged in red when its quantity is at or below its minimum quantity.
- **Summary dashboard**: total products, low-stock count, total stock value, and product count per category.
- **Safe deletion**: every delete asks for confirmation, and the database blocks deleting a category or supplier that still has products.
- **Clear feedback**: input validation, success and error messages, and empty states on every list.

## Tech Stack

| Area | Choice |
|---|---|
| Framework | Flutter (Material 3) |
| Language | Dart |
| Database | SQLite via [`sqflite`](https://pub.dev/packages/sqflite) |
| Paths | [`path`](https://pub.dev/packages/path) |
| State handling | Plain `setState`; all data lives in the database |
| Target platform | Android |

Developed with Flutter 3.47.2 (stable) and Dart 3.13.2.

## Screens and Navigation

The app uses a **Bottom Navigation Bar** with four main screens:

| Tab | Purpose |
|---|---|
| **Products** | Product list with search, category filter, and low-stock filter |
| **Categories** | Manage categories |
| **Suppliers** | Manage suppliers |
| **Summary** | Inventory statistics |

Additional screens:

- **Product Details**: opened by tapping a product (the selected product is passed to the screen). Adjust stock, edit, or delete from here.
- **Product Form**: used for both adding and editing a product.

Pressing the system back button on any tab other than Products returns to the Products tab. Back works normally on all pushed screens.

## Database Design

SQLite database file: `inventory.db`. Foreign keys are enabled with `PRAGMA foreign_keys = ON`.

```mermaid
erDiagram
    CATEGORIES ||--o{ PRODUCTS : "has"
    SUPPLIERS  ||--o{ PRODUCTS : "supplies"

    CATEGORIES {
        int id PK
        text name "UNIQUE, NOT NULL"
    }
    SUPPLIERS {
        int id PK
        text name "NOT NULL"
        text phone "NOT NULL"
    }
    PRODUCTS {
        int id PK
        text name "NOT NULL"
        real price "NOT NULL"
        int quantity "NOT NULL"
        int min_quantity "NOT NULL"
        int category_id FK
        int supplier_id FK
    }
```

**Relationships**

- One category has many products (one-to-many).
- One supplier supplies many products (one-to-many).
- Both foreign keys use `ON DELETE RESTRICT`, so a category or supplier cannot be deleted while products still reference it.

## Validation Rules

| Field | Rule |
|---|---|
| Product name | Required |
| Price | Required, a valid number, not negative |
| Quantity | Required, a whole number, not negative |
| Minimum quantity | Required, a whole number, not negative |
| Category / Supplier | Must be selected |
| Category name | Required and unique |
| Supplier name | Required |
| Supplier phone | Required, digits only, 10 to 15 digits |

## Project Structure

```
lib/
├── main.dart                     # App entry point and theme
├── data/
│   └── database_helper.dart      # SQLite setup and all queries
├── models/
│   ├── category.dart
│   ├── supplier.dart
│   └── product.dart
├── screens/
│   ├── home_screen.dart          # Bottom navigation
│   ├── products_screen.dart
│   ├── product_details_screen.dart
│   ├── product_form_screen.dart
│   ├── categories_screen.dart
│   ├── suppliers_screen.dart
│   └── summary_screen.dart
└── widgets/
    └── common.dart               # Shared snack bar, delete dialog, empty state
```

## Getting Started

### Prerequisites

- Flutter SDK installed and `flutter doctor` passing for Android
- An Android device (USB debugging enabled) or an Android emulator

### Run the app

```bash
# 1. Get dependencies
flutter pub get

# 2. Check that your device is detected
flutter devices

# 3. Run
flutter run
```

If you run on an emulator that shows a black screen, use:

```bash
flutter run --no-enable-impeller
```

### First-time setup order

Products depend on a category and a supplier, so add data in this order:

1. **Categories** tab: add a category.
2. **Suppliers** tab: add a supplier.
3. **Products** tab: add a product and choose its category and supplier.

To reset all data, uninstall the app from the device and run it again.

## Inspecting the Database

- **Android Studio (live)**: run the app on a device, then open *View → Tool Windows → App Inspection → Database Inspector* and select the app.
- **Command line**: copy the database to your computer (use Command Prompt on Windows, not PowerShell) and open it in any SQLite viewer:

```bash
adb exec-out run-as com.example.inventory_app cat databases/inventory.db > inventory.db
```

This works for debug builds only.

## Team

| Name | Responsibility |
|---|---|
| _Member 1_ | _e.g. Database and models_ |
| _Member 2_ | _e.g. Product screens_ |
| _Member 3_ | _e.g. Categories, suppliers, summary, navigation_ |

Each member's contribution is visible in the Git commit history.

## Screenshots

_Add screenshots of the Products, Categories, Suppliers, and Summary screens here._

## License

_Add a license here, or remove this section if not needed._
