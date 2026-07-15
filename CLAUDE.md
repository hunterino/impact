# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Serve To Be Free** is a volunteer service and rewards management Flutter application with a hybrid backend architecture combining Supabase, MQTT, and offline support. The app connects volunteers with service opportunities, tracks contributions, and provides a rewards/points system.

## Development Commands

### Setup & Dependencies
```bash
flutter pub get
dart run build_runner build                        # Generate code (json_serializable, freezed, hive)
dart run build_runner watch                        # Watch mode for continuous generation
dart run build_runner build --delete-conflicting-outputs  # Clean regenerate
```

### Running the App
```bash
flutter run                    # Run on connected device/emulator
flutter run -d <device-id>     # Run on specific device
flutter run --release          # Run in release mode
```

### Testing & Analysis
```bash
flutter test                   # Run all tests
flutter test test/widget_test.dart  # Run specific test
flutter analyze                # Static analysis
```

### Build
```bash
flutter build apk              # Android APK
flutter build appbundle         # Android App Bundle
flutter build ios               # iOS
flutter build web               # Web
```

## Architecture

### Hybrid Backend Architecture

The app uses a **hybrid data service** pattern combining three backends:

1. **Supabase** (`supabase_flutter`) - Primary persistent storage, auth, real-time subscriptions
2. **MQTT** (`mqtt_client`) - Real-time messaging via 5x platform broker
3. **Offline Service** - Local queue with sync-on-reconnect via Hive

The `HybridDataService` coordinates between these backends, routing operations to the appropriate service and managing offline queue synchronization.

### Feature-Based Organization

Features in `lib/features/`:
- **auth** - Authentication, registration, login (AuthWrapper entry point)
- **home** - Main dashboard and navigation shell
- **profile** - User profile management
- **service_opportunities** - Browse and register for volunteer projects
- **volunteer_management** - Teams, commitments, service history
- **rewards** - Points system, rewards marketplace
- **community** - Community features

Each feature contains `screens/`, `models/` (where applicable), and `widgets/` subdirectories.

### Core Services (`lib/core/services/`)

- **SupabaseService** - Supabase initialization and instance management
- **MqttService** - MQTT broker connection with platform-specific implementations (`mqtt_service_native.dart`, `mqtt_service_web.dart`) behind an interface (`mqtt_service_interface.dart`)
- **HybridDataService** - Coordinates Supabase + MQTT + offline, routes operations to appropriate backend
- **OfflineService** - Local data persistence and sync queue, notifies when connection restored
- **AuthService** - Authentication via Supabase and/or MQTT topics
- **UserService** - User profile operations (requires mqttService, hybridDataService, offlineService)
- **ProjectService** - Volunteer project data management
- **RewardsServiceSupabase** - Points/rewards via Supabase backend
- **RewardsService** - Rewards interface

### State Management

Uses **Provider** pattern:

1. **Service Providers** - Singleton instances injected at app root via `MultiProvider`:
   - `Provider<MqttService>`, `Provider<HybridDataService>`, `Provider<UserService>`, `Provider<ProjectService>`, `Provider<RewardsServiceSupabase>`
   - `ChangeNotifierProvider<OfflineService>`, `ChangeNotifierProvider<AuthService>`

2. **Feature Providers** (`lib/core/providers/`):
   - `AuthProvider` - Wraps AuthService, exposes auth state
   - `UserProvider` - Depends on AuthProvider via `ChangeNotifierProxyProvider`
   - `ProjectProvider` - Project state management

### Data Layer

- **JSON Serialization**: `json_serializable` + `freezed` for immutable models with code generation
- **Local Storage**: `hive_flutter` for local persistence, `flutter_secure_storage` for credentials
- **Generated files**: `.g.dart` (json_serializable) and `.freezed.dart` (freezed) suffixes
- **MQTT Topics**: Defined in `lib/core/constants/mqtt_topics.dart`
- **Environment Config**: `lib/core/config/environment.dart` (validated at startup)

### Navigation

Uses `go_router` for declarative routing with `AuthWrapper` as the entry point (checks auth state, routes to login or home).

### Theme

Located in `lib/core/theme/app_theme.dart` - dark theme by default using Material Design 3.

### Supabase Backend

The project has its own `supabase/` directory with:
- `functions/` - Deno edge functions
- `migrations/` - Database migration files
- `seeds/` - Seed data
- `config.toml` - Supabase configuration

## Key Dependencies

- **supabase_flutter** - Supabase client (primary backend)
- **mqtt_client** - MQTT protocol implementation
- **provider** - State management
- **go_router** - Declarative routing
- **flutter_secure_storage** - Secure credential storage
- **hive_flutter** - Local NoSQL database
- **json_annotation** / **json_serializable** - JSON serialization
- **freezed_annotation** / **freezed** - Immutable models with code generation
- **reactive_forms** - Form management
- **connectivity_plus** - Network status monitoring (for offline support)

## Important Notes

- This is a multi-platform Flutter app (iOS, Android, macOS, Web, Linux, Windows)
- Backend is **hybrid**: Supabase for persistence + MQTT for real-time + offline queue
- Code generation required for models: always run `build_runner` after model changes
- The app uses `provider` for state management (not Riverpod or Bloc)
- Environment SDK: Dart >=3.0.0 <4.0.0
- MQTT has platform-specific implementations (native vs web)
- The `extractor` git dependency is currently commented out in pubspec.yaml
