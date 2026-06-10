# Conquer - Risk Remake

Conquer is a remake of the famous board game "Risk". Play gainst bots or other players.

## Install

Download `conquer.apk` on your phone or build it from scratch with flutter toolkit from source code in `code/` folder.

## Authors

- Simon Gardier
- Lei Yang
- Marzouk Ouro-Gomma

### Dev

#### Packages to test

- <https://pub.dev/documentation/augmented_reality_plugin/latest/>
- <https://pub.dev/documentation/native_ar_viewer/latest/>
- <https://pub.dev/packages/ar_flutter_plugin>

#### Good practices

- DevTools: <https://youtu.be/_EYk-E29edo>
- Logging (instead of prints): <https://docs.flutter.dev/testing/code-debugging#add-logging-to-your-application>
- States management: <https://riverpod.dev/> (Or Provider? But Riverpod seems more modern and complete)
- DevTools: <https://docs.flutter.dev/tools/devtools>

#### Commands

- Run natively: `flutter run`
- Run on the web: `flutter run -d chrome`
- Run on a VM: `flutter run -d emulator-xxxx`
- Run on a an Android device (connected in USB): `flutter run -d <device_id>`
  - See [this page](https://medium.com/@fyattani/how-to-set-up-your-physical-device-to-run-your-flutter-project-in-vscode-019a5fc7b71e) to enable development on your Android device.
- Check available devices: `flutter devices`
- Add `--release` for release mode

- Build apk: `flutter build apk --target-platform=android-arm64`
- Add `--analyze-size` to analyze it with DevTools
