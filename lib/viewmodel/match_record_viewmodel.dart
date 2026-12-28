import 'package:flutter/material.dart';
import '../model/match_record_model.dart';

class MatchRecordViewModel extends ChangeNotifier {
  final List<MatchRecordModel> _records = List.from(MatchRecordModel.initialRecords);
  bool _isUploading = false;

  List<MatchRecordModel> get records => List.unmodifiable(_records);
  bool get isUploading => _isUploading;

  /// Requirement 4.4: See how many entries are waiting to upload
  int get pendingUploadCount {
    return _records.where((r) => r.isPendingUpload).length;
  }

  bool get hasPendingUploads => pendingUploadCount > 0;

  /// Requirement 2.10: Record the match score and result
  void recordMatchScore({
    required String homeTeam,
    required String awayTeam,
    required int homeScore,
    required int awayScore,
    required String competition,
    required DateTime matchDate,
  }) {
    String result;
    if (homeScore > awayScore) {
      result = 'WIN';
    } else if (homeScore < awayScore) {
      result = 'LOSS';
    } else {
      result = 'DRAW';
    }

    final newRecord = MatchRecordModel(
      matchId: 'mr_${DateTime.now().millisecondsSinceEpoch}',
      homeTeam: homeTeam,
      awayTeam: awayTeam,
      homeScore: homeScore,
      awayScore: awayScore,
      result: result,
      competition: competition,
      matchDate: matchDate,
      isPendingUpload: true, // Marked as waiting to upload upon recording
    );

    _records.insert(0, newRecord);
    notifyListeners();
  }

  /// Uploads/Syncs all pending entries to remote server
  Future<void> uploadPendingEntries() async {
    if (pendingUploadCount == 0 || _isUploading) return;

    _isUploading = true;
    notifyListeners();

    // Simulate network upload delay
    await Future.delayed(const Duration(seconds: 2));

    for (var i = 0; i < _records.length; i++) {
      if (_records[i].isPendingUpload) {
        _records[i] = _records[i].copyWith(
          isPendingUpload: false,
          uploadedAt: DateTime.now(),
        );
      }
    }

    _isUploading = false;
    notifyListeners();
  }
}
