# birdsong

Uses BirdNET+ V3.0 : [Apache License 2.0](https://zenodo.org/records/24362980)

Demo video - birdsong\mpx.mp4 -
[Drive link](https://drive.google.com/file/d/10PIKE9mCV9Xs99YfsGr3UHBylwQaYeDp/view?usp=sharing)

## App Pitch

BirdSong is a Flutter mobile application that records bird vocalizations and automatically identifies bird species using on-device machine learning. Users can capture birdsong in the field, receive bird species predictions powered by BirdNET, and maintain a personal library of recordings synchronized with Firebase.BirdSong helps birdwatchers, nature enthusiasts, and researchers identify birds by sound alone.

Instead of manually comparing bird calls, users can record a bird vocalization with a single tap. The application processes the audio locally using the BirdNET machine learning model and presents likely species matches ranked by confidence. Recordings are stored locally and uploaded to Firebase, allowing users to build a searchable history of bird encounters.

---

## Screenshots

### Home Screen

![Static dashboard](./readme_assets/deadmic.png)

The main dashboard displays all previously recorded bird sounds and their identification results.

### Recording Mode

![Live dashboard](./readme_assets/hotmic.png)

The animated microphone button indicates active audio recording.

---

## Technologies Used

### TensorFlow Lite
Used for running the BirdNET machine learning model directly on the device.

### BirdNET
Pretrained bird sound classification model used to identify bird species from audio recordings.

### Firebase
Used for cloud storage and synchronization of wav files and metadata.

---

## Architecture

The application follows the Model-View-ViewModel (MVVM) architecture.

### MVVM Diagram

```text
┌─────────────────────┐
│       Views         │
│─────────────────────│
│ HomeScreen          │
│ RecordingTile       │
└──────────┬──────────┘
           │
┌─────────────────────┐
│     ViewModels      │
│─────────────────────│
│ RecordingVm         │
└──────────┬──────────┘
           │
┌─────────────────────────────────┐
│            Services             │
│─────────────────────────────────│
│ AudioService                    │
│ BirdLabelService                │
│ BirdNetWorker                   │
│ WavAudioReader                  │
│ LocalStore                      │
└──────────┬──────────────────────┘
           │
┌─────────────────────────────────┐
│             Models              │
│─────────────────────────────────│
│ Recording                       │
│ BirdIdentification              │
└──────────┬──────────────────────┘
           │
┌─────────────────────────────────┐
│      External Dependencies      │
│─────────────────────────────────│
│ TensorFlow Lite (BirdNET)       │
│ Firebase Firestore              │
│ Firebase Storage                │
│ Microphone                      │
└─────────────────────────────────┘
```

---

## Project Structure

```text
lib/
├── models/
│   └── bird_identification.dart
│
├── services/
│   ├── audio_service.dart
│   ├── bird_label_service.dart
│   ├── birdnet_worker.dart
│   └── wav_audio_reader.dart
│
├── storage/
│   └── local_store.dart
│
├── ui/
│   ├── home_screen.dart
│   └── recording_tile.dart
│
├── viewmodels/
│   └── recording_vm.dart
│
├── app.dart
├── main.dart
└── models.dart
```

---

## Dependencies

Dependencies in `pubspec.yaml`. Install with `flutter pub get`

---

## Build Instructions

### Prerequisites

- Flutter SDK 3.x+
- Dart SDK
- Android Studio or VS Code
- Firebase project configured
- Android or iOS device/emulator (note. tested with android emulator)

### Setup

Clone the repository:

```bash
git clone <repository-url>
cd birdsong
```

Install packages:

```bash
flutter pub get
```

Generate Firebase configuration files using FlutterFire:

```bash
flutterfire configure
```

Run the application:

```bash
flutter run
```

### Assets Required

The following assets must exist (retrievable from the BirdNET link at the start of the readme):

```text
assets/models/birdnet.tflite
assets/models/labels.csv
```

These assets are reskinned versions of these files:
BirdNET+_V3.0_Global_12K_FP16_pruned.tflite

BirdNET+_V3.0_Global_12K_Labels.xlsx

