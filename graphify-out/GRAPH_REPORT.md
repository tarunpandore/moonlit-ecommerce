# Graph Report - moonlit-ecommerce  (2026-12-04)

## Corpus Check
- 71 files · ~13,564 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 51 file(s) not represented in the graph (top: .xcconfig 8, (none) 7, .xml 7)
- WARNING: 51 of 199 files seen (26%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 691 nodes · 1055 edges · 53 communities (39 shown, 14 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 17 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f3146b82`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- auth_bloc.dart
- GeneratedPluginRegistrant.swift
- store_home.dart
- dependencies
- my_application.cc
- catalog_bloc.dart
- product.dart
- favorites_bloc.dart
- CartBloc
- api_client.dart
- steps
- cart_bloc.dart
- user_profile.dart
- theme.dart
- store_bottom_navbar.dart
- catalog_repository.dart
- utils.cpp
- Win32Window
- store_product.dart
- state_views.dart
- cart_item.dart
- FavoritesBloc
- orders_bloc.dart
- order.dart
- win32_window.cpp
- router.dart
- auth_repository.dart
- manifest.json
- WindowClassRegistrar
- Equatable
- firebase_auth_implementation.dart
- FlutterWindow
- .MessageHandler
- .MessageHandler
- constants.dart
- List
- windows/flutter/generated_plugin_registrant.cc
- Point
- orders_repository.dart
- cart_repository.dart
- package:dio/dio.dart
- firebase_options.dart
- StatelessWidget
- analysis_options.yaml
- config.dart
- MoonLit — Modular Lighting E-Commerce App
- MainActivity.kt
- LaunchImage.imageset/README.md

## God Nodes (most connected - your core abstractions)
1. `AuthBloc` - 37 edges
2. `Win32Window` - 27 edges
3. `FavoritesBloc` - 18 edges
4. `CartBloc` - 17 edges
5. `dependencies` - 17 edges
6. `OrdersBloc` - 15 edges
7. `FlutterWindow` - 12 edges
8. `AuthEvent` - 10 edges
9. `_BottomNavBarState` - 10 edges
10. `FavoriteToggled` - 9 edges

## Surprising Connections (you probably didn't know these)
- `FlutterWindow::OnCreate()` --calls--> `RegisterPlugins()`  [INFERRED]
  windows/runner/flutter_window.cpp → windows/flutter/generated_plugin_registrant.cc
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `UserProfilePage` --calls--> `AuthSignOutRequested`  [EXTRACTED]
  lib/screens/user_profile_page/user_profile_page.dart → lib/blocs/auth/auth_bloc.dart
- `initState` --references--> `AuthBloc`  [EXTRACTED]
  lib/screens/splash_screen.dart → lib/blocs/auth/auth_bloc.dart
- `_SplashScreenState` --references--> `AuthBloc`  [EXTRACTED]
  lib/screens/splash_screen.dart → lib/blocs/auth/auth_bloc.dart

## Import Cycles
- None detected.

## Communities (53 total, 14 thin omitted)

### Community 0 - "auth_bloc.dart"
Cohesion: 0.08
Nodes (40): addresses, AuthAddressAdded, AuthAuthenticated, AuthBloc, AuthEvent, AuthLoading, AuthPasswordResetRequested, AuthProfileUpdated (+32 more)

### Community 1 - "GeneratedPluginRegistrant.swift"
Cohesion: 0.06
Nodes (18): Cocoa, firebase_auth, firebase_core, Flutter, flutter_secure_storage_macos, FlutterMacOS, Foundation, google_sign_in_ios (+10 more)

### Community 2 - "store_home.dart"
Cohesion: 0.10
Nodes (17): build, main, createState, dispose, _emailCtrl, _isSignUp, _nameCtrl, _passCtrl (+9 more)

### Community 3 - "dependencies"
Cohesion: 0.06
Nodes (31): dependencies, badges, cached_network_image, dio, equatable, firebase_auth, firebase_core, flutter (+23 more)

### Community 4 - "my_application.cc"
Cohesion: 0.09
Nodes (13): fl_register_plugins(), main(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line(), my_application_new() (+5 more)

### Community 5 - "catalog_bloc.dart"
Cohesion: 0.09
Nodes (23): AuthSignOutRequested, CatalogBloc, CatalogEvent, CatalogLoadRequested, categories, category, copyWith, error (+15 more)

### Community 6 - "product.dart"
Cohesion: 0.09
Nodes (21): categorySlug, colorTemp, description, dimensions, fromJson, id, images, imageUrl (+13 more)

### Community 7 - "favorites_bloc.dart"
Cohesion: 0.10
Nodes (18): error, FavoritesState, isFavorite, items, loading, _onLoad, _onToggle, product (+10 more)

### Community 8 - "CartBloc"
Cohesion: 0.27
Nodes (16): CartBloc, CartEvent, CartItemAdded, CartItemQuantityUpdated, CartItemRemoved, CartLoadRequested, OrderCheckoutRequested, OrdersBloc (+8 more)

### Community 9 - "api_client.dart"
Cohesion: 0.11
Nodes (11): clearTokens, dio, getAccessToken, getRefreshToken, instance, _kAccessKey, _kRefreshKey, _refreshInFlight (+3 more)

### Community 10 - "steps"
Cohesion: 0.11
Nodes (17): runs-on, steps, jobs, analyze-test-build, name, on, pull_request, push (+9 more)

### Community 11 - "cart_bloc.dart"
Cohesion: 0.12
Nodes (15): copyWith, error, items, loading, _onAdd, _onLoad, _onRemove, _onUpdateQty (+7 more)

### Community 12 - "user_profile.dart"
Cohesion: 0.12
Nodes (16): city, country, email, fromApi, fromJson, id, isDefault, label (+8 more)

### Community 13 - "theme.dart"
Cohesion: 0.12
Nodes (13): border, bronze, button, canvas, card, glowAmber, ink, light (+5 more)

### Community 14 - "store_bottom_navbar.dart"
Cohesion: 0.13
Nodes (7): LoginScreen, BottomNavBar, build, createState, _index, _pages, StoreHome

### Community 15 - "catalog_repository.dart"
Cohesion: 0.15
Nodes (9): CatalogRepository, _dio, fetchCategories, fetchProducts, addFavorite, _dio, FavoritesRepository, fetchFavorites (+1 more)

### Community 16 - "utils.cpp"
Cohesion: 0.18
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 17 - "Win32Window"
Cohesion: 0.18
Nodes (7): FlutterWindow::OnCreate(), Win32Window::GetClientArea(), Win32Window::OnCreate(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 18 - "store_product.dart"
Cohesion: 0.18
Nodes (7): createState, _galleryIndex, initState, label, product, _selectedSize, _selectedVariety

### Community 19 - "state_views.dart"
Cohesion: 0.15
Nodes (9): actionLabel, AppFeedback, build, fromError, icon, message, onAction, show (+1 more)

### Community 20 - "cart_item.dart"
Cohesion: 0.15
Nodes (11): fromJson, id, imageUrl, lineTotalPaise, pricePaise, productId, props, quantity (+3 more)

### Community 21 - "FavoritesBloc"
Cohesion: 0.29
Nodes (10): FavoritesBloc, FavoritesEvent, FavoritesLoadRequested, FavoriteToggled, build, StoreFavorite, _ProductCard, build (+2 more)

### Community 22 - "orders_bloc.dart"
Cohesion: 0.15
Nodes (10): error, idempotencyKey, lastCreatedOrder, loading, _onCheckout, _onLoad, orders, props (+2 more)

### Community 23 - "order.dart"
Cohesion: 0.15
Nodes (12): createdAt, fromJson, id, items, productImage, productTitle, props, quantity (+4 more)

### Community 24 - "win32_window.cpp"
Cohesion: 0.21
Nodes (4): Win32Window::Show(), EnableNonClientDpiScaling, Scale(), Win32Window::Win32Window()

### Community 27 - "auth_repository.dart"
Cohesion: 0.18
Nodes (8): ApiClient, addAddress, AuthRepository, _client, _dio, sendPasswordReset, signOut, updateProfile

### Community 28 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 29 - "WindowClassRegistrar"
Cohesion: 0.18
Nodes (4): Win32Window::Destroy(), WindowClassRegistrar, class_registered_, instance_

### Community 30 - "Equatable"
Cohesion: 0.20
Nodes (9): CartState, CatalogState, OrdersState, CartItem, OrderLineItem, OrderModel, Product, AddressModel (+1 more)

### Community 31 - "firebase_auth_implementation.dart"
Cohesion: 0.20
Nodes (6): _auth, FirebaseAuthImplementation, sendEmailVerificationLink, sendPasswordlResetLink, signInWithEmailAndPassword, signUpWithEmailAndPassword

### Community 32 - "FlutterWindow"
Cohesion: 0.20
Nodes (5): FlutterWindow::OnDestroy(), FlutterWindow, flutter_controller_, project_, Win32Window::OnDestroy()

### Community 35 - "constants.dart"
Cohesion: 0.22
Nodes (8): bgColor, buttonColor, kcontentColor, kprimaryColor, sliderColor, tileActive, tileInactive, titleColor

### Community 36 - "List"
Cohesion: 0.22
Nodes (6): Category, fromJson, name, props, roomType, slug

### Community 38 - "Point"
Cohesion: 0.21
Nodes (6): Point, x, y, Size, height, width

### Community 39 - "orders_repository.dart"
Cohesion: 0.29
Nodes (4): checkout, _dio, fetchOrders, OrdersRepository

### Community 40 - "cart_repository.dart"
Cohesion: 0.29
Nodes (5): addItem, CartRepository, _dio, removeItem, updateQuantity

### Community 43 - "StatelessWidget"
Cohesion: 0.40
Nodes (4): MoonLitApp, _ShimmerGrid, _SpecChip, AppStateView

### Community 44 - "analysis_options.yaml"
Cohesion: 0.50
Nodes (3): analyzer, exclude, include

### Community 46 - "MoonLit — Modular Lighting E-Commerce App"
Cohesion: 0.50
Nodes (3): Architecture, Local Development, MoonLit — Modular Lighting E-Commerce App

## Knowledge Gaps
- **262 isolated node(s):** `props`, `email`, `password`, `username`, `phoneNumber` (+257 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 425 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `Win32Window` to `FlutterWindow`, `.MessageHandler`, `Point`, `win32_window.cpp`, `String?`, `WindowClassRegistrar`?**
  _High betweenness centrality (0.073) - this node is a cross-community bridge._
- **What connects `props`, `email`, `password` to the rest of the system?**
  _262 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `auth_bloc.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.08130081300813008 - nodes in this community are weakly interconnected._
- **Why does `AuthBloc` connect `auth_bloc.dart` to `store_home.dart`, `catalog_bloc.dart`, `CartBloc`, `store_bottom_navbar.dart`, `store_product.dart`, `FavoritesBloc`?**
  _High betweenness centrality (0.038) - this node is a cross-community bridge._
- **Should `GeneratedPluginRegistrant.swift` be split into smaller, more focused modules?**
  _Cohesion score 0.06116642958748222 - nodes in this community are weakly interconnected._
- **Why does `FlutterWindow` connect `FlutterWindow` to `Win32Window`, `String?`, `.MessageHandler`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Should `store_home.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.09848484848484848 - nodes in this community are weakly interconnected._