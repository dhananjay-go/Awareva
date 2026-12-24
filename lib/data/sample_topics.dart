import '../models/topic.dart';

/// Built-in educational content for AwareVA.
///
/// The material is general legal awareness only, not legal advice. Laws and
/// procedures vary by jurisdiction and change over time, so readers should
/// confirm current rules with an official source or a qualified professional.
const List<Topic> sampleTopics = <Topic>[
  Topic(
    id: 'workspace-safety',
    title: 'Workspace Safety',
    category: 'Workplace',
    summary:
        'Every worker has a reasonable expectation of a safe, healthy and '
        'respectful workplace, along with clear ways to raise concerns.',
    explanation:
        'Workplace safety covers both physical conditions and the way people '
        'are treated at work. Employers are generally expected to provide a '
        'safe environment, appropriate equipment and training, and clear '
        'reporting channels for hazards or harm. Workers can play an active '
        'part by following safety instructions, documenting problems, and '
        'reporting risks or mistreatment through internal or official '
        'channels. Retaliation against someone who raises a genuine concern '
        'in good faith is commonly discouraged or prohibited.',
    examples: <String>[
      'An employee notices damaged electrical wiring and reports it to the '
          'facilities team in writing before an accident occurs.',
      'A worker documents repeated safety instructions that are ignored and '
          'raises the issue with the safety officer or a labour authority.',
      'A team member experiences unwanted comments at work and uses the '
          'organization’s internal complaints committee or grievance channel.',
    ],
    keyPoints: <String>[
      'Employers generally owe workers a safe working environment, training '
          'and protective equipment where needed.',
      'Report hazards or incidents promptly and keep copies of what you '
          'reported, to whom, and when.',
      'Most workplaces are expected to have an internal grievance or '
          'anti-harassment mechanism.',
      'Good-faith complaints are generally protected from retaliation.',
    ],
    lawReferences: <String>[
      'Occupational Safety, Health and Working Conditions Code, 2020 (India)',
      'Factories Act, 1948 (India)',
      'Sexual Harassment of Women at Workplace Act, 2013 (India)',
    ],
  ),
  Topic(
    id: 'online-rights',
    title: 'Online Rights',
    category: 'Digital & Privacy',
    summary:
        'People keep basic rights when they go online, including privacy, '
        'safety from abuse, and control over their personal information.',
    explanation:
        'Online activity is still governed by law. Individuals generally have '
        'a right to keep personal data private, to be protected from fraud, '
        'impersonation and harassment, and to report harmful content to '
        'platforms or authorities. At the same time, users are responsible for '
        'what they post and share. Practical steps such as strong unique '
        'passwords, two-factor authentication, reviewing app permissions and '
        'saving evidence of abuse help protect both rights and safety. When '
        'facing serious threats, fraud or non-consensual sharing of images, '
        'report to the platform and the appropriate cybercrime authority.',
    examples: <String>[
      'An app requests access to contacts and location for no clear reason, '
          'and the user declines and reviews the privacy settings instead.',
      'Someone receives threatening messages online, avoids replying, saves '
          'screenshots and reports the account to the platform and police.',
      'A shopper notices an unauthorized transaction and immediately blocks '
          'the card and informs the bank and service provider.',
    ],
    keyPoints: <String>[
      'Privacy and safety rights generally continue to apply online.',
      'Use strong passwords and two-factor authentication, and limit app '
          'permissions to what is actually needed.',
      'Save evidence of abuse or fraud with dates, links and screenshots '
          'before blocking or reporting.',
      'Report serious offences to the relevant cybercrime portal or police.',
    ],
    lawReferences: <String>[
      'Information Technology Act, 2000 (India)',
      'Digital Personal Data Protection Act, 2023 (India)',
      'Bharatiya Nyaya Sanhita, 2023 (India)',
    ],
  ),
  Topic(
    id: 'consumer-protection',
    title: 'Consumer Protection',
    category: 'Consumer Rights',
    summary:
        'Buyers of goods and services have rights to accurate information, '
        'fair treatment and redress when something goes wrong.',
    explanation:
        'Consumer protection law generally recognizes rights to safety, '
        'information, choice, being heard and seeking redressal. Sellers and '
        'service providers are expected to be honest about quality, price and '
        'terms, and to honor warranties or refund policies they advertise. If '
        'a product is defective or a service is deficient, a consumer can '
        'first contact the seller in writing, then escalate to a consumer '
        'commission or mediation forum if the issue is not resolved. Keeping '
        'bills, advertisements, chat records and warranty documents makes a '
        'complaint stronger and easier to pursue.',
    examples: <String>[
      'A buyer receives a faulty appliance and requests repair, replacement '
          'or refund under the warranty, keeping the invoice as proof.',
      'A customer discovers hidden charges on a bill that were not disclosed '
          'and asks the provider for a written explanation and correction.',
      'A diner is overcharged or served unsafe food and files a complaint '
          'with the establishment and the food safety authority.',
    ],
    keyPoints: <String>[
      'Consumers generally have rights to safety, information, choice and '
          'redressal.',
      'Keep receipts, invoices, advertisements and written communication as '
          'evidence.',
      'Raise the issue with the seller or provider first, in writing, and '
          'set a reasonable deadline.',
      'If unresolved, complaints can usually be escalated to a consumer '
          'commission or mediation forum.',
    ],
    lawReferences: <String>[
      'Consumer Protection Act, 2019 (India)',
      'Food Safety and Standards Act, 2006 (India)',
      'Legal Metrology Act, 2009 (India)',
    ],
  ),
  Topic(
    id: 'traffic-rules',
    title: 'Traffic Rules',
    category: 'Road Safety',
    summary:
        'Traffic rules exist to keep everyone on the road safe, and following '
        'them protects both drivers and the public.',
    explanation:
        'Road safety law sets basic duties for drivers, riders and '
        'pedestrians. These commonly include holding a valid licence for the '
        'vehicle type, wearing a helmet or seat belt, obeying signals and '
        'speed limits, avoiding driving under the influence, and carrying '
        'required vehicle documents. Drivers also have a duty of care after '
        'an accident, such as stopping, helping injured persons and reporting '
        'to the police. Understanding the rules and keeping documents up to '
        'date helps reduce penalties and makes roads safer for everyone.',
    examples: <String>[
      'A rider wears a certified helmet and carries a valid licence, '
          'registration and insurance while commuting.',
      'A driver refuses to drive after drinking and arranges a cab or a '
          'sober driver instead.',
      'After a minor collision, a driver stops, checks on anyone hurt, '
          'exchanges details and reports the incident as required.',
    ],
    keyPoints: <String>[
      'A valid licence, registration and insurance are generally required to '
          'drive on public roads.',
      'Helmets and seat belts are basic legal and safety requirements.',
      'Never drive under the influence of alcohol or drugs.',
      'After an accident, stop, assist the injured and report to the police.',
    ],
    lawReferences: <String>[
      'Motor Vehicles Act, 1988 (India)',
      'Central Motor Vehicles Rules, 1989 (India)',
      'State motor vehicle rules and road safety notifications',
    ],
  ),
  Topic(
    id: 'harassment-reporting',
    title: 'Harassment & Reporting',
    category: 'Safety & Redressal',
    summary:
        'Harassment is unwanted conduct that harms a person’s dignity, and '
        'there are formal ways to report it and seek protection.',
    explanation:
        'Harassment can take many forms, including unwanted comments or '
        'contact, intimidation, bullying, stalking and online abuse. The law '
        'generally treats such conduct seriously, whether it happens at work, '
        'in public or online. Reporting can feel difficult, so it helps to '
        'know the options in advance: internal complaints committees at '
        'workplaces, institutional grievance cells, platforms for online '
        'abuse, and police or dedicated helplines for offences. A written '
        'record of dates, times, words or actions, and any witnesses, is '
        'valuable. Support from trusted people and counseling services can '
        'also help while a complaint is being handled.',
    examples: <String>[
      'An employee keeps a dated diary of repeated unwanted messages and '
          'submits a written complaint to the internal complaints committee.',
      'A student reports persistent bullying to a teacher or grievance cell '
          'and asks for a written acknowledgement.',
      'A person facing online stalking blocks the account, preserves '
          'screenshots and reports the conduct on the cybercrime portal.',
    ],
    keyPoints: <String>[
      'Harassment includes unwanted comments, contact, threats, stalking and '
          'online abuse.',
      'Workplaces and institutions are generally expected to provide a '
          'confidential complaints mechanism.',
      'Record incidents with dates, details and witnesses as early as '
          'possible.',
      'Serious or repeated conduct can be reported to the police or a '
          'dedicated helpline.',
    ],
    lawReferences: <String>[
      'Sexual Harassment of Women at Workplace Act, 2013 (India)',
      'Bharatiya Nyaya Sanhita, 2023 (India)',
      'Information Technology Act, 2000 (India)',
    ],
  ),
  Topic(
    id: 'right-to-information',
    title: 'Right to Information',
    category: 'Governance & Transparency',
    summary:
        'Citizens can generally request information held by public bodies, '
        'which helps people hold authorities accountable.',
    explanation:
        'Right to information law promotes transparency by allowing people to '
        'ask public authorities for records, documents and details about '
        'decisions and spending. A request usually needs to be in writing '
        '(often through a designated portal or office), clearly describe the '
        'information sought, and be sent to the correct public information '
        'officer along with any prescribed fee. Authorities are expected to '
        'respond within a set time limit, though certain categories of '
        'information, such as material affecting national security or personal '
        'privacy, may be exempt. If a request is refused or ignored, the law '
        'usually provides a route to appeal.',
    examples: <String>[
      'A resident asks the municipal corporation for details of road repair '
          'contracts and the funds spent on a particular project.',
      'A parent requests the status of an application submitted under a '
          'public welfare scheme.',
      'An applicant whose request receives no reply within the time limit '
          'files a first appeal with the designated appellate authority.',
    ],
    keyPoints: <String>[
      'Public authorities are generally required to disclose information on '
          'request, within a set time limit.',
      'Requests should be specific, in writing, and sent to the designated '
          'information officer.',
      'Some information, such as national security or personal privacy '
          'details, may be exempt.',
      'Unanswered or refused requests usually have an appeal mechanism.',
    ],
    lawReferences: <String>[
      'Right to Information Act, 2005 (India)',
      'Right to Information Rules, 2012 (India)',
      'State right to information rules and notifications',
    ],
  ),
];
