import 'package:flutter/material.dart';

import 'package:squash_journey/models/match_result.dart';
import 'package:squash_journey/models/opponent.dart';
import 'package:squash_journey/data/repositories/match_repository.dart';
import 'package:squash_journey/data/repositories/opponent_repository.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class MatchResultScreen extends StatefulWidget {
  const MatchResultScreen({super.key});

  @override
  State<MatchResultScreen> createState() => _MatchResultScreenState();
}

class _MatchResultScreenState extends State<MatchResultScreen> {
  final _matchRepository = MatchRepository();
  final _opponentRepository = OpponentRepository();
  final _coachNotesController = TextEditingController();
  final _matchNameController = TextEditingController();

  List<Opponent> _opponents = [];
  Opponent? _selectedOpponent;
  MatchType _matchType = MatchType.practice;
  int _bestOf = 3;
  String _matchStage = 'QF';
  DateTime _selectedMatchDate = DateTime.now();
  bool _loadingOpponents = true;
  bool _saving = false;
  String? _error;

  late List<TextEditingController> _playerControllers;
  late List<TextEditingController> _opponentControllers;

  @override
  void initState() {
    super.initState();
    _createScoreControllers();
    _loadOpponents();
  }

  @override
  void dispose() {
    _disposeScoreControllers();
    _coachNotesController.dispose();
    _matchNameController.dispose();
    super.dispose();
  }

  void _createScoreControllers() {
    _playerControllers = List.generate(_bestOf, (_) => TextEditingController());
    _opponentControllers = List.generate(_bestOf, (_) => TextEditingController());
    for (final c in [..._playerControllers, ..._opponentControllers]) {
      c.addListener(_refreshScores);
    }
  }

  void _disposeScoreControllers() {
    for (final c in [..._playerControllers, ..._opponentControllers]) {
      c.dispose();
    }
  }

  void _refreshScores() {
    if (mounted) setState(() {});
  }

  Future<void> _loadOpponents() async {
    try {
      final opponents = await _opponentRepository.getOpponents();
      if (!mounted) return;
      setState(() {
        _opponents = opponents;
        _loadingOpponents = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingOpponents = false;
        _error = 'Could not load opponents. Add one using the + button.';
      });
    }
  }

  List<MatchGame> get _enteredGames {
    final games = <MatchGame>[];
    for (var i = 0; i < _bestOf; i++) {
      final me = _playerControllers[i].text.trim();
      final opp = _opponentControllers[i].text.trim();
      if (me.isEmpty && opp.isEmpty) break;
      final meScore = int.tryParse(me);
      final oppScore = int.tryParse(opp);
      if (meScore == null || oppScore == null) continue;
      games.add(MatchGame(playerScore: meScore, opponentScore: oppScore));
    }
    return games;
  }

  int get _neededWins => (_bestOf ~/ 2) + 1;
  int get _gamesWon => _enteredGames.where((g) => g.isWin).length;
  int get _gamesLost => _enteredGames.where((g) => !g.isWin).length;
  bool get _hasWinner => _gamesWon >= _neededWins || _gamesLost >= _neededWins;
  bool get _isWin => _hasWinner && _gamesWon > _gamesLost;

  void _changeBestOf(int value) {
    _disposeScoreControllers();
    setState(() {
      _bestOf = value;
      _error = null;
      _createScoreControllers();
    });
  }

  String? _validate() {
    if (_selectedOpponent == null) return 'Please select an opponent.';

    var started = false;
    var foundGap = false;
    for (var i = 0; i < _bestOf; i++) {
      final me = _playerControllers[i].text.trim();
      final opp = _opponentControllers[i].text.trim();
      final bothBlank = me.isEmpty && opp.isEmpty;
      if (bothBlank) {
        if (started) foundGap = true;
        continue;
      }
      if (foundGap) return 'Enter game scores in order without gaps.';
      started = true;
      if (me.isEmpty || opp.isEmpty) {
        return 'Enter both scores for Game ${i + 1}.';
      }
      final meScore = int.tryParse(me);
      final oppScore = int.tryParse(opp);
      if (meScore == null || oppScore == null) return 'Use numeric scores only.';
      if (meScore == oppScore) return 'Game ${i + 1} cannot end in a tie.';
    }

    if (!started) return 'Enter at least one game score.';
    if (!_hasWinner) return 'Enter enough games to complete Best of $_bestOf.';
    if (_matchType != MatchType.practice &&
        _matchNameController.text.trim().isEmpty) {
      return 'Please enter the match name.';
    }
    return null;
  }


  Future<void> _pickMatchDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMatchDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Select match date',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _selectedMatchDate = picked;
      _error = null;
    });
  }

  String _formatMatchDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _saveMatch() async {
    final validation = _validate();
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final now = DateTime.now();
      final matchDateTime = DateTime(
        _selectedMatchDate.year,
        _selectedMatchDate.month,
        _selectedMatchDate.day,
        now.hour,
        now.minute,
        now.second,
        now.millisecond,
      );

      final match = MatchResult(
        id: matchDateTime.millisecondsSinceEpoch.toString(),
        matchDate: matchDateTime,
        opponentId: _selectedOpponent!.id,
        opponentName: _selectedOpponent!.name,
        matchType: _matchType,
        bestOf: _bestOf,
        games: _enteredGames,
        coachNotes: _coachNotesController.text.trim(),
        matchName: _matchType != MatchType.practice
            ? _matchNameController.text.trim()
            : null,
        matchStage:
            _matchType != MatchType.practice ? _matchStage : null,
      );

      await _matchRepository.saveMatch(
        childId: AppDataService.demoChildId,
        match: match,
      );

      AppDataService.saveMatchResult(match);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save match. Please try again.';
      });
    }
  }

  Future<void> _addOpponent() async {
    final result = await showDialog<Opponent>(
      context: context,
      builder: (_) => _AddOpponentDialog(
        opponentRepository: _opponentRepository,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      final index = _opponents.indexWhere((o) => o.id == result.id);

      if (index >= 0) {
        _opponents[index] = result;
      } else {
        _opponents.add(result);
        _opponents.sort(
          (a, b) => a.name.toLowerCase().compareTo(
                b.name.toLowerCase(),
              ),
        );
      }

      _selectedOpponent = result;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Record Match'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: _saving ? null : _saveMatch,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(_saving ? 'Saving...' : 'Save Match'),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Match Date'),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickMatchDate,
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: RoundedCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _formatMatchDate(_selectedMatchDate),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            _label('Opponent'),
            const SizedBox(height: 8),
            RoundedCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.person_outline_rounded, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _loadingOpponents
                        ? const LinearProgressIndicator()
                        : DropdownButtonHideUnderline(
                            child: DropdownButton<Opponent>(
                              isExpanded: true,
                              value: _selectedOpponent,
                              hint: const Text('Select opponent'),
                              items: _opponents
                                  .map((o) => DropdownMenuItem(value: o, child: Text(o.name)))
                                  .toList(),
                              onChanged: (value) => setState(() {
                                _selectedOpponent = value;
                                _error = null;
                              }),
                            ),
                          ),
                  ),
                  IconButton(
                    onPressed: _addOpponent,
                    icon: const Icon(Icons.add_circle_outline_rounded,
                        color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _label('Match Type'),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.65,
              children: [
                _typeButton(
                  'Practice',
                  Icons.sports_tennis_rounded,
                  _matchType == MatchType.practice,
                  () => setState(() {
                    _matchType = MatchType.practice;
                    _error = null;
                  }),
                ),
                _typeButton(
                  'School',
                  Icons.school_outlined,
                  _matchType == MatchType.school,
                  () => setState(() {
                    _matchType = MatchType.school;
                    _error = null;
                  }),
                ),
                _typeButton(
                  'Local',
                  Icons.location_on_outlined,
                  _matchType == MatchType.local,
                  () => setState(() {
                    _matchType = MatchType.local;
                    _error = null;
                  }),
                ),
                _typeButton(
                  'SRFI',
                  Icons.emoji_events_outlined,
                  _matchType == MatchType.srfi,
                  () => setState(() {
                    _matchType = MatchType.srfi;
                    _error = null;
                  }),
                ),
              ],
            ),
            if (_matchType != MatchType.practice) ...[
              const SizedBox(height: 14),
              RoundedCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _matchNameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Match name',
                        hintText: 'Example: Inter School Championship',
                        border: InputBorder.none,
                      ),
                    ),
                    const Divider(),
                    DropdownButtonFormField<String>(
                      value: _matchStage,
                      decoration: const InputDecoration(
                        labelText: 'Match stage',
                        border: InputBorder.none,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'R32',
                          child: Text('Round of 32'),
                        ),
                        DropdownMenuItem(
                          value: 'R16',
                          child: Text('Round of 16'),
                        ),
                        DropdownMenuItem(
                          value: 'QF',
                          child: Text('Quarter Final'),
                        ),
                        DropdownMenuItem(
                          value: 'SF',
                          child: Text('Semi Final'),
                        ),
                        DropdownMenuItem(
                          value: 'F',
                          child: Text('Final'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _matchStage = value);
                      },
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            _label('Match Format'),
            const SizedBox(height: 8),
            Row(
              children: [1, 3, 5].map((value) {
                final selected = _bestOf == value;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: value == 5 ? 0 : 8),
                    child: InkWell(
                      onTap: () => _changeBestOf(value),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? AppColors.primary : Colors.grey.shade300,
                          ),
                        ),
                        child: Text(
                          'Best of $value',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: selected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            _label('Game Scores'),
            const SizedBox(height: 8),
            RoundedCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  const Row(
                    children: [
                      SizedBox(width: 50, child: Text('Game')),
                      Expanded(child: Text('Me', textAlign: TextAlign.center)),
                      SizedBox(width: 12),
                      Expanded(child: Text('Opponent', textAlign: TextAlign.center)),
                      SizedBox(width: 62),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(_bestOf, _scoreRow),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _resultCard(),
            const SizedBox(height: 18),
            _label('Coach Notes (Optional)'),
            const SizedBox(height: 8),
            RoundedCard(
              child: TextField(
                controller: _coachNotesController,
                maxLines: 4,
                maxLength: 200,
                decoration: const InputDecoration(
                  hintText: 'Great comeback in the third game...',
                  border: InputBorder.none,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _scoreRow(int index) {
    final me = int.tryParse(_playerControllers[index].text.trim());
    final opp = int.tryParse(_opponentControllers[index].text.trim());
    final complete = me != null && opp != null;
    final tied = complete && me == opp;
    final won = complete && !tied && me > opp;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(width: 50, child: Text('${index + 1}')),
          Expanded(child: _scoreField(_playerControllers[index])),
          const SizedBox(width: 12),
          Expanded(child: _scoreField(_opponentControllers[index])),
          const SizedBox(width: 8),
          SizedBox(
            width: 54,
            child: complete
                ? Text(
                    tied ? 'Tie' : won ? 'Win' : 'Loss',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: tied ? Colors.orange : won ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _scoreField(TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.cream,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _resultCard() {
    final color = !_hasWinner ? Colors.grey : _isWin ? Colors.green : Colors.red;
    final label = !_hasWinner ? 'Enter scores' : _isWin ? 'WIN' : 'LOSS';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Icon(_isWin ? Icons.emoji_events_rounded : Icons.sports_tennis_rounded,
              color: color, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Result (Auto Calculated)'),
                Text(label,
                    style: TextStyle(
                      color: color,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    )),
              ],
            ),
          ),
          _metric('Won', _gamesWon),
          const SizedBox(width: 18),
          _metric('Lost', _gamesLost),
        ],
      ),
    );
  }

  Widget _metric(String label, int value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11)),
        Text('$value', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _typeButton(
    String label,
    IconData icon,
    bool selected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? Colors.white : AppColors.primary, size: 18),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String value) {
    return Text(
      value.toUpperCase(),
      style: const TextStyle(
        color: AppColors.primary,
        fontSize: 11,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _AddOpponentDialog extends StatefulWidget {
  const _AddOpponentDialog({
    required this.opponentRepository,
  });

  final OpponentRepository opponentRepository;

  @override
  State<_AddOpponentDialog> createState() => _AddOpponentDialogState();
}

class _AddOpponentDialogState extends State<_AddOpponentDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _academyController = TextEditingController();
  final TextEditingController _ageGroupController = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _academyController.dispose();
    _ageGroupController.dispose();
    super.dispose();
  }

  Future<void> _saveOpponent() async {
    final name = _nameController.text.trim();
    final academy = _academyController.text.trim();
    final ageGroup = _ageGroupController.text.trim();

    if (name.isEmpty) {
      setState(() {
        _error = 'Opponent name is required.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final opponent = await widget.opponentRepository.saveOpponent(
        name: name,
        academy: academy,
        ageGroup: ageGroup,
      );

      if (!mounted) return;
      Navigator.of(context).pop(opponent);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _saving = false;
        _error = 'Could not save opponent. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Opponent'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              enabled: !_saving,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _academyController,
              enabled: !_saving,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Academy (optional)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ageGroupController,
              enabled: !_saving,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Age group (optional)',
                hintText: 'Example: U11',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _saveOpponent,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Text('Add'),
        ),
      ],
    );
  }
}

