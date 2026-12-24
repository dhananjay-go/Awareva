import 'package:awareva_app/models/quiz_questions.dart';
import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/utils/progress.dart';
import 'package:awareva_app/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mock quiz set: three questions for `demo`, one for `other`, none for
/// `missing`.
const List<QuizQuestion> _mockQuizzes = <QuizQuestion>[
  QuizQuestion(
    id: 'demo-q1',
    topicID: 'demo',
    question: 'Question 1?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 0,
    explanation: 'Explanation 1.',
  ),
  QuizQuestion(
    id: 'demo-q2',
    topicID: 'demo',
    question: 'Question 2?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 1,
    explanation: 'Explanation 2.',
  ),
  QuizQuestion(
    id: 'demo-q3',
    topicID: 'demo',
    question: 'Question 3?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 2,
    explanation: 'Explanation 3.',
  ),
  QuizQuestion(
    id: 'other-q1',
    topicID: 'other',
    question: 'Other question?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 3,
    explanation: 'Other explanation.',
  ),
];

/// In-memory [AppStorage] fake so tests exercise [AppState] without touching
/// real persisted storage.
class _FakeAppStorage extends AppStorage {
  _FakeAppStorage({Set<String>? bookmarks, Map<String, int>? bestScores})
    : bookmarks = <String>{...?bookmarks},
      bestScores = <String, int>{...?bestScores};

  final Set<String> bookmarks;
  final Map<String, int> bestScores;

  @override
  Future<Set<String>> loadBookmarks() async => Set<String>.of(bookmarks);

  @override
  Future<Map<String, int>> loadBestScores() async =>
      Map<String, int>.of(bestScores);

  @override
  Future<void> saveBookmarks(Iterable<String> ids) async {
    bookmarks
      ..clear()
      ..addAll(ids);
  }

  @override
  Future<void> saveBestScores(Map<String, int> scores) async {
    bestScores
      ..clear()
      ..addAll(scores);
  }
}

Future<AppState> _mockedState({
  Set<String>? bookmarks,
  Map<String, int>? bestScores,
}) async {
  final state = AppState(
    storage: _FakeAppStorage(bookmarks: bookmarks, bestScores: bestScores),
  );
  await state.load();
  return state;
}

void main() {
  group('getQuizPercentage', () {
    test('returns rounded percentages', () {
      expect(getQuizPercentage(0, 5), 0);
      expect(getQuizPercentage(1, 5), 20);
      expect(getQuizPercentage(3, 5), 60);
      expect(getQuizPercentage(5, 5), 100);
      expect(getQuizPercentage(2, 3), 67);
      expect(getQuizPercentage(1, 3), 33);
      expect(getQuizPercentage(1, 6), 17);
      expect(getQuizPercentage(5, 6), 83);
      expect(getQuizPercentage(3, 7), 43);
    });

    test('handles zero, negative and out-of-range inputs', () {
      expect(getQuizPercentage(3, 0), 0);
      expect(getQuizPercentage(3, -2), 0);
      expect(getQuizPercentage(-1, 5), 0);
      expect(getQuizPercentage(7, 5), 100);
      expect(getQuizPercentage(-2, -3), 0);
    });
  });

  group('formatScore', () {
    test('formats score over total', () {
      expect(formatScore(3, 5), '3/5');
      expect(formatScore(0, 0), '0/0');
      expect(formatScore(5, 5), '5/5');
      expect(formatScore(4, 6), '4/6');
    });

    test('clamps negative and out-of-range inputs', () {
      expect(formatScore(-2, 5), '0/5');
      expect(formatScore(9, 5), '5/5');
      expect(formatScore(2, -1), '0/0');
      expect(formatScore(2, 0), '0/0');
    });
  });

  group('getTopicQuestionCount', () {
    test('counts only questions belonging to the topic', () {
      expect(getTopicQuestionCount('demo', _mockQuizzes), 3);
      expect(getTopicQuestionCount('other', _mockQuizzes), 1);
      expect(getTopicQuestionCount('missing', _mockQuizzes), 0);
      expect(getTopicQuestionCount('demo', const <QuizQuestion>[]), 0);
    });
  });

  group('getTopicBestScore', () {
    test('returns null until a score has been recorded', () async {
      final state = await _mockedState();

      expect(getTopicBestScore('demo', state), isNull);

      await state.setBestScore('demo', 2);
      expect(getTopicBestScore('demo', state), 2);

      // Lower scores do not replace the recorded best score.
      await state.setBestScore('demo', 1);
      expect(getTopicBestScore('demo', state), 2);
    });

    test('returns zero when a zero score was recorded', () async {
      final state = await _mockedState();
      await state.setBestScore('demo', 0);

      expect(getTopicBestScore('demo', state), 0);
    });

    test('reads scores restored from storage', () async {
      final state = await _mockedState(bestScores: <String, int>{'demo': 2});

      expect(getTopicBestScore('demo', state), 2);
      expect(getTopicBestScore('other', state), isNull);
    });
  });

  group('getTopicStatus', () {
    test('returns No quiz when the topic has no questions', () async {
      final state = await _mockedState();

      expect(getTopicStatus('missing', state, _mockQuizzes), topicStatusNoQuiz);
      expect(
        getTopicStatus('demo', state, const <QuizQuestion>[]),
        topicStatusNoQuiz,
      );
    });

    test('returns Not started when there is no score', () async {
      final state = await _mockedState();

      expect(
        getTopicStatus('demo', state, _mockQuizzes),
        topicStatusNotStarted,
      );
    });

    test(
      'returns Not started for a zero score or another topic score',
      () async {
        final zeroScoreState = await _mockedState(
          bestScores: <String, int>{'demo': 0},
        );
        final otherTopicState = await _mockedState(
          bestScores: <String, int>{'other': 1},
        );

        expect(
          getTopicStatus('demo', zeroScoreState, _mockQuizzes),
          topicStatusNotStarted,
        );
        expect(
          getTopicStatus('demo', otherTopicState, _mockQuizzes),
          topicStatusNotStarted,
        );
      },
    );

    test('returns In progress for a partial best score', () async {
      final state = await _mockedState();
      await state.setBestScore('demo', 1);
      expect(
        getTopicStatus('demo', state, _mockQuizzes),
        topicStatusInProgress,
      );

      await state.setBestScore('demo', 2);
      expect(
        getTopicStatus('demo', state, _mockQuizzes),
        topicStatusInProgress,
      );
    });

    test(
      'returns Completed when every question is answered correctly',
      () async {
        final state = await _mockedState();
        await state.setBestScore('demo', 3);

        expect(
          getTopicStatus('demo', state, _mockQuizzes),
          topicStatusCompleted,
        );
      },
    );

    test('returns Completed for a score above the question count', () async {
      final state = await _mockedState(bestScores: <String, int>{'demo': 5});

      expect(getTopicStatus('demo', state, _mockQuizzes), topicStatusCompleted);
    });

    test('counts only questions belonging to the topic', () async {
      final state = await _mockedState();
      await state.setBestScore('other', 1);

      expect(
        getTopicStatus('other', state, _mockQuizzes),
        topicStatusCompleted,
      );
      expect(
        getTopicStatus('demo', state, _mockQuizzes),
        topicStatusNotStarted,
      );
    });

    test('uses mocked app state restored from storage', () async {
      final inProgress = await _mockedState(
        bestScores: <String, int>{'demo': 2},
      );
      final completed = await _mockedState(
        bestScores: <String, int>{'demo': 3},
      );

      expect(
        getTopicStatus('demo', inProgress, _mockQuizzes),
        topicStatusInProgress,
      );
      expect(
        getTopicStatus('demo', completed, _mockQuizzes),
        topicStatusCompleted,
      );
    });

    test('bookmarks do not change the status', () async {
      final bookmarkedOnly = await _mockedState(bookmarks: <String>{'demo'});
      expect(
        getTopicStatus('demo', bookmarkedOnly, _mockQuizzes),
        topicStatusNotStarted,
      );

      final bookmarkedCompleted = await _mockedState(
        bookmarks: <String>{'demo'},
        bestScores: <String, int>{'demo': 3},
      );
      expect(
        getTopicStatus('demo', bookmarkedCompleted, _mockQuizzes),
        topicStatusCompleted,
      );
    });

    test('does not modify the app state or quiz list', () async {
      final state = await _mockedState(bestScores: <String, int>{'demo': 2});
      final quizzes = List<QuizQuestion>.of(_mockQuizzes);

      expect(getTopicStatus('demo', state, quizzes), topicStatusInProgress);
      expect(state.bestScores, <String, int>{'demo': 2});
      expect(state.bookmarkedTopicIds, isEmpty);
      expect(quizzes, _mockQuizzes);
    });
  });
}
