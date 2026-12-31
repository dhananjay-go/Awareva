import '../models/quiz_question.dart';

const List<QuizQuestion> sampleQuizQuestions = [
  // Workplace Safety (4 questions)
  QuizQuestion(
    id: 'ws_q1',
    topicId: 'workplace_safety',
    question: 'Who is responsible for providing required Personal Protective Equipment (PPE) at a workplace?',
    options: [
      'The employee must buy it out of pocket',
      'The employer at no cost to the worker',
      'Only unionized workers receive it',
      'Local municipal authorities',
    ],
    correctIndex: 1,
    explanation:
        'Workplace safety laws require employers to supply necessary PPE and safety training without charging employees.',
  ),
  QuizQuestion(
    id: 'ws_q2',
    topicId: 'workplace_safety',
    question: 'What protection does a worker have when reporting an unsafe working condition?',
    options: [
      'None, employers can dismiss them immediately',
      'Protection against retaliation by the employer',
      'They must pay a reporting fee first',
      'Only managers are allowed to report hazards',
    ],
    correctIndex: 1,
    explanation:
        'Workers are legally protected against retaliation when reporting genuine workplace hazards.',
  ),
  QuizQuestion(
    id: 'ws_q3',
    topicId: 'workplace_safety',
    question: 'If a worker is injured while performing their job duties, what are they entitled to?',
    options: [
      'Medical care and compensation for work-related injuries',
      'Automatic termination of employment',
      'Only unpaid leave',
      'A fine for causing a delay',
    ],
    correctIndex: 0,
    explanation:
        'Employees are entitled to medical care and compensation for injuries arising out of and in the course of employment.',
  ),
  QuizQuestion(
    id: 'ws_q4',
    topicId: 'workplace_safety',
    question: 'Before assigning a worker to a hazardous task such as working at height, the employer must:',
    options: [
      'Ask the worker to sign a waiver giving up all rights',
      'Provide proper safety training and protective equipment',
      'Skip training if the worker has prior experience elsewhere',
      'Wait until an accident occurs to inspect equipment',
    ],
    correctIndex: 1,
    explanation:
        'Employers must identify hazards and train workers on safe procedures before assigning hazardous tasks.',
  ),

  // Online Rights (4 questions)
  QuizQuestion(
    id: 'or_q1',
    topicId: 'online_rights',
    question: 'Under data protection principles, what is required before an app collects and shares your personal data?',
    options: [
      'No permission is needed once the app is downloaded',
      'Clear, informed consent from the user',
      'Only verbal permission from a friend',
      'A court order for every login',
    ],
    correctIndex: 1,
    explanation:
        'Personal data collection and sharing require clear, informed consent from the individual.',
  ),
  QuizQuestion(
    id: 'or_q2',
    topicId: 'online_rights',
    question: 'Which of the following is a useful step when reporting online impersonation or cyber fraud?',
    options: [
      'Delete all messages and close your account immediately',
      'Preserve screenshots and URLs as digital evidence',
      'Share your bank PIN to verify your identity',
      'Ignore it because online actions have no legal remedies',
    ],
    correctIndex: 1,
    explanation:
        'Preserving screenshots, URLs, and transaction details helps platforms and cybercrime authorities investigate.',
  ),
  QuizQuestion(
    id: 'or_q3',
    topicId: 'online_rights',
    question: 'What rights do users generally have regarding personal data held by a digital platform?',
    options: [
      'Right to access, correct, and request erasure of their data',
      'No rights once data is uploaded',
      'Only the right to view data once a year for a fee',
      'Only businesses can request data corrections',
    ],
    correctIndex: 0,
    explanation:
        'Modern data protection frameworks grant individuals the right to access, correct, and request erasure of their personal data.',
  ),
  QuizQuestion(
    id: 'or_q4',
    topicId: 'online_rights',
    question: 'Creating a fake profile to impersonate someone else online is:',
    options: [
      'Legal as long as no money is stolen',
      'A punishable cybercrime offense',
      'Allowed for parody without any limits',
      'Only a civil matter with no penalties',
    ],
    correctIndex: 1,
    explanation:
        'Identity theft and impersonation are punishable offenses under the Information Technology Act, 2000.',
  ),

  // Consumer Protection (4 questions)
  QuizQuestion(
    id: 'cp_q1',
    topicId: 'consumer_protection',
    question: 'If a newly purchased appliance fails due to a manufacturing defect within its warranty period, what can a consumer seek?',
    options: [
      'A replacement, repair, or refund',
      'Nothing, all sales are final',
      'Only a discount on a future purchase',
      'A penalty paid by the consumer',
    ],
    correctIndex: 0,
    explanation:
        'Consumer protection laws entitle buyers to remedies such as repair, replacement, or refund for defective goods.',
  ),
  QuizQuestion(
    id: 'cp_q2',
    topicId: 'consumer_protection',
    question: 'What must e-commerce platforms display to help consumers resolve complaints?',
    options: [
      'Only the platform\'s marketing email',
      'Seller details and grievance officer contact information',
      'Nothing, buyers must contact manufacturers abroad',
      'Only a phone number that works once a month',
    ],
    correctIndex: 1,
    explanation:
        'E-commerce rules require platforms to display seller details and a grievance officer\'s contact information.',
  ),
  QuizQuestion(
    id: 'cp_q3',
    topicId: 'consumer_protection',
    question: 'Which documents are most helpful when filing a consumer complaint?',
    options: [
      'Invoices, receipts, and written communication with the seller',
      'Only verbal recollections without any proof',
      'Social media likes on the product page',
      'A handwritten note from a neighbor',
    ],
    correctIndex: 0,
    explanation:
        'Keeping invoices, receipts, and written communication provides essential proof of purchase and the dispute.',
  ),
  QuizQuestion(
    id: 'cp_q4',
    topicId: 'consumer_protection',
    question: 'Do consumers always need to hire a lawyer to file a straightforward claim in a consumer commission?',
    options: [
      'Yes, a lawyer is mandatory for all claims',
      'No, consumers can file complaints themselves, including online',
      'Only businesses can file without a lawyer',
      'Consumer commissions do not accept individual complaints',
    ],
    correctIndex: 1,
    explanation:
        'Consumer commissions are designed to be accessible, allowing consumers to file straightforward claims themselves.',
  ),
];
