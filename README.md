# MAATI — Village Data Management App

[![Android Release](https://github.com/animeshpthk/maati-app/actions/workflows/release.yaml/badge.svg)](https://github.com/animeshpthk/maati-app/actions/workflows/release.yaml)
[![Latest release](https://img.shields.io/github/v/release/animeshpthk/maati-app?display_name=tag)](https://github.com/animeshpthk/maati-app/releases/latest)

A Flutter client used by field officers to record and verify village relocation data: houses, plots, families, community facilities, materials, meetings, and feedback.

This repository contains the **mobile client only**. The backend lives at [shreyomer10/villageRelocation](https://github.com/shreyomer10/villageRelocation).

## Highlights

- **32 screens, ~18K lines of Dart**, built for field use across four officer ranks.
- **54 REST endpoints** integrated through Dio/Retrofit.
- **Rank-gated approve/reject workflow** with status history: an item at level *N* is actionable only by rank *N+1*.
- **JWT authentication** with secure token storage, a token-expiry countdown, refresh-token re-authentication, and auth-guarded navigation.
- **Photo and document uploads**, paginated and debounced search, and **English/Hindi localization**.
- **Android releases** built and published by GitHub Actions on every push to `main`.

## How it works

```mermaid
flowchart LR
  O[Field officer] -->|JWT| A[Flutter app]
  A -->|Dio / Retrofit| API[Village relocation backend]
  API -->|54 REST endpoints| A
  A --> S[(Secure token storage)]
  A -->|photo / document upload| API
```

The client is a thin, explicit layer over the backend API: typed Dio clients for every endpoint group, a GoRouter navigation graph guarded by auth state, and Provider-based state for the approval workflow.

## Roles and workflow

| Level | What happens |
|---|---|
| Officer | Records houses, plots, families, facilities, materials, meetings, feedback |
| Level N | Item submitted for verification |
| Level N+1 | Approves or rejects with a reason; the decision is appended to status history |
| Higher ranks | See the full audit trail and can act on escalated items |

## Tech stack

`Flutter` `Dart` · Dio, Retrofit, GoRouter, Provider · JWT + secure storage · GitHub Actions

## My role

Sole developer of the mobile client: designed and built all 32 screens (~18K lines), integrated 54 API endpoints, coordinated the API contract with the backend developer, implemented the JWT/refresh flow, the rank-gated approval workflow, uploads, localization, and the release pipeline.

## Getting started

```sh
cd app_villagertracker
flutter pub get
flutter run
```

Build a release APK:

```sh
cd app_villagertracker
flutter build apk --release
```

The [Android Release workflow](.github/workflows/release.yaml) does the same on every push to `main`.

## Download

[Latest APK](https://github.com/animeshpthk/maati-app/releases/latest) — see Releases for the current version.

## Notes

- The app requires connectivity to the backend API; it is not an offline-first client.
- Built against Flutter 3.35.x / Dart 3.9.

## Acknowledgements

Backend and API design: [shreyomer10/villageRelocation](https://github.com/shreyomer10/villageRelocation) contributors.
