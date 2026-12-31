# Architecture

One Flutter codebase for Android and iOS. There is no backend.

| Folder | Role | May depend on |
| --- | --- | --- |
| `lib/content` | Exercises, areas, safety questions and tips, as typed constants in three languages | nothing |
| `lib/engine` | Pure Dart rules that build and adapt a program | `content` |
| `lib/services` | Device features: encrypted storage, reminders, voice | `content`, `engine` |
| `lib/ui` | Screens and widgets | everything above |

## Decisions

- **Content is code.** The compiler guarantees that each text exists in all three
  languages, and tests check that each exercise and question has a source.
- **The engine is deterministic.** The same answers always give the same session,
  which makes safety rules testable. It never invents exercises.
- **Data stays on the device.** Profile and history are health data, so they are
  encrypted at rest and never sent anywhere.
- **Images are bundled** so sessions work offline.
