/// Revision identifiers are separate from company subscription terms.
const individualTermsVersion = '2026-12-11';
const privacyPolicyVersion = '2026-12-11';

const commonIndividualTerms = <(String, String)>[
  (
    'Platform fees and transparency',
    'Workfolio aims to keep its service fees fair and competitive. The applicable fee, total project price, and freelancer payout will be disclosed before an offer or payment is confirmed. No undisclosed commission will be charged.',
  ),
  (
    'On-platform communication and payments',
    'Project discussions, offers, agreements, deliverables, disputes, and payments must remain within Workfolio. Do not share personal contact details, phone numbers, email addresses, external messaging handles, bank account information, or off-platform payment details in chat. Use the approved communication and payment forms instead.',
  ),
  (
    'Project scope and deadlines',
    'Both parties must confirm the deliverables, milestones, acceptance criteria, compensation, and final deadline before work begins. Notify the other party and Workfolio Support promptly if a delay becomes unavoidable. Deadline changes must be documented and mutually agreed through the platform.',
  ),
  (
    'Payment protection',
    'The recruiter funds the agreed project amount through Workfolio’s approved payment process before work begins. Once the agreed deliverables are completed and accepted or a dispute is resolved in the freelancer’s favor, the payment is released to the freelancer, less the disclosed fees. Payment release and refunds are subject to the agreed contract and the applicable payment-provider rules.',
  ),
  (
    'Disputes, non-delivery and refunds',
    'If work is overdue or not delivered, either party may contact Workfolio Support. Workfolio will review the contract, milestones, submitted work and relevant evidence. Where a project cannot be completed and a refund is due, the recruiter will receive the eligible amount through the original payment method, in accordance with applicable rules. Any accepted partial work will be considered fairly.',
  ),
  (
    'Reporting and account integrity',
    'Users must provide accurate information, respect other members, protect their account credentials, and report suspicious activity. Potential violations may trigger a safety alert for review. Workfolio will give notice and an opportunity to respond before imposing a final restriction, except where immediate action is necessary to protect users.',
  ),
];

const freelancerTerms = <(String, String)>[
  (
    'Freelancer responsibilities',
    'Deliver professional work that meets the agreed scope, quality standards, and deadlines. Keep the recruiter informed of progress, submit deliverables through Workfolio, and do not misrepresent qualifications or ownership of work.',
  ),
  (
    'Late delivery and account restrictions',
    'Missing an agreed deadline without a documented, compelling reason may result in a temporary account suspension and, where disclosed in advance and permitted by law, a contractual late-delivery charge. Workfolio will review the circumstances, including force majeure, notify the freelancer of the decision and applicable charge, and provide an opportunity to appeal. Reinstatement may require the suspension period to end and any valid, undisputed charge to be settled.',
  ),
];

const recruiterTerms = <(String, String)>[
  (
    'Recruiter responsibilities',
    'Provide complete project requirements, realistic deadlines, and accurate compensation. Fund the agreed project through Workfolio before work begins, respond to submissions within the agreed review period, and pay freelancers fairly for accepted work. Do not request unpaid work outside the agreed scope or circumvent payment protections.',
  ),
  (
    'Individual recruiter access',
    'Free individual recruiters can search for talent and manage hiring independently, subject to the platform’s published offer limits. Company-only premium features require a separate approved company subscription.',
  ),
];

const chatPrivacyTerms = <(String, String)>[
  (
    'Private conversations by default',
    'Workfolio treats private conversations as confidential. Support and moderation staff do not routinely read private chats. Human access to a conversation for moderation or support is restricted to conversations associated with a valid safety alert or user report. Without such an alert, staff cannot open the chat through the support or moderation workflow.',
  ),
  (
    'Automated detection and safety alerts',
    'Automated format checks may identify suspected phone numbers, email addresses, external contact information, bank details or off-platform payment arrangements. A potential violation may be blocked and generate a safety alert. Users may also report a conversation, including suspected fraud, harassment or a project dispute. An alert is a signal for review, not proof of wrongdoing.',
  ),
  (
    'Limited, authorized review',
    'When a valid alert or report is received, only trained and authorized staff may access the relevant portion of that conversation to investigate the reported issue, protect users, resolve disputes, or enforce the platform rules. Access must be limited to the relevant purpose, logged, and protected against unauthorized disclosure. Unrelated conversations are not made available. Any disclosure required by law is handled separately under the applicable legal process.',
  ),
  (
    'Data handling and your rights',
    'Messages and safety-review records are used only for the stated purposes and retained only as necessary under the published retention policy and applicable law. Workfolio does not use private conversation content for unrelated purposes without an appropriate lawful basis. Users may contact Support to request access, correction, deletion or restriction of their personal data, subject to applicable legal requirements, and to challenge moderation decisions.',
  ),
];
