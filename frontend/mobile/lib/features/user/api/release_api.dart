import 'package:ajil/backend/release.dart';
import 'package:ajil/features/user/models/release.dart';

/// The version this app runs, as its build or its container set it (lib/backend/release.dart).
Release appRelease() => Release(version: appVersion, commit: appCommit);
