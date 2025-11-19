# LocalLens

**AI-Powered AR Travel Companion**

**Domain:** Travel & Exploration
**Focus:** AR + LLM + Offline-first architecture

---

## Project Summary

LocalLens is an offline-first mobile app (built with Flutter) that transforms how people explore cities. Point your phone at a landmark to identify it using AR, get historical context, ratings, nearby recommendations, and chat with an AI travel guide. LocalLens is designed for fast responses, minimal network dependence, and a delightful AR-first experience.

---

## Key Features

* **AR Landmark Recognition** — Detect landmarks using ARCore / ARKit via `ar_flutter_plugin` and a pretrained recognition model.
* **AI Travel Guide** — Chat-based, context-aware assistant powered by an LLM (OpenAI, HuggingFace, or on-device smaller models for offline), with support for follow-up questions.
* **Offline Mode** — Cache previously queried landmarks, brief articles, and offline map tiles; operate in a read-only mode without connectivity.
* **Map Integration** — Google Maps integration for navigation and pins; offline-friendly routing where possible.
* **Trip Planner** — Save places, build itineraries, export/import trips, and sync across devices.
* **User Profiles** — Preferences, visited places, and personalization stored in Supabase / Firebase.
* **Multilingual** — On-device translation for UI and short content via ML Kit.
* **Privacy Controls** — Manage local storage, opt-out of analytics, and fine-grained permission handling.

---

## Architecture (High-level)

Adopt a modular Clean Architecture with clear boundaries:

* **Presentation Layer** — Flutter UI, BLoC for state management.
* **Domain Layer** — Business logic, use-cases (Discovery, Trips, Chat, Cache).
* **Data Layer** — Repositories, local DB (SQLite / sembast), network sources (Supabase, REST LLM API, Google Maps).
* **AR Module** — Encapsulates camera, pose, and detection logic (using `ar_flutter_plugin`).
* **AI Module** — LLM client wrapper with online and offline backends.

### Module examples

* `discovery` — landmark recognition + details
* `trips` — itinerary CRUD, synchronization
* `chat` — LLM conversation history + context injection
* `profile` — user preferences and visited places

---

## Tech Stack

* **Framework**: Flutter
* **State management**: BLoC (flutter_bloc)
* **AR**: `ar_flutter_plugin` (ARCore / ARKit bridge)
* **Backend**: Supabase (Postgres, Auth), optional Firebase features
* **Maps**: Google Maps SDK (with offline caching considerations)
* **Local DB**: sqflite / sembast / hive (pick based on schema complexity)
* **LLM**: OpenAI API or self-hosted HuggingFace models; fallback to small on-device model
* **Translation**: ML Kit on-device translation
* **CI/CD**: GitHub Actions + Fastlane
* **Monitoring**: Sentry + Firebase Performance
* **Testing**: Unit tests, widget tests, integration tests (integration_test)

---

## Getting Started (developer)

### Prerequisites

* Flutter SDK (stable channel)
* Android Studio / Xcode (for native SDKs and emulators)
* Google Cloud project with Maps API key
* Supabase project and API keys
* OpenAI API key (or details of your LLM endpoint)

### Quick setup

1. Clone the repository

```bash
git clone <repo-url>
cd local-lens
```

2. Create `.env` (or use a secure secret manager) with keys:

```
SUPABASE_URL=
SUPABASE_ANON_KEY=
GOOGLE_MAPS_API_KEY=
OPENAI_API_KEY=
SENTRY_DSN=
```

3. Install dependencies & run

```bash
flutter pub get
flutter run
```

> For iOS: open `ios/Runner.xcworkspace` and ensure ARKit entitlements and Google Maps setup are complete.

---

## Landmark Recognition (implementation notes)

* Use `ar_flutter_plugin` to access camera frames and device pose.
* Feed camera frames (or extracted keyframes) to a pretrained landmark recognition model (TensorFlow Lite recommended for mobile).
* Maintain a lightweight local index for previously-seen landmark embeddings to speed up offline recognition.
* Fallback: if no network, present cached metadata and offer "Save for later" to fetch more details when online.

---

## AI Travel Guide (design)

* **Context injection**: When a user points at a landmark, include brief metadata (name, location, time period) in the LLM prompt to generate accurate responses.
* **Safety**: sanitize user inputs, avoid hallucination by returning cached factual snippets when available, and provide source links in online mode.
* **Offline mode**: use canned responses and cached knowledge base for common landmarks; mark responses as "cached".
* **Prompt templates**: centralize prompts to allow iterative improvement.

---

## Offline-first strategy

* Cache strategy tiers:

  * Level 1: Minimal (landmark ID + title + thumbnail)
  * Level 2: Article (short summary + history + key facts)
  * Level 3: Rich (images, nearby POIs, translations)
* Use a LRU policy to bound storage size and allow user to pin favorites for permanent offline storage.
* Sync mechanisms: background sync when on Wi‑Fi and charging; conflict resolution by timestamp.

---

## Data model (suggested)

* `User` { id, name, prefs }
* `Landmark` { id, name, lat, lng, summary, images[], last_updated }
* `Trip` { id, user_id, title, items[] }
* `Visited` { user_id, landmark_id, date, notes }

Store indexes on `lat/lng` for nearby queries; store small vector embeddings if you implement similarity search locally.

---

## CI/CD

* Use GitHub Actions for:

  * Linting + formatting checks
  * Unit & widget tests
  * Building release artifacts (APK / IPA) with matrix builds for Android/iOS
* Use Fastlane to manage code signing and uploads to Play Store / App Store.

---

## Privacy & Permissions

* Request minimal permissions at run-time and explain why (camera for AR, location for maps, storage for caching).
* Offer a privacy settings page where users can clear local caches and opt out of analytics.

---

## Testing Plan

* Unit tests for domain logic and repository contracts.
* Widget tests for core screens (Discovery, Chat, Trips).
* Integration tests for full flows (point -> identify -> chat -> add to trip).
* E2E on-device smoke tests (manually or via CI device farm).

---

## Roadmap / Milestones

1. MVP: AR landmark detection + basic landmark detail view + caching + simple LLM chat (online only).
2. Offline enhancements: TFLite model, advanced cache tiers, LRU eviction.
3. Trip planner and sync across devices with Supabase.
4. Multilingual support and on-device translation.
5. Polishing: performance, animations, accessibility, and dark mode.

---

## Contribution Guidelines

* Follow commit conventions (e.g., Conventional Commits).
* Open PRs against `develop`, include tests for new features.
* Run `flutter analyze` and `flutter test` before submitting.

---

## Resume blurb

> Developed an AI-powered AR travel companion using Flutter; implemented a modular clean architecture with BLoC and Supabase backend. Integrated AR landmark recognition, an LLM-based conversational travel assistant, offline caching, and CI/CD pipelines using GitHub Actions and Fastlane.

---

## License & Contact

* License: MIT (change if needed).
* Contact: Your Name — add your email or preferred contact method here.


Folder Structure

lib/
├─ main.dart
├─ app.dart
├─ core/
│  ├─ di/                 # Dependency injection (get_it setup, service locators)
│  ├─ utils/              # Helpers, formatters, extensions, constants
│  └─ errors/             # Failure models, exceptions, error handling utilities
│
├─ modules/
│  ├─ discovery/          # Landmark recognition + AR-powered discovery flow
│  │  ├─ data/
│  │  │  ├─ local/        # Cache handlers, sqflite storage, offline data
│  │  │  ├─ remote/       # API calls (landmark metadata, recognition backend)
│  │  │  └─ models/       # Data models (JSON-serializable)
│  │  ├─ domain/
│  │  │  ├─ entities/     # Core business entities (Landmark)
│  │  │  └─ repositories/ # Abstract repository interfaces
│  │  └─ presentation/
│  │     ├─ bloc/         # BLoC state management for Discovery
│  │     └─ pages/        # UI screens (DiscoveryPage, AR view)
│  │
│  ├─ chat/               # AI Travel Guide module
│  │  ├─ data/            # LLM clients, API calls
│  │  ├─ domain/          # Entities + repository contracts
│  │  └─ presentation/
│  │     └─ bloc/         # Chat BLoC (messages, context, assistant replies)
│  │
│  ├─ trips/              # Trip planner, itineraries, saved places
│  └─ profile/            # User preferences, visited places, personalization
│
├─ modules_common/        # Shared UI components, themes, widgets, localization
│
└─ services/
   ├─ llm/                # Online + on-device LLM clients
   ├─ ar/                 # ARCore / ARKit interaction layer
   └─ maps/               # Google Maps integration and map helper services
