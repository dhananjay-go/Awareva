import '../models/topic.dart';

const List<Topic> sampleLegalTopics = [
  Topic(
    id: 'workplace_safety',
    title: 'Workplace Safety',
    description: 'Know your right to a safe, hazard-free work environment and fair compensation.',
    category: 'Labor & Employment',
    iconName: 'health_and_safety',
    estimatedMinutes: 6,
    summary:
        'Employers must maintain a safe working environment, provide protective equipment, and report workplace injuries.',
    explanation:
        'Workplace safety laws require employers to identify hazards, train workers on safe procedures, and supply necessary personal protective equipment (PPE) without charging employees. Workers have the right to refuse unsafe tasks and report violations without retaliation.',
    examples: [
      'A construction worker is provided a helmet, harness, and safety training before working at height.',
      'An office employee reports exposed electrical wiring and management is required to fix it promptly.',
    ],
    keyPoints: [
      'Right to a hazard-free workplace and proper safety training.',
      'Employers must provide required PPE at no cost to the worker.',
      'Protection against retaliation when reporting unsafe conditions.',
      'Right to medical care and compensation for work-related injuries.',
    ],
    lawRefs: [
      'Occupational Safety, Health and Working Conditions Code, 2020',
      'Employees\' Compensation Act, 1923',
    ],
  ),
  Topic(
    id: 'online_rights',
    title: 'Online Rights',
    description: 'Understand data privacy, digital consent, and protection against cybercrime.',
    category: 'Digital & Privacy',
    iconName: 'security',
    estimatedMinutes: 5,
    summary:
        'Your personal data online is protected by consent rules, and cybercrimes like phishing or impersonation are punishable offenses.',
    explanation:
        'Online rights cover how platforms collect, store, and share your personal information, as well as your legal remedies against online fraud, identity theft, and non-consensual sharing of private content. Platforms must obtain clear consent and provide mechanisms to correct or erase your data.',
    examples: [
      'A shopping app must ask for explicit consent before sharing your phone number with third-party marketers.',
      'Reporting a fake social media profile impersonating you to the platform and cybercrime portal.',
    ],
    keyPoints: [
      'Personal data collection requires clear, informed consent.',
      'Right to access, correct, and request erasure of personal data.',
      'Identity theft, phishing, and online defamation are legally actionable.',
      'Preserve screenshots and URLs as digital evidence when reporting.',
    ],
    lawRefs: [
      'Information Technology Act, 2000 (Sections 66C, 66D, 66E)',
      'Digital Personal Data Protection Act, 2023',
    ],
  ),
  Topic(
    id: 'consumer_protection',
    title: 'Consumer Protection',
    description: 'Learn how to challenge defective goods, unfair trade practices, and hidden fees.',
    category: 'Consumer Law',
    iconName: 'shopping_bag',
    estimatedMinutes: 5,
    summary:
        'Consumers are entitled to safe products, accurate pricing, and remedies such as refunds, replacements, or compensation.',
    explanation:
        'Consumer protection laws safeguard buyers against defective products, deficient services, misleading advertisements, and unfair contract terms. You can file complaints with consumer commissions—including online portals—without needing a lawyer for straightforward claims.',
    examples: [
      'Demanding a replacement or refund for a smartphone that fails within its warranty period due to a manufacturing defect.',
      'Challenging an e-commerce seller who refuses to honor an advertised return policy.',
    ],
    keyPoints: [
      'Right to be informed about quality, quantity, potency, and price.',
      'Right to seek redressal against unfair or restrictive trade practices.',
      'E-commerce platforms must display seller details and grievance officer contacts.',
      'Keep invoices, receipts, and written communication as proof.',
    ],
    lawRefs: [
      'Consumer Protection Act, 2019',
      'Consumer Protection (E-Commerce) Rules, 2020',
    ],
  ),
  Topic(
    id: 'traffic_rules',
    title: 'Traffic Rules',
    description: 'Essential road safety duties, documentation requirements, and rights during stops.',
    category: 'Transport & Civic',
    iconName: 'directions_car',
    estimatedMinutes: 5,
    summary:
        'Following traffic rules, carrying valid documents, and knowing your rights during roadside checks keep roads safe and prevent penalties.',
    explanation:
        'Drivers and riders must obey speed limits, wear helmets or seatbelts, avoid using handheld phones, and never drive under the influence. You may present digital copies of your driving license, registration, and insurance via recognized government apps during a traffic stop.',
    examples: [
      'Showing your driving license and vehicle registration in DigiLocker during a routine traffic check.',
      'Receiving an official e-challan receipt for a red-light violation rather than paying an unreceipted fine.',
    ],
    keyPoints: [
      'Always wear a helmet on two-wheelers and a seatbelt in four-wheelers.',
      'Digital documents in DigiLocker or mParivahan are legally valid.',
      'Always request an official challan or receipt for any fine paid.',
      'Good Samaritans helping accident victims are protected from legal harassment.',
    ],
    lawRefs: [
      'Motor Vehicles Act, 1988 (as amended in 2019)',
      'Central Motor Vehicles Rules, 1989',
    ],
  ),
  Topic(
    id: 'harassment_reporting',
    title: 'Harassment & Reporting',
    description: 'Recognize harassment, know internal complaint channels, and protect your dignity.',
    category: 'Personal Safety',
    iconName: 'report_problem',
    estimatedMinutes: 6,
    summary:
        'Every person has the right to a respectful environment free from harassment, with confidential channels to report misconduct.',
    explanation:
        'Laws against harassment cover unwelcome physical, verbal, or digital conduct at workplaces, educational institutions, and public spaces. Organizations with 10 or more employees must constitute an Internal Complaints Committee (ICC) to investigate complaints fairly and confidentially.',
    examples: [
      'Filing a written complaint with the Internal Complaints Committee within 3 months of an incident.',
      'Blocking and reporting persistent abusive messages on a messaging app to cybercrime authorities.',
    ],
    keyPoints: [
      'Harassment includes unwelcome verbal, non-verbal, physical, or online behavior.',
      'Organizations must maintain an Internal Complaints Committee (ICC).',
      'Complaints are handled confidentially, and retaliation is prohibited.',
      'Document dates, times, witnesses, and messages when reporting.',
    ],
    lawRefs: [
      'Sexual Harassment of Women at Workplace (Prevention, Prohibition and Redressal) Act, 2013',
      'Bharatiya Nyaya Sanhita, 2023 (relevant provisions on stalking and harassment)',
    ],
  ),
  Topic(
    id: 'right_to_information',
    title: 'Right to Information',
    description: 'Request public records and promote transparency in government functioning.',
    category: 'Civic & Governance',
    iconName: 'account_balance',
    estimatedMinutes: 5,
    summary:
        'Citizens can formally request information from public authorities, which must generally respond within 30 days.',
    explanation:
        'The Right to Information empowers citizens to inspect government documents, obtain certified copies, and ask about the status of public services or spending. Applications can be filed online or in writing to the Public Information Officer (PIO) with a nominal fee.',
    examples: [
      'Filing an RTI application to check the status of a delayed passport or ration card application.',
      'Requesting details of municipal road repair expenditure in your neighborhood.',
    ],
    keyPoints: [
      'Any citizen can request information from a public authority.',
      'Public Information Officers must typically reply within 30 days (48 hours if life or liberty is involved).',
      'You do not need to give a reason for requesting the information.',
      'If no reply is received or information is denied, you can file a First Appeal.',
    ],
    lawRefs: [
      'Right to Information Act, 2005 (Sections 6, 7, and 19)',
    ],
  ),
];
