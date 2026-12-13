import '../entities/account.dart';
import '../entities/category.dart';
import '../entities/commitment.dart';
import '../entities/net_worth_snapshot.dart';
import '../entities/transaction.dart';

/// Contract for durable financial persistence.
///
/// The data layer implements this; domain code never depends on Flutter,
/// Drift, Supabase, or any concrete storage technology. A future Supabase
/// implementation must satisfy the same contract.
///
/// All mutating operations are atomic: a multi-record operation (transfer,
/// borrowing, repayment) is applied as a single unit and either fully succeeds
/// or leaves no partial state.
abstract interface class FinanceRepository {
  // -- Accounts ---------------------------------------------------------------
  Future<List<Account>> getAccounts();
  Future<Account?> findAccount(String id);
  Future<void> saveAccount(Account account);
  Future<void> updateAccount(Account account);
  Future<void> archiveAccount(String id, {required bool archived});
  Future<void> deleteAccount(String id);

  /// Counts ledger rows that reference [id] as either the primary account or
  /// the counterpart account. Used to prevent orphaning financial history.
  Future<int> countTransactionsForAccount(String id);

  // -- Categories ------------------------------------------------------------
  Future<List<Category>> getCategories();
  Future<Category?> findCategory(String id);
  Future<void> saveCategory(Category category);
  Future<void> deleteCategory(String id);

  // -- Transactions ----------------------------------------------------------
  Future<List<Transaction>> getTransactions();
  Future<Transaction?> findTransaction(String id);
  Future<void> saveTransaction(Transaction transaction);
  Future<void> updateTransaction(Transaction transaction);
  Future<void> deleteTransaction(String id);

  /// Persist a group of transactions atomically (transfer / borrow / repay).
  Future<void> saveTransactionGroup(List<Transaction> transactions);

  /// Seed default categories if none exist. No-op when already seeded.
  Future<void> seedDefaultCategories();

  /// Upserts today's reading. One row per calendar day.
  Future<void> saveNetWorthSnapshot(NetWorthSnapshot snapshot);

  // -- Commitments -----------------------------------------------------------
  Future<List<Commitment>> getCommitments();
  Future<void> saveCommitment(Commitment commitment);
  Future<void> updateCommitment(Commitment commitment);
  Future<void> deleteCommitment(String id);

  /// Readings in ascending date order, most recent [limit] of them.
  Future<List<NetWorthSnapshot>> getNetWorthSnapshots({int limit = 30});
}
