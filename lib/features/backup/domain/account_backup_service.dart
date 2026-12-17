import 'dart:async';
import 'dart:typed_data';

import '../../../core/persistence/app_database.dart';
import '../../../core/settings/settings_storage.dart';
import 'backup_account.dart';
import 'backup_destination.dart';
import 'backup_key.dart';
import 'backup_seal.dart';
import 'database_file.dart';

/// Why a copy could not be written or opened. Stored as a name, so the screen
/// can say the reason in the reader's language instead of showing a raw string.
enum BackupFailure {
  /// Nobody is signed in, so there is nowhere the copy belongs.
  notSignedIn,

  /// The account needs the person present before it will authorize anything.
  needsSignIn,

  /// The copy's storage could not be reached: no network, or the service said
  /// no.
  unreachable,

  /// A copy is there but cannot be opened: a key that does not match it, or a
  /// file that was damaged.
  unreadable,

  /// There is no copy to restore.
  noCopy,

  /// Signing in failed because there was no connection to Google.
  signInNoNetwork,

  /// Google refused the account: not on the app's test-user list, or the
  /// permission was not granted.
  signInNotAllowed,

  /// Google answered and would not sign him in.
  signInRefused,

  /// This build carries no client ID, so signing in cannot work at all. A build
  /// problem, not his: the screen says so in those words.
  notConfigured,

  /// Something the app did not expect. Named rather than swallowed, because a
  /// failure with no reason is what left the last screen stuck.
  unknown,
}

/// Which step failed. The screen says this out loud, and the retry button
/// repeats that step rather than starting the whole screen again.
enum BackupStep { load, signIn, write, restore }

/// What the app knows about the copy in the account.
class BackupStatus {
  const BackupStatus({
    this.signedInAs,
    this.lastWrittenAt,
    this.lastSizeBytes,
    this.failure,
    this.failedStep,
    this.details,
    this.checkedAt,
  });

  /// The account the copy belongs to, or null when nobody is signed in.
  final String? signedInAs;

  /// When the copy last landed in the account. On a fresh install this comes
  /// from the copy itself, so the screen can say "there is a copy from Tuesday"
  /// before anything is restored.
  final DateTime? lastWrittenAt;

  final int? lastSizeBytes;

  /// Why the last attempt failed. Null after a success.
  final BackupFailure? failure;

  /// Which step failed: loading, signing in, writing the copy, restoring.
  final BackupStep? failedStep;

  /// The exception's own words, short and raw.
  ///
  /// He is the only tester and he cannot debug what he cannot see: this is what
  /// he screenshots when something goes wrong, and it is what turns "it did not
  /// work" into a line someone can act on.
  final String? details;

  /// When the account was last asked, so the screen can be honest about how
  /// current what it is showing is.
  final DateTime? checkedAt;

  bool get signedIn => signedInAs != null;
  bool get hasCopy => lastWrittenAt != null;

  BackupStatus copyWith({
    String? signedInAs,
    bool clearSignedIn = false,
    DateTime? lastWrittenAt,
    int? lastSizeBytes,
    BackupFailure? failure,
    BackupStep? failedStep,
    String? details,
    bool clearFailure = false,
    DateTime? checkedAt,
  }) {
    return BackupStatus(
      signedInAs: clearSignedIn ? null : (signedInAs ?? this.signedInAs),
      lastWrittenAt: lastWrittenAt ?? this.lastWrittenAt,
      lastSizeBytes: lastSizeBytes ?? this.lastSizeBytes,
      failure: clearFailure ? null : (failure ?? this.failure),
      failedStep: clearFailure ? null : (failedStep ?? this.failedStep),
      details: clearFailure ? null : (details ?? this.details),
      checkedAt: checkedAt ?? this.checkedAt,
    );
  }
}

/// Writes, reads and restores the copy that lives in the person's account.
///
/// One owner per figure: this is the only place that decides what a copy
/// contains, when one is due, and what a failure means. The screen reads
/// [status] and calls [signIn], [backupNow] or [restore]; it computes none of
/// it. Nothing here throws at the caller for a state the person can be told
/// about: every failure becomes a [BackupFailure] on the status, because a
/// screen that receives an exception it did not expect is a screen that hangs.
class AccountBackupService {
  // The fields are private and the parameters are named, so an initializing
  // formal cannot be used here: Dart does not allow a named parameter to start
  // with an underscore.
  // ignore_for_file: prefer_initializing_formals
  AccountBackupService({
    required AppDatabase database,
    required BackupAccount account,
    required BackupDestination destination,
    required SettingsStorage storage,
    required String scratchDirectory,
    required String databasePath,
    DateTime Function()? clock,
    Duration deadline = const Duration(seconds: 20),
    bool configured = true,
  }) : _database = database,
       _account = account,
       _destination = destination,
       _storage = storage,
       _scratchDirectory = scratchDirectory,
       _databasePath = databasePath,
       _clock = clock ?? DateTime.now,
       _deadline = deadline,
       _configured = configured;

  /// The copy. One name, always the newest: a restore has nothing to choose
  /// between, and a phone that comes back from a lost install gets the latest
  /// state rather than a list it cannot judge.
  static const String copyName = 'qrsh-copy.qrshbackup';

  /// The key the copy is encrypted with, kept beside it in the same private
  /// folder. Losing this file loses the copy, which is why it is written before
  /// the copy and never deleted.
  static const String keyName = 'qrsh-copy-key.qrshkey';

  static const String lastWrittenKey = 'qrsh.backup.lastWrittenAt';
  static const String lastSizeKey = 'qrsh.backup.lastSizeBytes';
  static const String lastFailureKey = 'qrsh.backup.lastFailure';
  static const String lastEmailKey = 'qrsh.backup.account';

  final AppDatabase _database;
  final BackupAccount _account;
  final BackupDestination _destination;
  final SettingsStorage _storage;
  final String _scratchDirectory;
  final String _databasePath;
  final DateTime Function() _clock;

  /// The longest any outside call may take. A screen that waits forever is
  /// worse than one that shows an error: with no deadline the last version of
  /// this screen spun until the app was killed, and nobody could say why.
  final Duration _deadline;

  /// False when the build carries no client IDs. Every entry point then says so
  /// immediately rather than calling a plugin that is certain to refuse.
  final bool _configured;

  BackupStatus _status = const BackupStatus();
  BackupStatus get status => _status;

  /// Reads what is known: who is signed in, what was written last, and whether
  /// the account already holds a copy this phone has never seen. Called once
  /// when the screen opens.
  ///
  /// A network failure here is not a failure of the copy: the screen still
  /// shows the last known state, with the reason the account could not be
  /// asked.
  Future<BackupStatus> load() async {
    if (!_configured) return _record(failure: BackupFailure.notConfigured);
    final written = DateTime.tryParse(
      await _storage.read(lastWrittenKey) ?? '',
    );
    final size = int.tryParse(await _storage.read(lastSizeKey) ?? '');
    final failure = _parseFailure(await _storage.read(lastFailureKey));
    final storedEmail = await _storage.read(lastEmailKey);

    String? email;
    try {
      email = await _account.currentEmail().timeout(_deadline);
    } on Object {
      email = storedEmail;
    }

    RemoteCopy? remote;
    String? loadDetails;
    if (email != null) {
      try {
        remote = await _destination.describe(copyName).timeout(_deadline);
      } on Object catch (error) {
        // The copy's store could not be asked. That is a named state, not a
        // silent zero: the screen says it could not reach the store, and the
        // line under it carries the exception's own words.
        remote = null;
        loadDetails = _describe(error);
      }
    }

    _status = BackupStatus(
      signedInAs: email,
      lastWrittenAt: remote?.modifiedAt ?? written,
      lastSizeBytes: remote?.sizeBytes ?? size,
      failure: loadDetails == null ? failure : BackupFailure.unreachable,
      failedStep: loadDetails == null
          ? (failure == null ? null : BackupStep.load)
          : BackupStep.load,
      details: loadDetails,
      checkedAt: _clock(),
    );
    if (email != null) await _storage.write(lastEmailKey, email);
    return _status;
  }

  /// Signs in, and writes the first copy straight away.
  ///
  /// Nobody should have to press a second button after signing in: the point of
  /// signing in is that the copy exists from that moment. A person backing out
  /// is not a failure worth a red card, so the status keeps its last good state.
  Future<BackupStatus> signIn() async {
    if (!_configured) return _record(failure: BackupFailure.notConfigured);
    try {
      // No deadline on the interactive call: a chooser he takes a minute to
      // answer is not a network failure. The screen draws its own state either
      // way, so a stuck sheet cannot leave it blank.
      final email = await _account.signIn();
      await _storage.write(lastEmailKey, email);
      _status = _status.copyWith(
        signedInAs: email,
        clearFailure: true,
        checkedAt: _clock(),
      );
    } on BackupAccountRefused catch (error) {
      final failure = _failureFor(error.kind);
      if (failure == null) {
        // He closed the sheet: not a failure, and nothing to clear.
        _status = _status.copyWith(checkedAt: _clock());
        return _status;
      }
      return _record(
        failure: failure,
        step: BackupStep.signIn,
        details: _describe(error),
      );
    } on Object catch (error) {
      return _record(
        failure: BackupFailure.signInRefused,
        step: BackupStep.signIn,
        details: _describe(error),
      );
    }
    return _deadlined(_write);
  }

  static BackupFailure? _failureFor(SignInRefusal kind) {
    return switch (kind) {
      SignInRefusal.canceled => null,
      SignInRefusal.noNetwork => BackupFailure.signInNoNetwork,
      SignInRefusal.notAllowed => BackupFailure.signInNotAllowed,
      SignInRefusal.refused => BackupFailure.signInRefused,
    };
  }

  /// Forgets the account on this phone. The copy stays in the account.
  Future<BackupStatus> signOut() async {
    await _account.signOut();
    await _storage.write(lastEmailKey, '');
    _status = _status.copyWith(clearSignedIn: true, checkedAt: _clock());
    return _status;
  }

  /// A copy the person asked for.
  Future<BackupStatus> backupNow() async {
    if (!_configured) return _record(failure: BackupFailure.notConfigured);
    if (!_status.signedIn) {
      final email = await _safeCurrentEmail();
      if (email == null) return _record(failure: BackupFailure.notSignedIn);
      _status = _status.copyWith(signedInAs: email);
    }
    return _deadlined(_write);
  }

  /// A copy written with nobody present. It never opens a sign-in sheet: with
  /// no account it records that it could not run, and the screen says so.
  Future<BackupStatus> backupAutomatically() async {
    if (!_configured) return _record(failure: BackupFailure.notConfigured);
    final email = await _safeCurrentEmail();
    if (email == null) return _record(failure: BackupFailure.notSignedIn);
    return _deadlined(_write);
  }

  /// Runs [work] under the deadline. A call that never answers becomes a named
  /// failure instead of a spinner nobody can explain.
  Future<BackupStatus> _deadlined(Future<BackupStatus> Function() work) async {
    try {
      return await work().timeout(_deadline);
    } on TimeoutException {
      return _record(failure: BackupFailure.unreachable);
    }
  }

  /// A copy written without anyone asking, when the last one is old enough.
  ///
  /// It never opens a sign-in sheet: with no account it records that it could
  /// not run and leaves the screen to say so. This is what makes "it backs up
  /// by itself" true rather than a claim on a card.
  Future<BackupStatus> backupIfDue({
    Duration every = const Duration(hours: 12),
  }) async {
    final status = _status.checkedAt == null ? await load() : _status;
    if (!status.signedIn) return status;
    final last = status.lastWrittenAt;
    if (last != null && _clock().difference(last) < every) return status;
    return backupAutomatically();
  }

  Future<BackupStatus> _write() async {
    try {
      final key = await _keyForWriting();
      final databaseBytes = await DatabaseFile.snapshot(
        _database,
        scratchPath: '$_scratchDirectory/snapshot.db',
      );
      final sealed = await BackupSeal.seal(payload: databaseBytes, key: key);
      await _destination.put(copyName, sealed);
      return await _record(writtenAt: _clock(), sizeBytes: sealed.length);
    } on BackupAccountNeedsSignIn catch (error) {
      return _record(
        failure: BackupFailure.needsSignIn,
        step: BackupStep.write,
        details: _describe(error),
      );
    } on BackupDestinationUnavailable catch (error) {
      return _record(
        failure: BackupFailure.unreachable,
        step: BackupStep.write,
        details: _describe(error),
      );
    } on CopyUnreadable catch (error) {
      return _record(
        failure: BackupFailure.unreadable,
        step: BackupStep.write,
        details: _describe(error),
      );
    } on Object catch (error) {
      return _record(
        failure: BackupFailure.unknown,
        step: BackupStep.write,
        details: _describe(error),
      );
    }
  }

  /// The exception's own words, on one short line.
  ///
  /// Raw on purpose: this is what he sends when something fails, and a tidy
  /// sentence here would be a worse bug report than the exception's own text.
  static String _describe(Object error) {
    final text = error is TimeoutException
        ? 'TimeoutException: no answer from ${error.message}'
        : '$error';
    final oneLine = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return oneLine.length <= 300 ? oneLine : '${oneLine.substring(0, 300)}...';
  }

  /// The key a new copy is written with. The key already in the account wins,
  /// so a phone that restores and then backs up again keeps every earlier copy
  /// readable. A key that is missing is created once and written before the
  /// copy that needs it.
  Future<Uint8List> _keyForWriting() async {
    final existing = await _destination.get(keyName);
    if (existing != null) return BackupKey.decode(existing);
    final key = BackupSeal.generateKey();
    await _destination.put(keyName, BackupKey.encode(key));
    return key;
  }

  /// Puts the copy from the account into place. The caller must close the
  /// database first: a restore replaces the file the app is holding, and a
  /// write under an open connection appears to do nothing.
  ///
  /// Returns the path the copy was written to, or null when it could not be
  /// restored. Nothing is thrown for a state the screen can show: a missing
  /// copy, a key that does not fit and a file that cannot be opened all come
  /// back as [BackupFailure] on the status.
  Future<String?> restore() async {
    try {
      return await _restore().timeout(_deadline);
    } on TimeoutException catch (error) {
      await _record(
        failure: BackupFailure.unreachable,
        step: BackupStep.restore,
        details: _describe(error),
      );
      return null;
    }
  }

  Future<String?> _restore() async {
    try {
      final keyFile = await _destination.get(keyName);
      final copy = await _destination.get(copyName);
      if (copy == null) {
        await _record(
          failure: BackupFailure.noCopy,
          step: BackupStep.restore,
          details: 'no $copyName in the store',
        );
        return null;
      }
      if (keyFile == null) {
        await _record(
          failure: BackupFailure.unreadable,
          step: BackupStep.restore,
          details: 'no $keyName beside it',
        );
        return null;
      }
      final databaseBytes = await BackupSeal.open(
        file: copy,
        key: BackupKey.decode(keyFile),
      );
      await DatabaseFile.write(databaseBytes, _databasePath);
      await _record(writtenAt: _clock(), sizeBytes: copy.length);
      return _databasePath;
    } on BackupAccountNeedsSignIn catch (error) {
      await _record(
        failure: BackupFailure.needsSignIn,
        step: BackupStep.restore,
        details: _describe(error),
      );
      return null;
    } on BackupDestinationUnavailable catch (error) {
      await _record(
        failure: BackupFailure.unreachable,
        step: BackupStep.restore,
        details: _describe(error),
      );
      return null;
    } on CopyUnreadable catch (error) {
      await _record(
        failure: BackupFailure.unreadable,
        step: BackupStep.restore,
        details: _describe(error),
      );
      return null;
    } on Object catch (error) {
      await _record(
        failure: BackupFailure.unknown,
        step: BackupStep.restore,
        details: _describe(error),
      );
      return null;
    }
  }

  Future<String?> _safeCurrentEmail() async {
    try {
      return await _account.currentEmail();
    } on Object {
      return null;
    }
  }

  static BackupFailure? _parseFailure(String? name) {
    if (name == null || name.isEmpty) return null;
    for (final value in BackupFailure.values) {
      if (value.name == name) return value;
    }
    return BackupFailure.unknown;
  }

  Future<BackupStatus> _record({
    DateTime? writtenAt,
    int? sizeBytes,
    BackupFailure? failure,
    BackupStep? step,
    String? details,
  }) async {
    _status = BackupStatus(
      signedInAs: _status.signedInAs,
      lastWrittenAt: writtenAt ?? _status.lastWrittenAt,
      lastSizeBytes: sizeBytes ?? _status.lastSizeBytes,
      failure: failure,
      failedStep: failure == null ? null : step,
      details: failure == null ? null : details,
      checkedAt: _clock(),
    );
    if (writtenAt != null) {
      await _storage.write(lastWrittenKey, writtenAt.toIso8601String());
    }
    if (sizeBytes != null) {
      await _storage.write(lastSizeKey, sizeBytes.toString());
    }
    await _storage.write(lastFailureKey, failure?.name ?? '');
    return _status;
  }
}
