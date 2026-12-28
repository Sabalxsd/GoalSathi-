import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/match_record_viewmodel.dart';

class RecordMatchScoreScreen extends StatelessWidget {
  const RecordMatchScoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MatchRecordViewModel(),
      child: const _RecordMatchScoreView(),
    );
  }
}

class _RecordMatchScoreView extends StatefulWidget {
  const _RecordMatchScoreView();

  @override
  State<_RecordMatchScoreView> createState() => _RecordMatchScoreViewState();
}

class _RecordMatchScoreViewState extends State<_RecordMatchScoreView> {
  final _formKey = GlobalKey<FormState>();
  final _homeTeamController = TextEditingController(text: 'Goal Sathi FC');
  final _awayTeamController = TextEditingController();
  final _homeScoreController = TextEditingController(text: '0');
  final _awayScoreController = TextEditingController(text: '0');
  final _competitionController = TextEditingController(text: 'Nepal Super League');
  final DateTime _selectedDate = DateTime.now();

  static const darkBg = Color(0xFF06130B);
  static const cardBg = Color(0xFF14291D);
  static const greenAccent = Color(0xFF1F5C3B);
  static const coralAccent = Color(0xFFFF6B5E);
  static const creamText = Color(0xFFF6F0E1);

  @override
  void dispose() {
    _homeTeamController.dispose();
    _awayTeamController.dispose();
    _homeScoreController.dispose();
    _awayScoreController.dispose();
    _competitionController.dispose();
    super.dispose();
  }

  void _submitRecord(MatchRecordViewModel viewModel) {
    if (_formKey.currentState!.validate()) {
      final homeScore = int.tryParse(_homeScoreController.text) ?? 0;
      final awayScore = int.tryParse(_awayScoreController.text) ?? 0;

      viewModel.recordMatchScore(
        homeTeam: _homeTeamController.text.trim(),
        awayTeam: _awayTeamController.text.trim(),
        homeScore: homeScore,
        awayScore: awayScore,
        competition: _competitionController.text.trim(),
        matchDate: _selectedDate,
      );

      _awayTeamController.clear();
      _homeScoreController.text = '0';
      _awayScoreController.text = '0';

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Match score recorded! Added to pending upload queue.'),
          backgroundColor: greenAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MatchRecordViewModel>();
    final pendingCount = viewModel.pendingUploadCount;

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        foregroundColor: creamText,
        title: const Text(
          'Record Match Score',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Requirement 4.4: See how many entries are waiting to upload
              Card(
                color: pendingCount > 0
                    ? Colors.amber.shade900.withValues(alpha: 0.4)
                    : greenAccent.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: pendingCount > 0 ? Colors.amber : greenAccent,
                    width: 1.5,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: pendingCount > 0
                              ? Colors.amber.withValues(alpha: 0.2)
                              : greenAccent.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          pendingCount > 0
                              ? Icons.cloud_upload_outlined
                              : Icons.cloud_done_outlined,
                          color: pendingCount > 0 ? Colors.amber : Colors.greenAccent,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'UPLOAD QUEUE STATUS',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              pendingCount > 0
                                  ? '$pendingCount ${pendingCount == 1 ? "entry" : "entries"} waiting to upload'
                                  : 'All entries synced to cloud',
                              style: TextStyle(
                                color: pendingCount > 0 ? Colors.amber : creamText,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (pendingCount > 0)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: darkBg,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: viewModel.isUploading
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: darkBg,
                                  ),
                                )
                              : const Icon(Icons.sync, size: 16),
                          label: Text(
                            viewModel.isUploading ? 'Syncing...' : 'Upload Now',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          onPressed: viewModel.isUploading
                              ? null
                              : () async {
                                  await viewModel.uploadPendingEntries();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('All pending entries successfully uploaded!'),
                                        backgroundColor: greenAccent,
                                      ),
                                    );
                                  }
                                },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Requirement 2.10: Record the match score and result form
              const Text(
                'RECORD MATCH SCORE & RESULT',
                style: TextStyle(
                  color: coralAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),

              Card(
                color: cardBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _homeTeamController,
                                style: const TextStyle(color: creamText),
                                decoration: const InputDecoration(
                                  labelText: 'Home Team',
                                  labelStyle: TextStyle(color: Colors.grey),
                                  enabledBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(color: greenAccent),
                                  ),
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'Enter home team' : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _awayTeamController,
                                style: const TextStyle(color: creamText),
                                decoration: const InputDecoration(
                                  labelText: 'Away Team',
                                  labelStyle: TextStyle(color: Colors.grey),
                                  enabledBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(color: greenAccent),
                                  ),
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'Enter away team' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _homeScoreController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(color: creamText, fontSize: 18),
                                decoration: const InputDecoration(
                                  labelText: 'Home Goals',
                                  labelStyle: TextStyle(color: Colors.grey),
                                  enabledBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(color: greenAccent),
                                  ),
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.0),
                              child: Text(
                                'VS',
                                style: TextStyle(
                                  color: coralAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Expanded(
                              child: TextFormField(
                                controller: _awayScoreController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(color: creamText, fontSize: 18),
                                decoration: const InputDecoration(
                                  labelText: 'Away Goals',
                                  labelStyle: TextStyle(color: Colors.grey),
                                  enabledBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(color: greenAccent),
                                  ),
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _competitionController,
                          style: const TextStyle(color: creamText),
                          decoration: const InputDecoration(
                            labelText: 'Competition / League',
                            labelStyle: TextStyle(color: Colors.grey),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: greenAccent),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: greenAccent,
                            foregroundColor: creamText,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.score),
                          label: const Text(
                            'Save Match Score & Result',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => _submitRecord(viewModel),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Recorded Match Log List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'RECORDED MATCHES',
                    style: TextStyle(
                      color: coralAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    '${viewModel.records.length} Total',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: viewModel.records.length,
                itemBuilder: (ctx, idx) {
                  final item = viewModel.records[idx];

                  Color resColor;
                  if (item.result == 'WIN') {
                    resColor = Colors.greenAccent;
                  } else if (item.result == 'DRAW') {
                    resColor = Colors.amber;
                  } else {
                    resColor = coralAccent;
                  }

                  return Card(
                    color: cardBg,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: resColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: resColor, width: 1),
                        ),
                        child: Text(
                          item.result,
                          style: TextStyle(
                            color: resColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      title: Text(
                        '${item.homeTeam} ${item.homeScore} - ${item.awayScore} ${item.awayTeam}',
                        style: const TextStyle(
                          color: creamText,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${item.competition} • ${_formatDate(item.matchDate)}',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: item.isPendingUpload
                              ? Colors.amber.withValues(alpha: 0.15)
                              : Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.isPendingUpload ? Icons.schedule : Icons.cloud_done,
                              size: 12,
                              color: item.isPendingUpload ? Colors.amber : Colors.greenAccent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.isPendingUpload ? 'Waiting' : 'Uploaded',
                              style: TextStyle(
                                color: item.isPendingUpload ? Colors.amber : Colors.greenAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
