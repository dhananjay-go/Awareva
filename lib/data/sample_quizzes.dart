import '../models/quiz_questions.dart';

/// Built-in multiple-choice questions for the sample topics.
///
/// Each question references a `Topic.id` from `sample_topics.dart` and has
/// exactly four options, a zero-based [QuizQuestion.correctIndex], and a short
/// explanation shown after the answer is revealed.
const List<QuizQuestion> sampleQuizQuestions = <QuizQuestion>[
  QuizQuestion(
    id: 'workspace-safety-q1',
    topicID: 'workspace-safety',
    question:
        'What is the best first step if you notice a safety hazard at work?',
    options: <String>[
      'Ignore it and hope someone else deals with it',
      'Report it through the workplace safety or grievance channel and keep a '
          'record',
      'Wait until an accident happens before telling anyone',
      'Post about it on social media instead of informing the workplace',
    ],
    correctIndex: 1,
    explanation:
        'Reporting a hazard promptly through the proper channel, and keeping a '
        'written record of the report, helps the employer fix the problem and '
        'protects workers from harm.',
  ),
  QuizQuestion(
    id: 'online-rights-q1',
    topicID: 'online-rights',
    question:
        'What is the most appropriate response to threatening messages you '
        'receive online?',
    options: <String>[
      'Reply angrily with personal details to intimidate the sender',
      'Delete all messages immediately and tell no one',
      'Save evidence such as screenshots, links and dates, then report the '
          'account to the platform and authorities if needed',
      'Forward the messages to classmates as a joke',
    ],
    correctIndex: 2,
    explanation:
        'Preserving evidence before blocking or reporting is important. '
        'Platforms and cybercrime authorities can act more effectively when '
        'they have clear records of the messages and the accounts involved.',
  ),
  QuizQuestion(
    id: 'consumer-protection-q1',
    topicID: 'consumer-protection',
    question:
        'Which document is most useful when complaining about a defective '
        'product?',
    options: <String>[
      'The original invoice or bill and any warranty documents',
      'A screenshot of an unrelated advertisement',
      'A handwritten note with no date or seller details',
      'Nothing, because proof is never needed for consumer complaints',
    ],
    correctIndex: 0,
    explanation:
        'A bill or invoice shows what was bought, from whom, and when. Together '
        'with warranty terms and written communication with the seller, it '
        'makes a complaint easier to verify and resolve.',
  ),
  QuizQuestion(
    id: 'traffic-rules-q1',
    topicID: 'traffic-rules',
    question:
        'Which of the following is generally required to drive a motor vehicle '
        'on public roads?',
    options: <String>[
      'A valid driving licence, vehicle registration and insurance',
      'Only a helmet, with no other documents',
      'A letter from a neighbour confirming you can drive',
      'No documents are required as long as you drive carefully',
    ],
    correctIndex: 0,
    explanation:
        'Traffic law generally requires drivers to hold a valid licence for the '
        'vehicle type and to carry registration and insurance documents. '
        'Helmets and seat belts are also mandatory safety requirements in '
        'many situations.',
  ),
  QuizQuestion(
    id: 'right-to-information-q1',
    topicID: 'right-to-information',
    question: 'What should a right to information request usually include?',
    options: <String>[
      'A clear description of the information sought, sent in writing to the '
          'designated information officer with any prescribed fee',
      'Only a verbal question asked to any government employee',
      'A demand for the officer’s personal details',
      'A request sent to a private company instead of a public authority',
    ],
    correctIndex: 0,
    explanation:
        'A request is generally made in writing to the designated public '
        'information officer, should clearly describe the information needed, '
        'and may require the prescribed fee. Authorities are then expected to '
        'respond within the time limit set by law.',
  ),
];
