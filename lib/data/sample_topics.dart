import '../models/topic.dart';

/// Sample educational legal-awareness topics for Awareva.
const List<Topic> sampleTopics = [
  Topic(
    id: 'workplace-safety',
    title: 'Workplace Safety',
    category: 'Labor & Employment',
    summary:
        'Essential worker rights to a safe, healthy work environment, protective equipment, and protection from retaliation when reporting hazards.',
    explanation:
        'Employers have a legal duty to maintain safe working conditions, assess workplace risks, and provide appropriate safety training and protective gear. Workers have the right to be informed about hazards, to report unsafe practices without fear of dismissal or penalty, and to refuse tasks that present an imminent danger to life or health.',
    examples: [
      'A warehouse employee notices exposed electrical wiring near a wet loading dock and reports it to a supervisor; management must address the hazard without penalizing the worker.',
      'Staff operating loud industrial machinery are entitled to certified hearing protection and regular safety briefings at the employer\'s expense.',
      'A worker injured on the job documents the incident in the workplace log so medical care and statutory compensation claims are properly supported.',
    ],
    keyPoints: [
      'Employers must provide required Personal Protective Equipment (PPE) free of charge.',
      'Workers have the right to refuse work that poses an imminent risk to life or health.',
      'Retaliation against employees who report safety violations in good faith is prohibited.',
      'All workplace injuries and near-misses should be promptly documented and reported.',
    ],
    lawReferences: [
      'Occupational Safety and Health Standards',
      'Workplace Hazard & PPE Compliance Guidelines',
      'Employees\' Injury & Compensation Framework',
    ],
  ),
  Topic(
    id: 'online-rights',
    title: 'Online Rights',
    category: 'Digital & Privacy',
    summary:
        'Core principles of digital privacy, informed data consent, protection against cyber fraud, and preserving digital evidence.',
    explanation:
        'Digital privacy and cyber laws protect personal information—such as contact details, financial records, and private communications—from unauthorized collection or misuse. Platforms should obtain clear, purpose-specific consent before processing personal data, while unauthorized access, identity impersonation, and online scams are punishable offenses.',
    examples: [
      'A mobile utility app requests access to your contacts and microphone despite not needing them; you can deny unnecessary permissions.',
      'Someone creates a fake social media profile using your photos to deceive others; you can capture screenshots and report the impersonation to the platform and cybercrime authorities.',
      'You receive an urgent message asking for a one-time password (OTP) to verify your bank account; legitimate institutions never ask for OTPs or PINs.',
    ],
    keyPoints: [
      'Personal data collection should be transparent and based on informed consent.',
      'Impersonation, phishing, and unauthorized account access are unlawful acts.',
      'Users may request correction or deletion of inaccurate personal data held by services.',
      'Preserve screenshots, URLs, and timestamps as evidence before blocking an offender.',
    ],
    lawReferences: [
      'Data Protection & Privacy Principles',
      'Information Technology & Cybercrime Statutes',
      'Consumer & Financial Cyber Fraud Reporting Guidelines',
    ],
  ),
  Topic(
    id: 'consumer-protection',
    title: 'Consumer Protection',
    category: 'Consumer Law',
    summary:
        'Your rights to safe products, transparent pricing, accurate advertising, and fair remedies for defective goods or poor services.',
    explanation:
        'Consumer protection frameworks ensure buyers receive accurate information about price, quality, and terms before making a purchase. When goods are defective or services fall short of what was promised, consumers are entitled to timely redressal such as repair, replacement, refund, or formal dispute resolution.',
    examples: [
      'An electronic appliance purchased online fails within days of delivery; the seller or platform must honor warranty, replacement, or refund policies.',
      'A business adds an undisclosed mandatory fee at checkout that was not stated in the advertised price; hidden charges are treated as an unfair trade practice.',
      'An advertisement promises a guaranteed outcome using fabricated testimonials; misleading claims violate fair advertising standards.',
    ],
    keyPoints: [
      'Consumers have the right to clear total pricing, labels, and terms before purchase.',
      'Defective goods or deficient services entitle buyers to repair, replacement, or refund.',
      'Misleading advertisements and hidden mandatory charges are prohibited.',
      'Keep receipts, invoices, order confirmations, and support chats to support any claim.',
    ],
    lawReferences: [
      'Consumer Protection & Fair Trade Legislation',
      'E-Commerce & Distance Selling Regulations',
      'Standard Weights, Measures & Labeling Rules',
    ],
  ),
  Topic(
    id: 'traffic-rules',
    title: 'Traffic Rules',
    category: 'Road & Transport',
    summary:
        'Fundamental road safety obligations, valid vehicle documentation, respectful traffic stops, and Good Samaritan protections.',
    explanation:
        'Road traffic regulations are designed to protect pedestrians, cyclists, and motorists alike. Drivers must carry a valid license, registration, insurance, and required safety gear such as helmets or seatbelts. During traffic stops, citizens are entitled to transparent enforcement with official receipts or electronic citations.',
    examples: [
      'During a routine traffic check, a driver presents verified digital copies of a license and registration where electronic documents are legally recognized.',
      'A bystander assists an injured accident victim to a nearby hospital; Good Samaritan rules shield helpers from unnecessary legal or financial harassment.',
      'Both the rider and passenger on a two-wheeler wear certified helmets, reducing injury risk and complying with mandatory road safety laws.',
    ],
    keyPoints: [
      'Carry valid driving, registration, and insurance documents (physical or recognized digital copies).',
      'Helmets for two-wheeler riders and seatbelts for vehicle occupants are mandatory.',
      'Good Samaritans who assist road accident victims are protected from civil or criminal liability.',
      'Always request an official citation or receipt rather than making undocumented payments.',
    ],
    lawReferences: [
      'Motor Vehicles & Road Traffic Act',
      'Good Samaritan Protection Guidelines',
      'Road Safety & Mandatory Protective Gear Rules',
    ],
  ),
  Topic(
    id: 'harassment-reporting',
    title: 'Harassment & Reporting',
    category: 'Personal Safety',
    summary:
        'Recognizing verbal, physical, or digital harassment, knowing your right to dignity, and using confidential reporting channels.',
    explanation:
        'Every person has the right to live, study, and work free from intimidation, stalking, or unwelcome conduct. Organizations and public institutions are expected to maintain confidential complaint mechanisms, protect complainants and witnesses from retaliation, and provide access to emergency or formal law enforcement support.',
    examples: [
      'An employee receives repeated unwelcome messages from a colleague and submits a written complaint to the workplace internal complaints committee.',
      'A commuter experiencing persistent stalking in public contacts emergency services and files a report at the nearest police station.',
      'A coworker who witnesses misconduct provides a statement; anti-retaliation rules protect both the complainant and supporting witnesses.',
    ],
    keyPoints: [
      'Unwelcome verbal, physical, or digital conduct that violates dignity is unlawful.',
      'Workplace complaint committees must handle reports confidentially and fairly.',
      'Complainants and witnesses are legally protected against workplace retaliation.',
      'Emergency helplines and police stations can record complaints regardless of where an incident occurred.',
    ],
    lawReferences: [
      'Workplace Harassment Prevention & Redressal Framework',
      'Criminal Law Provisions on Stalking & Intimidation',
      'Public Emergency & Victim Support Guidelines',
    ],
  ),
  Topic(
    id: 'right-to-information',
    title: 'Right to Information',
    category: 'Civic & Governance',
    summary:
        'How citizens can request public records, inspect government decisions, and appeal delayed or denied information requests.',
    explanation:
        'Transparency laws empower citizens to request official documents, inspect public works, and understand how public funds are spent. Public authorities must appoint designated information officers to respond within statutory timelines, with structured appeal procedures if a request is ignored or improperly refused.',
    examples: [
      'A resident notices a newly built neighborhood road deteriorating quickly and requests the sanctioned budget and inspection report from the local authority.',
      'An applicant facing an unexplained delay in a public service or scholarship submits an information request to learn the current status of the file.',
      'When an information officer fails to reply within the statutory deadline, the applicant files a formal first appeal with the designated appellate authority.',
    ],
    keyPoints: [
      'Citizens can request public records in writing or online without stating a personal motive.',
      'Public authorities must respond within statutory deadlines, with faster timelines for urgent matters.',
      'Applicants have the right to file appeals if information is delayed, incomplete, or denied.',
      'Withholding records is permitted only under narrow, legally defined exemptions.',
    ],
    lawReferences: [
      'Right to Information & Public Transparency Act',
      'Public Records & Information Officer Rules',
      'Administrative Appeal & Ombudsman Procedures',
    ],
  ),
];
