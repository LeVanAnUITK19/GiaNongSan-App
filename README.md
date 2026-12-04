# Nông Sản Việt · Vietnam Agricultural Prices

A Vietnamese-language Flutter application for following agricultural prices and managing farm seasons. The Android-first client keeps grower records on-device and uses a separate Node.js API for market data.

## Implemented features

| Area | Capability |
| --- | --- |
| Market prices | Browse and filter prices, view commodity details and plot available API history |
| Farm records | Manage growing seasons, diary photos, expenses, harvests, sales and farm tasks |
| Tools | Farm calculations, favorites, alert thresholds and local backup and restore |

## Architecture

```mermaid
flowchart TD
    Mobile[Flutter app] -->|Farm records| Local[SQLite and local photo storage]
    Mobile -->|Market data over REST| API[Node.js and Express API]
    API -->|Configured persistence| Mongo[MongoDB]
    API -.->|Requires configured access| Provider[Price data providers]
```

The mobile app keeps farm records and diary photos in app-private storage. The API serves market data, with MongoDB configured on the server. Farm records stay on the device. Development fixtures are labeled as demo data. The production build disables fixtures. Live market coverage depends on provider configuration, data availability and distribution rights.

## Interface preview

![Nông Sản Việt main screens design reference](design/references/main-screens.png)

*Design reference. This image illustrates the interface and does not represent a captured device build or live market prices.*

## Run locally

Use Flutter compatible with [mobile/pubspec.yaml](mobile/pubspec.yaml), the Android SDK and Node.js 22 for the API.

```sh
cd mobile
flutter pub get
flutter run --dart-define-from-file=config/preview.json
flutter analyze
flutter test
```

To run the API independently from the repository root:

```sh
cd backend
npm ci
cp .env.example .env
npm run dev
```

Configure private values in the local environment. The API listens on port 3000 by default. `/health` checks the process and `/ready` reports database readiness. Use `API_BASE_URL` in the Flutter build configuration to connect to a development API.

## Engineering notes

- [System architecture](docs/ARCHITECTURE.md) · [Implementation status](docs/IMPLEMENTATION_STATUS.md)
- [REST API](docs/API.md) · [Backend data model](docs/DATABASE.md) · [On-device SQLite](docs/LOCAL_DATABASE.md)
- [Price providers](docs/DATA_PROVIDERS.md) · [Render configuration guide](docs/DEPLOY_RENDER.md) · [Privacy policy](docs/PRIVACY_POLICY.md)
- [CI workflow](.github/workflows/ci.yml) includes Flutter analysis, tests and a debug build, plus backend type checking, tests and build.
- Android release builds require local upload signing configuration. See [Gradle configuration](mobile/android/app/build.gradle.kts). The Render blueprint and production client config describe intended settings. Deployment and provider availability should be verified separately.
