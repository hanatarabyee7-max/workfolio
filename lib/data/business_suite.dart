const businessSuiteName = 'Business Suite Pro';
const businessSuiteTermsVersion = '2026-12-11';
const freeRecruiterWeeklyOfferLimit = 5;
const businessSuiteAnnualMinor = 2500000;

enum CompanyAccessStage {
  applicationRequired,
  underReview,
  paymentRequired,
  active,
}

const businessSuiteTerms = <(String, String)>[
  (
    'Company eligibility and verification',
    'Business Suite Pro is available exclusively to verified company accounts. Companies must complete their company profile, provide the requested legal documentation and accept these terms. Workfolio reviews the application before payment becomes available.',
  ),
  (
    'Annual subscription',
    'The Business Suite Pro subscription costs EGP 25,000 per year. Access activates only after company approval and confirmation of successful payment. The annual term starts on activation. Renewal and payment confirmation are required to continue using premium features after the subscription expires.',
  ),
  (
    'Premium company features',
    'Active Business Suite Pro companies receive an exclusive recruitment dashboard, unlimited professional posts and job or project offers, organized candidate and hiring pipelines, and tailored talent recommendations. Published roles and projects must include clear compensation.',
  ),
  (
    'Project team matching',
    'Companies can submit a project brief, define the required roles and deliverables, and request a recommended team of freelancers from Workfolio. Companies can review the recommendations and prepare contracts for selected team members. Recommendations do not guarantee availability, acceptance, or project outcomes.',
  ),
  (
    'Hiring and contracts',
    'Companies are responsible for reviewing candidates, confirming project scope, compensation, deadlines and contract terms before hiring. Official offers, payments and contracts must follow Workfolio’s applicable workflows; any separate project fees or sponsored advertising charges are not included in the annual subscription.',
  ),
  (
    'Free individual recruiters',
    'Individual Hirer accounts remain free. Verified individual recruiters can search for talent themselves, publish up to 5 job or freelance offer listings in any rolling seven-day period, and manage their recruitment process manually. They do not receive Business Suite Pro dashboards, managed recruitment tools, unlimited offer publishing, or full-team recommendations.',
  ),
  (
    'Account integrity and acceptable use',
    'Companies and individual recruiters must provide accurate information, protect account credentials, respect candidate privacy, and comply with Workfolio’s platform rules. Workfolio may restrict access when verification, subscription status, or platform requirements are not met.',
  ),
];
