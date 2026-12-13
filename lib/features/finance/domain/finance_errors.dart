/// Errors the financial core raises for conditions the UI has to explain.
library;

/// A write named an account that no longer exists.
///
/// The ledger is the record of what happened to real accounts, so a
/// transaction pointing at a deleted one would sit in the totals with nothing
/// behind it. The service refuses the write instead of persisting it.
class AccountNotFoundException implements Exception {
  const AccountNotFoundException(this.accountId);

  final String accountId;

  @override
  String toString() => 'AccountNotFoundException($accountId)';
}
