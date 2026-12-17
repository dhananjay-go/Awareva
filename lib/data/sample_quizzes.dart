import '../models/quiz_question.dart';

/// Sample multiple-choice quiz questions for Awareva topics.
const List<QuizQuestion> sampleQuizzes = [
  // Workplace Safety (4 questions)
  QuizQuestion(
    id: 'ws-1',
    topicId: 'workplace-safety',
    question:
        'Who is responsible for providing required Personal Protective Equipment (PPE) at a hazardous workplace?',
    options: [
      'The employee must purchase it out of pocket',
      'The employer must provide it free of charge',
      'Only full-time managers receive free PPE',
      'PPE is optional if the employee signs a waiver',
    ],
    correctIndex: 1,
    explanation:
        'Employers have a legal duty to provide necessary, certified PPE free of cost to workers exposed to workplace hazards.',
  ),
  QuizQuestion(
    id: 'ws-2',
    topicId: 'workplace-safety',
    question:
        'How must an employer respond when a worker reports a genuine safety hazard?',
    options: [
      'Deduct pay for interrupting operations',
      'Reassign the worker as a penalty',
      'Investigate and address the hazard without retaliating',
      'Dismiss the worker immediately',
    ],
    correctIndex: 2,
    explanation:
        'Anti-retaliation protections prohibit employers from punishing workers who report unsafe conditions in good faith.',
  ),
  QuizQuestion(
    id: 'ws-3',
    topicId: 'workplace-safety',
    question: 'When may a worker lawfully refuse to perform an assigned task?',
    options: [
      'When the task poses an imminent danger to life or health',
      'Whenever the worker prefers a different schedule',
      'Only after obtaining a court order',
      'Never; all instructions must be carried out first',
    ],
    correctIndex: 0,
    explanation:
        'Workers have the right to refuse tasks that present an immediate, serious risk to life or health until the hazard is controlled.',
  ),
  QuizQuestion(
    id: 'ws-4',
    topicId: 'workplace-safety',
    question:
        'Why is it important to document workplace injuries and near-misses promptly?',
    options: [
      'To hide safety issues from inspectors',
      'To support medical care and statutory compensation claims',
      'To penalize the injured worker',
      'Documentation is only needed after six months',
    ],
    correctIndex: 1,
    explanation:
        'Prompt documentation ensures timely medical attention, helps prevent future incidents, and preserves eligibility for compensation.',
  ),

  // Online Rights (4 questions)
  QuizQuestion(
    id: 'or-1',
    topicId: 'online-rights',
    question:
        'Under data protection principles, when should an app or website collect your personal data?',
    options: [
      'Whenever it chooses, without notifying users',
      'Only with informed, purpose-specific consent',
      'Only if the user has a public social profile',
      'Whenever the device is connected to Wi-Fi',
    ],
    correctIndex: 1,
    explanation:
        'Collecting personal data requires transparent disclosure and informed consent tied to a stated purpose.',
  ),
  QuizQuestion(
    id: 'or-2',
    topicId: 'online-rights',
    question:
        'What should you do FIRST if someone impersonates you or sends threats online?',
    options: [
      'Delete your own account immediately without saving anything',
      'Share your account password to prove your identity',
      'Preserve screenshots, URLs, and timestamps as evidence before blocking and reporting',
      'Send money to make them stop',
    ],
    correctIndex: 2,
    explanation:
        'Preserving screenshots, profile URLs, and timestamps provides essential evidence for platform moderation and cybercrime reports.',
  ),
  QuizQuestion(
    id: 'or-3',
    topicId: 'online-rights',
    question:
        'Someone calls claiming to be from your bank and asks for an OTP to "verify your card." What is this?',
    options: [
      'A routine security verification',
      'A phishing or social engineering scam',
      'A mandatory account renewal step',
      'A harmless customer survey',
    ],
    correctIndex: 1,
    explanation:
        'Legitimate banks never ask for OTPs, PINs, or passwords over calls or messages. Sharing an OTP enables unauthorized transactions.',
  ),
  QuizQuestion(
    id: 'or-4',
    topicId: 'online-rights',
    question:
        'Which right helps you fix inaccurate personal information stored by an online service?',
    options: [
      'The right to request correction or deletion of personal data',
      'The right to disable device notifications only',
      'The right to create unlimited duplicate accounts',
      'No right applies once data is uploaded',
    ],
    correctIndex: 0,
    explanation:
        'Modern privacy principles grant users the right to request correction of inaccurate data or deletion when it is no longer needed.',
  ),

  // Consumer Protection (4 questions)
  QuizQuestion(
    id: 'cp-1',
    topicId: 'consumer-protection',
    question:
        'A business adds an undisclosed mandatory fee at checkout that was not part of the advertised price. How is this treated?',
    options: [
      'As a standard government tax',
      'As an unfair trade practice',
      'As a valid requirement for online orders only',
      'As a non-refundable tip',
    ],
    correctIndex: 1,
    explanation:
        'Consumers have the right to transparent total pricing before purchase; hidden mandatory charges are an unfair trade practice.',
  ),
  QuizQuestion(
    id: 'cp-2',
    topicId: 'consumer-protection',
    question:
        'If a product purchased online arrives defective, what remedies are consumers generally entitled to?',
    options: [
      'Nothing, because online purchases are final',
      'Repair, replacement, or refund under warranty and consumer rules',
      'Only a store credit for a higher-priced item',
      'Paying an extra inspection fee before returning it',
    ],
    correctIndex: 1,
    explanation:
        'Defective goods entitle buyers to a fair remedy such as repair, replacement, or refund without unfair barriers.',
  ),
  QuizQuestion(
    id: 'cp-3',
    topicId: 'consumer-protection',
    question: 'Which of the following is an example of a misleading advertisement?',
    options: [
      'Displaying the exact net weight and price on a label',
      'Making false "100% guaranteed" claims using fabricated testimonials',
      'Listing product ingredients and expiry dates clearly',
      'Providing a customer support email address',
    ],
    correctIndex: 1,
    explanation:
        'False or deceptive claims about a product\'s effectiveness, quality, or guarantees violate fair advertising standards.',
  ),
  QuizQuestion(
    id: 'cp-4',
    topicId: 'consumer-protection',
    question:
        'What is the best practice to support a consumer complaint if a dispute arises?',
    options: [
      'Discard receipts immediately after payment',
      'Keep invoices, order confirmations, warranty cards, and support logs',
      'Avoid requesting any written bill',
      'Wait several years before contacting the seller',
    ],
    correctIndex: 1,
    explanation:
        'Invoices, receipts, and written communication logs serve as proof of purchase and deficiency in consumer disputes.',
  ),

  // Traffic Rules (4 questions)
  QuizQuestion(
    id: 'tr-1',
    topicId: 'traffic-rules',
    question:
        'During a traffic check, how are verified digital copies of driving and vehicle documents treated where recognized by law?',
    options: [
      'They are never accepted',
      'They are legally accepted equivalents to physical originals',
      'They are valid only on weekends',
      'They are valid only if printed on cardstock',
    ],
    correctIndex: 1,
    explanation:
        'Where official digital document platforms are legally recognized, verified electronic records carry the same validity as physical originals.',
  ),
  QuizQuestion(
    id: 'tr-2',
    topicId: 'traffic-rules',
    question:
        'How do Good Samaritan protections treat a bystander who helps an injured road accident victim reach medical care?',
    options: [
      'They are held financially liable for hospital expenses',
      'They are protected from unnecessary civil or criminal liability',
      'They must remain at the police station for 48 hours',
      'They are fined for stopping near the accident',
    ],
    correctIndex: 1,
    explanation:
        'Good Samaritan rules encourage timely emergency assistance by shielding helpers from legal harassment and liability.',
  ),
  QuizQuestion(
    id: 'tr-3',
    topicId: 'traffic-rules',
    question:
        'When paying a traffic fine during a stop, what should you always request?',
    options: [
      'An undocumented cash arrangement',
      'An official printed receipt or electronic citation',
      'Nothing at all',
      'A verbal promise only',
    ],
    correctIndex: 1,
    explanation:
        'Always insist on an official citation or receipt so any penalty is transparently recorded.',
  ),
  QuizQuestion(
    id: 'tr-4',
    topicId: 'traffic-rules',
    question: 'Who is required to wear a protective helmet on a two-wheeler?',
    options: [
      'Only the rider',
      'Only the passenger',
      'Both the rider and the passenger',
      'Nobody during daylight hours',
    ],
    correctIndex: 2,
    explanation:
        'Road safety laws require both the rider and pillion passenger to wear certified protective helmets.',
  ),
];
