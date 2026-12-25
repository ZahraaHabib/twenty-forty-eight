# 2048

This is a simple puzzle game made with Flutter. The goal is to combine matching
numbered tiles until you make a tile worth 2048.

## How to play

- Swipe up, down, left, or right to move the tiles.
- Matching tiles combine into one tile, and your score increases.
- A new tile appears after each move that changes the board.
- Restart the game with the **Restart** button.
- Your best score is saved on your device.

## Screenshots

### Gameplay

<img src="screenshots/gameon.png" alt="2048 gameplay showing the board and scores" width="220">

### Game over

<img src="screenshots/gameover.png" alt="Game over screen with the final score and restart button" width="220">

## Run the app

1. Start an Android emulator.
2. Open a terminal in the project folder and run:

   ```sh
   flutter pub get
   flutter devices
   flutter run -d <device-id>
   ```

   Replace `<device-id>` with the Android emulator ID shown by `flutter devices`.
   Press `q` in the terminal to stop the app.

## Project information

- Built with Flutter and Dart.
- The game runs on a 4×4 board.
- The app has been run on an Android emulator.
- iOS has not yet been tested.

## Project structure

```text
lib/
  main.dart             App entry point
  app.dart              App setup and theme
  models/               Game rules and board state
  screens/              Game screen
  services/             Best-score storage
  widgets/              Board, tiles, and score display
test/                   Game and screen tests
android/                Android app files
ios/                    iOS app files
```
