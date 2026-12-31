# Testing Guide

Run static analysis and unit tests from `D:\awareva\greatest-main\Source-Code`:

```powershell
flutter analyze
flutter test
```

Test suites:
- `test/progress_utils_test.dart`: Unit tests for `ProgressUtils`.
- `test/models_test.dart`: JSON serialization tests for `Topic`, `QuizQuestion`, and `UserProfile`.
- `test/sample_data_test.dart`: Validation tests for legal topics and MCQ quiz questions.
