# Kalinga Flutter Client

Kalinga is a Flutter emergency-response app that connects to the deployed Django REST API at `https://kalingabckend.onrender.com/api`. Authentication and supported emergency-report operations use the backend; features without corresponding API endpoints remain local UI workflows and are not synchronized to Django.

## Backend integration

The client uses these existing endpoints:

- `POST /register/` — register with username, email, and password.
- `POST /login/` — authenticate with email and password.
- `GET /me/` — verify a saved token and obtain the authoritative profile and role.
- `GET /reports/`, `POST /reports/`, `GET /reports/{id}/`, and `PATCH /reports/{id}/` — retrieve and update supported reports.

Authenticated requests use Django REST Framework token authentication. On startup, the app verifies a saved token with `/me/`; an invalid token clears the session. Passwords are never persisted by the Flutter client.

Report assignment/release workflows, organization applications and approval, password reset, and other UI-preview features do not have matching endpoints in the supplied API contract. They remain local-only and should not be treated as backend data.

## Existing UI

- Resident dashboard, emergency reporting, rescue tracking, announcements, and notifications.
- Response-team dashboard and report-management UI.
- Administrator dashboard and user, organization, report, and audit-log UI.
- Responsive navigation and the existing Kalinga visual design.

Only the operations listed under Backend integration are connected to the deployed API. Other dashboard data may be local or preview content.

## Run and verify

With Flutter installed:

```bash
flutter pub get
flutter analyze
flutter test
flutter build web
```

Run the app locally with `flutter run` and use a backend account to exercise authenticated flows. Credentialed production behavior depends on the deployed API's response schema, permissions, and availability.

## Backend deployment

This repository contains the Flutter client, not the Django backend source or deployment configuration. The production API URL is configured in `lib/api_service.dart`; do not place Django secrets or user credentials in the client.
