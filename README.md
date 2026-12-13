# CampusMart

**A Student Marketplace Flutter Application**

CampusMart is a campus-based marketplace application designed to help students browse, post, and discover items within their school community. It provides a simple platform for students to buy and sell academic materials and other campus-related items.

## Features

- **Buyer and Seller Accounts** – Separate account experiences for buyers and sellers.
- **Marketplace Listings** – Browse available products posted by sellers.
- **Product Categories** – Dynamically display categories based on available listings.
- **Product Details** – View item information and listing details.
- **Item Posting** – Create product listings with descriptions, prices, and photos.
- **Photo Upload** – Select product images from the device gallery.
- **Messaging** – Communicate between buyer and seller accounts.
- **Unread Message Notifications** – Display unread message indicators.
- **Seller Dashboard** – Manage seller account information and posted listings.
- **Navigation Drawer** – Access the application's main sections.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application framework |
| Dart | Application programming language |
| image_picker | Selecting product photos |
| shared_preferences | Local data persistence |
| crypto | Cryptographic utility package |

## Project Structure

```text
student-marketplace/
├── android/
├── assets/
│   └── images/
├── ios/
├── lib/
│   ├── core/
│   │   └── theme/
│   ├── data/
│   ├── models/
│   ├── screens/
│   │   ├── account/
│   │   ├── auth/
│   │   ├── item_details/
│   │   ├── marketplace/
│   │   ├── messages/
│   │   └── post_item/
│   ├── widgets/
│   └── main.dart
├── linux/
├── macos/
├── windows/
├── pubspec.yaml
└── README.md
```

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Visual Studio Code or another Flutter-compatible IDE

### Installation

1. Clone the repository:

```bash
git clone https://github.com/stevicy/student-marketplace.git
```

2. Navigate to the project directory:

```bash
cd student-marketplace
```

3. Install the project dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## Project Scope and Limitations

CampusMart is a Flutter-based application prototype focused on marketplace interface design and local functionality.

- The application uses local data storage.
- It does not currently use a centralized backend server or online database.
- Data persistence and account functionality are limited to the local prototype implementation.
- Messaging is implemented as a local prototype rather than a real-time online messaging service.

## Project Repository

GitHub: https://github.com/stevicy/student-marketplace

---

**CampusMart** – Connecting students through a campus marketplace.