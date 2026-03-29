# Recipe Scanner App

A Flutter mobile app to scan recipes via **barcode**, **QR code**, and **OCR** (camera or gallery image), with local storage powered by **Hive**.

---

## Architecture

```
Clean Architecture  +  BLoC  +  Feature-first folder structure
```

```
lib/
├── core/
│   ├── constants/        # App-wide & Hive constants, API endpoints
│   ├── di/               # GetIt dependency injection setup
│   ├── errors/           # Sealed Failure classes + custom Exceptions
│   ├── network/          # Dio client with interceptors, NetworkInfo
│   ├── router/           # GoRouter routes + shell navigation
│   ├── theme/            # Colors, TextStyles, ThemeData (light & dark)
│   └── utils/            # Logger, BuildContext extensions
│
├── domain/               # Pure Dart — no Flutter dependencies
│   ├── entities/         # Freezed immutable models (Recipe, Ingredient)
│   ├── repositories/     # Abstract interfaces
│   └── usecases/         # One use-case per file, Either<Failure, T>
│
├── data/
│   ├── models/           # Hive-annotated RecipeModel, IngredientModel
│   ├── datasources/
│   │   ├── local/        # Hive CRUD (RecipeLocalDatasource)
│   │   └── remote/       # Dio API calls (RecipeRemoteDatasource)
│   └── repositories/     # RecipeRepositoryImpl
│
├── features/
│   ├── home/             # Recent & saved recipes grid
│   ├── scanner/          # Live camera scan + gallery OCR
│   ├── recipe_detail/    # Full recipe view + save/unsave
│   └── saved_recipes/    # Swipe-to-delete saved list
│
└── shared/
    └── widgets/          # AppButton, AppLoading, ErrorView
```

---

## Key Libraries

| Purpose              | Package                            |
|----------------------|------------------------------------|
| State management     | `flutter_bloc` + `equatable`       |
| Navigation           | `go_router`                        |
| Networking           | `dio`                              |
| Local storage        | `hive_flutter` + `hive_generator`  |
| Barcode / QR scanner | `mobile_scanner`                   |
| Image picker         | `image_picker`                     |
| OCR text recognition | `google_mlkit_text_recognition`    |
| Dependency injection | `get_it`                           |
| Error handling       | `dartz` (Either type)              |
| Immutable entities   | `freezed` + `freezed_annotation`   |
| Image caching        | `cached_network_image`             |
| UI utilities         | `shimmer`, `lottie`, `gap`         |
| Logging              | `logger`                           |

---

## Getting Started

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Generate code (Hive adapters + Freezed)

```bash
dart run build_runner build --delete-conflicting-outputs
```

> Re-run whenever you add/change a `@HiveType`, `@freezed`, or `@JsonSerializable` class.

### 3. Platform permissions

**Android** — `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

**iOS** — `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Used to scan recipe barcodes, QR codes, and text.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Used to pick images for OCR recipe scanning.</string>
```

### 4. API key

Add your [Spoonacular](https://spoonacular.com/food-api) API key inside `DioClient` or as an env variable before making remote calls.

### 5. Run

```bash
flutter run
```

---

## Adding a New Feature

1. Create `lib/features/<name>/presentation/bloc/` (event, state, bloc).
2. Create `lib/features/<name>/presentation/pages/` and `widgets/`.
3. Register the BLoC in `lib/core/di/injection.dart`.
4. Add the route in `lib/core/router/app_router.dart` and `routes.dart`.
