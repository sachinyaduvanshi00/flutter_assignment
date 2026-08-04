# Flutter Assignment – WebView Integration

A Flutter Android application that loads and runs two web-based simulations inside a WebView without requiring an internet connection.

## Features

* Displays two available simulations on the home screen.
* Loads simulation content inside a Flutter WebView.
* Copies bundled web files to application-private local storage.
* Serves local files through a loopback HTTP server.
* Supports HTML, CSS, JavaScript, images, audio and 3D model files.
* Supports HTTP byte-range requests for media and model assets.
* Works without Wi-Fi or mobile data.
* Includes loading, retry and error states.
* Prevents navigation to external websites.
* Handles Android back navigation and WebView history.
* Includes unit tests for path validation and byte-range parsing.

## Available Simulations

1. Balancing Act
2. Respiratory System Explorer

## Project Structure

```text
lib/
├── main.dart
├── app/
│   └── offline_simulations_app.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   └── theme/
│       └── app_theme.dart
└── features/
    └── simulations/
        ├── data/
        │   └── simulation_catalog.dart
        ├── models/
        │   └── simulation_item.dart
        ├── screens/
        │   ├── simulation_home_screen.dart
        │   └── simulation_webview_screen.dart
        ├── services/
        │   ├── byte_range.dart
        │   ├── byte_range_parser.dart
        │   ├── content_type_resolver.dart
        │   ├── local_simulation_server.dart
        │   ├── path_validator.dart
        │   └── simulation_asset_service.dart
        └── widgets/
            ├── simulation_card.dart
            ├── simulation_error_view.dart
            └── simulation_loading_view.dart
```

## Simulation Assets

The simulation files are stored inside:

```text
assets/simulations/
```

Expected asset structure:

```text
assets/
└── simulations/
    ├── balancing_act.html
    └── respiratory_system/
        ├── index.html
        ├── css/
        ├── js/
        ├── assets/
        ├── audio/
        └── models/
```

The internal folder structure of the respiratory simulation must remain unchanged because its HTML files load CSS, JavaScript, audio and 3D assets using relative paths.

## How Offline Loading Works

The web simulations are bundled as Flutter assets.

When the application starts:

1. The simulation assets are copied to the application's private support directory.
2. A content-version marker prevents unnecessary copying on every launch.
3. A local HTTP server starts on the IPv4 loopback interface.
4. The selected simulation entry point is loaded through the local server.
5. The WebView displays the simulation and loads its related local resources.

A loopback HTTP server is used instead of directly loading a `file://` URL because the simulations contain multiple dependent resources, including JavaScript modules, audio and 3D model files.

The application does not require an external internet connection.

## Requirements

* Flutter SDK 3.41.6
* Dart SDK 3.11.4
* Android SDK
* Android Studio or Visual Studio Code
* Android emulator or physical Android device

## Development Environment

```text
Flutter: 3.41.6
Dart: 3.11.4
DevTools: 2.54.2
Channel: stable
```

## Setup Instructions

Clone or extract the project and open the project directory:

```bash
cd flutter_assignment
```

Install dependencies:

```bash
flutter pub get
```

Format the source code:

```bash
dart format lib test
```

Run static analysis:

```bash
flutter analyze
```

Run the application:

```bash
flutter run
```

## Build APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

On Windows:

```text
build\app\outputs\flutter-apk\app-release.apk
```

## Android Configuration

The application requires the following permission in:

```text
android/app/src/main/AndroidManifest.xml
```

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

The permission is used for communication between the WebView and the local loopback HTTP server.

The application also allows local cleartext HTTP traffic:

```xml
<application
    android:usesCleartextTraffic="true">
```

No external or public storage permission is required because the simulation files are copied to the application's private support directory.

## WebView Configuration

The application uses:

* `WebViewController`
* `NavigationDelegate`
* `WebViewWidget`
* JavaScript unrestricted mode
* Local navigation filtering
* Android media playback configuration
* Loading progress handling
* Main-frame error handling
* Reload support
* WebView back-history handling

External navigation is blocked. Only URLs served through the local loopback server are allowed.

## HTTP Server Support

The local server supports the following file types:

* HTML
* CSS
* JavaScript
* JSON
* SVG
* PNG
* JPG and JPEG
* WebP
* GIF
* MP3
* WAV
* GLB
* GLTF
* WASM
* WOFF
* WOFF2

The server also supports HTTP byte-range requests. This is useful for audio files and 3D model resources that may be loaded partially by the WebView.

## Error Handling

The application handles:

* Missing simulation assets
* Asset extraction failures
* Invalid local file paths
* Missing requested files
* Local server failures
* WebView loading errors
* Retry actions
* Simulation reload
* Safe shutdown of the local server

## Testing

Unit tests are included for:

* Path traversal validation
* Valid relative file paths
* Explicit byte ranges
* Open-ended byte ranges
* Suffix byte ranges
* Invalid byte ranges

Run tests with:

```bash
flutter test
```

## Manual Testing Checklist

Before submission, verify the following:

* The application installs successfully.
* Both simulation cards appear on the home screen.
* Balancing Act opens correctly.
* Respiratory System Explorer opens correctly.
* JavaScript interactions work.
* CSS and images load correctly.
* Respiratory 3D model loads correctly.
* Audio works after user interaction.
* Reload button works.
* Android back button works correctly.
* WebView history is handled before closing the screen.
* External links do not open inside the WebView.
* The app works with Wi-Fi and mobile data disabled.
* No crash occurs when repeatedly opening and closing simulations.
* The release APK builds successfully.

## Assumptions

* The supplied simulation ZIP contains trusted files.
* The simulation files are not modified after being bundled into the application.
* The original internal folder structure is preserved.
* The application is intended for Android only.
* The simulations are responsible for their own responsive layout.
* The local HTTP server remains active only while the application is running.
* App-private storage is sufficient for storing extracted simulation files.
* No external backend or internet API is required.

## Known Limitations

* The application currently targets Android only.
* External websites are intentionally blocked.
* Simulation content updates require updating the bundled assets and incrementing the local content version.
* WebView rendering may vary slightly depending on the Android System WebView version installed on the device.

## Dependencies

Main packages used:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  path_provider: ^2.1.5
  webview_flutter: ^4.14.1
  webview_flutter_android: ^4.13.0
```

## Submission Files

The final submission should include:

* Complete Flutter source code
* Release or debug APK
* README file
* Bundled simulation assets

## Author

Developed as part of the Flutter WebView Integration assignment.
