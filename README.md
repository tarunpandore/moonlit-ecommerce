# MoonLit — Personal Refactor & Backend Integration

This repository started as a collaborative team project (documented below) and was later refactored and extended independently by **Tarun Pandore** into a full-stack modular lighting storefront backed by a custom API.

### What I Changed & Built Personally

- **Custom Backend & Database:** Replaced Firebase Auth and Cloud Firestore with [`moonlit-backend`](https://github.com/tarunpandore/moonlit-backend) (Node/Express + Supabase Postgres and Storage, hosted on Render at `https://moonlit-backend-3eng.onrender.com`).
- **Storefront Pivot:** Repositioned the catalog for minimalist and modular lighting (`Desk Setup`, `Bedroom`, `Living Room`, `Drawing Room`) while keeping the original MoonLit warm neutral color palette.
- **State Management & Networking:** Migrated app state to `flutter_bloc` + `equatable` (`AuthBloc`, `CatalogBloc`, `CartBloc`, `FavoritesBloc`, `OrdersBloc`) and added a `Dio` client with `FlutterSecureStorage` and automatic `401` token refresh (`/api/v1/auth/refresh`).
- **Routing, UI & Motion:** Added `GoRouter` with `CustomTransitionPage` transitions, `Hero` product image transitions, a swipeable `PageView` product gallery, `Shimmer` loading skeletons, `flutter_animate`, and `HapticFeedback`.
- **Error & Edge-Case Handling:** Built a centralized `AppError` mapper with `AppStateView` and `AppFeedback` for offline, timeout, stock-conflict (`409`), and empty states instead of raw system errors.
- **Testing & CI/CD:** Added unit tests (`test/models_and_errors_test.dart`) and a GitHub Actions workflow (`.github/workflows/ci.yml`) for `dart analyze`, `flutter test`, split release APK builds, and Firebase App Distribution.

### Running the Refactored App

```bash
flutter pub get
dart analyze lib/
flutter test

# Connects to the live Render backend by default, or pass a local API URL:
flutter run -d chrome --dart-define=API_URL=http://localhost:4000
```

---

# MoonLit — E-Commerce Mobile App (Original Group Project)

A cross-platform fashion e-commerce mobile application built with Flutter, Firebase Auth, and Cloud Firestore.

> **Project Context:** This repository is my working copy of a collaborative team project.  
> **Original Team Repository:** [ishaanj26/ecom_app](https://github.com/ishaanj26/ecom_app)

---

## 👥 Team & Roles

- **Ishaan Jain** ([GitHub](https://github.com/ishaanj26))
- **Rishab Negi** ([GitHub](https://github.com/RISHAB-999))
- **Tarun Pandore** ([GitHub](https://github.com/tarunpandore)) — **Role:** Frontend UI screens (team project), including customer shopping flow and store views (`store_home.dart`, `store_cart.dart`, `store_product.dart`, `store_favorite.dart`).

---

## 🚀 Getting Started (Original Setup)

### Prerequisites
- Flutter SDK (3.x or higher)
- Android Studio / Xcode / VS Code with Flutter extension

### Installation & Run

1. Clone the repository:
   ```bash
   git clone https://github.com/tarunpandore/moonlit-ecommerce.git
   cd moonlit-ecommerce/MoonLit
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the application:
   ```bash
   # Run with optional custom Razorpay test key via dart-define
   flutter run --dart-define=RAZORPAY_KEY_ID=your_razorpay_key_id
   ```

---

## 📸 Screenshots
*(Screenshots will be added once finalized).*
