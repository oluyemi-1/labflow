import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../data/walkthrough_data.dart';
import '../widgets/mockups.dart';

enum _ScreenState { intro, walkthrough, outro }

class WalkthroughScreen extends StatefulWidget {
  const WalkthroughScreen({super.key});

  @override
  State<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _WalkthroughScreenState extends State<WalkthroughScreen>
    with TickerProviderStateMixin {
  // ── State ──
  _ScreenState _screenState = _ScreenState.intro;
  int _phaseIndex = 0;
  int _stepIndex = 0;
  bool _isPlaying = false;
  bool _ttsReady = false;
  bool _ttsSpeaking = false;
  double _stepProgress = 0.0;

  // ── Controllers ──
  late final FlutterTts _tts;
  late final AnimationController _introController;
  late final AnimationController _stepAnimController;
  late final AnimationController _transitionController;
  bool _showPhaseTransition = false;

  // ── Voiceover text display ──
  String _currentVoiceover = '';
  int _voiceoverCharsRevealed = 0;

  @override
  void initState() {
    super.initState();
    _initTTS();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward();

    _stepAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addListener(() {
        setState(() {
          _stepProgress = _stepAnimController.value;
        });
      });

    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  Future<void> _initTTS() async {
    _tts = FlutterTts();
    try {
      await _tts.setLanguage('en-GB');
      await _tts.setSpeechRate(0.48);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);

      _tts.setCompletionHandler(() {
        if (mounted) {
          setState(() => _ttsSpeaking = false);
          if (_isPlaying) {
            Future.delayed(const Duration(milliseconds: 1200), () {
              if (_isPlaying && mounted) _advance();
            });
          }
        }
      });

      _tts.setProgressHandler((String text, int start, int end, String word) {
        if (mounted) {
          setState(() {
            _voiceoverCharsRevealed = end;
          });
        }
      });

      setState(() => _ttsReady = true);
    } catch (e) {
      debugPrint('TTS init error: $e');
      setState(() => _ttsReady = false);
    }
  }

  @override
  void dispose() {
    _tts.stop();
    _introController.dispose();
    _stepAnimController.dispose();
    _transitionController.dispose();
    super.dispose();
  }

  // ── Navigation ──

  void _startWalkthrough() {
    setState(() {
      _screenState = _ScreenState.walkthrough;
      _phaseIndex = 0;
      _stepIndex = 0;
      _isPlaying = true;
    });
    _playCurrentStep();
  }

  void _playCurrentStep() {
    final phase = kPhases[_phaseIndex];
    final step = phase.steps[_stepIndex];
    _currentVoiceover = step.voiceover;
    _voiceoverCharsRevealed = 0;

    _stepAnimController.reset();
    _stepAnimController.duration = const Duration(milliseconds: 800);
    _stepAnimController.forward();

    if (_ttsReady) {
      setState(() => _ttsSpeaking = true);
      _tts.speak(step.voiceover);
    } else {
      // Fallback: auto-advance after estimated reading time
      final words = step.voiceover.split(' ').length;
      final durationMs = (words / 2.5 * 1000).round().clamp(4000, 20000);
      _startTextRevealTimer(durationMs);
    }
  }

  void _startTextRevealTimer(int totalMs) {
    final totalChars = _currentVoiceover.length;
    final interval = (totalMs / totalChars).round().clamp(20, 100);
    Future.doWhile(() async {
      await Future.delayed(Duration(milliseconds: interval));
      if (!mounted || !_isPlaying) return false;
      setState(() {
        _voiceoverCharsRevealed =
            (_voiceoverCharsRevealed + 1).clamp(0, totalChars);
      });
      if (_voiceoverCharsRevealed >= totalChars) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (_isPlaying && mounted) _advance();
        });
        return false;
      }
      return true;
    });
  }

  void _advance() {
    if (_screenState == _ScreenState.outro) return;
    if (_screenState == _ScreenState.intro) {
      _startWalkthrough();
      return;
    }

    final phase = kPhases[_phaseIndex];
    if (_stepIndex < phase.steps.length - 1) {
      setState(() => _stepIndex++);
      _playCurrentStep();
    } else if (_phaseIndex < kPhases.length - 1) {
      _showPhaseTransitionThen(() {
        setState(() {
          _phaseIndex++;
          _stepIndex = 0;
        });
        _playCurrentStep();
      });
    } else {
      _showOutro();
    }
  }

  void _goBack() {
    _tts.stop();
    setState(() => _ttsSpeaking = false);

    if (_screenState == _ScreenState.outro) {
      setState(() {
        _screenState = _ScreenState.walkthrough;
        _phaseIndex = kPhases.length - 1;
        _stepIndex = kPhases.last.steps.length - 1;
        _isPlaying = false;
      });
      _playCurrentStep();
      return;
    }

    if (_stepIndex > 0) {
      setState(() => _stepIndex--);
    } else if (_phaseIndex > 0) {
      setState(() {
        _phaseIndex--;
        _stepIndex = kPhases[_phaseIndex].steps.length - 1;
      });
    }
    _playCurrentStep();
  }

  void _goForward() {
    _tts.stop();
    setState(() => _ttsSpeaking = false);
    _advance();
  }

  void _togglePlay() {
    if (_screenState == _ScreenState.intro) {
      _startWalkthrough();
      return;
    }

    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      if (!_ttsSpeaking) {
        _playCurrentStep();
      }
    } else {
      _tts.stop();
      setState(() => _ttsSpeaking = false);
    }
  }

  void _jumpToPhase(int index) {
    _tts.stop();
    setState(() {
      _screenState = _ScreenState.walkthrough;
      _phaseIndex = index;
      _stepIndex = 0;
      _isPlaying = true;
      _ttsSpeaking = false;
    });
    _playCurrentStep();
  }

  void _showPhaseTransitionThen(VoidCallback onComplete) {
    setState(() => _showPhaseTransition = true);
    _transitionController.reset();
    _transitionController.forward().then((_) {
      if (mounted) {
        setState(() => _showPhaseTransition = false);
        onComplete();
      }
    });
  }

  void _showOutro() {
    _tts.stop();
    setState(() {
      _screenState = _ScreenState.outro;
      _isPlaying = false;
      _currentVoiceover = kOutroVoiceover;
      _voiceoverCharsRevealed = 0;
    });
    if (_ttsReady) {
      _tts.speak(kOutroVoiceover);
    }
  }

  // ── Build ──

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              _buildHeader(),
              if (_screenState == _ScreenState.walkthrough) _buildPhaseNav(),
              Expanded(child: _buildContent()),
              if (_screenState != _ScreenState.intro) _buildControls(),
            ],
          ),
          if (_showPhaseTransition) _buildPhaseTransitionOverlay(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0B1D3A), Color(0xFF132743)],
        ),
        border: Border(
          bottom: BorderSide(color: Color(0x4D00A499)),
        ),
      ),
      child: Row(
        children: [
          const Text.rich(
            TextSpan(children: [
              TextSpan(
                text: 'Lab',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF00A499),
                ),
              ),
              TextSpan(
                text: 'Flow',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ]),
          ),
          const SizedBox(width: 12),
          Text(
            'Animated Walkthrough',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withAlpha(102),
            ),
          ),
          const Spacer(),
          if (_screenState == _ScreenState.walkthrough) ...[
            Text(
              'Phase ${_phaseIndex + 1} of ${kPhases.length}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withAlpha(128),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: kPhases[_phaseIndex].color.withAlpha(38),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                kPhases[_phaseIndex].title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: kPhases[_phaseIndex].color,
                ),
              ),
            ),
          ],
          if (_ttsReady) ...[
            const SizedBox(width: 12),
            Icon(
              _ttsSpeaking ? Icons.volume_up : Icons.volume_off,
              size: 18,
              color: _ttsSpeaking
                  ? const Color(0xFF00A499)
                  : Colors.white.withAlpha(77),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhaseNav() {
    return Container(
      height: 44,
      color: const Color(0x4D000000),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: kPhases.length,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemBuilder: (context, i) {
          final phase = kPhases[i];
          final isActive = i == _phaseIndex;
          return GestureDetector(
            onTap: () => _jumpToPhase(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              decoration: BoxDecoration(
                gradient: isActive
                    ? LinearGradient(
                        colors: [phase.color, phase.darkColor],
                      )
                    : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    phase.icon,
                    size: 14,
                    color: isActive
                        ? Colors.white
                        : Colors.white.withAlpha(77),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    phase.title,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive
                          ? Colors.white
                          : Colors.white.withAlpha(102),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    switch (_screenState) {
      case _ScreenState.intro:
        return _buildIntro();
      case _ScreenState.walkthrough:
        return _buildWalkthroughContent();
      case _ScreenState.outro:
        return _buildOutro();
    }
  }

  Widget _buildIntro() {
    return AnimatedBuilder(
      animation: _introController,
      builder: (context, child) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Opacity(
                opacity: _introController.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - _introController.value)),
                  child: Column(
                    children: [
                      // Logo
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00A499), Color(0xFF00796B)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00A499).withAlpha(77),
                              blurRadius: 30,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.biotech,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text.rich(
                        TextSpan(children: [
                          TextSpan(
                            text: 'Lab',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF00A499),
                            ),
                          ),
                          TextSpan(
                            text: 'Flow',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'FHIR-Native Pathology Laboratory Information\n& Management System',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withAlpha(153),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Platnik Solutions Ltd  |  v0.9.0  |  March 2026',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withAlpha(77),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Opacity(
                opacity: (_introController.value * 2 - 1).clamp(0.0, 1.0),
                child: ElevatedButton.icon(
                  onPressed: _startWalkthrough,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Begin Walkthrough'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A499),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Opacity(
                opacity: (_introController.value * 2 - 1).clamp(0.0, 1.0),
                child: Text(
                  '8 phases  |  40 steps  |  Voice narration',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withAlpha(77),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWalkthroughContent() {
    final phase = kPhases[_phaseIndex];
    final step = phase.steps[_stepIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step header
            _buildStepHeader(phase, step),
            const SizedBox(height: 6),
            // Step progress
            _buildStepProgress(phase),
            const SizedBox(height: 20),
            // Mockup
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: buildMockup(
                phase.id,
                _stepIndex,
                _stepProgress,
              ),
            ),
            const SizedBox(height: 20),
            // Voiceover text
            _buildVoiceoverText(phase),
          ],
        ),
      ),
    );
  }

  Widget _buildStepHeader(WalkthroughPhase phase, WalkthroughStep step) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [phase.color, phase.darkColor],
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: phase.color.withAlpha(64),
                blurRadius: 12,
              ),
            ],
          ),
          child: Icon(step.icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STEP ${_stepIndex + 1} OF ${phase.steps.length}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: phase.color,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                step.label,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepProgress(WalkthroughPhase phase) {
    return Row(
      children: List.generate(phase.steps.length, (i) {
        return Expanded(
          child: Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: i <= _stepIndex
                  ? phase.color
                  : Colors.white.withAlpha(26),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildVoiceoverText(WalkthroughPhase phase) {
    final displayText = _voiceoverCharsRevealed >= _currentVoiceover.length
        ? _currentVoiceover
        : _currentVoiceover.substring(
            0, _voiceoverCharsRevealed.clamp(0, _currentVoiceover.length));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: phase.color.withAlpha(10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: phase.color.withAlpha(38)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _ttsSpeaking ? Icons.record_voice_over : Icons.text_snippet,
            size: 18,
            color: phase.color.withAlpha(153),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              displayText,
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withAlpha(204),
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutro() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00A499), Color(0xFF00796B)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00A499).withAlpha(77),
                  blurRadius: 30,
                ),
              ],
            ),
            child: const Icon(Icons.check_circle, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 24),
          const Text(
            'Walkthrough Complete',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              kOutroVoiceover,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withAlpha(153),
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _screenState = _ScreenState.intro;
                    _isPlaying = false;
                  });
                  _introController.reset();
                  _introController.forward();
                },
                icon: const Icon(Icons.replay),
                label: const Text('Start Over'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF00A499),
                  side: const BorderSide(color: Color(0xFF00A499)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Platnik Solutions Ltd  |  Company No. 17076988  |  LabFlow v0.9.0',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withAlpha(64),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF0B1D3A),
        border: Border(
          top: BorderSide(color: Color(0x1AFFFFFF)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Back button
            IconButton(
              onPressed: _screenState == _ScreenState.walkthrough ||
                      _screenState == _ScreenState.outro
                  ? _goBack
                  : null,
              icon: const Icon(Icons.skip_previous),
              tooltip: 'Previous step',
              color: Colors.white70,
            ),
            const SizedBox(width: 8),
            // Play/Pause
            GestureDetector(
              onTap: _togglePlay,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00A499), Color(0xFF00796B)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00A499).withAlpha(64),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Forward button
            IconButton(
              onPressed: _screenState == _ScreenState.walkthrough
                  ? _goForward
                  : null,
              icon: const Icon(Icons.skip_next),
              tooltip: 'Next step',
              color: Colors.white70,
            ),
            const SizedBox(width: 16),
            // Overall progress
            if (_screenState == _ScreenState.walkthrough)
              Expanded(child: _buildOverallProgress()),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallProgress() {
    int totalSteps = 0;
    int completedSteps = 0;
    for (int i = 0; i < kPhases.length; i++) {
      final pSteps = kPhases[i].steps.length;
      totalSteps += pSteps;
      if (i < _phaseIndex) {
        completedSteps += pSteps;
      } else if (i == _phaseIndex) {
        completedSteps += _stepIndex;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              '${kPhases[_phaseIndex].title} — Step ${_stepIndex + 1}/${kPhases[_phaseIndex].steps.length}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withAlpha(153),
              ),
            ),
            const Spacer(),
            Text(
              '$completedSteps / $totalSteps steps',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withAlpha(102),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: completedSteps / totalSteps,
            backgroundColor: Colors.white.withAlpha(26),
            color: const Color(0xFF00A499),
            minHeight: 3,
          ),
        ),
      ],
    );
  }

  Widget _buildPhaseTransitionOverlay() {
    final nextPhaseIdx =
        (_phaseIndex + 1).clamp(0, kPhases.length - 1);
    final nextPhase = kPhases[nextPhaseIdx];

    return AnimatedBuilder(
      animation: _transitionController,
      builder: (context, child) {
        final t = _transitionController.value;
        final opacity = t < 0.5
            ? (t * 2).clamp(0.0, 1.0)
            : ((1 - t) * 2).clamp(0.0, 1.0);

        return Positioned.fill(
          child: IgnorePointer(
            ignoring: opacity < 0.1,
            child: Opacity(
              opacity: opacity,
              child: Container(
                color: const Color(0xFF0A0E1A).withAlpha(242),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [nextPhase.color, nextPhase.darkColor],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          nextPhase.icon,
                          size: 36,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Phase ${nextPhaseIdx + 1}',
                        style: TextStyle(
                          fontSize: 14,
                          color: nextPhase.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nextPhase.title,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nextPhase.subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withAlpha(128),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
