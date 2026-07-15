# Executive Summary: Serve To Be Free (Flutter Mobile App)

## Overview
Serve To Be Free is a multi-platform Flutter application for volunteer service and rewards management. It differentiates itself through a hybrid backend architecture that combines Supabase for persistent storage, MQTT for real-time messaging, and an offline-first data layer that queues operations when connectivity is lost.

## Technology Stack
- Flutter (Dart SDK >=3.0.0 <4.0.0)
- Provider (state management)
- Supabase Flutter (primary backend)
- MQTT Client (real-time messaging via 5x platform broker)
- Hive Flutter (local NoSQL storage / offline queue)
- GoRouter (navigation)
- json_serializable + Freezed (code generation)
- reactive_forms (form handling)

## Status
Development -- v2.0.0, active feature development with hybrid backend integration.

## Key Features
- Hybrid backend with automatic failover (Supabase + MQTT + offline queue)
- Volunteer service opportunity discovery and registration
- Team and commitment management with service history tracking
- Points-based rewards marketplace
- Community features and social feed
- Offline-capable with sync-on-reconnect
- Platform-specific MQTT implementations (native vs. web)

## Architecture
Feature-based organization with a HybridDataService that coordinates between Supabase (persistence), MQTT (real-time), and an offline service (local queue). Provider pattern injects singleton services at the app root. Code generation via build_runner produces serialization and immutable model classes.

## Target Users
Volunteers on mobile devices (iOS, Android, macOS, web) who need reliable access to service opportunities and rewards tracking, including in low-connectivity environments.

## Dependencies & Infrastructure
- Supabase (PostgreSQL, Auth, real-time subscriptions, Edge Functions, Storage)
- MQTT broker (5x platform, with platform-specific client implementations)
- Hive (local persistence for offline queue)
- flutter_secure_storage (credential management)
- connectivity_plus (network status monitoring)
