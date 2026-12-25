import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConnectivityState extends Equatable {
  final bool isOffline;

  const ConnectivityState({this.isOffline = false});

  @override
  List<Object?> get props => [isOffline];
}

class ConnectivityCubit extends Cubit<ConnectivityState> {
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  ConnectivityCubit({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity(),
        super(const ConnectivityState()) {
    _init();
  }

  void _init() {
    _checkInitialConnectivity();
    _subscription = _connectivity.onConnectivityChanged.listen(
      _updateFromResults,
    );
  }

  Future<void> _checkInitialConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _updateFromResults(results);
    } catch (_) {
      // Keep default state if platform connectivity check fails.
    }
  }

  void _updateFromResults(List<ConnectivityResult> results) {
    if (isClosed) return;
    final offline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (state.isOffline != offline) {
      emit(ConnectivityState(isOffline: offline));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
