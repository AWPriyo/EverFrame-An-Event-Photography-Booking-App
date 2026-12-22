
<div align="center">

# 📸 EverFrame

### An Event Photography Booking App

**Every Moment Deserves a Frame.**

A smart photography service booking application designed to simplify event planning, package selection, and photography service management.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Figma](https://img.shields.io/badge/Figma-F24E1E?style=for-the-badge&logo=figma&logoColor=white)

![Project Status](https://img.shields.io/badge/Status-Working%20Prototype-success?style=flat-square)

[Overview](#project-overview) •
[Features](#key-features) •
[Architecture](#system-architecture) •
[Installation](#installation-and-setup) •
[Future Work](#future-work)

</div>

---

## 📖 Project Overview

EverFrame is a mobile application developed to simplify the process of booking professional photography and cinematography services for different events.

The application provides a user-friendly platform where customers can explore photography portfolios, compare service packages, prepare event booking requests, and receive photography recommendations from a built-in smart assistant.

EverFrame combines a minimalist black-and-white interface with Flutter, Dart, Firebase Authentication, and Cloud Firestore.

The project has been successfully demonstrated on a physical Android device and in a web browser.

---

## 📱 Application Preview

<div align="center">

<img src="preview/EverFrame_Master_Demo.png" alt="EverFrame Application Preview" width="100%"/>

</div>

---

## ✨ Key Features

### 👤 Customer Module

- Email and password authentication
- Account registration and email verification
- Password recovery
- Phone authentication interface
- Photography portfolio browsing
- Event category exploration
- Photography package selection
- Event booking interface
- Cash on Delivery (COD) booking workflow
- Booking history interface
- User profile management
- Light and dark mode
- Smart photography assistant

### 🛡️ Admin Module

- Secure administrator authentication
- Role-based administrator access
- Dedicated admin dashboard
- Manage packages interface
- Custom Package Builder
- Manage bookings interface
- Manage event categories
- Manage promotional offers
- Application settings
- Secure logout

Persistent database operations for the management interfaces are planned as future improvements.

### 🤖 EverFrame AI Assistant

EverFrame includes a rule-based smart photography assistant designed to help customers make informed decisions about photography services.

The assistant can provide guidance regarding:

- Suitable photography packages
- Event budget
- Photography coverage duration
- Number of photographers
- Cinematography requirements
- Package comparison
- Event booking information

The current assistant uses sample catalogue information. Live database integration and generative AI capabilities are planned for future development.

---

## 📷 Photography Categories

<div align="center">

<img src="preview/EverFrame_Event_Image_Collection.jpg" alt="EverFrame Photography Collection" width="100%"/>

</div>

| Category | Description |
|---|---|
| Wedding | Wedding photography and cinematography |
| Engagement | Engagement ceremony coverage |
| Nikah | Traditional Nikah photography |
| Walima | Wedding reception photography |
| Birthday | Birthday event coverage |
| Anniversary | Anniversary photography |
| Corporate | Corporate and business events |
| Signature | Premium photography experiences |
| Other Events | Customized event photography |

---

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| Firebase Authentication | User and admin authentication |
| Cloud Firestore | Cloud-based database |
| Firebase Admin SDK | Trusted administrator provisioning |
| Python | Database seeding and administrative utilities |
| Figma | UI/UX design and prototyping |
| Android Studio | Application development environment |
| Git | Version control |
| GitHub | Source code management |

---

## 🏗️ System Architecture

```mermaid
flowchart TD
    A[Customer] --> C[EverFrame Flutter Application]
    B[Administrator] --> C

    C --> D[Firebase Authentication]
    C --> E[Cloud Firestore]
    C --> F[Rule-based AI Assistant]
    C --> G[Local Prototype Booking Workflow]

    D --> H[Customer Verification]
    D --> I[Admin Custom Claims]

    E --> J[Categories]
    E --> K[Packages]
    E --> L[Offers]
    E --> M[AI Knowledge Base]

    N[Python Firebase Admin SDK] --> D
    N --> E
```

The application uses Flutter for the presentation layer and Firebase for authentication and cloud database connectivity. Administrator access is controlled through Firebase custom claims.

The current booking and management workflows are prototype interfaces with local state.

---

## 🔄 Application Workflow

```mermaid
flowchart TD
    A[Start EverFrame] --> B[Login or Registration]
    B --> C{Account Type}

    C -->|Customer| D[Customer Dashboard]
    C -->|Admin| E[Admin Dashboard]

    D --> F[Explore Portfolio]
    F --> G[Select Package]
    G --> H[Prepare Booking]
    H --> I[COD Booking Review]
    I --> J[Booking Confirmation Interface]

    D --> K[EverFrame AI Assistant]

    E --> L[Manage Packages]
    E --> M[Manage Bookings]
    E --> N[Manage Categories]
    E --> O[Manage Offers]
    E --> P[Custom Package Builder]
```

---

## 📂 Project Structure

```text
EverFrame/
│
├── database/
│   ├── catalog.json
│   ├── firebase_check.dart
│   ├── firestore.rules
│   ├── seed.py
│   └── setup_admin.py
│
├── design/
│
├── figma/
│
├── flutter/
│   ├── android/
│   ├── web/
│   ├── assets/
│   │   ├── images/
│   │   ├── logo.png
│   │   └── catalog.json
│   │
│   ├── lib/
│   │   ├── main.dart
│   │   ├── assistant.dart
│   │   └── firebase_options.dart
│   │
│   ├── pubspec.yaml
│   └── pubspec.lock
│
├── preview/
│   ├── EverFrame_Master_Demo.png
│   └── EverFrame_Event_Image_Collection.jpg
│
├── .gitignore
└── README.md
```

The Firebase options file may need to be generated locally during configuration.

---

## 🗄️ Firebase Database

EverFrame uses Cloud Firestore for storing initial application catalogue information.

| Collection | Purpose |
|---|---|
| `categories` | Photography event categories |
| `packages` | Photography service packages |
| `offers` | Promotional offers |
| `ai_knowledge` | Photography assistant knowledge |

The initial database was successfully populated with 14 documents using Python and Firebase Admin SDK.

---

## 🔐 Authentication and Security

EverFrame includes Firebase-based authentication for customers and administrators.

- Email/password authentication
- Email verification
- Password recovery
- Phone authentication flows
- Separate administrator login
- Firebase custom claims for admin authorization
- Protected administrative credentials

Private service account keys, passwords, signing keys, and access tokens must not be committed to GitHub.

Future database modifications must be protected through properly configured Firestore Security Rules.

---

## 🚀 Installation and Setup

### Prerequisites

Make sure the following tools are installed:

- Flutter SDK
- Dart SDK
- Android Studio
- Android SDK
- Git
- Node.js
- Firebase CLI
- FlutterFire CLI

Python and Firebase Admin SDK are required only for local database administration.

### Step 1: Clone the Repository

```bash
git clone https://github.com/AWPriyo/EverFrame-An-Event-Photography-Booking-App.git
```

### Step 2: Navigate to the Project

```bash
cd EverFrame-An-Event-Photography-Booking-App
cd flutter
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Configure Firebase

Create or select your own Firebase project.

Enable Email/Password Authentication and create a Cloud Firestore database.

```bash
firebase login
```

```bash
dart pub global activate flutterfire_cli
```

```bash
dart pub global run flutterfire_cli:flutterfire configure --platforms=android,web
```

Select the appropriate Firebase project.

Do not share privileged credentials or enable unrestricted database write permissions.

---

## ▶️ Run the Application

### Run on Chrome

```bash
flutter run -d chrome
```

### Run on an Android Device

Enable Developer Options and USB Debugging on your Android phone.

Connect your phone to your computer using a USB cable.

```bash
flutter devices
```

```bash
flutter run
```

Select the connected Android device if prompted.

---

## 📦 Build APK

To generate a debug APK:

```bash
flutter build apk --debug
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Install the APK on a connected Android device:

```bash
flutter install --debug
```

Firebase-backed features require an internet connection.

---

## 🧪 Application Testing

The application was successfully demonstrated using the following environment:

| Component | Specification |
|---|---|
| Mobile Device | Samsung Galaxy A12 |
| Device Model | SM-A127F |
| Operating System | Android 13 |
| Android API Level | API 33 |
| Architecture | ARM64 |
| Connection | USB Debugging |
| IDE | Android Studio |
| Web Testing | Google Chrome |

### Implementation Status

| Feature | Status |
|---|---|
| Android Application Build | ✅ Successful |
| Physical Device Installation | ✅ Successful |
| Customer Authentication | ✅ Demonstrated |
| Admin Authentication | ✅ Demonstrated |
| Admin Dashboard | ✅ Implemented |
| Firebase Database Connection | ✅ Verified |
| Database Seeding | ✅ Completed |
| Web Application Execution | ✅ Successful |
| AI Assistant | ✅ Rule-based prototype |
| Booking and Payment Workflow | 🟡 Prototype interface |
| Full Admin CRUD | 🔜 Future Work |
| Phone OTP Validation | 🔜 Further Testing |
| Offline Mode | 🔜 Future Work |

---

## 🎯 Project Objectives

- Simplify photography service discovery.
- Provide an organized event booking experience.
- Support customer and administrator roles.
- Enable Firebase-based authentication.
- Provide photography package recommendations.
- Design a clean and accessible mobile interface.
- Establish a foundation for future commercial development.

---

## 🔮 Future Work

The following features are planned for future development:

- Complete Firebase CRUD integration
- Dynamic category and package management
- Real-time booking synchronization
- Advanced Custom Package Builder
- Online payment gateway integration
- Push notifications
- Live database integration with EverFrame AI
- Generative AI-powered recommendations
- Offline mode and data synchronization
- Enhanced security and performance optimization
- Google Play Store deployment

---

## 📚 Learning Outcomes

During the development of EverFrame, practical experience was gained in:

- Flutter and Dart programming
- Cross-platform mobile application development
- UI/UX design using Figma
- Firebase Authentication
- Cloud Firestore database integration
- Role-based authentication
- Python Firebase Admin SDK
- Android APK generation
- Physical device debugging
- Git and GitHub version control
- Rule-based recommendation systems

---

## 🏁 Conclusion

EverFrame demonstrates how mobile application development, cloud authentication, database connectivity, and intelligent recommendations can be combined into a single photography service booking prototype.

The project successfully establishes the foundation for a modern photography management platform, with advanced database operations and commercial features planned for future development.

---

## 👨‍💻 Developer

<div align="center">

### Abdul Wadud Priyo
### Atik Shahriar Mahi
### Proma Rani Saha

**Computer Science and Engineering**  
**East West University**

[![GitHub](https://img.shields.io/badge/GitHub-AWPriyo-181717?style=for-the-badge&logo=github)](https://github.com/AWPriyo)

<!-- [![Portfolio](https://img.shields.io/badge/Portfolio-PriyoFolio-000000?style=for-the-badge&logo=googlechrome&logoColor=white)]([https://awpriyo.github.io/PriyoFolio/(https://priyofolio.vercel.app/#projects))
[![Portfolio](https://img.shields.io/badge/Portfolio-PriyoFolio-000000?style=for-the-badge&logo=googlechrome&logoColor=white)]([](https://priyofolio.vercel.app/#projects)) -->

</div>

---

<div align="center">

### EverFrame

**Turning Moments into Memories.**

Designed with passion. Developed with purpose.

Made with Flutter, Dart and Firebase.

⭐ If you find this project interesting, consider starring the repository.

</div>
