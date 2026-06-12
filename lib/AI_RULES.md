# Squash Journey - AI Rules

## Project Stack

* Flutter 3.22.0
* Dart 3.4
* Firebase (planned)
* Android-first application

## Compatibility Rules

* Never use Color.withValues()
* Always use Color.withOpacity()
* Do not use APIs introduced after Flutter 3.22
* Do not use APIs requiring Dart > 3.4

## UI Guidelines

* Material 3 compatible with Flutter 3.22
* Purple primary theme
* Soft pastel background
* Rounded cards (20-24 radius)
* Kid-friendly but not cartoonish
* Large touch targets

## Architecture

* Keep screens in lib/screens
* Keep reusable widgets in lib/widgets
* Keep models in lib/models
* Keep Firebase code in lib/services

## Coding Style

* Prefer stateless widgets where possible
* Keep widgets small and reusable
* Avoid over-engineering
* Use clean naming conventions

## Current Product Scope

* Coach Dashboard
* Kid Dashboard
* Training Plan
* Training Feedback
* Match Results
* Reward Points
* Champion Progress
* Training Journal
* Student Reflection

Do not implement:

* Payments
* Multi-player support
* Chat
* Video
* Ads
* Social features

Always generate code compatible with Flutter 3.22 without requiring manual fixes.
