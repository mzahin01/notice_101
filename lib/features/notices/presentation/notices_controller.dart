import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
import '../domain/notice_failure.dart';
import '../domain/notice_repository.dart';
import 'notices_state.dart';

part 'notices_controller.g.dart';

/// Loads notices and keeps read state optimistic.
///
/// The model has two parts:
/// * `confirmed`: what the server last said;
/// * `pending`: id → the read value the user wants, plus the operation that
///   owns it.
///
/// Starting a save adds a pending entry, so the UI changes at once. Success
/// writes it into `confirmed`. Failure removes only that operation's entries,
/// and the confirmed value shows again by itself. No list snapshot is ever
/// restored, so a failure can't wipe out other changes made meanwhile.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  late NoticeRepository _repo;

  int _nextOp = 0;
  int _nextEvent = 0;

  /// Ticks once per confirmed change. A fetch remembers the tick it started
  /// at, and ignores flags for notices confirmed after that (stale GET).
  int _clock = 0;
  final _confirmedAt = <String, int>{};

  /// The save currently in flight for each notice. A new save for the same
  /// notice waits for it, so one notice never has two saves in flight.
  final _inFlight = <String, Future<void>>{};

  /// Failed saves waiting for Retry: id → the value the user wanted.
  final _failed = <String, bool>{};
  bool _markAllFailed = false;

  Future<void>? _fetching;

  @override
  NoticesState build() {
    _repo = ref.watch(noticeRepositoryProvider);
    Future.microtask(_fetch);
    return const NoticesState();
  }

  // ---------------------------------------------------------------- loading

  /// Retry from the full-screen error: back to skeletons, then fetch.
  Future<void> retry() {
    state = state.copyWith(status: LoadStatus.loading, loadFailure: null);
    return _fetch();
  }

  /// Pull to refresh. The current list stays visible meanwhile.
  Future<void> refresh() => _fetch();

  Future<void> _fetch() =>
      _fetching ??= _doFetch().whenComplete(() => _fetching = null);

  Future<void> _doFetch() async {
    if (!ref.mounted) return;
    final startedAt = _clock;
    if (state.status == LoadStatus.ready) {
      state = state.copyWith(isRefreshing: true);
    }
    try {
      final fresh = await _repo.fetchNotices();
      if (!ref.mounted) return;
      final known = {for (final n in state.confirmed) n.id: n};
      final merged = [
        for (final n in fresh)
          if ((_confirmedAt[n.id] ?? -1) > startedAt && known[n.id] != null)
            n.copyWith(isRead: known[n.id]!.isRead)
          else
            n,
      ];
      // Pending entries are kept: they still lie on top of the new data.
      state = state.copyWith(
        status: LoadStatus.ready,
        loadFailure: null,
        isRefreshing: false,
        confirmed: merged,
      );
    } on NoticeFailure catch (failure) {
      if (!ref.mounted) return;
      if (state.status == LoadStatus.ready) {
        state = state.copyWith(
          isRefreshing: false,
          event: RefreshFailedEvent(_nextEvent++, failure),
        );
      } else {
        state = state.copyWith(status: LoadStatus.failed, loadFailure: failure);
      }
    }
  }

  // ---------------------------------------------------------------- filters

  void setFilter(ReadFilter filter) {
    if (filter == state.filter) return;
    state = state.copyWith(filter: filter, expandedId: null);
  }

  /// Picks a category, or clears it when it is already selected.
  void toggleCategory(NoticeCategory category) {
    state = state.copyWith(
      category: state.category == category ? null : category,
      expandedId: null,
    );
  }

  // -------------------------------------------------------------- read flags

  /// A tap on a card. Opens it and marks it read, or closes it if it is open.
  void tap(String id) {
    if (state.expandedId == id) {
      state = state.copyWith(expandedId: null); // closing sends nothing
      return;
    }
    state = state.copyWith(expandedId: id);
    final notice = _find(id);
    if (notice != null && !state.isRead(notice)) {
      unawaited(setRead(id, isRead: true));
    }
  }

  /// Marks one notice read or unread, optimistically. Used by open, swipe and
  /// undo. If a save for this notice is in flight, this one waits for it.
  Future<void> setRead(String id, {required bool isRead}) {
    final op = _nextOp++;
    _addPending({id}, isRead, op);
    _failed.remove(id);
    final previous = _inFlight[id];

    Future<void> run() async {
      if (previous != null) await previous;
      if (!ref.mounted || !_owns(id, op)) return; // replaced while waiting
      if (_confirmedRead(id) == isRead) {
        _removePending(op); // the server already agrees
        return;
      }
      try {
        isRead ? await _repo.markRead(id) : await _repo.markUnread(id);
        if (!ref.mounted) return;
        _confirm({id}, isRead, op);
      } on NoticeFailure {
        if (!ref.mounted) return;
        _rollback(op, {id: isRead});
      }
    }

    return _track({id}, run());
  }

  /// Marks every unread notice read. Only the notices it changed go back to
  /// unread if it fails.
  Future<void> markAllRead() async {
    if (state.isMarkingAll) return;
    final ids = {
      for (final n in state.notices)
        if (!n.isRead) n.id,
    };
    if (ids.isEmpty) return;

    final op = _nextOp++;
    _addPending(ids, true, op);
    ids.forEach(_failed.remove);
    state = state.copyWith(isMarkingAll: true);
    final earlier = [for (final id in ids) ?_inFlight[id]];

    Future<void> run() async {
      try {
        if (earlier.isNotEmpty) {
          await Future.wait(earlier); // don't race a single save already sent
          if (!ref.mounted) return;
        }
        await _repo.markAllRead();
        if (!ref.mounted) return;
        // The server now has every notice read, not only the ones we changed.
        _confirm({for (final n in state.confirmed) n.id}, true, op);
      } on NoticeFailure {
        if (!ref.mounted) return;
        _rollback(op, {for (final id in ids) id: true}, markAll: true);
      } finally {
        if (ref.mounted) state = state.copyWith(isMarkingAll: false);
      }
    }

    await _track(ids, run());
  }

  /// Retries everything that failed and was rolled back. Skips notices that
  /// already have the wanted value.
  Future<void> retryFailed() async {
    final failed = Map.of(_failed);
    final all = _markAllFailed;
    _failed.clear();
    _markAllFailed = false;

    final tasks = <Future<void>>[if (all) markAllRead()];
    for (final MapEntry(key: id, value: wanted) in failed.entries) {
      if (all && wanted) continue; // mark all covers it
      final notice = _find(id);
      if (notice == null || state.isRead(notice) == wanted) continue;
      tasks.add(setRead(id, isRead: wanted));
    }
    await Future.wait(tasks);
  }

  /// Shows the Retry snackbar again if failed saves are still waiting for it.
  ///
  /// Another snackbar (Undo after a swipe, a refresh failure) can replace the
  /// Retry one while failures are kept. Once that snackbar has gone, this
  /// brings Retry back, so a failure is never left without a way to retry.
  void remindFailures() {
    if (_failed.isEmpty && !_markAllFailed) return;
    state = state.copyWith(
      event: SaveFailedEvent(_nextEvent++, _failureKind()),
    );
  }

  /// The failure snackbar went away without Retry.
  void forgetFailures() {
    _failed.clear();
    _markAllFailed = false;
  }

  // ---------------------------------------------------------------- helpers

  Notice? _find(String id) {
    for (final n in state.confirmed) {
      if (n.id == id) return n;
    }
    return null;
  }

  bool? _confirmedRead(String id) => _find(id)?.isRead;

  bool _owns(String id, int op) => state.pending[id]?.op == op;

  void _addPending(Set<String> ids, bool isRead, int op) {
    state = state.copyWith(
      pending: {
        ...state.pending,
        for (final id in ids) id: (isRead: isRead, op: op),
      },
    );
  }

  void _removePending(int op) {
    state = state.copyWith(
      pending: {
        for (final e in state.pending.entries)
          if (e.value.op != op) e.key: e.value,
      },
    );
  }

  void _confirm(Set<String> ids, bool isRead, int op) {
    final stamp = ++_clock;
    for (final id in ids) {
      _confirmedAt[id] = stamp;
    }
    state = state.copyWith(
      confirmed: [
        for (final n in state.confirmed)
          ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
      ],
    );
    _removePending(op);
  }

  /// Drops [op]'s pending entries. If that visibly undid something the user
  /// wanted, remember it for Retry and tell the screen.
  void _rollback(int op, Map<String, bool> wanted, {bool markAll = false}) {
    final owned = [
      for (final e in state.pending.entries)
        if (e.value.op == op) e.key,
    ];
    _removePending(op);

    final undone = [
      for (final id in owned)
        if (_confirmedRead(id) != wanted[id]) id,
    ];
    if (undone.isEmpty) return; // replaced meanwhile, or the server agrees

    if (markAll) {
      _markAllFailed = true;
    } else {
      for (final id in undone) {
        _failed[id] = wanted[id]!;
      }
    }
    state = state.copyWith(
      event: SaveFailedEvent(_nextEvent++, _failureKind()),
    );
  }

  SaveFailureKind _failureKind() {
    if (_markAllFailed) {
      return _failed.isEmpty ? SaveFailureKind.all : SaveFailureKind.many;
    }
    if (_failed.length > 1) return SaveFailureKind.many;
    return _failed.values.single ? SaveFailureKind.one : SaveFailureKind.unread;
  }

  /// Records [future] as the save in flight for [ids] until it completes.
  Future<void> _track(Set<String> ids, Future<void> future) {
    for (final id in ids) {
      _inFlight[id] = future;
    }
    return future.whenComplete(() {
      for (final id in ids) {
        if (identical(_inFlight[id], future)) _inFlight.remove(id);
      }
    });
  }
}
