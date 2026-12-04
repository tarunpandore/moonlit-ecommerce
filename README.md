# MoonLit — Modular Lighting E-Commerce App

Flutter storefront for **MoonLit** minimalist & modular lighting (`Desk Setup`, `Bedroom`, `Living Room`, `Drawing Room`), connected to [`moonlit-backend`](https://github.com/tarunpandore/moonlit-backend) + Supabase Postgres/Storage.

## Architecture
- **State Management:** `flutter_bloc` + `equatable` (`AuthBloc`, `CatalogBloc`, `CartBloc`, `FavoritesBloc`, `OrdersBloc`)
- **Networking & Auth:** `Dio` with `FlutterSecureStorage` + automatic `401` token refresh interceptor (`/api/v1/auth/refresh`)
- **Routing & Motion:** `GoRouter` (`CustomTransitionPage` slide+fade transitions), `Hero` image transitions, `flutter_animate`, `Shimmer` skeletons, and `HapticFeedback`
- **Resilience:** Centralized `AppError` mapper + `AppStateView` for offline, timeout, stock-conflict (`409`), and empty states

## Local Development

```bash
flutter pub get
dart analyze lib/
flutter test

# Run against live Render backend (or override with --dart-define=API_URL=http://10.0.2.2:4000)
flutter run -d chrome
```
