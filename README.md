# FogVision AI

Android-first driving visibility assistant starter with a small browser preview.

## Run the localhost preview

Requires Node.js 18 or later. From the repository root:

```powershell
node web/serve.mjs
```

Open <http://localhost:5178/>. The preview uses the browser's camera and GPS
only after the user taps the matching control. Camera frames stay in the page
and are not recorded or uploaded. The contrast and night controls only change
the displayed image; they are not an AI dehazing model.

## Deploy on Vercel

`vercel.json` sets `web/` as the static output directory, so the preview's
`index.html` becomes the deployment homepage. A root `index.html` is also
included as a fallback entry that opens `/web/index.html` when Vercel uses the
repository root without the output-directory setting. Pushes to the connected
GitHub production branch should start a new deployment.

## Run the Android app

Requires Flutter 3.44 or later, Dart 3.12 or later, Android Studio, and an
Android 7.0+ device or emulator. Generate the Android platform shell once:

```powershell
./tool/bootstrap_android.ps1
flutter pub get
flutter run
```

The bootstrap script adds camera and foreground location permissions and sets
Android minSdk to 24. The app asks for camera permission when the live camera
opens and location permission only after **Check** is tapped. It does not
request microphone access or background location.

## Included

- Dark automotive dashboard and real device camera preview.
- Camera switching, permission and error handling, and lifecycle disposal.
- Original and contrast-assist views, intensity control, and basic night display
  adjustment.
- Foreground GPS status check.
- Browser preview with a real `getUserMedia` camera and geolocation flow.
- Clear status that Maps and weather integrations are not configured.

## Next modules

- Replace the display contrast matrix with a validated on-device dehazing model
  and an insufficient-visibility state.
- Add Google Maps and a weather provider after their API keys and app setup are
  available.
- Add object detection only with a validated on-device model and measured
  latency. Do not report distance without suitable sensor data.

## Safety

Use the camera preview only while parked. Contrast changes can hide detail and
cannot recover information obscured by dense fog. Follow safe driving practices
and stop safely when visibility is inadequate.
