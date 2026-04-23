# Fashion Store

Fashion Store is a Flutter fashion e-commerce app using local mock data.

## Features

- Mock authentication with local in-memory accounts
- Mock catalog (categories, featured, filtered listing)
- Product detail with gallery, size/color selection, and add-to-cart
- In-memory cart with quantity controls and order summary
- Checkout flow with delivery details and order placement
- Order success confirmation with order ID
- Order history with expandable item details
- Editable user profile in mock session

## Tech Stack

- Flutter (Material 3)
- Provider for state management
- go_router for navigation
- google_fonts for typography

## Project Setup

1. Install Flutter SDK and Android toolchain.
2. Install dependencies:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run
```

## Data Notes

- Phase 1 mode: all data is mock in-memory data and resets when the app restarts.
- No Firebase or external database integration is used at this stage.
- Products should include: name, description, price, originalPrice, categoryId, imageUrls, sizes, colors, stock, isFeatured, createdAt.
- Orders include: userId, items, totalAmount, deliveryName, deliveryAddress, deliveryPhone, status, createdAt.

## Quality Checklist

- Analyzer clean
- Widget tests passing
- Auth/session route guards active
- Loading, empty, and error states present in core flows
