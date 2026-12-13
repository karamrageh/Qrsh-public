/// The account this device holds.
///
/// There is no server behind it: the identifier names who signs in, the salt
/// and the hash are what the passcode is checked against, and both live on the
/// device. Nothing in this object is a secret that would be worth stealing on
/// its own, which is why it can sit in ordinary preferences.
class LocalAccount {
  const LocalAccount({
    required this.identifier,
    required this.salt,
    required this.passwordHash,
    required this.createdAt,
  });

  /// Normalised by `IdentityIdentifier.normalise` before it is stored.
  final String identifier;
  final String salt;
  final String passwordHash;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'identifier': identifier,
    'salt': salt,
    'passwordHash': passwordHash,
    'createdAt': createdAt.toIso8601String(),
  };

  static LocalAccount? fromJson(Map<String, Object?> json) {
    final identifier = json['identifier'];
    final salt = json['salt'];
    final hash = json['passwordHash'];
    final created = json['createdAt'];
    if (identifier is! String || salt is! String || hash is! String) {
      return null;
    }
    final createdAt = created is String
        ? DateTime.tryParse(created) ?? DateTime.fromMillisecondsSinceEpoch(0)
        : DateTime.fromMillisecondsSinceEpoch(0);
    return LocalAccount(
      identifier: identifier,
      salt: salt,
      passwordHash: hash,
      createdAt: createdAt,
    );
  }
}
