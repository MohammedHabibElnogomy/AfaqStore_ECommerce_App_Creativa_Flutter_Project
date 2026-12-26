# 🛒 Afaq Store - E-Commerce Mobile Application

**Afaq Store** is a modern E-Commerce mobile application built with **Flutter** featuring the **Noire Coral-Violet** design system.
The application provides a complete shopping experience, including token-based REST API authentication with 4-digit email OTP verification, product browsing, categories, product details, cart & checkout management, wishlist, order history, and comprehensive user profile & account settings.

The project is organized using a **Feature-First architecture** with **Cubit** (`flutter_bloc`) for state management, a dedicated REST **Auth API** (`accessories-eshop.runasp.net`) for authentication and OTP verification, and the **DummyJSON API** for product data.

---

## 👥 Team Members & Contributors

| Member Name                         | Student ID | Role              |
| :---------------------------------- | :--------- | :---------------- |
| **Mohammed Habib Mahmoud Elnogomy** | `902b052`  | Flutter Developer |

---

## ✨ Key Features

### 🔐 Authentication & Email OTP Verification

* User registration (`POST /api/auth/register`) with automatic 6-digit OTP email verification.
* Dedicated 4-digit OTP verification screen (`POST /api/auth/verify-email`) with auto-focus, paste support, and a 45-second resend cooldown (`POST /api/auth/resend-otp`).
* User login (`POST /api/auth/login`) with automatic redirect to OTP verification if the account email is unverified.
* Token persistence (`accessToken`, `refreshToken`, `expiresAtUtc`) with automatic token refresh (`POST /api/auth/refresh-token`) and profile loading (`GET /api/auth/me`).
* Change password (`POST /api/auth/change-password`) with live password strength requirements.
* Sign out (`POST /api/auth/logout`) that clears local session tokens and returns directly to the Login screen.

### 🚀 Splash & Onboarding

* Animated Noire splash screen with automatic session check.
* Three-step onboarding screen shown after every login before entering the main app shell.
* Seamless navigation across Splash, Login, Register, OTP Verification, Onboarding, and `MainShell`.

### 🏠 Home & Product Catalog

* Fetch products and categories from the DummyJSON REST API.
* Search products and filter by category (`category_products_screen.dart`).
* Promotional banner carousel and reusable product cards.

### 📦 Product Details & Management

* Display detailed product images, title, description, price, rating, and reviews.
* Add products to the shopping cart or toggle wishlist favorites.
* Product management screen (`manage_products_screen.dart`).

### 🛒 Shopping Cart & Checkout

* Add/remove items, adjust quantities, and calculate totals automatically.
* Checkout screen (`checkout_screen.dart`) and order confirmation screen (`order_success_screen.dart`).

### ❤️ Wishlist & 📋 Orders

* Dedicated wishlist screen managed by `WishlistCubit`.
* Create orders from the cart and view order history managed by `OrderCubit`.

### 👤 Profile & Settings

* View authenticated user details and live stats (Orders, Wishlist, In Cart).
* **Edit Profile** (`edit_profile_screen.dart`) with local persistence.
* **Change Password** (`change_password_screen.dart`) connected to the Auth API.
* **Payment Methods** (`payment_methods_screen.dart`) & **Add New Card** (`add_new_card_screen.dart`) with live card preview.
* **Notification Settings** (`notification_settings_screen.dart`) with persisted toggles.
* **Shipping Addresses**, **Order History**, **Privacy Policy**, **About Us**, and **Contact Us**.
* Sign out confirmation dialog returning to `LoginScreen`.

### 🌙 Theme Support

* Noire Dark mode and Light mode managed by `ThemeCubit` and persisted via `SharedPreferences`.

---

## 🛠️ Technologies & Tools

| Technology             | Usage                                                     |
| :--------------------- | :-------------------------------------------------------- |
| **Flutter & Dart**     | Cross-platform mobile application development             |
| **Flutter Bloc/Cubit** | State management across auth, home, cart, orders & theme  |
| **Dio**                | HTTP client for Auth API & Product API communication      |
| **Auth REST API**      | Registration, OTP verification, JWT login, refresh & me   |
| **DummyJSON API**      | Remote product catalog & categories                       |
| **Shared Preferences** | Local persistence for tokens, theme, and user preferences |
| **Google Fonts**       | `Outfit` & `Hanken Grotesk` Noire typography              |

---

## 🏗️ Architecture

The project follows a **Feature-First Architecture**.

```text
lib/
│
├── app/
│   ├── app.dart
│   └── main_shell.dart
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_strings.dart
│   │   └── app_text_styles.dart
│   │
│   ├── theme/
│   │   └── app_theme.dart
│   │
│   ├── utils/
│   │   └── shared_prefs_helper.dart
│   │
│   └── widgets/
│       ├── custom_button.dart
│       ├── custom_text_field.dart
│       ├── loading_widget.dart
│       └── noire_widgets.dart
│
├── data/
│   ├── models/
│   │   ├── cart_item_model.dart
│   │   ├── order_model.dart
│   │   └── product_model.dart
│   │
│   └── services/
│       ├── auth_api_service.dart
│       └── product_service.dart
│
├── features/
│   ├── auth/
│   │   ├── cubit/
│   │   │   ├── auth_cubit.dart
│   │   │   └── auth_state.dart
│   │   └── views/
│   │       ├── login_screen.dart
│   │       ├── otp_verification_screen.dart
│   │       └── register_screen.dart
│   │
│   ├── onboarding/
│   │   └── views/
│   │       ├── splash_screen.dart
│   │       └── onboarding_screen.dart
│   │
│   ├── home/
│   │   ├── cubit/
│   │   │   ├── home_cubit.dart
│   │   │   └── home_state.dart
│   │   └── views/
│   │       ├── category_products_screen.dart
│   │       ├── home_screen.dart
│   │       └── widgets/
│   │           ├── category_chip.dart
│   │           ├── product_card.dart
│   │           └── promo_banner.dart
│   │
│   ├── product/
│   │   ├── cubit/
│   │   │   ├── product_cubit.dart
│   │   │   └── product_state.dart
│   │   └── views/
│   │       ├── manage_products_screen.dart
│   │       └── product_detail_screen.dart
│   │
│   ├── cart/
│   │   ├── cubit/
│   │   │   ├── cart_cubit.dart
│   │   │   └── cart_state.dart
│   │   └── views/
│   │       ├── cart_screen.dart
│   │       ├── checkout_screen.dart
│   │       └── order_success_screen.dart
│   │
│   ├── wishlist/
│   │   ├── cubit/
│   │   │   ├── wishlist_cubit.dart
│   │   │   └── wishlist_state.dart
│   │   └── views/
│   │       └── wishlist_screen.dart
│   │
│   ├── orders/
│   │   └── cubit/
│   │       ├── order_cubit.dart
│   │       └── order_state.dart
│   │
│   └── profile/
│       ├── cubit/
│       │   ├── theme_cubit.dart
│       │   └── theme_state.dart
│       └── views/
│           ├── about_us_screen.dart
│           ├── add_new_card_screen.dart
│           ├── change_password_screen.dart
│           ├── contact_us_screen.dart
│           ├── edit_profile_screen.dart
│           ├── notification_settings_screen.dart
│           ├── order_history_screen.dart
│           ├── payment_methods_screen.dart
│           ├── privacy_policy_screen.dart
│           ├── profile_screen.dart
│           └── shipping_addresses_screen.dart
│
└── main.dart
```

---

## 🔄 State Management

The application uses **Cubit from `flutter_bloc`** to manage state cleanly across features:

* `AuthCubit` → Authentication, OTP verification, token refresh, password change, and logout.
* `HomeCubit` → Product catalog loading, categories, and search.
* `ManageProductsCubit` → Product creation and deletion operations.
* `CartCubit` → Shopping cart items and total calculations.
* `WishlistCubit` → Saved wishlist items.
* `OrderCubit` → Order creation and order history.
* `ThemeCubit` → Light/Dark mode persistence.

---

## 🌐 Data & API Layer

The application separates network communication into two services using **Dio**:

* `AuthApiService` (`https://accessories-eshop.runasp.net`) → Handles `/api/auth/*` endpoints (`register`, `verify-email`, `resend-otp`, `login`, `refresh-token`, `me`, `change-password`, `logout`).
* `ProductService` (`https://dummyjson.com`) → Handles product catalog, categories, and reviews.

---

## 🔐 Authentication Flow

```text
Register Screen ──▶ POST /api/auth/register ──▶ 4-Digit OTP Screen
                                                     │
Login Screen ────▶ POST /api/auth/login              ▼
      │                │                    POST /api/auth/verify-email
      │                ├─ (Unverified) ──────────────┘
      │                ▼
      └──────────▶ Onboarding Screen ──▶ MainShell (Home / Cart / Wishlist / Profile)
```

---

## 💾 Local Storage

**SharedPreferences** (`SharedPrefsHelper`) is used to store:

* JWT `accessToken`, `refreshToken`, and `expiresAtUtc`
* Cached user profile metadata (`userId`, `email`, `fullName`, `profilePicture`)
* Theme preference (`dark_mode`)
* Notification & edited profile preferences

---

## 🎨 UI & Theme

Shared UI components and the **Noire Coral-Violet** design system are centralized inside `lib/core/`:

* `AppColors`, `AppStrings`, `AppTextStyles`, `AppTheme`
* `CustomButton`, `CustomOutlinedButton`, `CustomTextField`, `LoadingWidget`
* `NoireHeader`, `NoireCard`, `NoireBrandLogo`, `NoireAmbientGlow`, `NoireFilterPill`

---

## 🚀 Future Improvements

* Online payment gateway integration (Paymob / Stripe).
* Connect products, cart, wishlist, and orders to the live `accessories-eshop` backend endpoints.
* Forgot password & reset password flow UI.
* Persistent cart and wishlist synchronization across devices.
* Real-time push notifications.

---

## 📌 Conclusion

**Afaq Store** demonstrates a complete Flutter E-Commerce application built with a clean **Feature-First Architecture**, real **REST API authentication with 4-digit OTP verification**, **Cubit** state management, **Dio** networking, and a cohesive **Noire Coral-Violet** UI.
