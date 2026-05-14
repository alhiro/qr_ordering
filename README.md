# IPOT QR Ordering App

Flutter implementation of the IPOT Mobile Developer Technical Test: scan QR,
browse menu, customize cart items, submit an order, and track status.

## Features

- QR scanner for values in the `ipot://table/{tableId}` format.
- Manual table entry for simulator/offline demos.
- Typed API client with `GET /api/v1/menu`, `POST /api/v1/orders`, and
  `GET /api/v1/orders/{id}`.
- Mock API fallback so the app works without a live backend.
- Category tabs, search, item cards, customization options, quantity controls,
  customer note, cart subtotal, order confirmation, and polling status tracker.
- Unit tests for QR parsing and cart pricing/identity logic.
- GitHub Actions workflow for `flutter analyze` and `flutter test`.

## Setup

```bash
flutter pub get
flutter run
```

By default the app uses the built-in mock API. To point it to a real API:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
```

Build APK:

```bash
flutter build apk --release
```

Run tests:

```bash
flutter test
```

## Architecture

The project keeps business logic separate from UI:

- `lib/src/api` contains API abstractions, HTTP client, and mock fallback.
- `lib/src/models` contains typed Dart models for menu, cart, and order data.
- `lib/src/state` contains a `ChangeNotifier` store for menu, cart, and order
  lifecycle.
- `lib/src/screens` contains scanner, menu, cart, and tracking screens.
- `lib/src/components` contains reusable UI pieces.
- `lib/src/utils` contains small pure helpers.

The state layer is intentionally lightweight: `AppState` owns cart operations,
search filtering, order submission, and status refresh. This keeps the UI
declarative while making core logic straightforward to test.

## Demo Flow

1. Scan `ipot://table/T001`, or type `T001` and tap **Open table**.
2. Browse menu categories and search items.
3. Add items, choose required/optional customizations, and adjust quantities.
4. Submit the order.
5. Watch status progress through pending, confirmed, preparing, ready, served.
