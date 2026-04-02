<div align="center">
  <h1>🗺️ NaviJam</h1>
  <p><b>Your Personal Traffic Radar & Congestion Watcher</b></p>
  
  [![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
  [![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
  [![TomTom](https://img.shields.io/badge/TomTom-000000?style=for-the-badge&logo=tomtom&logoColor=white)](https://developer.tomtom.com)
</div>

<br/>

A Flutter mobile application designed to provide intelligent traffic awareness. Instead of just giving you turn-by-turn directions, **NaviJam** acts as a 15km radar, proactively identifying heavy traffic, moderate slowdowns, and road closures around your location and your destination.

## ✨ Key Features

- **🎯 15km Radar UI**: Displays a visual 15km scanning perimeter around your current location.
- **🚦 Comprehensive Traffic Detection**: Leverages the TomTom API to detect exact severity—rendering Moderate (orange), Severe (red), and Closed (black/dark red) routes dynamically.
- **📍 Dual-Point Scanning**: When searching for a destination, NaviJam scans a 15km radius around *both* your start location and destination, merging the data to ensure no traffic jam goes unnoticed on your route.
- **🗺️ Live Map Overlays**: Uses lutter_map to draw precise polyline overlays directly on the map for clear visual awareness.
- **🛣️ Alternative Routes**: Visually suggests ways around congestion without forcing you into a strict navigation mode.

## 📸 Screenshots

*(Replace these placeholders with actual screenshots of your app)*
<div align="center">
  <img src="https://via.placeholder.com/250x500.png?text=Map+Radar+View" width="250" />
  <img src="https://via.placeholder.com/250x500.png?text=Traffic+Incidents" width="250" />
  <img src="https://via.placeholder.com/250x500.png?text=Route+Overview" width="250" />
</div>

## 🛠 Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (Cross-platform)
- **Maps Engine**: MapLibre GL / OpenStreetMap via lutter_map
- **Traffic & Geocoding**: 
  - [TomTom Traffic Incidents API](https://developer.tomtom.com/routing-api/documentation/routing/routing-service)
  - [OpenRouteService](https://openrouteservice.org/)
  - [Nominatim](https://nominatim.org/)
- **Backend & Analytics**: Firebase (Core, Firestore, Analytics)

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (≥ 3.0.0)
- Android Studio / Xcode
- API Keys:
  - TomTom Developers Account
  - OpenRouteService Account
- Firebase Project Setup

### Installation

1. **Clone the repository**
   `ash
   git clone https://github.com/yourusername/NaviJam.git
   cd NaviJam
   `

2. **Install Flutter dependencies**
   `ash
   flutter pub get
   `

3. **Configure Environment Variables**
   Create a .env file in the root of the project:
   `env
   TOMTOM_API_KEY=your_tomtom_key_here
   OPENROUTESERVICE_API_KEY=your_ors_key_here
   `

4. **Connect to Firebase**
   Make sure you have the FlutterFire CLI installed.
   `ash
   dart pub global activate flutterfire_cli
   flutterfire configure
   `

5. **Run the App**
   `ash
   flutter run
   `

## 🏗️ Project Structure

`	ext
lib/
├── config/          # API & Environment Configurations
├── models/          # Data Models (TrafficIncident, etc.)
├── screens/         # UI Screens (Map, Search, Jam List)
├── services/        # API Network Calls (TomTom, OSMR)
├── utils/           # Helper classes (GeoUtils bounding boxes)
├── widgets/         # Reusable UI Components
└── main.dart        # Application Entry Point
`

## ⚠️ Important Notes
- **API Rate Limits**: The free tier of TomTom allows 2,500 requests/day, and OpenRouteService limits to 2,000 requests/day. The app caches data and restricts the scanning radius to 15km to optimize API usage.
- **Traffic Types**: Internally configured to only flag incidents with a magnitude >= 2 (Moderate/Heavy) or type 8/10 (Closures) to reduce map clutter.

---
*Built with ❤️ using Flutter.*
