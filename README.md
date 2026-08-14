# Flutter CRUD App 🚀
### Teaching Project — REST API Integration with JSONPlaceholder

---

## 📁 Folder Structure

```
lib/
├── main.dart                   ← App entry point
├── theme.dart                  ← Colors, typography, shared styles
│
├── models/
│   └── post.dart               ← Data model + fromJson / toJson
│
├── services/
│   └── api_service.dart        ← All HTTP calls (CRUD)
│
├── screens/
│   ├── home_screen.dart        ← Post list (READ)
│   ├── post_detail_screen.dart ← Single post view (READ one)
│   └── post_form_screen.dart   ← Create / Edit form (CREATE + UPDATE)
│
└── widgets/
    └── post_card.dart          ← Reusable card UI component
```

---

## 🌐 Free API Used

**JSONPlaceholder** — https://jsonplaceholder.typicode.com

| Operation | HTTP Method | Endpoint           |
|-----------|-------------|---------------------|
| Read All  | GET         | `/posts?_limit=20`  |
| Read One  | GET         | `/posts/{id}`       |
| Create    | POST        | `/posts`            |
| Update    | PUT         | `/posts/{id}`       |
| Delete    | DELETE      | `/posts/{id}`       |

> ⚠️ JSONPlaceholder is a fake API — changes are NOT actually persisted on the server. This is perfect for teaching!

---

## 🔑 Key Concepts Covered

1. **Model class** — `fromJson()` and `toJson()` for serialization
2. **http package** — GET, POST, PUT, DELETE requests
3. **FutureBuilder** — async data + loading/error states
4. **Navigator** — passing data between screens
5. **Form + validation** — TextFormField, GlobalKey<FormState>
6. **State management** — local setState for UI updates
7. **Error handling** — try/catch with user feedback (SnackBar)
8. **Reusable widgets** — PostCard extracted as a component

---

## 🚀 Setup

```bash
# 1. Install dependencies
flutter pub get

# 2. Run the app
flutter run
```

Only one dependency needed:
```yaml
dependencies:
  http: ^1.2.1
```

---

## 📱 Screens

| Screen | Route | Purpose |
|--------|-------|---------|
| HomeScreen | `/` | Lists all posts, FAB to create |
| PostDetailScreen | pushed | View a single post |
| PostFormScreen | pushed (no post) | Create new post |
| PostFormScreen | pushed (with post) | Edit existing post |
