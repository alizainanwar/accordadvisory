# Accord Advisory

Business, tax and financial advisory — company website built with Flutter.

Live: https://accord-462f4.web.app

## What it is

A company website for Accord Advisory: services, why choose us, how we work,
and a contact form. Messages from the form are saved to Cloud Firestore
(`contacts` collection) and can be read in the Firebase console.

Content is a first draft — services and wording are to be confirmed with the
business owner.

## Tech

- Flutter (web)
- GetX for state management
- Firebase Hosting + Cloud Firestore (project `accord-462f4`)

## Run

```sh
flutter pub get
flutter run -d chrome
```

## Deploy

```sh
flutter build web --release
firebase deploy --only hosting,firestore:rules --project accord-462f4
```
