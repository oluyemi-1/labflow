import 'dart:math';
import 'package:flutter/material.dart';

/// Returns the appropriate mockup widget for the given phase and step.
Widget buildMockup(String phaseId, int stepIndex, double progress) {
  switch (phaseId) {
    case 'registration':
      return _RegistrationMockup(stepIndex: stepIndex, progress: progress);
    case 'scheduling':
      return _SchedulingMockup(stepIndex: stepIndex, progress: progress);
    case 'analysis':
      return _InstrumentMockup(stepIndex: stepIndex, progress: progress);
    case 'results':
      return _ResultsMockup(stepIndex: stepIndex, progress: progress);
    case 'validation':
      return _ValidationMockup(stepIndex: stepIndex, progress: progress);
    case 'qc':
      return _QCMockup(stepIndex: stepIndex, progress: progress);
    case 'failure':
      return _FailureMockup(stepIndex: stepIndex, progress: progress);
    case 'fhir':
      return _FHIRMockup(stepIndex: stepIndex, progress: progress);
    default:
      return const SizedBox.shrink();
  }
}

// ─── Shared Helpers ────────────────────────────────────────────────────────

class _MockupCard extends StatelessWidget {
  final Widget child;
  final Color? borderColor;

  const _MockupCard({required this.child, this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1526),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor ?? const Color(0x1AFFFFFF),
        ),
      ),
      child: child,
    );
  }
}

class _AnimatedField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final double progress;
  final Color accentColor;

  const _AnimatedField({
    required this.label,
    required this.value,
    required this.icon,
    required this.progress,
    this.accentColor = const Color(0xFF00A499),
  });

  @override
  Widget build(BuildContext context) {
    final chars = (value.length * progress.clamp(0.0, 1.0)).round().clamp(0, value.length);
    final displayValue = value.substring(0, chars);
    return Opacity(
      opacity: progress.clamp(0.0, 1.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2236),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accentColor.withAlpha(77)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: accentColor),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withAlpha(128),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                displayValue,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                ),
              ),
            ),
            if (progress >= 1.0)
              Icon(Icons.check_circle, size: 16, color: accentColor),
          ],
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final double progress;

  const _PriorityBadge({
    required this.label,
    required this.color,
    required this.selected,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: progress.clamp(0.0, 1.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withAlpha(51) : const Color(0xFF1A2236),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? color : const Color(0x33FFFFFF),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: color.withAlpha(64), blurRadius: 12)]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? color : Colors.white54,
          ),
        ),
      ),
    );
  }
}

class _TestChip extends StatelessWidget {
  final String label;
  final Color color;
  final double progress;

  const _TestChip({
    required this.label,
    required this.color,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: progress.clamp(0.0, 1.0),
      child: Transform.scale(
        scale: 0.8 + 0.2 * progress.clamp(0.0, 1.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withAlpha(128)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── GanttBar ──────────────────────────────────────────────────────────────

class _GanttBar extends StatelessWidget {
  final String label;
  final Color color;
  final double widthFactor;
  final double offsetFactor;
  final double progress;

  const _GanttBar({
    required this.label,
    required this.color,
    required this.widthFactor,
    required this.offsetFactor,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: progress.clamp(0.0, 1.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          return Stack(
            children: [
              Positioned(
                left: totalWidth * offsetFactor,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  width: totalWidth * widthFactor * progress.clamp(0.0, 1.0),
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withAlpha(179)],
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: color.withAlpha(77),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Center(
                    child: progress > 0.5
                        ? Text(
                            label,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Registration Mockup ───────────────────────────────────────────────────

class _RegistrationMockup extends StatelessWidget {
  final int stepIndex;
  final double progress;

  const _RegistrationMockup({required this.stepIndex, required this.progress});

  @override
  Widget build(BuildContext context) {
    return _MockupCard(
      borderColor: const Color(0xFF1565C0).withAlpha(77),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          if (stepIndex >= 0)
            _AnimatedField(
              label: 'BARCODE',
              value: 'LAB-2024-00847',
              icon: Icons.qr_code_scanner,
              progress: stepIndex == 0 ? progress : (stepIndex > 0 ? 1.0 : 0.0),
              accentColor: const Color(0xFF1565C0),
            ),
          if (stepIndex >= 1)
            _AnimatedField(
              label: 'NHS No.',
              value: '943 476 5919',
              icon: Icons.person,
              progress: stepIndex == 1 ? progress : (stepIndex > 1 ? 1.0 : 0.0),
              accentColor: const Color(0xFF1565C0),
            ),
          if (stepIndex >= 2) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'TEST PANELS',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withAlpha(102),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _TestChip(label: 'CRP', color: const Color(0xFF1565C0), progress: stepIndex == 2 ? (progress * 4).clamp(0, 1) : 1),
                _TestChip(label: 'FBC', color: const Color(0xFF7B2D8E), progress: stepIndex == 2 ? ((progress - 0.25) * 4).clamp(0, 1) : 1),
                _TestChip(label: 'UE', color: const Color(0xFFE65100), progress: stepIndex == 2 ? ((progress - 0.5) * 4).clamp(0, 1) : 1),
                _TestChip(label: 'LFT', color: const Color(0xFF2E7D32), progress: stepIndex == 2 ? ((progress - 0.75) * 4).clamp(0, 1) : 1),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (stepIndex >= 3) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'PRIORITY',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withAlpha(102),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _PriorityBadge(
                    label: 'STAT',
                    color: Colors.red,
                    selected: stepIndex >= 3,
                    progress: stepIndex == 3 ? progress : 1,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PriorityBadge(
                    label: 'Urgent',
                    color: Colors.orange,
                    selected: false,
                    progress: stepIndex == 3 ? progress : 1,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PriorityBadge(
                    label: 'Routine',
                    color: const Color(0xFF1565C0),
                    selected: false,
                    progress: stepIndex == 3 ? progress : 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (stepIndex >= 4) ...[
            const SizedBox(height: 8),
            Opacity(
              opacity: stepIndex == 4 ? progress.clamp(0.0, 1.0) : 1.0,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1565C0),
                      const Color(0xFF0D47A1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1565C0).withAlpha(77),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      stepIndex == 4 && progress > 0.7
                          ? Icons.check_circle
                          : Icons.send,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      stepIndex == 4 && progress > 0.7
                          ? 'Registered & Scheduled'
                          : 'Register & Schedule',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.local_hospital, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Register Sample',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              '/Samples/Create',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF4A5A7A),
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Scheduling Mockup ─────────────────────────────────────────────────────

class _SchedulingMockup extends StatelessWidget {
  final int stepIndex;
  final double progress;

  const _SchedulingMockup({required this.stepIndex, required this.progress});

  @override
  Widget build(BuildContext context) {
    return _MockupCard(
      borderColor: const Color(0xFF00A499).withAlpha(77),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKPIRow(),
          const SizedBox(height: 16),
          _buildGanttChart(),
        ],
      ),
    );
  }

  Widget _buildKPIRow() {
    final kpis = [
      {'label': 'Pending', 'value': stepIndex >= 1 ? '0' : '4', 'color': const Color(0xFFF57F17)},
      {'label': 'Scheduled', 'value': stepIndex >= 3 ? '4' : '0', 'color': const Color(0xFF00A499)},
      {'label': 'Running', 'value': stepIndex >= 4 ? '1' : '0', 'color': const Color(0xFF1565C0)},
      {'label': 'Completed', 'value': '12', 'color': const Color(0xFF2E7D32)},
    ];

    return Row(
      children: kpis.map((kpi) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              color: (kpi['color'] as Color).withAlpha(20),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: (kpi['color'] as Color).withAlpha(51)),
            ),
            child: Column(
              children: [
                Text(
                  kpi['value'] as String,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: kpi['color'] as Color,
                  ),
                ),
                Text(
                  kpi['label'] as String,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withAlpha(128),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGanttChart() {
    final instruments = [
      {
        'name': 'cobas Bay 1',
        'bars': [
          {'label': 'CRP', 'color': Colors.red, 'width': 0.2, 'offset': 0.05},
          {'label': 'LFT', 'color': const Color(0xFF1565C0), 'width': 0.25, 'offset': 0.3},
        ],
      },
      {
        'name': 'cobas Bay 2',
        'bars': [
          {'label': 'UE', 'color': Colors.orange, 'width': 0.22, 'offset': 0.1},
        ],
      },
      {
        'name': 'Sysmex XN',
        'bars': [
          {'label': 'FBC', 'color': Colors.red, 'width': 0.18, 'offset': 0.02},
          {'label': 'FBC', 'color': const Color(0xFF1565C0), 'width': 0.18, 'offset': 0.25},
        ],
      },
      {
        'name': 'Stago STA-R',
        'bars': [
          {'label': 'COAG', 'color': const Color(0xFF1565C0), 'width': 0.3, 'offset': 0.15},
        ],
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.view_timeline, size: 16, color: const Color(0xFF00A499)),
            const SizedBox(width: 6),
            Text(
              'INSTRUMENT TIMELINE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white.withAlpha(128),
              ),
            ),
            const Spacer(),
            Text(
              '4h view',
              style: TextStyle(fontSize: 10, color: Colors.white.withAlpha(77)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...instruments.asMap().entries.map((entry) {
          final idx = entry.key;
          final inst = entry.value;
          final bars = inst['bars'] as List<Map<String, dynamic>>;
          final instrProgress = stepIndex >= 3
              ? progress
              : stepIndex > 3
                  ? 1.0
                  : ((stepIndex * 5 + (progress * 5).round()) > idx * 2 ? 1.0 : 0.0);

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  child: Text(
                    inst['name'] as String,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withAlpha(153),
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2236),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Stack(
                      children: [
                        // NOW cursor
                        if (stepIndex >= 3)
                          Positioned(
                            left: (stepIndex >= 4 ? 0.15 : 0.08) * 200,
                            top: 0,
                            bottom: 0,
                            child: Container(
                              width: 1.5,
                              color: Colors.white.withAlpha(77),
                            ),
                          ),
                        ...bars.map((bar) {
                          return _GanttBar(
                            label: bar['label'] as String,
                            color: bar['color'] as Color,
                            widthFactor: bar['width'] as double,
                            offsetFactor: bar['offset'] as double,
                            progress: instrProgress,
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ─── Instrument Mockup ─────────────────────────────────────────────────────

class _InstrumentMockup extends StatelessWidget {
  final int stepIndex;
  final double progress;

  const _InstrumentMockup({required this.stepIndex, required this.progress});

  @override
  Widget build(BuildContext context) {
    return _MockupCard(
      borderColor: const Color(0xFF7B2D8E).withAlpha(77),
      child: Column(
        children: [
          _buildConnectionDiagram(),
          if (stepIndex >= 2) ...[
            const SizedBox(height: 16),
            _buildMessageFeed(),
          ],
        ],
      ),
    );
  }

  Widget _buildConnectionDiagram() {
    return Row(
      children: [
        // LabFlow side
        _buildNode('LabFlow', Icons.computer, const Color(0xFF00A499), true),
        Expanded(
          child: Column(
            children: [
              _buildConnectionLine(
                stepIndex >= 1 ? progress : 0,
                stepIndex >= 1,
              ),
              const SizedBox(height: 4),
              if (stepIndex >= 1)
                Text(
                  stepIndex >= 1 && stepIndex < 3 ? 'ASTM E1394' : 'HL7 v2.5.1',
                  style: TextStyle(
                    fontSize: 9,
                    color: const Color(0xFF7B2D8E).withAlpha(179),
                    fontFamily: 'monospace',
                  ),
                ),
            ],
          ),
        ),
        // Instrument side
        _buildNode(
          stepIndex <= 1
              ? 'cobas 8000'
              : stepIndex == 2
                  ? 'Middleware'
                  : stepIndex == 3
                      ? 'Parser'
                      : 'Mapper',
          stepIndex <= 1
              ? Icons.precision_manufacturing
              : stepIndex == 2
                  ? Icons.dns
                  : stepIndex == 3
                      ? Icons.settings
                      : Icons.account_tree,
          const Color(0xFF7B2D8E),
          stepIndex >= 0,
        ),
      ],
    );
  }

  Widget _buildNode(String label, IconData icon, Color color, bool active) {
    return Opacity(
      opacity: active ? 1.0 : 0.3,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withAlpha(102)),
              boxShadow: active
                  ? [BoxShadow(color: color.withAlpha(51), blurRadius: 12)]
                  : null,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white.withAlpha(179),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionLine(double progress, bool active) {
    return SizedBox(
      height: 24,
      child: CustomPaint(
        size: const Size(double.infinity, 24),
        painter: _DataFlowPainter(
          progress: progress,
          color: active ? const Color(0xFF7B2D8E) : Colors.white24,
        ),
      ),
    );
  }

  Widget _buildMessageFeed() {
    final messages = [
      {'time': '09:14:23', 'msg': 'STX|H|\\^&|||cobas^8000|||||||LIS2-A2|P|1|'},
      {'time': '09:14:24', 'msg': 'STX|R|1|^^^CRP|42.5|mg/L|0.0-5.0|H|||F|'},
      {'time': '09:14:24', 'msg': 'STX|L|1|N|'},
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.terminal, size: 14, color: const Color(0xFF7B2D8E)),
              const SizedBox(width: 6),
              Text(
                'LIVE MESSAGE FEED',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withAlpha(128),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...messages.asMap().entries.map((entry) {
            final idx = entry.key;
            final m = entry.value;
            final msgProgress = ((progress - idx * 0.3) * 3).clamp(0.0, 1.0);
            return Opacity(
              opacity: stepIndex > 2 ? 1.0 : msgProgress,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Text(
                      m['time']!,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white.withAlpha(77),
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        m['msg']!,
                        style: TextStyle(
                          fontSize: 10,
                          color: const Color(0xFF7B2D8E).withAlpha(204),
                          fontFamily: 'monospace',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _DataFlowPainter extends CustomPainter {
  final double progress;
  final Color color;

  _DataFlowPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withAlpha(77)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );

    // Animated dot
    if (progress > 0) {
      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      final x = size.width * ((progress * 3) % 1.0);
      canvas.drawCircle(Offset(x, size.height / 2), 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DataFlowPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ─── Results Mockup ────────────────────────────────────────────────────────

class _ResultsMockup extends StatelessWidget {
  final int stepIndex;
  final double progress;

  const _ResultsMockup({required this.stepIndex, required this.progress});

  @override
  Widget build(BuildContext context) {
    return _MockupCard(
      borderColor: const Color(0xFFE65100).withAlpha(77),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildResultHeader(),
          const SizedBox(height: 12),
          ..._buildAnalyteRows(),
          if (stepIndex >= 3) ...[
            const SizedBox(height: 12),
            _buildTATBar(),
          ],
        ],
      ),
    );
  }

  Widget _buildResultHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE65100).withAlpha(51),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'UE',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFFE65100),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Urea & Electrolytes',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const Spacer(),
        if (stepIndex >= 1)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: stepIndex >= 1 && progress > 0.5
                  ? Colors.amber.withAlpha(26)
                  : Colors.green.withAlpha(26),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              stepIndex >= 1 && progress > 0.5 ? 'ABNORMAL' : 'NORMAL',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: stepIndex >= 1 && progress > 0.5
                    ? Colors.amber
                    : Colors.green,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildAnalyteRows() {
    final analytes = [
      {'code': 'Na', 'name': 'Sodium', 'value': '142', 'unit': 'mmol/L', 'low': 133, 'high': 146, 'actual': 142, 'flag': 'N'},
      {'code': 'K', 'name': 'Potassium', 'value': '4.8', 'unit': 'mmol/L', 'low': 3.5, 'high': 5.3, 'actual': 4.8, 'flag': 'N'},
      {'code': 'Urea', 'name': 'Urea', 'value': '6.2', 'unit': 'mmol/L', 'low': 2.5, 'high': 7.8, 'actual': 6.2, 'flag': 'N'},
      {'code': 'Cr', 'name': 'Creatinine', 'value': '112', 'unit': 'umol/L', 'low': 59, 'high': 104, 'actual': 112, 'flag': 'H'},
    ];

    return analytes.asMap().entries.map((entry) {
      final idx = entry.key;
      final a = entry.value;
      final rowProgress = stepIndex > 0
          ? 1.0
          : stepIndex == 0
              ? ((progress - idx * 0.2) * 5).clamp(0.0, 1.0)
              : 0.0;

      final low = (a['low'] as num).toDouble();
      final high = (a['high'] as num).toDouble();
      final actual = (a['actual'] as num).toDouble();
      final rangeFraction = ((actual - low) / (high - low)).clamp(0.0, 1.0);
      final isHigh = a['flag'] == 'H';

      return Opacity(
        opacity: rowProgress,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 36,
                    child: Text(
                      a['code'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withAlpha(179),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      a['name'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withAlpha(128),
                      ),
                    ),
                  ),
                  Text(
                    '${a['value']} ${a['unit']}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isHigh ? Colors.amber : Colors.white,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (stepIndex >= 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isHigh
                            ? Colors.amber.withAlpha(26)
                            : Colors.green.withAlpha(26),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        isHigh ? 'HIGH' : 'N',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: isHigh ? Colors.amber : Colors.green,
                        ),
                      ),
                    ),
                ],
              ),
              if (stepIndex >= 2) ...[
                const SizedBox(height: 4),
                _buildRangeBar(rangeFraction, isHigh, low, high),
              ],
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildRangeBar(double fraction, bool isHigh, double low, double high) {
    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            low.toStringAsFixed(0),
            style: TextStyle(fontSize: 8, color: Colors.white.withAlpha(77)),
          ),
        ),
        Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              color: const Color(0xFF1A2236),
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: fraction,
              child: Container(
                decoration: BoxDecoration(
                  color: isHigh ? Colors.amber : const Color(0xFF00A499),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            high.toStringAsFixed(0),
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 8, color: Colors.white.withAlpha(77)),
          ),
        ),
      ],
    );
  }

  Widget _buildTATBar() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2236),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.timer, size: 14, color: Colors.white.withAlpha(128)),
          const SizedBox(width: 8),
          Text(
            'TAT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white.withAlpha(128),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: 0.45 * progress.clamp(0.0, 1.0),
                backgroundColor: const Color(0xFF0F1526),
                color: const Color(0xFF00A499),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '27min / 60min',
            style: TextStyle(
              fontSize: 10,
              color: const Color(0xFF00A499),
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Validation Mockup ─────────────────────────────────────────────────────

class _ValidationMockup extends StatelessWidget {
  final int stepIndex;
  final double progress;

  const _ValidationMockup({required this.stepIndex, required this.progress});

  @override
  Widget build(BuildContext context) {
    return _MockupCard(
      borderColor: const Color(0xFF2E7D32).withAlpha(77),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Validation banner
          if (stepIndex == 0)
            _buildBanner(
              '4 tests awaiting validation',
              Icons.pending_actions,
              Colors.amber,
            ),
          if (stepIndex >= 1 && stepIndex < 3)
            _buildBanner(
              '${4 - stepIndex} tests awaiting validation',
              Icons.pending_actions,
              Colors.amber,
            ),
          if (stepIndex >= 3)
            _buildBanner(
              'All tests validated',
              Icons.check_circle,
              Colors.green,
            ),
          const SizedBox(height: 12),
          ..._buildPanelRows(),
          if (stepIndex >= 2) ...[
            const SizedBox(height: 12),
            _buildValidateAllButton(),
          ],
          if (stepIndex >= 3) ...[
            const SizedBox(height: 12),
            _buildReportPreview(),
          ],
        ],
      ),
    );
  }

  Widget _buildBanner(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPanelRows() {
    final panels = [
      {'code': 'CRP', 'name': 'C-Reactive Protein', 'status': 'Normal'},
      {'code': 'FBC', 'name': 'Full Blood Count', 'status': 'Normal'},
      {'code': 'UE', 'name': 'Urea & Electrolytes', 'status': 'Abnormal'},
      {'code': 'LFT', 'name': 'Liver Function Tests', 'status': 'Normal'},
    ];

    return panels.asMap().entries.map((entry) {
      final idx = entry.key;
      final p = entry.value;
      final validated = stepIndex >= 3 ||
          (stepIndex == 1 && idx == 0 && progress > 0.7) ||
          (stepIndex == 2 && idx <= 1);

      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2236),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: validated
                ? Colors.green.withAlpha(77)
                : const Color(0x1AFFFFFF),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withAlpha(38),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                p['code']!,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                p['name']!,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ),
            if (validated)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 16, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    'Validated',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green.withAlpha(204),
                    ),
                  ),
                ],
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withAlpha(26),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF2E7D32).withAlpha(77)),
                ),
                child: const Text(
                  'Validate',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildValidateAllButton() {
    final allValidated = stepIndex >= 3;
    return Opacity(
      opacity: stepIndex == 2 ? progress.clamp(0.0, 1.0) : 1.0,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: allValidated
                ? [Colors.green, Colors.green.shade800]
                : [const Color(0xFF2E7D32), const Color(0xFF1B5E20)],
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              allValidated ? Icons.check_circle : Icons.done_all,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              allValidated ? 'All Validated' : 'Validate All',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportPreview() {
    return Opacity(
      opacity: stepIndex == 3 ? progress.clamp(0.0, 1.0) : 1.0,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0E1A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0x1AFFFFFF)),
        ),
        child: Row(
          children: [
            Icon(
              stepIndex >= 4 ? Icons.cloud_upload : Icons.print,
              size: 20,
              color: stepIndex >= 4
                  ? const Color(0xFF0277BD)
                  : const Color(0xFF2E7D32),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stepIndex >= 4 ? 'FHIR R4 Published' : 'Laboratory Report Ready',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    stepIndex >= 4
                        ? 'DiagnosticReport status: final'
                        : 'Print-ready PDF with visual flags',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withAlpha(128),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── QC Mockup ─────────────────────────────────────────────────────────────

class _QCMockup extends StatelessWidget {
  final int stepIndex;
  final double progress;

  const _QCMockup({required this.stepIndex, required this.progress});

  @override
  Widget build(BuildContext context) {
    return _MockupCard(
      borderColor: const Color(0xFFC62828).withAlpha(77),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stepIndex <= 1) _buildSubmitForm(),
          if (stepIndex >= 2 && stepIndex <= 2) _buildWestgardTable(),
          if (stepIndex >= 3) _buildLeveyJennings(),
          if (stepIndex >= 4) ...[
            const SizedBox(height: 12),
            _buildAlertBanner(),
          ],
        ],
      ),
    );
  }

  Widget _buildSubmitForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.biotech, size: 18, color: const Color(0xFFC62828)),
            const SizedBox(width: 8),
            const Text(
              'Submit QC Result',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _AnimatedField(
          label: 'INSTRUMENT',
          value: 'cobas 8000 (Bay 1)',
          icon: Icons.precision_manufacturing,
          progress: stepIndex == 0 ? progress : 1.0,
          accentColor: const Color(0xFFC62828),
        ),
        _AnimatedField(
          label: 'ANALYTE',
          value: 'CRP (C-Reactive Protein)',
          icon: Icons.science,
          progress: stepIndex == 0 ? (progress - 0.3).clamp(0, 1) * 1.5 : 1.0,
          accentColor: const Color(0xFFC62828),
        ),
        if (stepIndex >= 1)
          _AnimatedField(
            label: 'VALUE',
            value: '4.82 mg/L  (Z-score: -0.34)',
            icon: Icons.edit,
            progress: stepIndex == 1 ? progress : 1.0,
            accentColor: const Color(0xFFC62828),
          ),
      ],
    );
  }

  Widget _buildWestgardTable() {
    final rules = [
      {'rule': '1-2s', 'status': 'PASS', 'color': Colors.green},
      {'rule': '1-3s', 'status': 'FAIL', 'color': Colors.red},
      {'rule': '2-2s', 'status': 'PASS', 'color': Colors.green},
      {'rule': 'R-4s', 'status': 'PASS', 'color': Colors.green},
      {'rule': '4-1s', 'status': 'PASS', 'color': Colors.green},
      {'rule': '10x', 'status': 'PASS', 'color': Colors.green},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.rule, size: 16, color: const Color(0xFFC62828)),
            const SizedBox(width: 6),
            const Text(
              'WESTGARD MULTI-RULE EVALUATION',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFFC62828),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...rules.asMap().entries.map((entry) {
          final idx = entry.key;
          final r = entry.value;
          final ruleProgress = ((progress - idx * 0.12) * 6).clamp(0.0, 1.0);
          return Opacity(
            opacity: ruleProgress,
            child: Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1A2236),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 50,
                    child: Text(
                      r['rule'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: (r['color'] as Color).withAlpha(26),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      r['status'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: r['color'] as Color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLeveyJennings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.show_chart, size: 16, color: const Color(0xFFC62828)),
            const SizedBox(width: 6),
            const Text(
              'LEVEY-JENNINGS CHART — CRP',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFFC62828),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 140,
          child: CustomPaint(
            size: const Size(double.infinity, 140),
            painter: _LeveyJenningsPainter(progress: progress),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendDot(Colors.green, 'Pass'),
            const SizedBox(width: 16),
            _buildLegendDot(Colors.red, 'Fail'),
            const SizedBox(width: 16),
            Text(
              'Mean: 5.0  SD: 0.3',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withAlpha(128),
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.white.withAlpha(128)),
        ),
      ],
    );
  }

  Widget _buildAlertBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withAlpha(77)),
      ),
      child: Row(
        children: [
          const Icon(Icons.notification_important, size: 20, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'QC FAILURE ALERT',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.red,
                  ),
                ),
                Text(
                  'cobas Bay 1 — CRP — Rule 1-3s violated',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.red.withAlpha(179),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LeveyJenningsPainter extends CustomPainter {
  final double progress;

  _LeveyJenningsPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final midY = h / 2;

    // SD lines
    final sdLinePaint = Paint()..strokeWidth = 1;
    final labels = ['+3SD', '+2SD', '+1SD', 'Mean', '-1SD', '-2SD', '-3SD'];
    final yPositions = [
      midY - h * 0.42,
      midY - h * 0.28,
      midY - h * 0.14,
      midY,
      midY + h * 0.14,
      midY + h * 0.28,
      midY + h * 0.42,
    ];

    for (int i = 0; i < yPositions.length; i++) {
      final y = yPositions[i];
      sdLinePaint.color = i == 3
          ? Colors.white.withAlpha(77)
          : i == 0 || i == 6
              ? Colors.red.withAlpha(51)
              : i == 1 || i == 5
                  ? Colors.orange.withAlpha(51)
                  : Colors.yellow.withAlpha(38);

      canvas.drawLine(Offset(30, y), Offset(w, y), sdLinePaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(fontSize: 8, color: Colors.white.withAlpha(77)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(0, y - 5));
    }

    // Data points
    final points = [0.08, -0.15, 0.22, -0.05, 0.12, -0.35, 0.18, -0.1, 0.95, 0.05, -0.2, 0.08];
    final numVisible = (points.length * progress).round();

    for (int i = 0; i < numVisible; i++) {
      final x = 40 + (w - 50) * (i / (points.length - 1));
      final y = midY - points[i] * h * 0.42;
      final isFail = points[i].abs() > 0.7;

      final dotPaint = Paint()
        ..color = isFail ? Colors.red : Colors.green
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, y), 4, dotPaint);

      // Connect with line
      if (i > 0) {
        final prevX = 40 + (w - 50) * ((i - 1) / (points.length - 1));
        final prevY = midY - points[i - 1] * h * 0.42;
        canvas.drawLine(
          Offset(prevX, prevY),
          Offset(x, y),
          Paint()
            ..color = Colors.white.withAlpha(38)
            ..strokeWidth = 1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LeveyJenningsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ─── Failure Mockup ────────────────────────────────────────────────────────

class _FailureMockup extends StatelessWidget {
  final int stepIndex;
  final double progress;

  const _FailureMockup({required this.stepIndex, required this.progress});

  @override
  Widget build(BuildContext context) {
    return _MockupCard(
      borderColor: const Color(0xFFF57F17).withAlpha(77),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTestCard(),
          const SizedBox(height: 12),
          _buildActionButtons(),
          if (stepIndex >= 3) ...[
            const SizedBox(height: 12),
            _buildRerunFlow(),
          ],
        ],
      ),
    );
  }

  Widget _buildTestCard() {
    final isError = stepIndex >= 0 && stepIndex < 3;
    final isRerun = stepIndex >= 3;
    final cardColor = isRerun
        ? const Color(0xFF00A499)
        : isError
            ? Colors.red
            : const Color(0xFFF57F17);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor.withAlpha(15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cardColor.withAlpha(77)),
      ),
      child: Row(
        children: [
          Icon(
            isRerun
                ? Icons.refresh
                : stepIndex == 0
                    ? Icons.warning
                    : stepIndex == 1
                        ? Icons.cancel
                        : Icons.block,
            color: cardColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CRP — C-Reactive Protein',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isRerun
                      ? 'Status: Pending (Rerun)'
                      : stepIndex == 0
                          ? 'Status: Error — Instrument timeout'
                          : stepIndex == 1
                              ? 'Status: Failed'
                              : 'Status: Cancelled',
                  style: TextStyle(
                    fontSize: 11,
                    color: cardColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: cardColor.withAlpha(26),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              isRerun
                  ? 'PENDING'
                  : stepIndex == 1
                      ? 'FAILED'
                      : stepIndex == 2
                          ? 'CANCELLED'
                          : 'ERROR',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: cardColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        if (stepIndex <= 1)
          Expanded(
            child: Opacity(
              opacity: stepIndex == 1 ? progress : (stepIndex > 1 ? 1.0 : 0.6),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withAlpha(102)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cancel, size: 14, color: Colors.red),
                    SizedBox(width: 6),
                    Text('Fail', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red)),
                  ],
                ),
              ),
            ),
          ),
        if (stepIndex <= 2) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Opacity(
              opacity: stepIndex == 2 ? progress : 0.6,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.withAlpha(77)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.block, size: 14, color: Colors.grey),
                    SizedBox(width: 6),
                    Text('Cancel', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ),
        ],
        if (stepIndex >= 1) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Opacity(
              opacity: stepIndex == 3 ? progress : (stepIndex > 3 ? 1.0 : 0.6),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.amber.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withAlpha(102)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh, size: 14, color: Colors.amber),
                    SizedBox(width: 6),
                    Text('Rerun', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.amber)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRerunFlow() {
    return Opacity(
      opacity: stepIndex == 3 ? progress : (stepIndex >= 4 ? 1.0 : 0.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF00A499).withAlpha(15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF00A499).withAlpha(51)),
        ),
        child: Row(
          children: [
            const Icon(Icons.schedule_send, size: 20, color: Color(0xFF00A499)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Auto-Rescheduled',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF00A499),
                    ),
                  ),
                  Text(
                    stepIndex >= 4
                        ? 'Assigned to cobas Bay 2 — Slot allocated'
                        : 'Scheduling engine picking up test...',
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFF00A499).withAlpha(179),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── FHIR Mockup ───────────────────────────────────────────────────────────

class _FHIRMockup extends StatelessWidget {
  final int stepIndex;
  final double progress;

  const _FHIRMockup({required this.stepIndex, required this.progress});

  @override
  Widget build(BuildContext context) {
    return _MockupCard(
      borderColor: const Color(0xFF0277BD).withAlpha(77),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEndpointHeader(),
          const SizedBox(height: 12),
          _buildJsonPreview(),
          if (stepIndex >= 4) ...[
            const SizedBox(height: 12),
            _buildNHSBadges(),
          ],
        ],
      ),
    );
  }

  Widget _buildEndpointHeader() {
    final endpoints = [
      '/api/fhir/metadata',
      '/api/fhir/DiagnosticReport',
      '/api/fhir/Observation/{id}',
      '/api/fhir/Bundle?patient={NHS}',
      '/api/fhir — NHS Integration',
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0277BD).withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha(51),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'GET',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Colors.green,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              endpoints[stepIndex.clamp(0, endpoints.length - 1)],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0277BD),
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJsonPreview() {
    final jsonSnippets = [
      // CapabilityStatement
      '{\n'
          '  "resourceType": "CapabilityStatement",\n'
          '  "status": "active",\n'
          '  "kind": "instance",\n'
          '  "fhirVersion": "4.0.1",\n'
          '  "format": ["json"],\n'
          '  "rest": [{\n'
          '    "mode": "server",\n'
          '    "resource": [\n'
          '      { "type": "DiagnosticReport" },\n'
          '      { "type": "Observation" },\n'
          '      { "type": "Patient" }\n'
          '    ]\n'
          '  }]\n'
          '}',
      // DiagnosticReport
      '{\n'
          '  "resourceType": "DiagnosticReport",\n'
          '  "meta": {\n'
          '    "profile": ["UKCore-DiagnosticReport-Lab"]\n'
          '  },\n'
          '  "status": "final",\n'
          '  "category": [{"coding": [{\n'
          '    "code": "LAB"\n'
          '  }]}],\n'
          '  "subject": {\n'
          '    "identifier": {\n'
          '      "value": "9434765919"\n'
          '    }\n'
          '  }\n'
          '}',
      // Observation
      '{\n'
          '  "resourceType": "Observation",\n'
          '  "meta": {\n'
          '    "profile": ["UKCore-Observation-Lab"]\n'
          '  },\n'
          '  "code": {"coding": [{\n'
          '    "system": "http://snomed.info/sct",\n'
          '    "code": "365755003",\n'
          '    "display": "Sodium"\n'
          '  }]},\n'
          '  "valueQuantity": {\n'
          '    "value": 142, "unit": "mmol/L"\n'
          '  }\n'
          '}',
      // Bundle
      '{\n'
          '  "resourceType": "Bundle",\n'
          '  "meta": {\n'
          '    "profile": ["UKCore-Bundle"]\n'
          '  },\n'
          '  "type": "searchset",\n'
          '  "total": 5,\n'
          '  "entry": [\n'
          '    { "resource": { "resourceType": "Patient" } },\n'
          '    { "resource": { "resourceType": "DiagnosticReport" } },\n'
          '    { "resource": { "resourceType": "Observation" } },\n'
          '    { "resource": { "resourceType": "Observation" } },\n'
          '    { "resource": { "resourceType": "Observation" } }\n'
          '  ]\n'
          '}',
      // NHS
      '// DAPB4101 Compliant Output\n'
          '// NHS Number: 943 476 5919\n'
          '// ODS Code: RGT01\n'
          '// Profile: UK Core STU3\n'
          '//\n'
          '// Ready for:\n'
          '//   - GP Connect\n'
          '//   - Shared Care Records\n'
          '//   - NHS Spine\n'
          '//   - GPES Data Extraction',
    ];

    final json = jsonSnippets[stepIndex.clamp(0, jsonSnippets.length - 1)];
    final chars = (json.length * progress).round();
    final displayJson = stepIndex >= 4 ? json : json.substring(0, min(chars, json.length));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        displayJson,
        style: TextStyle(
          fontSize: 10,
          color: const Color(0xFF0277BD).withAlpha(204),
          fontFamily: 'monospace',
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildNHSBadges() {
    final badges = ['DAPB4101', 'UK Core STU3', 'FHIR R4', 'NHS Number'];
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: badges.asMap().entries.map((entry) {
        final idx = entry.key;
        final badge = entry.value;
        final badgeProgress = ((progress - idx * 0.2) * 5).clamp(0.0, 1.0);
        return Opacity(
          opacity: badgeProgress,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF0277BD).withAlpha(26),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF0277BD).withAlpha(77)),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0277BD),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
