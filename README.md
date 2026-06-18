# Peblo Story Buddy – Flutter Submission

A small AI Story Buddy experience built in Flutter. Pip the Robot reads a short story aloud using Text-to-Speech, then reveals a quiz generated from JSON data. The goal of this project was to focus on smooth state transitions, child-friendly interactions, and performance on mid-range Android devices.

---

## Demo Video

**Screen Recording:**
https://drive.google.com/file/d/1uCwicwI6J5cvyLX62CUHDq7QMetaqP0l/view?usp=drivesdk

The recording demonstrates:

* Story narration
* Quiz reveal after narration
* Wrong answer feedback (shake animation)
* Correct answer celebration (confetti)
* Retry and loading states

---

## Why Flutter?

I chose Flutter because it allows me to build a polished experience for both Android and iOS from a single codebase while maintaining strong performance on mid-range devices.

For this challenge, the most important part wasn't platform-specific code—it was managing the narration → quiz flow correctly, handling edge cases around audio playback, and delivering smooth interactions for children.

Flutter's widget system, Riverpod state management, and native TTS support through `flutter_tts` made it a practical choice for building this experience while keeping the implementation lightweight and maintainable.

---

## Features

* AI Story Buddy character (Pip)
* Native Text-to-Speech narration
* Loading and error handling
* Data-driven quiz rendering from JSON
* Smooth quiz reveal animation
* Shake animation on wrong answer
* Confetti celebration on correct answer
* Retry support
* Riverpod-based state management
* Tested and optimized for mid-range Android devices

---

## Project Structure

```text
lib/
├── models/
│   ├── app_status.dart
│   └── quiz_question.dart
│
├── services/
│   ├── tts_service.dart
│   └── quiz_service.dart
│
├── providers/
│   ├── story_buddy_provider.dart
│   └── story_buddy_state.dart
│
├── widgets/
│   ├── pip_buddy.dart
│   ├── story_card.dart
│   ├── read_story_button.dart
│   ├── quiz_card.dart
│   ├── quiz_status_card.dart
│   ├── success_celebration.dart
│   └── peblo_tokens.dart
│
├── screens/
│   └── story_buddy_screen.dart
│
└── main.dart

assets/
└── data/
    └── quiz_question.json

test/
└── story_buddy_test.dart
```

---

## State Management

The app uses Riverpod for state management.

A single `StoryBuddyNotifier` manages the complete story and quiz flow while exposing immutable `StoryBuddyState` objects to the UI.

### Narration State

```text
idle
 ↓
loading
 ↓
playing
 ↓
finished
```

or

```text
idle
 ↓
loading
 ↓
error
```

### Quiz State

```text
hidden
 ↓
loading
 ↓
answering
 ↓
correct
```

or

```text
hidden
 ↓
loading
 ↓
error
```

Widgets react to state changes through Riverpod providers, keeping business logic separate from presentation.

---

## Audio → Quiz Transition

When the user taps **Read Me a Story**:

1. Narration enters loading state.
2. TTS playback starts.
3. Narration status changes to playing.
4. When playback completes, narration status becomes finished.
5. Quiz JSON is loaded.
6. Quiz appears using `AnimatedSwitcher`.

The UI never manually checks whether audio has finished. It simply reacts to the current state exposed by the notifier.

---

## Data-Driven Quiz Engine

The quiz is rendered entirely from JSON.

Example payload:

```json
{
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue"
}
```

Options are generated dynamically using:

```dart
List.generate(question.options.length, ...)
```

Because of this:

* 2 options work
* 3 options work
* 4 options work
* 5 options work

No widget code changes are required when the backend sends a different number of options.

The model also validates incoming JSON and moves the quiz into an error state if malformed data is received.

---

## Audio Loading & Failure Handling

The app includes explicit handling for real-world TTS failures.

### Loading

* Button disabled
* Progress indicator shown
* Multiple taps prevented

### Playing

* Visual feedback shown to the user
* Story remains highlighted

### Failure

* Friendly error message displayed
* Retry option available
* App never hangs or crashes

TTS completion, cancellation, and error callbacks are wrapped into a single completion flow so the notifier always receives a clear result.

A timeout safeguard is also included to avoid indefinite loading if the platform TTS engine fails to respond.

---

## Wrong Answer Feedback

When a child selects the wrong answer:

* Option shakes horizontally
* User can immediately try again
* Quiz remains active

The screen never locks after an incorrect answer.

---

## Success State

When the correct answer is selected:

* Confetti animation plays
* Pip enters a happy state
* Success message is displayed

This provides a clear reward moment for the child.

---

## Caching Approach

### Current Submission

The quiz data is bundled as a local JSON asset.

Flutter automatically caches loaded assets through the asset bundle system, so no additional caching layer is necessary for this challenge.

### Production Approach

If backed by a real API:

#### Quiz Data

* Cache using Hive or SharedPreferences
* Key by Story ID
* Cache-first strategy
* Background refresh

#### Remote TTS Audio

If using ElevenLabs:

* Store generated audio files locally
* Key by Story Text + Voice ID hash
* Reuse existing files
* Apply a simple LRU cleanup policy

This would improve startup speed and support offline playback.

---

## Testing

Unit tests cover:

* Quiz JSON parsing
* Riverpod notifier state transitions
* Success path
* Failure path
* Retry behaviour
* Variable option counts

Because business logic is isolated inside Riverpod notifiers and services, state behaviour can be tested independently without relying on UI widgets.

---

## Performance Profiling

### Frame Timing Results

![Performance Profile](screenshots/performance_profile.png)

Profiling was performed using Flutter DevTools in profile mode on a physical Android device.

### What Was Measured

* Story narration flow
* Quiz reveal animation
* Wrong answer shake animation
* Success confetti animation

### Results

* Average frame rate: ~58 FPS
* No significant frame drops during quiz transitions
* No visible jank during shake or confetti animations
* UI and raster times remained comfortably below the frame budget for most frames

### Optimizations Performed

* Reduced confetti particle count
* Lightweight CustomPaint character
* Limited widget rebuild scope
* Local JSON-based quiz loading
* Lightweight animations optimized for mid-range Android devices

---

## AI Usage & Engineering Judgment

AI tools were used for brainstorming architecture and reviewing implementation approaches.

However, all final implementation decisions were manually reviewed, tested, and adjusted where necessary.

### One Suggestion I Rejected

An early version tracked wrong answers using a boolean flag.

I replaced it with an incrementing counter because a boolean cannot reliably retrigger consecutive shake animations when multiple wrong answers are selected back-to-back.

### What Didn't Work Initially

My first implementation assumed `flutter_tts.speak()` completed when narration finished.

After reviewing the package behavior, I discovered it only indicates that speech started.

The implementation was updated to rely on completion callbacks instead, ensuring the quiz appears only after narration has actually finished.

---

## Dependencies

```yaml
flutter_riverpod: ^2.6.1
flutter_tts: ^4.0.2
confetti: ^0.7.0
```

---

## Getting Started

Clone the repository:

```bash
git clone <repository-url>
cd peblo_story_buddy
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Run tests:

```bash
flutter test
```

---

## Future Improvements

* Real backend integration
* Multiple stories
* Story history
* ElevenLabs integration
* Offline audio playback
* More expressive character animations
* Analytics and progress tracking

---
```
