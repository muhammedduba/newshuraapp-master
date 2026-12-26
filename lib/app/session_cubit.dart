import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/user.dart';
import '../data/models/workspace.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/workspace_repository.dart';

enum SessionStatus { unknown, signedOut, signedIn }

class SessionState extends Equatable {
  const SessionState({this.status = SessionStatus.unknown, this.user, this.workspaces = const [], this.workspaceId, this.generation = 0});

  final SessionStatus status;
  final ShuraUser? user;
  final List<Workspace> workspaces;
  final String? workspaceId;

  /// Bumped when the workspace changes, so the signed-in screens rebuild
  /// from scratch (the old app restarted itself for this).
  final int generation;

  Workspace? get workspace {
    for (final w in workspaces) {
      if (w.workspaceId == workspaceId) return w;
    }
    return null;
  }

  SessionState copyWith({SessionStatus? status, ShuraUser? user, List<Workspace>? workspaces, String? workspaceId, int? generation}) =>
      SessionState(
        status: status ?? this.status,
        user: user ?? this.user,
        workspaces: workspaces ?? this.workspaces,
        workspaceId: workspaceId ?? this.workspaceId,
        generation: generation ?? this.generation,
      );

  @override
  List<Object?> get props => [status, user?.toJson().toString(), workspaces.length, workspaceId, generation];
}

class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._auth, this._workspaces) : super(const SessionState());

  final AuthRepository _auth;
  final WorkspaceRepository _workspaces;

  void restore() {
    final user = _auth.currentUser();
    if (user == null) {
      emit(const SessionState(status: SessionStatus.signedOut));
    } else {
      emit(SessionState(status: SessionStatus.signedIn, user: user, workspaceId: _auth.store.workspaceId ?? user.wsId));
      loadWorkspaces();
    }
  }

  Future<void> signIn(String email, String password) async {
    final user = await _auth.login(email, password);
    emit(SessionState(status: SessionStatus.signedIn, user: user, workspaceId: user.wsId, generation: state.generation + 1));
    await loadWorkspaces();
  }

  Future<void> loadWorkspaces() async {
    try {
      final list = await _workspaces.all();
      emit(state.copyWith(workspaces: list.workspaces));
    } catch (_) {
      // The list is a nicety; the app works with the saved workspace.
    }
  }

  Future<void> switchWorkspace(String id) async {
    if (id == state.workspaceId) return;
    await _workspaces.select(id);
    emit(state.copyWith(workspaceId: id, generation: state.generation + 1));
  }

  Future<void> updateUser(ShuraUser user) async {
    await _auth.saveUser(user);
    emit(state.copyWith(user: user));
  }

  Future<void> signOut() async {
    await _auth.logout();
    emit(SessionState(status: SessionStatus.signedOut, generation: state.generation + 1));
  }
}
