import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../../core/remote/safe_call.dart';
import '../../../core/utils/data_utils.dart';
import '../../../core/utils/logger.dart';
import '../../content/models/media_set.dart';
import '../../game/models/online_game.dart';
import 'game_media_repo.dart';

/// Returns the folder that holds downloaded game media
/// (e.g. `getApplicationSupportDirectory`).
typedef MediaRootProvider = Future<String> Function();

/// Downloads [url] into the file at [savePath] (e.g. `Dio().download`).
typedef FileDownloader = Future<void> Function(String url, String savePath);

/// [GameMediaRepo] on the device file system: `<root>/game_media/<gameId>/<file>`.
///
/// Files are named after their storage path (a content hash from the server),
/// downloaded to a `.part` file first and renamed when complete, so a cut
/// download is never used.
class LocalGameMediaRepo implements GameMediaRepo {
  LocalGameMediaRepo({required this.mediaRoot, required this.download, this.parallelDownloads = 3});

  final MediaRootProvider mediaRoot;
  final FileDownloader download;
  final int parallelDownloads;

  static const String folderName = 'game_media';

  /// The questions of the game, next to its media.
  static const String _gameFile = '.game.json';

  /// One download at a time per game: opening it again joins the first one.
  final Map<String, Future<void>> _running = {};

  /// Media of an unfinished game is kept this long after its last download.
  static const Duration defaultMaxAge = Duration(days: 7);

  /// Exposed for tests: the marker that records a game's last use.
  static const String lastUsedFileName = _lastUsedFile;

  @override
  Future<Either<Failure, void>> saveGame(OnlineGame game) {
    return safeCall(() async {
      final dir = await _gameDir(game.id);
      await dir.create(recursive: true);
      // Written aside first, so a cut write never replaces a good file.
      final target = '${dir.path}${Platform.pathSeparator}$_gameFile';
      final part = File('$target.part');
      await part.writeAsString(jsonEncode(game.toJson()), flush: true);
      await part.rename(target);
      await _markUsed(dir);
    });
  }

  @override
  Future<Either<Failure, OnlineGame?>> loadGame(String gameId) {
    return safeCall(() async {
      final dir = await _gameDir(gameId);
      final file = File('${dir.path}${Platform.pathSeparator}$_gameFile');
      if (!file.existsSync()) return null;
      final Object? json;
      try {
        json = jsonDecode(await file.readAsString());
      } on FormatException {
        return null; // Damaged: ask the server again.
      }
      final game = OnlineGame.fromSaved(validateMap(json));
      if (game.id != gameId || game.cells.isEmpty) return null;
      await _markUsed(dir);
      return _withLocalFiles(game, dir);
    });
  }

  @override
  Future<Either<Failure, OnlineGame>> downloadGameMedia(
    OnlineGame game, {
    void Function(int done, int total)? onProgress,
  }) {
    return safeCall(() async {
      final dir = await _gameDir(game.id);
      while (_running[game.id] != null) {
        await _running[game.id];
      }
      final done = Completer<void>();
      _running[game.id] = done.future;
      try {
        await _downloadMissing(game, dir, onProgress);
      } finally {
        _running.remove(game.id);
        done.complete();
      }
      return _withLocalFiles(game, dir);
    });
  }

  Future<void> _downloadMissing(OnlineGame game, Directory dir, void Function(int done, int total)? onProgress) async {
    await dir.create(recursive: true);

    final pending = <String, String>{}; // storage path -> URL
    for (final cell in game.cells) {
      for (final (path, media) in _mediaOf(cell)) {
        final url = media.media;
        if (path.isEmpty || url == null || !_isRemote(url)) continue;
        if (!File(_fileFor(dir, path)).existsSync()) pending[path] = url;
      }
    }

    final total = pending.length;
    var done = 0;
    onProgress?.call(done, total);
    final queue = pending.entries.toList();
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final entry = queue.removeLast();
        await _downloadOne(entry.value, _fileFor(dir, entry.key));
        onProgress?.call(++done, total);
      }
    }

    await Future.wait(List.generate(parallelDownloads, (_) => worker()));
    await _markUsed(dir);
  }

  @override
  Future<Either<Failure, OnlineGame>> useDownloadedMedia(OnlineGame game) {
    return safeCall(() async {
      final dir = await _gameDir(game.id);
      if (dir.existsSync()) await _markUsed(dir);
      return _withLocalFiles(game, dir);
    });
  }

  @override
  Future<Either<Failure, void>> deleteGameMedia(String gameId) {
    return safeCall(() async {
      final dir = await _gameDir(gameId);
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
  }

  @override
  Future<Either<Failure, int>> deleteOldMedia({Duration maxAge = defaultMaxAge}) {
    return safeCall(() async {
      final root = Directory('${await mediaRoot()}${Platform.pathSeparator}$folderName');
      if (!root.existsSync()) return 0;
      final cutoff = DateTime.now().subtract(maxAge);
      var deleted = 0;
      for (final entity in root.listSync().whereType<Directory>()) {
        final marker = File('${entity.path}${Platform.pathSeparator}$_lastUsedFile');
        final lastUsed = marker.existsSync() ? marker.lastModifiedSync() : entity.statSync().modified;
        if (lastUsed.isBefore(cutoff)) {
          await entity.delete(recursive: true);
          deleted++;
        }
      }
      return deleted;
    });
  }

  /// Marker file whose modified time is the game's last use (download or reopen).
  static const String _lastUsedFile = '.last_used';

  Future<void> _markUsed(Directory dir) async {
    await File('${dir.path}${Platform.pathSeparator}$_lastUsedFile').writeAsString(DateTime.now().toIso8601String());
  }

  /// Downloads one file; a failure is logged and the file is skipped.
  Future<void> _downloadOne(String url, String target) async {
    final part = File('$target.part');
    try {
      await download(url, part.path);
      await part.rename(target);
    } catch (e) {
      logger('LocalGameMediaRepo', 'download failed for $target: $e');
      if (part.existsSync()) await part.delete().catchError((_) => part);
    }
  }

  OnlineGame _withLocalFiles(OnlineGame game, Directory dir) {
    MediaSet local(String path, MediaSet media) {
      if (path.isEmpty || media.media == null) return media;
      final file = _fileFor(dir, path);
      return File(file).existsSync() ? media.withMedia(file) : media;
    }

    return game.copyWith(
      cells: [
        for (final cell in game.cells)
          cell.copyWith(
            question: local(cell.questionMediaPath, cell.question),
            answer: local(cell.answerMediaPath, cell.answer),
          ),
      ],
    );
  }

  Future<Directory> _gameDir(String gameId) async {
    final sep = Platform.pathSeparator;
    return Directory('${await mediaRoot()}$sep$folderName$sep${_safeName(gameId)}');
  }

  /// `sheet/ab12.png` -> `<dir>/ab12.png` (storage names are content hashes).
  static String _fileFor(Directory dir, String storagePath) =>
      '${dir.path}${Platform.pathSeparator}${_safeName(storagePath.split('/').last)}';

  static String _safeName(String value) => value.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

  static bool _isRemote(String value) => value.startsWith('http://') || value.startsWith('https://');

  static List<(String, MediaSet)> _mediaOf(OnlineGameCell cell) => [
    (cell.questionMediaPath, cell.question),
    (cell.answerMediaPath, cell.answer),
  ];
}
