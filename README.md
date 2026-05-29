# JestJet Client App

> **Affordable delivery jetting to your doorstep** 🚀

Flutter + Firebase delivery app for JestJet customers in Ghana (Accra & Kumasi).

---

## 📁 Project Structure

```lib/
├── core/
│   ├── theme/          # AppColors, AppTextStyles, AppTheme
│   ├── constants/      # AppConstants (pricing, routes, collections)
│   └── widgets/        # JJButton, JJTextField (reusable components)
├── features/
│   ├── splash/         # Splash screen
│   ├── onboarding/     # 3-slide onboarding
│   ├── auth/           # Login, Signup, OTP verification
│   ├── home/           # Dashboard + bottom nav
│   ├── delivery/       # Create delivery flow (4 steps)
│   ├── history/        # Delivery history + details
│   ├── notifications/  # Notifications feed
│   ├── profile/        # Profile management
│   └── support/        # Contact + FAQs
├── models/             # UserModel, DeliveryModel, etc.
├── services/           # AuthService, DeliveryService
└── router/             # GoRouter navigation
```

---

## 🚀 Setup

### 1. Prerequisites

- Flutter 3.19+ (`flutter --version`)
- Dart 3.0+
- Firebase project

### 2. Firebase Setup

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase (run inside project folder)
flutterfire configure
```

This generates `lib/firebase_options.dart`. Then in `main.dart`, uncomment:

```dart
import 'firebase_options.dart';
// and inside main():
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

### 3. Enable Firebase Services

In Firebase Console:

- ✅ **Authentication** → Phone sign-in
- ✅ **Firestore Database** → Create database
- ✅ **Storage** → For proof-of-delivery photos
- ✅ **Cloud Messaging** → Push notifications

### 4. Add Google Maps API Key

**Android** (`android/app/src/main/AndroidManifest.xml`):

```xml
<meta-data
  android:name="com.google.android.geo.API_KEY"
  android:value="YOUR_GOOGLE_MAPS_KEY"/>
```

**iOS** (`ios/Runner/AppDelegate.swift`):

```swift
GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_KEY")
```

### 5. Paystack Setup

Replace in `app_constants.dart`:

```dart
static const String paystackPublicKey = 'pk_live_YOUR_KEY_HERE';
```

### 6. Install & Run

```bash
flutter pub get
flutter run
```

---

## 💰 Pricing

| Route | Fee | Notes |
| Within Accra | GHS 40 – 50 | Same/next day |
| Accra → Kumasi | GHS 45 (fixed) | ≤10kg, 24–72hrs |

---

## 🔑 Firestore Collections

| Collection | Purpose |
| `users` | Client profiles |
| `deliveries` | All delivery requests |
| `notifications` | Push + in-app notifications |
| `riders` | Rider profiles |
| `payments` | Payment records |

---

## 🗺 App Flow

```Splash → Onboarding (1st time)
       → Login → OTP → Home Dashboard
                            ├── Create Delivery (4 steps)
                            │   1. Destination
                            │   2. Pickup & Drop-off
                            │   3. Package Details
                            │   4. Payment → Order Summary → Live Tracking
                            ├── History (Active / Completed / Cancelled)
                            ├── Notifications
                            └── Profile
```

---

## 🎨 Brand Colors

| Name | Hex | Usage |
| Forest Green | `#325036` | Primary, CTA buttons |
| Light Green | `#95C685` | Secondary, accents |
| Pale Yellow | `#EEEA99` | Accent, info cards |

---

## 📱 Next Steps: JestJet Ops App

The companion app for **Riders + Admins** is in `jestjet_ops/`.
Both apps share the same Firebase project and Firestore collections.
