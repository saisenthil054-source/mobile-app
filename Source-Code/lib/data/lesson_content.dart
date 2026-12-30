class LessonTerm {
  const LessonTerm(this.term, this.meaning);

  final String term;
  final String meaning;
}

class LessonContent {
  const LessonContent({
    required this.id,
    required this.title,
    required this.track,
    required this.difficulty,
    required this.minutes,
    required this.summary,
    required this.whatItMeans,
    required this.whyItMatters,
    required this.commonMisunderstandings,
    required this.keyTerms,
  });

  final String id;
  final String title;
  final String track;
  final String difficulty;
  final int minutes;
  final String summary;
  final String whatItMeans;
  final List<String> whyItMatters;
  final List<String> commonMisunderstandings;
  final List<LessonTerm> keyTerms;
}

const _lessons = <String, LessonContent>{
  'public-procurement-tenders': LessonContent(
    id: 'public-procurement-tenders',
    title: 'Public Procurement & Tenders',
    track: 'Procurement',
    difficulty: 'Intermediate',
    minutes: 12,
    summary:
        'How public bodies invite bids, compare tenders, and award contracts.',
    whatItMeans: 'Procurement clauses set the rules for how a public body buys goods or services: who can bid, how bids are evaluated, what information must be disclosed, and what happens after an award. They often sit alongside legislation, policy, and the tender documents.',
    whyItMatters: [
      'Public money and fair competition depend on transparent, consistent award criteria.',
      'Unclear evaluation or disclosure terms can lead to challenges or disputes after award.',
      'Bidders need to know binding requirements and deadlines before submitting a tender.',
    ],
    commonMisunderstandings: [
      '"Lowest price always wins." Many tenders weigh quality, experience, and social value as well as cost.',
      '"The advertisement is the whole contract." The tender pack, clarifications, and final contract terms all matter.',
      '"Rules can be changed after bids open." Material changes usually require a formal process and may be unlawful.',
    ],
    keyTerms: [
      LessonTerm(
        'Tender',
        'The formal offer submitted in response to a public procurement opportunity.',
      ),
      LessonTerm(
        'Evaluation criteria',
        'The stated factors and weightings used to compare bids.',
      ),
      LessonTerm(
        'Mandatory requirement',
        'A condition a bid must meet to be considered further.',
      ),
      LessonTerm(
        'Award notice',
        'The published record identifying the winning bidder and contract details.',
      ),
      LessonTerm(
        'Standstill period',
        'A short pause after award, where rules provide one, before the contract is signed.',
      ),
      LessonTerm(
        'Subcontracting',
        'Passing part of the contract work to another organisation, usually with permission and while remaining responsible to the client.',
      ),
    ],
  ),
  'municipal-service-agreements': LessonContent(
    id: 'municipal-service-agreements',
    title: 'Municipal Service Agreements',
    track: 'Municipal',
    difficulty: 'Beginner',
    minutes: 9,
    summary: 'Key terms in contracts for local public services and works.',
    whatItMeans: 'A municipal service agreement describes what a local authority is buying, the service levels expected, how performance is measured, how the provider is paid, and how either side can raise concerns.',
    whyItMatters: [
      'Residents rely on services continuing safely and consistently.',
      'Clear service levels and reporting duties make performance easier to monitor.',
      'Payment and variation terms determine how changes and poor performance are handled.',
    ],
    commonMisunderstandings: [
      '"The contract only sets the price." Service levels, reporting, insurance, and exit duties are also core obligations.',
      '"Verbal assurances change the deal." Formal written variations are usually required.',
      '"Performance is judged only by complaints." Contracts often use KPIs, audits, and scheduled reports.',
    ],
    keyTerms: [
      LessonTerm(
        'Service level',
        'The standard of service the provider must deliver.',
      ),
      LessonTerm(
        'KPI',
        'A measurable target used to track performance against the service level.',
      ),
      LessonTerm(
        'Payment mechanism',
        'The rules linking invoices and deductions to delivered performance.',
      ),
      LessonTerm(
        'Variation',
        'A formal written change to scope, price, or contract terms.',
      ),
      LessonTerm(
        'Exit plan',
        'Arrangements for handing over or winding down services at contract end.',
      ),
      LessonTerm(
        'Audit rights',
        'A right to inspect records and practices to check compliance with the agreement.',
      ),
    ],
  ),
  'grant-funding-terms': LessonContent(
    id: 'grant-funding-terms',
    title: 'Grant & Funding Terms',
    track: 'Grants',
    difficulty: 'Intermediate',
    minutes: 11,
    summary: 'Conditions attached to public grants and funding awards.',
    whatItMeans: 'Grant terms explain the purpose of the funding, what the recipient must deliver, how money may be spent, what records to keep, and when the funder can ask for money back or end the grant.',
    whyItMatters: [
      'Public funding comes with accountability for how money is used and results are reported.',
      'Missed reporting or eligibility conditions can trigger repayment or suspension.',
      'Knowing variation and record-keeping rules helps recipients protect funding.',
    ],
    commonMisunderstandings: [
      '"A grant is a gift with no strings." Grants are usually conditional and subject to monitoring.',
      '"Any related expense is eligible." Costs must meet the eligibility rules and often need approval.',
      '"Reporting can wait until the project ends." Interim reports and deadlines are commonly required.',
    ],
    keyTerms: [
      LessonTerm(
        'Grant agreement',
        'The document setting out the funding purpose, conditions, and reporting duties.',
      ),
      LessonTerm(
        'Eligible costs',
        'Expenses the funder agrees to pay under the grant rules.',
      ),
      LessonTerm(
        'Milestone',
        'A defined deliverable or stage tied to reporting or payment.',
      ),
      LessonTerm(
        'Clawback',
        'A right for the funder to recover money that was misspent or unearned.',
      ),
      LessonTerm(
        'Monitoring report',
        'A periodic update showing progress and how funds were used.',
      ),
    ],
  ),
  'data-privacy-clauses': LessonContent(
    id: 'data-privacy-clauses',
    title: 'Data & Privacy Clauses',
    track: 'Privacy',
    difficulty: 'Advanced',
    minutes: 14,
    summary:
        'How contracts handle personal data, access, sharing, and security.',
    whatItMeans: 'Data and privacy clauses allocate responsibilities for collecting, using, sharing, storing, and protecting personal information. They often define permitted purposes, security duties, breach notification, and what happens at contract end.',
    whyItMatters: [
      'Public contracts often involve sensitive information about residents and service users.',
      'Clear roles help prevent unauthorised access, loss, or misuse of data.',
      'Breach, audit, and deletion duties shape how quickly risks must be handled.',
    ],
    commonMisunderstandings: [
      '"Data belongs to whoever holds it." Ownership, controllership, and permitted use are separate questions.',
      '"Security is only an IT issue." Contracts usually make data protection a shared governance duty.',
      '"All data can be kept forever." Retention and deletion duties often apply once the purpose ends.',
    ],
    keyTerms: [
      LessonTerm(
        'Personal data',
        'Information relating to an identified or identifiable person.',
      ),
      LessonTerm(
        'Data controller',
        'The party that decides why and how personal data is processed.',
      ),
      LessonTerm(
        'Data processor',
        'A party that processes personal data on behalf of a controller.',
      ),
      LessonTerm(
        'Sub-processor',
        'A third party engaged by a processor to handle personal data.',
      ),
      LessonTerm(
        'Data breach',
        'A security incident that risks unauthorised access, loss, or disclosure.',
      ),
      LessonTerm(
        'Retention period',
        'The time personal data may be kept before it must be deleted or reviewed.',
      ),
    ],
  ),
  'termination-dispute-resolution': LessonContent(
    id: 'termination-dispute-resolution',
    title: 'Termination & Dispute Resolution',
    track: 'Disputes',
    difficulty: 'Advanced',
    minutes: 13,
    summary: 'How contracts end and how disagreements are escalated.',
    whatItMeans: 'Termination and dispute clauses explain when a party may end the contract, how much notice is required, what happens to ongoing work and payments, and the steps required before a formal claim or hearing.',
    whyItMatters: [
      'Clear exit and escalation steps reduce disruption when relationships break down.',
      'Notice and cure periods are often strict and can affect available remedies.',
      'Knowing deadlines helps parties preserve evidence and choose the right forum.',
    ],
    commonMisunderstandings: [
      '"Either side can walk away at any time." Termination rights depend on the clause, notice, and any cure period.',
      '"A dispute means going straight to court." Many contracts require negotiation, escalation, or mediation first.',
      '"Ending the contract erases past obligations." Accrued payments, confidentiality, and liability terms may survive.',
    ],
    keyTerms: [
      LessonTerm(
        'Force majeure',
        'An unexpected event beyond a party\'s control that may excuse performance when it makes performance impossible.',
      ),
      LessonTerm(
        'Termination for convenience',
        'Ending the contract without fault, usually on agreed notice and with payment for work already done.',
      ),
      LessonTerm(
        'Termination for cause',
        'Ending the contract because the other party committed a material breach.',
      ),
      LessonTerm(
        'Cure period',
        'Time allowed to fix a breach before termination takes effect.',
      ),
      LessonTerm(
        'Notice of default',
        'Formal written notice identifying a breach and required remedy.',
      ),
      LessonTerm(
        'Dispute escalation',
        'A staged process for referring disagreements to senior representatives or mediation.',
      ),
      LessonTerm(
        'Survival',
        'Contract terms that continue to apply after the agreement ends.',
      ),
    ],
  ),
  'liability-indemnification': LessonContent(
    id: 'liability-indemnification',
    title: 'Liability & Indemnification',
    track: 'Liability',
    difficulty: 'Intermediate',
    minutes: 10,
    summary: 'Who bears risk, loss, and third-party claims under a contract.',
    whatItMeans: 'Liability and indemnity clauses allocate responsibility if something goes wrong. They may cap or exclude certain losses, require insurance, and explain when one party must cover claims brought by someone else.',
    whyItMatters: [
      'Public contracts can expose parties to significant third-party and service-delivery risks.',
      'Caps, exclusions, and insurance requirements determine what protection is realistic.',
      'Unclear indemnities can create open-ended exposure or duplicate coverage disputes.',
    ],
    commonMisunderstandings: [
      '"An indemnity is just another word for damages." Indemnities are specific promises to cover defined losses or claims.',
      '"Liability is always unlimited." Contracts often cap liability, though some exceptions may apply.',
      '"Insurance covers every claim." Policies have limits, exclusions, and notification conditions.',
    ],
    keyTerms: [
      LessonTerm(
        'Liability cap',
        'The maximum amount a party must pay for covered claims.',
      ),
      LessonTerm(
        'Indemnity',
        'A promise to cover specified losses or third-party claims.',
      ),
      LessonTerm(
        'Consequential loss',
        'Indirect losses flowing from a breach, such as lost profits.',
      ),
      LessonTerm(
        'Insurance obligation',
        'A duty to maintain specified cover and often provide evidence of it.',
      ),
      LessonTerm(
        'Third-party claim',
        'A claim brought by someone who is not a party to the contract.',
      ),
    ],
  ),
};

LessonContent lessonContentFor(String topicId) {
  final lesson = _lessons[topicId];
  if (lesson != null) return lesson;
  return LessonContent(
    id: topicId,
    title: 'Lesson',
    track: 'General',
    difficulty: 'Beginner',
    minutes: 5,
    summary: 'An introductory reading on public contract clauses.',
    whatItMeans: 'This lesson explains a common public contract clause in plain language and highlights what to check before you agree.',
    whyItMatters: const [
      'Clear contract reading helps you spot obligations and risks early.',
    ],
    commonMisunderstandings: const [
      'Contract language should be checked in context with related documents.',
    ],
    keyTerms: const [
      LessonTerm(
        'Clause',
        'A distinct provision within a contract or agreement.',
      ),
    ],
  );
}
