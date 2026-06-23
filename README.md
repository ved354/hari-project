# Suresh Handlooms and Weavers

**Premium Saree E-Commerce Application**

A complete Flutter e-commerce application for handwoven sarees with dual portals (Admin + Customer), built with Flutter (Android/iOS/Web) and Firebase.

## 🛍️ Features

### Customer Portal
- **Home** — Banner carousel, category chips, new arrivals, bestsellers
- **Category Browse** — 7 curated saree categories with image cards
- **Product Detail** — Multi-image gallery, pinch-to-zoom, reviews, share
- **Cart & Checkout** — Quantity management, discount codes, UPI payment
- **Order Tracking** — Real-time 4-step status stepper
- **Wishlist** — Save favorites with heart toggle
- **Search** — Live search-as-you-type across products
- **Profile** — Account info, orders, logout
- **WhatsApp FAB** — Floating chat button on every screen
- **Login/Signup** — Firebase Auth with email/password, guest browsing

### Admin Portal
- **Dashboard** — Order stats, revenue chart, recent orders
- **Product Management** — CRUD with multi-image upload, categories, tags
- **Order Management** — Real-time status updates, cancel with reason
- **Inventory** — Stock levels, QR codes, low stock alerts
- **Enquiries** — Customer messages with WhatsApp reply
- **Reviews** — Approve/hide moderation
- **Promotions** — Create discount campaigns with date ranges
- **Settings** — Shop info, UPI ID, WhatsApp number, banners

## 🎨 Design
- Material Design 3 with traditional Indian aesthetic
- Deep red, gold, and ivory color palette
- Shimmer loading states throughout

## 🏗️ Tech Stack
- **Frontend**: Flutter (single codebase — Android, iOS, Web)
- **Backend**: Firebase (Auth, Firestore, Storage, FCM, Analytics)
- **State**: Provider (5 providers)
- **Payment**: UPI deep links (no paid gateway)
- **Chat**: WhatsApp via url_launcher

## 📁 Architecture
```
lib/
├── core/
│   ├── constants/ (colors, routes, strings)
│   ├── themes/ (Material 3 theme)
│   └── utils/ (image compressor, UPI, WhatsApp)
├── models/ (7 data models)
├── providers/ (5 state providers)
├── services/ (5 Firebase services)
├── screens/
│   ├── admin/ (10 screens)
│   └── customer/ (15 screens)
├── widgets/ (7 reusable widgets)
└── main.dart
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ≥ 3.5.4
- Firebase project configured
- Dart ≥ 3.5.0

### Setup
```bash
# Clone
git clone https://github.com/ved354/hari-project.git
cd hari-project

# Install dependencies
flutter pub get

# Configure Firebase (required for first run)
flutterfire configure

# Run
flutter run
```

### Firebase Setup
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Run `flutterfire configure` to generate `firebase_options.dart`
3. Enable **Authentication** (Email/Password)
4. Enable **Cloud Firestore**
5. Enable **Firebase Storage**
6. Deploy Firestore rules: `firebase deploy --only firestore:rules`
7. Create admin account: `admin@sureshhandlooms.com`

## 📜 License
MIT
