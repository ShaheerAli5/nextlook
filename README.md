# NextLook — Visual Transformation App

A Flutter image-transformation client with category/style selection, image upload, generation and before/after comparison flows.

## Features

- Choose a transformation category such as room redesign or hairstyle
- Select photos and transformation styles
- Call an image-generation API and display result state
- Before/after comparison and result history
- Save/share workflows and local preferences

## Technology stack

Flutter · Dart · Riverpod · GoRouter · Dio · image_picker · SharedPreferences

## Getting started

### Prerequisites

- Flutter SDK and Dart compatible with [the project manifest](pubspec.yaml) (Dart constraint: `^3.11.5`).
- A supported device/emulator and the required platform development tools.
- The generation service requires an authorized backend or image API. Configure the service locally; do not add private API credentials or user photos to source control.

### Run locally

```bash
git clone https://github.com/ShaheerAli5/nextlook.git
cd nextlook
flutter pub get
flutter run
```

### Development checks

```bash
flutter analyze
flutter test
```

## Code overview

- [`lib/screens/`](lib/screens/)
- [`lib/providers/workflow_providers.dart`](lib/providers/workflow_providers.dart)
- [`lib/models/app_category.dart`](lib/models/app_category.dart)
- [`lib/services/api_service.dart`](lib/services/api_service.dart)
- [`lib/services/history_storage.dart`](lib/services/history_storage.dart)

## Project status

The client implements a generation workflow. Output quality and service availability depend on the configured backend.

Setup commands are provided as a development guide; a build or live deployment has not been verified as part of this documentation update.
