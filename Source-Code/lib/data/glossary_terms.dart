class GlossaryTerm {
  const GlossaryTerm({
    required this.term,
    required this.definition,
    this.aliases = const [],
  });

  final String term;
  final String definition;
  final List<String> aliases;

  String get letter => term.isEmpty ? '#' : term[0].toUpperCase();

  String get id {
    final slug = term
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug;
  }
}

const glossaryTerms = <GlossaryTerm>[
  GlossaryTerm(
    term: 'Audit Rights',
    definition: 'A clause that lets one party inspect records, accounts, or practices to check that the other side is following the agreement.',
    aliases: ['Audit right', 'Right to audit'],
  ),
  GlossaryTerm(
    term: 'Award Notice',
    definition: 'The published notice that identifies the winning bidder and key details of a contract after a tender process.',
  ),
  GlossaryTerm(
    term: 'Clawback',
    definition: 'A funder\'s right to recover money that was misspent, unearned, or paid in breach of the grant terms.',
  ),
  GlossaryTerm(
    term: 'Clause',
    definition: 'A distinct provision inside a contract that sets out a specific right, duty, or rule.',
  ),
  GlossaryTerm(
    term: 'Consequential Loss',
    definition: 'Indirect loss that flows from a breach, such as lost profits or lost business opportunities.',
    aliases: ['Consequential loss', 'Indirect loss'],
  ),
  GlossaryTerm(
    term: 'Cure Period',
    definition: 'The time a party has to fix a breach before the other side can terminate or escalate the dispute.',
    aliases: ['Cure period', 'Right to cure'],
  ),
  GlossaryTerm(
    term: 'Data Breach',
    definition: 'A security incident that risks unauthorised access, loss, or disclosure of personal data.',
  ),
  GlossaryTerm(
    term: 'Data Controller',
    definition:
        'The organisation that decides why and how personal data is used.',
  ),
  GlossaryTerm(
    term: 'Data Processor',
    definition: 'An organisation that handles personal data on behalf of a data controller.',
  ),
  GlossaryTerm(
    term: 'Dispute Escalation',
    definition: 'A staged process for referring a disagreement to senior representatives, mediation, or another forum before formal proceedings.',
  ),
  GlossaryTerm(
    term: 'Eligible Costs',
    definition: 'Expenses that the funder agrees to pay under the grant rules.',
  ),
  GlossaryTerm(
    term: 'Evaluation Criteria',
    definition:
        'The stated factors and weightings a public body uses to compare bids.',
  ),
  GlossaryTerm(
    term: 'Exit Plan',
    definition: 'The arrangements for handing over or winding down services when a contract ends.',
    aliases: ['Exit plan', 'Exit arrangements'],
  ),
  GlossaryTerm(
    term: 'Force Majeure',
    definition: 'A clause excusing a party from performance when an unexpected event beyond its control makes performance impossible—such as a natural disaster, war, or epidemic. It usually sets notice and mitigation duties and does not automatically end the contract.',
    aliases: ['Force majeure', 'Force-majeure'],
  ),
  GlossaryTerm(
    term: 'Grant Agreement',
    definition: 'The document setting out a funding award\'s purpose, conditions, reporting duties, and repayment rules.',
  ),
  GlossaryTerm(
    term: 'Indemnity',
    definition: 'A promise by one party to cover specified losses or third-party claims suffered by the other. It sits alongside, and may be limited by, liability caps and insurance.',
    aliases: ['Indemnify', 'Indemnification'],
  ),
  GlossaryTerm(
    term: 'Insurance Obligation',
    definition: 'A duty to maintain specified insurance cover and usually provide evidence of it.',
  ),
  GlossaryTerm(
    term: 'Key Performance Indicator (KPI)',
    definition: 'A measurable target used to track whether a service is meeting its agreed standard.',
    aliases: ['KPI', 'Key performance indicator'],
  ),
  GlossaryTerm(
    term: 'Liability Cap',
    definition: 'The maximum amount a party must pay for covered claims under the contract.',
  ),
  GlossaryTerm(
    term: 'Mandatory Requirement',
    definition: 'A condition a bidder must meet for its tender to be considered further.',
  ),
  GlossaryTerm(
    term: 'Milestone',
    definition: 'A defined deliverable or stage tied to reporting, acceptance, or payment.',
  ),
  GlossaryTerm(
    term: 'Monitoring Report',
    definition: 'A periodic update showing progress, spending, and delivery against the agreement.',
  ),
  GlossaryTerm(
    term: 'Notice of Default',
    definition: 'Formal written notice identifying a breach and the remedy required before further action.',
  ),
  GlossaryTerm(
    term: 'Payment Mechanism',
    definition: 'The rules linking invoices, deductions, and bonuses to delivered performance.',
  ),
  GlossaryTerm(
    term: 'Personal Data',
    definition: 'Information about an identified or identifiable person.',
  ),
  GlossaryTerm(
    term: 'Purpose Limitation',
    definition: 'The rule that personal data may only be used for the specific purposes stated and agreed.',
  ),
  GlossaryTerm(
    term: 'Retention Period',
    definition: 'The time personal data may be kept before it must be deleted or reviewed.',
  ),
  GlossaryTerm(
    term: 'Service Level',
    definition:
        'The standard of service a provider must deliver under the agreement.',
    aliases: ['Service level agreement', 'SLA'],
  ),
  GlossaryTerm(
    term: 'Standstill Period',
    definition: 'A short pause after an award decision, where rules provide one, before the contract is signed.',
  ),
  GlossaryTerm(
    term: 'Sub-processor',
    definition:
        'A third party engaged by a data processor to handle personal data.',
    aliases: ['Subprocessor'],
  ),
  GlossaryTerm(
    term: 'Subcontracting',
    definition: 'Passing part of the contract work to another organisation. It usually requires permission, flow-down terms, and the contractor remains responsible to the client.',
    aliases: ['Subcontract', 'Subcontractor'],
  ),
  GlossaryTerm(
    term: 'Survival',
    definition: 'Contract terms that continue to apply after the agreement ends, such as confidentiality or accrued payment rights.',
  ),
  GlossaryTerm(
    term: 'Tender',
    definition: 'The formal offer submitted in response to a public procurement opportunity.',
    aliases: ['Bid', 'Tender submission'],
  ),
  GlossaryTerm(
    term: 'Termination for Cause',
    definition: 'Ending the contract because the other party committed a material breach or failed to cure it.',
  ),
  GlossaryTerm(
    term: 'Termination for Convenience',
    definition: 'Ending the contract without anyone being at fault, usually on agreed notice and subject to payment for work already done. The clause will say whether and when this right is available.',
    aliases: ['Termination for convenience', 'Convenience termination'],
  ),
  GlossaryTerm(
    term: 'Third-party Claim',
    definition:
        'A claim brought by someone who is not a party to the contract.',
  ),
  GlossaryTerm(
    term: 'Variation',
    definition:
        'A formal written change to scope, price, or other contract terms.',
    aliases: ['Contract variation', 'Change order'],
  ),
];

final List<GlossaryTerm> sortedGlossaryTerms = List.unmodifiable(
  [...glossaryTerms]
    ..sort((a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase())),
);

String _normalizeTerm(String value) {
  return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
}

GlossaryTerm? findGlossaryTerm(String term) {
  final target = _normalizeTerm(term);
  for (final entry in glossaryTerms) {
    if (_normalizeTerm(entry.term) == target ||
        entry.aliases.any((alias) => _normalizeTerm(alias) == target)) {
      return entry;
    }
  }
  return null;
}
