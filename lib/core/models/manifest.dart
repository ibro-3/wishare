import 'transfer.dart';
import 'parse_helpers.dart';

/// Transfer manifest: a flat list of relative paths, including explicit
/// directory entries so empty folders survive the round trip.
class TransferManifest {
  const TransferManifest({
    required this.transferId,
    required this.senderId,
    required this.senderName,
    required this.rootName,
    required this.entries,
    required this.totalBytes,
  });

  final String transferId;
  final String senderId;
  final String senderName;
  final String rootName;
  final List<TransferFileEntry> entries;
  final int totalBytes;

  int get fileCount => entries.where((e) => !e.isDirectory).length;

  Map<String, dynamic> toJson() => {
    'transferId': transferId,
    'senderId': senderId,
    'senderName': senderName,
    'rootName': rootName,
    'entries': entries.map((e) => e.toJson()).toList(),
    'totalBytes': totalBytes,
  };

  factory TransferManifest.fromJson(Map<String, dynamic> json) {
    // Reject a malformed manifest rather than silently dropping entries: a
    // partial manifest would verify fewer files than the sender intended.
    final entries = <TransferFileEntry>[];
    for (final entry in list(json['entries']) ?? const <dynamic>[]) {
      final mapped = object(entry);
      if (mapped == null) {
        throw const FormatException('Invalid transfer entry');
      }
      entries.add(TransferFileEntry.fromJson(mapped));
    }
    return TransferManifest(
      transferId: text(json['transferId']) ?? '',
      senderId: text(json['senderId']) ?? '',
      senderName: text(json['senderName']) ?? 'Wishare device',
      rootName: text(json['rootName']) ?? 'Files',
      entries: entries,
      totalBytes: integer(json['totalBytes'], 0),
    );
  }
}
