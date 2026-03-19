import 'package:flutter/material.dart';

class WalkthroughStep {
  final String label;
  final String voiceover;
  final IconData icon;

  const WalkthroughStep({
    required this.label,
    required this.voiceover,
    required this.icon,
  });
}

class WalkthroughPhase {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color darkColor;
  final List<WalkthroughStep> steps;

  const WalkthroughPhase({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.darkColor,
    required this.steps,
  });
}

const kIntroVoiceover =
    'Welcome to LabFlow. A FHIR-native Laboratory Information and Management System, '
    'purpose-built for NHS pathology laboratories. '
    'This walkthrough demonstrates the complete sample lifecycle, '
    'from registration through to validated FHIR output. '
    'LabFlow orchestrates sample receipt, instrument scheduling, real-time result acquisition, '
    'quality control evaluation, clinical validation, and standards-compliant FHIR R4 output, '
    'all in a single integrated platform.';

const kOutroVoiceover =
    'That completes the LabFlow workflow walkthrough. '
    'From sample registration through intelligent scheduling, instrument analysis, '
    'results processing, clinical validation, quality control, failure recovery, '
    'and FHIR integration, LabFlow provides a complete, standards-compliant '
    'laboratory information management system for NHS pathology. '
    'Thank you for watching.';

final kPhases = <WalkthroughPhase>[
  // ── Phase 1: Sample Registration ──
  WalkthroughPhase(
    id: 'registration',
    title: 'Sample Registration',
    subtitle: 'Phase 1 — Sample intake and test ordering',
    icon: Icons.local_hospital,
    color: const Color(0xFF1565C0),
    darkColor: const Color(0xFF0D47A1),
    steps: [
      WalkthroughStep(
        label: 'Scan Barcode',
        icon: Icons.qr_code_scanner,
        voiceover:
            'The process begins when a biomedical scientist scans the sample barcode. '
            'LabFlow supports camera-based scanning or manual barcode entry, '
            'eliminating the need for dedicated scanning hardware. '
            'The barcode uniquely identifies the sample throughout its lifecycle.',
      ),
      WalkthroughStep(
        label: 'Identify Patient',
        icon: Icons.person_search,
        voiceover:
            'The patient is identified using their NHS Number or Medical Record Number. '
            'When connected to the Patient Administration System, '
            'patient details such as name, date of birth, and ward populate automatically, '
            'reducing manual data entry and transcription errors.',
      ),
      WalkthroughStep(
        label: 'Select Test Panels',
        icon: Icons.science,
        voiceover:
            'Test panels are selected from the available menu. '
            'Multiple panels can be ordered for a single sample. '
            'Common panels include C-Reactive Protein, Full Blood Count, '
            'Urea and Electrolytes, Liver Function Tests, Troponin, Coagulation, '
            'Thyroid Function, and many more.',
      ),
      WalkthroughStep(
        label: 'Set Priority',
        icon: Icons.priority_high,
        voiceover:
            'Priority determines scheduling order and turnaround time targets. '
            'STAT samples, shown in red, must complete within 60 minutes and always schedule first. '
            'Urgent samples, in orange, allow 2 hours. '
            'Routine samples, in blue, allow 4 hours. '
            'STAT samples always take precedence over all others.',
      ),
      WalkthroughStep(
        label: 'Register & Schedule',
        icon: Icons.check_circle,
        voiceover:
            'Clicking Register and Schedule simultaneously creates the sample record '
            'and triggers the intelligent scheduling engine. '
            'All requested tests are automatically assigned to the most appropriate '
            'available instruments based on capability, availability, and current workload.',
      ),
    ],
  ),

  // ── Phase 2: Intelligent Scheduling ──
  WalkthroughPhase(
    id: 'scheduling',
    title: 'Intelligent Scheduling',
    subtitle: 'Phase 2 — Priority-aware instrument allocation',
    icon: Icons.calendar_today,
    color: const Color(0xFF00A499),
    darkColor: const Color(0xFF00796B),
    steps: [
      WalkthroughStep(
        label: 'Priority Ordering',
        icon: Icons.sort,
        voiceover:
            'The scheduling engine processes tests in strict priority order. '
            'STAT tests are always scheduled first, then Urgent, then Routine. '
            'Within the same priority band, tests follow first-in, first-out ordering. '
            'This ensures critical patient results are never delayed by routine workload.',
      ),
      WalkthroughStep(
        label: 'Instrument Matching',
        icon: Icons.device_hub,
        voiceover:
            'Each test code is matched to capable instruments. '
            'Chemistry tests like CRP and Liver Function route to cobas analysers. '
            'Haematology tests like Full Blood Count go to the Sysmex XN-9100. '
            'Coagulation tests route to the Stago STA-R. '
            'Immunoassay tests like Troponin go to the Alinity.',
      ),
      WalkthroughStep(
        label: 'Load Balancing',
        icon: Icons.balance,
        voiceover:
            'When multiple instruments can run the same test, '
            'LabFlow selects the one with the fewest queued samples, '
            'automatically balancing the workload across available analysers. '
            'For example, chemistry tests are split between cobas Bay 1 and Bay 2 '
            'based on current queue depth.',
      ),
      WalkthroughStep(
        label: 'Gantt Allocation',
        icon: Icons.view_timeline,
        voiceover:
            'A schedule slot is allocated on the Gantt chart with a calculated start time '
            'and estimated duration. Red bars indicate STAT priority, '
            'orange bars for Urgent, and blue bars for Routine. '
            'The real-time NOW cursor shows the current time position. '
            'Views can be adjusted from 2 hours up to 24 hours.',
      ),
      WalkthroughStep(
        label: 'Real-time Updates',
        icon: Icons.sync,
        voiceover:
            'All dashboard KPIs update in real time via SignalR WebSocket connections. '
            'No page refresh is required. '
            'The four summary cards show Pending, Scheduled, Running, and Completed counts. '
            'The Live Events feed displays timestamped instrument status changes and test starts.',
      ),
    ],
  ),

  // ── Phase 3: Instrument Analysis ──
  WalkthroughPhase(
    id: 'analysis',
    title: 'Instrument Analysis',
    subtitle: 'Phase 3 — Middleware communication and result acquisition',
    icon: Icons.precision_manufacturing,
    color: const Color(0xFF7B2D8E),
    darkColor: const Color(0xFF4A148C),
    steps: [
      WalkthroughStep(
        label: 'Test Starts Running',
        icon: Icons.play_circle,
        voiceover:
            'When the scheduled start time arrives, the test status changes to Running. '
            'The instrument badge on the Gantt chart updates to show Running status. '
            'The Live Events feed displays a Test Started notification with the instrument name '
            'and test code.',
      ),
      WalkthroughStep(
        label: 'ASTM / HL7 Communication',
        icon: Icons.cell_tower,
        voiceover:
            'The instrument analyses the sample and transmits results via standardised protocols. '
            'ASTM E1394 is used by cobas, Sysmex, and Stago instruments. '
            'HL7 version 2.5.1 with MLLP framing is used by Alinity and ABL90. '
            'All communication flows over TCP/IP network connections.',
      ),
      WalkthroughStep(
        label: 'Middleware Receives',
        icon: Icons.download,
        voiceover:
            'LabFlow\'s TCP listener receives the raw message on the configured port. '
            'Each instrument has its own dedicated port, typically in the range 9101 to 9106. '
            'The raw message appears in the Live Message Feed on the Middleware page, '
            'providing full visibility into instrument communications.',
      ),
      WalkthroughStep(
        label: 'Protocol Parsing',
        icon: Icons.settings,
        voiceover:
            'The ASTM Protocol Handler or HL7 v2 Parser extracts structured data '
            'from the raw instrument message. '
            'This includes the test code, measured value, unit of measurement, '
            'reference range, and abnormal flag. '
            'The parser handles all framing, checksums, and acknowledgement responses.',
      ),
      WalkthroughStep(
        label: 'Panel Mapping',
        icon: Icons.account_tree,
        voiceover:
            'Individual analyte results such as Sodium, Potassium, and Chloride '
            'are mapped back to the panel-level test request, in this case Urea and Electrolytes. '
            'This Panel Analyte Mapping bridges what clinicians order at the panel level '
            'with what instruments return at the individual analyte level.',
      ),
    ],
  ),

  // ── Phase 4: Results Processing ──
  WalkthroughPhase(
    id: 'results',
    title: 'Results Processing',
    subtitle: 'Phase 4 — Analyte evaluation and flag assignment',
    icon: Icons.assignment,
    color: const Color(0xFFE65100),
    darkColor: const Color(0xFFBF360C),
    steps: [
      WalkthroughStep(
        label: 'Results Stored',
        icon: Icons.save,
        voiceover:
            'Each analyte value is stored with its unit, reference range, '
            'and calculated abnormal flag. '
            'Panels use a compound format showing all analytes together. '
            'For example, a UE panel stores Sodium 142, Potassium 4.8, '
            'Urea 6.2, and Creatinine 88, each in their respective SI units.',
      ),
      WalkthroughStep(
        label: 'Flags Assigned',
        icon: Icons.flag,
        voiceover:
            'Each analyte is automatically flagged based on configurable reference ranges. '
            'Normal results show a green indicator. '
            'High or Low results show an amber warning. '
            'Critical High or Critical Low results show a red alert. '
            'These thresholds are age and sex-specific where clinically appropriate.',
      ),
      WalkthroughStep(
        label: 'Panel Cards Render',
        icon: Icons.dashboard,
        voiceover:
            'Results appear as expandable panel cards with visual range bars. '
            'Each card shows the test code, panel name, analyte count, and overall status. '
            'Clicking a panel expands it to reveal individual analyte rows. '
            'A graphical range bar shows where each result falls within its reference interval. '
            'Critical or abnormal panels auto-expand for immediate visibility.',
      ),
      WalkthroughStep(
        label: 'TAT Calculated',
        icon: Icons.timer,
        voiceover:
            'Turnaround time is calculated as the difference between sample receipt '
            'and result completion. '
            'This is displayed as a progress bar against the target turnaround time. '
            'Breaches, where the actual time exceeds the target, are flagged in red. '
            'Per-test TAT tracking enables detailed performance analysis.',
      ),
      WalkthroughStep(
        label: 'Schedule Completes',
        icon: Icons.task_alt,
        voiceover:
            'The schedule slot status moves to Complete. '
            'The Gantt bar is removed from the active timeline. '
            'The Live Events feed shows a Result Complete notification with the measured TAT. '
            'The Completed KPI card on the dashboard increments in real time.',
      ),
    ],
  ),

  // ── Phase 5: Validation & Reporting ──
  WalkthroughPhase(
    id: 'validation',
    title: 'Validation & Reporting',
    subtitle: 'Phase 5 — Clinical review and report generation',
    icon: Icons.verified,
    color: const Color(0xFF2E7D32),
    darkColor: const Color(0xFF1B5E20),
    steps: [
      WalkthroughStep(
        label: 'Review Results',
        icon: Icons.visibility,
        voiceover:
            'A Senior Biomedical Scientist, Section Lead, or Lab Manager '
            'opens the sample results page. '
            'The validation banner at the top shows how many tests are awaiting validation. '
            'Only staff at Band 6 or above have permission to validate results, '
            'enforced by LabFlow\'s role-based access control.',
      ),
      WalkthroughStep(
        label: 'Validate Individual',
        icon: Icons.check_box,
        voiceover:
            'Each panel can be validated individually by clicking its Validate button. '
            'The button changes to a green tick showing the validation timestamp '
            'and the name of the validating scientist. '
            'This allows partial validation where some panels may need further review.',
      ),
      WalkthroughStep(
        label: 'Validate All',
        icon: Icons.done_all,
        voiceover:
            'Clicking Validate All authorises all pending results for the sample in one action. '
            'A confirmation dialog appears to prevent accidental validation. '
            'Once confirmed, all panels are marked as validated simultaneously. '
            'The sample status changes to Complete.',
      ),
      WalkthroughStep(
        label: 'Print Report',
        icon: Icons.print,
        voiceover:
            'A print-ready clinical laboratory report is generated for each validated sample. '
            'The report includes patient details, sample metadata, '
            'a results table with analyte values, units, reference ranges, and visual flags, '
            'instrument attribution, and per-test turnaround times. '
            'Reports can be printed or exported as PDF.',
      ),
      WalkthroughStep(
        label: 'FHIR Published',
        icon: Icons.cloud_upload,
        voiceover:
            'Validated results are immediately available as FHIR R4 DiagnosticReport resources '
            'using UK Core profiles. The report status changes to final. '
            'These resources are accessible via the REST API for consumption '
            'by NHS systems including GP Connect, Shared Care Records, and NHS Spine.',
      ),
    ],
  ),

  // ── Phase 6: Quality Control ──
  WalkthroughPhase(
    id: 'qc',
    title: 'Quality Control',
    subtitle: 'Phase 6 — ISO 15189 Westgard multi-rule evaluation',
    icon: Icons.verified_user,
    color: const Color(0xFFC62828),
    darkColor: const Color(0xFFB71C1C),
    steps: [
      WalkthroughStep(
        label: 'Run QC Material',
        icon: Icons.biotech,
        voiceover:
            'At the start of each day or shift, quality control materials are run on each instrument '
            'at Level 1, normal, and Level 2, abnormal concentration levels. '
            'This is a mandatory ISO 15189 requirement to verify that instruments '
            'are producing accurate and reliable results before processing patient samples.',
      ),
      WalkthroughStep(
        label: 'Submit QC Result',
        icon: Icons.edit_note,
        voiceover:
            'The biomedical scientist submits the measured QC value via the Submit QC form. '
            'They select the instrument, analyte, and control level, then enter the measured value. '
            'The Z-score, which indicates how many standard deviations the result is from the mean, '
            'is calculated automatically.',
      ),
      WalkthroughStep(
        label: 'Westgard Evaluation',
        icon: Icons.rule,
        voiceover:
            'Six Westgard rules are evaluated automatically. '
            '1-2s is a warning when a result exceeds 2 standard deviations. '
            '1-3s triggers immediate rejection for random error. '
            '2-2s detects systematic error. R-4s detects random error over a 4 SD range. '
            '4-1s detects systematic shift. 10x detects systematic drift. '
            'Each result receives a PASS or FAIL determination with specific rule citation.',
      ),
      WalkthroughStep(
        label: 'Levey-Jennings Chart',
        icon: Icons.show_chart,
        voiceover:
            'An interactive Levey-Jennings chart plots individual QC measurements over time. '
            'Horizontal lines show plus and minus 1, 2, and 3 standard deviation control limits. '
            'Data points are colour-coded green for Pass and red for Fail. '
            'Summary statistics show total points, pass count, fail count, mean, and standard deviation.',
      ),
      WalkthroughStep(
        label: 'Alert on Failure',
        icon: Icons.notification_important,
        voiceover:
            'A failed QC result triggers an alert badge in the navigation bar, '
            'an entry in the Alerts page with severity classification, '
            'and a notification to the Section Lead. '
            'The affected instrument is flagged, '
            'and patient results may be held pending investigation and corrective action.',
      ),
    ],
  ),

  // ── Phase 7: Failure & Recovery ──
  WalkthroughPhase(
    id: 'failure',
    title: 'Failure & Recovery',
    subtitle: 'Phase 7 — Error handling and test reruns',
    icon: Icons.build,
    color: const Color(0xFFF57F17),
    darkColor: const Color(0xFFE65100),
    steps: [
      WalkthroughStep(
        label: 'Detect Problem',
        icon: Icons.warning,
        voiceover:
            'Problems can arise from instrument errors mid-run, '
            'sample quality issues, QC failures invalidating a batch of results, '
            'or a test running significantly past its expected completion time. '
            'LabFlow provides visual indicators and timeout warnings to flag these situations.',
      ),
      WalkthroughStep(
        label: 'Fail Test',
        icon: Icons.cancel,
        voiceover:
            'A lab manager clicks the Fail button on the results page. '
            'The test status changes to Failed. The schedule slot is marked as Cancelled. '
            'The turnaround time is still recorded for performance tracking. '
            'All state transitions are captured in the immutable audit trail.',
      ),
      WalkthroughStep(
        label: 'Cancel Test',
        icon: Icons.block,
        voiceover:
            'If a test was ordered in error, the Cancel action is used instead. '
            'The test status changes to Cancelled. '
            'This is a terminal state with no further action possible. '
            'The distinction between Fail and Cancel supports accurate workload reporting.',
      ),
      WalkthroughStep(
        label: 'Rerun Test',
        icon: Icons.refresh,
        voiceover:
            'Clicking the Rerun button on a failed test clears all existing result data. '
            'The old schedule slot is deleted, maintaining the one-to-one relationship constraint. '
            'The test resets to Pending status, ready for fresh scheduling.',
      ),
      WalkthroughStep(
        label: 'Auto-Reschedule',
        icon: Icons.schedule_send,
        voiceover:
            'The scheduling engine immediately picks up the Pending test '
            'and allocates it to the next available instrument, '
            'which may be a different instrument from the original. '
            'A new Gantt bar appears on the schedule. '
            'The test proceeds through the full workflow again from the scheduling phase.',
      ),
    ],
  ),

  // ── Phase 8: FHIR Integration ──
  WalkthroughPhase(
    id: 'fhir',
    title: 'FHIR R4 Integration',
    subtitle: 'Phase 8 — Standards-compliant NHS output',
    icon: Icons.language,
    color: const Color(0xFF0277BD),
    darkColor: const Color(0xFF01579B),
    steps: [
      WalkthroughStep(
        label: 'Capability Statement',
        icon: Icons.description,
        voiceover:
            'The FHIR API exposes a CapabilityStatement at the metadata endpoint. '
            'This declares all supported resources: DiagnosticReport, Observation, '
            'Patient, Specimen, ServiceRequest, Organization, and Bundle. '
            'It enables automated discovery by NHS integration platforms.',
      ),
      WalkthroughStep(
        label: 'Diagnostic Report',
        icon: Icons.summarize,
        voiceover:
            'Each validated laboratory report is published as a FHIR DiagnosticReport resource '
            'conforming to the UK Core DiagnosticReport Lab profile. '
            'It includes mandatory DAPB4101 elements: status, category, SNOMED code, '
            'subject with NHS Number, effective date, issued timestamp, and result references.',
      ),
      WalkthroughStep(
        label: 'Observations',
        icon: Icons.search,
        voiceover:
            'Each individual analyte result is represented as a FHIR Observation resource '
            'with SNOMED CT and LOINC coding, measured value with SI units, '
            'reference range, and interpretation flag. '
            'Observations are linked to their parent DiagnosticReport via result references.',
      ),
      WalkthroughStep(
        label: 'Complete Bundle',
        icon: Icons.inventory_2,
        voiceover:
            'A complete FHIR Bundle packages the Patient resource, all DiagnosticReports, '
            'and all linked Observations into a single retrievable package. '
            'The Bundle endpoint accepts patient NHS Number as a query parameter, '
            'returning the full laboratory record.',
      ),
      WalkthroughStep(
        label: 'NHS Integration',
        icon: Icons.account_balance,
        voiceover:
            'LabFlow\'s FHIR output is standards-compliant and ready for integration '
            'with GP Connect, Shared Care Records, and NHS Spine. '
            'The NHS Number serves as the primary patient identifier. '
            'All resources align with DAPB4101, the NHS Pathology FHIR Implementation Guide. '
            'No middleware translation layer is required.',
      ),
    ],
  ),
];
