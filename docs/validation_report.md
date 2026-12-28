# Validation report

Version 0.0.1, checked on 28 December 2026 with Flutter 3.47.5, Dart 3.13.4 and
Xcode 27.2 on an Apple silicon Mac.

| Check | Result |
| --- | --- |
| Formatting | No changes needed |
| `flutter analyze`, package and example | No issues |
| Unit, widget and regression tests | 257 passed |
| Golden tests | 31 passed |
| Example app tests | 6 passed |
| Line coverage, whole package | 96.6% (5305 of 5494 lines) |
| `dart doc --dry-run` | No warnings |
| Dart code in the guides | All 72 examples compile |

Coverage excludes golden tests. The core, extensions, formatters, models,
utilities and controllers folders are at 100%; timezone is at 98.9%.

## Platforms

| Platform | Build | Run |
| --- | --- | --- |
| Android | Debug APK | Not run |
| iOS | Simulator, debug | All 5 integration journeys passed on an iPad mini simulator (iOS 27.0) |
| Web | Release | Not run |
| macOS | Release | 3 of 5 journeys passed; one failed because of an error in the test, since fixed, and one was cut short. Not repeated. |
| Windows | Release, in CI | Not run |
| Linux | Release, in CI | Not run |

CI builds all six platforms. Golden tests ignore faint differences on the edges of
text, because machines draw it slightly differently. See [Testing](testing.md).

## Not checked

- Physical devices.
- iPhone: a run on an iPhone 18 Pro simulator (iOS 27.2) stopped before the first
  test, while the disk was filling up. The cause was not confirmed.
- Frame rates and memory use.
- Manual use with VoiceOver, TalkBack or other assistive technology.
- Flutter versions other than 3.47.5.
- Review of the Khmer text by a native speaker.
