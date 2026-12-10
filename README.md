# Library Management App (Flutter + SQLite)

تطبيق إدارة مكتبة بسيط: كتب، تصنيفات، أعضاء، واستعارة/إرجاع.
مفيش State Management، الكود كله `setState` عادي، وقاعدة البيانات SQLite عن طريق `sqflite`.

---

## الجزء الأول: تشغيل المشروع (خطوة بخطوة)

### الخطوة 1: اتأكد إن Flutter شغال
افتح PowerShell أو Terminal واكتب:

```
flutter doctor
```
المفروض تلاقي علامة ✓ على Flutter و Android toolchain. (متعملوش `flutter upgrade`.)

### الخطوة 2: اعمل مشروع Flutter جديد
في أي فولدر عاوزه (مثلا `D:\projects`):

```
flutter create library_app
cd library_app
```

### الخطوة 3: ضيف الباكدجات
جوه فولدر `library_app` اكتب:

```
flutter pub add sqflite path
```
ده بيضيفهم في `pubspec.yaml` لوحده، مش محتاجين تعدلوا فيه حاجة.

### الخطوة 4: انسخ الكود
1. فك ضغط `library_app_lib.zip`.
2. هتلاقي فولدر اسمه `lib`.
3. انسخه وحطه جوه `library_app` وقول **Replace / استبدال** للفولدر القديم.
4. امسح الملف `test/widget_test.dart` (ملف تجريبي بيعمل error لأنه بيدور على `MyApp` ومش موجود).

الشكل النهائي:

```
library_app/
  lib/
    main.dart
    data/database_helper.dart
    models/   (category.dart, book.dart, member.dart, loan.dart)
    screens/  (home, books, book_details, book_form, categories, members, loans)
    widgets/  common.dart
  pubspec.yaml
```

### الخطوة 5: شغل الإيميوليتر
من Android Studio: Device Manager ← اضغط ▶ على Pixel 9 Pro.
أو من التيرمنال:

```
flutter emulators
flutter emulators --launch <اسم الإيميوليتر>
```

### الخطوة 6: شغل التطبيق
```
flutter pub get
flutter run --no-enable-impeller
```
(`--no-enable-impeller` مهم عشان الشاشة السودة اللي بتظهر عندك.)

أول مرة هياخد وقت لأن Gradle بيحمل حاجات. استنوا.

أثناء التشغيل: اضغط `r` في التيرمنال للـ hot reload، و `R` للـ restart، و `q` للخروج.

---

## الجزء التاني: إزاي تجربوا التطبيق (الترتيب مهم)

الجداول مربوطة ببعض، فلازم الترتيب ده:

1. تبويب **Categories** ← زرار `+` ← ضيف تصنيف (مثلا Science).
2. تبويب **Books** ← زرار `+` ← ضيف كتاب واختار التصنيف.
3. تبويب **Members** ← زرار `+` ← ضيف عضو (الموبايل أرقام بس، 10 لـ 15 رقم).
4. تبويب **Loans** ← زرار **Borrow** ← اختار كتاب وعضو.
5. الكتاب هيبقى **Borrowed** باللون الأحمر في تبويب Books، وتقدروا تعملوا **Return** من Loans.

جربوا كمان:
- البحث بالاسم أو المؤلف + فلتر التصنيف (Books).
- فلتر "Show only not returned" (Loans).
- اضغطوا على كتاب ← شاشة التفاصيل ← تعديل أو حذف.
- احذفوا تصنيف فيه كتب ← هيطلع رسالة خطأ (ده مقصود، بسبب الـ Foreign Key).
- لفوا الشاشة والبيانات هتفضل موجودة (لأنها في الداتا بيز).

لو عاوزين تمسحوا كل البيانات وتبدأوا من الأول: امسحوا التطبيق من الإيميوليتر (Uninstall) وشغلوه تاني.

---

## الجزء التالت: قاعدة البيانات

```
categories (id PK, name UNIQUE)
books      (id PK, title, author, category_id FK -> categories.id)
members    (id PK, name, phone)
loans      (id PK, book_id FK -> books.id, member_id FK -> members.id,
            loan_date, return_date)
```

- **One-to-many:** Category ← Books.
- **Many-to-many (بونص):** Books ↔ Members عن طريق جدول `loans`.
- كل الـ Foreign Keys معمولة `ON DELETE RESTRICT`، و `PRAGMA foreign_keys = ON` متفعّلة في `database_helper.dart`.
- حالة الكتاب (Borrowed / Available) بتتحسب من جدول loans (لو فيه استعارة `return_date` فاضي).

## الجزء الرابع: مطابقة المتطلبات (للمناقشة)

| المطلوب | فين في الكود |
|---|---|
| 3 جداول + PK/FK | `data/database_helper.dart` |
| One-to-many | categories ← books |
| Full CRUD على جدولين+ | Categories, Books, Members |
| Search / Filter | `books_screen.dart` (بحث + تصنيف)، `loans_screen.dart` (فلتر) |
| 4 شاشات + Navigation | `home_screen.dart` (Bottom Navigation) |
| Back button | `PopScope` في `home_screen.dart` + `Navigator.pop` |
| تمرير بيانات بين الشاشات | `BookDetailsScreen(book: book)` و `BookFormScreen(book: book)` |
| Validation | `Form` + `validator` في كل الفورمز |
| تأكيد قبل الحذف | `confirmDelete` في `widgets/common.dart` |
| Empty state | `EmptyState` في `widgets/common.dart` |
| رسائل نجاح/خطأ | `showMessage` (SnackBar) |
| تصميم موحد | `ThemeData` واحد في `main.dart` |

---

## الجزء الخامس: Git (لازم كل واحد يعمل commits باسمه)

### مرة واحدة بس (واحد من الفريق)
```
cd library_app
git init
git add .
git commit -m "Initial Flutter project"
```
اعمل Repository على GitHub (فاضي) وانسخ الرابط:
```
git branch -M main
git remote add origin <رابط الريبو>
git push -u origin main
```
وضيفوا باقي الأعضاء كـ Collaborators من Settings ← Collaborators.

### كل عضو على جهازه
```
git clone <رابط الريبو>
git config user.name "اسمك الحقيقي"
git config user.email "ايميلك اللي على GitHub"
```

### شغل يومي
```
git checkout -b feature/books      # اسم الفرع حسب شغلك
# ... اشتغل ...
git add .
git commit -m "Add book form validation"
git push -u origin feature/books
```
وبعدين على GitHub اعملوا Pull Request وادمجوه في `main`.
لو حد عمل تعديل: `git pull` قبل ما تبدأ.

**تقسيم مقترح:**
- **عضو 1:** `data/` و `models/` (الداتا بيز).
- **عضو 2:** `books_screen`, `book_form_screen`, `book_details_screen`.
- **عضو 3:** `categories_screen`, `members_screen`, `loans_screen`, `home_screen`.

(ولو عددكم 5 مش 3 قسموا الشاشات أكتر، المهم كل واحد له commits واضحة.)

---

## مشاكل شائعة

| المشكلة | الحل |
|---|---|
| شاشة سودة | شغلوا بـ `--no-enable-impeller` |
| `Target of URI doesn't exist: sqflite` | اكتبوا `flutter pub add sqflite path` ثم `flutter pub get` |
| Error في `widget_test.dart` | امسحوا الملف `test/widget_test.dart` |
| Gradle build فشل أول مرة | شغلوا الأمر تاني، وتأكدوا من النت |
| `Cannot delete...` | ده مقصود: الـ Foreign Key بيمنع حذف حاجة مرتبطة بحاجة تانية |
| عاوزين بيانات جديدة من الأول | Uninstall التطبيق من الإيميوليتر وشغلوه تاني |
