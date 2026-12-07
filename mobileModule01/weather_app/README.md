# weather_app

This is the first steps for a Flutter weather application built with Material 3, featuring tabbed navigation, search, geolocation, and theme switching.

## 📱 Overview

This is a learning project structured around three weather views — **Currently**, **Today**, and **Weekly** — navigable via tabs with both tap and swipe gestures. The app includes a search bar with live suggestions, a geolocation button, and a light/dark theme toggle.

## ✨ Features

- **Tabbed navigation** with `TabBar` + `TabBarView` (tap and swipe work)
- **Search with suggestions** via `SearchAnchor` + `SearchBar`
- **Geolocation button** (placeholder — currently displays "Geolocation")
- **Theme toggle** (sun/moon) with animated icon transition
- **System theme detection** on startup
- **Responsive layout** adapted for both mobile and desktop/web
- **Material 3** color scheme generated from a seed color (`#bb86fc`)

## 🧱 Project Structure

```
lib/
├── main.dart          # App entry point, theme management, home scaffold
├── currently.dart     # "Currently" tab content
├── today.dart         # "Today" tab content
└── weekly.dart        # "Weekly" tab content
```

### Key classes

| Class | Responsibility |
|---|---|
| `MyApp` | Owns `ThemeMode`, builds `MaterialApp`, wires theme callbacks |
| `MyHomePage` | Stateless widget receiving theme props |
| `_MyHomePageState` | Owns `TabController`, `SearchController`, and `_city` state |
| `Tabs` | Small data class bundling label, icon, and content widget |

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.x or later)
- Dart 3.x

### Run

```bash
flutter pub get
flutter run -d chrome   # web
flutter run             # default device
```

### Analyze

```bash
flutter analyze
```

## 🧠 Architecture Notes

### Theme handling

`_MyAppState` initializes `_themeMode` from the **platform brightness** in `initState`, so the toggle button reflects the correct state from the first frame. This avoids the "first tap does nothing" issue that appears when starting from `ThemeMode.system` while still needing a concrete value to render the icon.

### Tab navigation

A single `TabController` (created in `initState`, disposed in `dispose`) drives both `TabBar` and `TabBarView`. They share it, which is what makes swipe and tap stay in sync — `NavigationBar` would require manual index management and wouldn't support swipe.

`vsync: this` requires `SingleTickerProviderStateMixin`, which supplies the `Ticker` that the internal `AnimationController` needs to animate tab transitions.

### Search

A `SearchController` is created as a plain `final` field (no `vsync` needed) and passed to `SearchAnchor`. This gives explicit control over:

- `openView()` when the user taps or types
- `closeView(value)` on submit and on suggestion selection

Both `SearchBar.onSubmitted` (desktop, inline field) and `SearchAnchor.viewOnSubmitted` (mobile/overlay field) are wired up, because `SearchAnchor` renders **two different `TextField`s** depending on the layout. Missing one means Enter silently does nothing on the other platform.

`shrinkWrap: true` + `viewConstraints` keep the suggestion overlay from covering the screen when only a few items match.

### State

`_city` lives in `_MyHomePageState` and is passed down to `Currently`, `Today`, and `Weekly` as constructor arguments. The `_tabs` getter rebuilds the tab list on each `build`, so a `setState(() => _city = …)` propagates the new value to all three tabs.

`Currently`, `Today`, and `Weekly` are `StatelessWidget`s that read `city` in `build()` — that's what makes them react to changes.

## 🔌 Known Limitations

- **Geolocation is a placeholder.** The button currently sets `_city = "Geolocation"` instead of querying the real location.
- **No weather data.** Tabs only display the tab name plus the selected city/label.
- **Search suggestions are static.** The list is hardcoded (`Barcelona`, `Madrid`, `Paris`, `London`); no network request is made.
- **No persistence.** Selected city and theme reset on reload.

## 🗺️ Roadmap

- [ ] Integrate `geolocator` for real location lookup
- [ ] Fetch weather data from an API (OpenWeatherMap, WeatherAPI, etc.)
- [ ] Persist theme and last city (`shared_preferences`)
- [ ] Debounce search input before filtering
- [ ] Add loading and error states
- [ ] Add unit and widget tests

## 🧩 Widgets Used

| Widget | Purpose |
|---|---|
| `MaterialApp` | App shell, theming |
| `Scaffold` | Page layout |
| `AppBar` | Top bar with search and actions |
| `SearchAnchor` / `SearchBar` | Search with suggestions |
| `TabBar` / `TabBarView` | Tab navigation and content |
| `BottomAppBar` | Hosts the `TabBar` |
| `AnimatedSwitcher` + `RotationTransition` | Theme icon animation |
| `Tooltip` | Accessibility hints on icon buttons |

## 📄 License

This is a personal learning project. No license specified.