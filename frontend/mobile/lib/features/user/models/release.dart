/// What the app runs: the tag deployed, and the commit it was built from. Both are empty outside
/// a deploy, under `flutter run`.
class Release {
  const Release({required this.version, required this.commit});

  /// How long a commit is shown: as long as git shows it, enough to find it.
  static const _shortCommitLength = 7;

  final String version;
  final String commit;

  /// `v1.4.0 (0437f38)`, or the version alone from an image built without its commit. Null outside
  /// a deploy, where there is no version to show.
  String? get label {
    if (version.isEmpty) return null;
    if (commit.isEmpty) return version;
    final shortCommit = commit.length > _shortCommitLength ? commit.substring(0, _shortCommitLength) : commit;
    return '$version ($shortCommit)';
  }
}
