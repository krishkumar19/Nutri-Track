# NutriTrack AI

NutriTrack is a modern Flutter application designed to be a smart diet planner with integrated health sensor tracking. 

## Features
- **Personalized Planning**: Tailored recommendations and food tracking.
- **Sensor Integration**: Connects with device pedometers to track your daily steps automatically.
- **Progress Tracking**: Visualize your BMI, weight trends, and daily calorie balance over time with beautiful interactive charts.
- **Neon Glass UI**: A sleek, modern user interface built using frosted glass and glowing neon design principles.

## Getting Started

To run this project locally, ensure you have the Flutter SDK installed.

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/nutritrack.git
   ```
2. Navigate to the project directory:
   ```bash
   cd nutritrack
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the application:
   ```bash
   flutter run
   ```

## Requirements
- Flutter SDK `>=3.0.0 <4.0.0`
- Android Studio or VS Code
- A physical Android device or emulator (Pedometer sensor testing requires a physical device)

## Permissions
This application requires the `ACTIVITY_RECOGNITION` permission on Android to track steps accurately in the background. Ensure permissions are granted when prompted on first launch.

## Dependencies Used
- `image_picker`
- `firebase_core`, `firebase_auth`, `cloud_firestore`
- `pedometer`, `permission_handler`
- `fl_chart`, `intl`
