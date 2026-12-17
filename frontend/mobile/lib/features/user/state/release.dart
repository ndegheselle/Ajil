import 'package:ajil/features/user/api/release_api.dart';
import 'package:ajil/features/user/models/release.dart';
import 'package:riverpod/riverpod.dart';

/// The version this app runs, shown at the foot of *Mon espace*. It cannot change while the app runs.
final releaseProvider = Provider<Release>((ref) => appRelease());
