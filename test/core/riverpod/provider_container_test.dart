import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Foundation tests for the approved Riverpod 3 state-management standard.
///
/// No production providers exist yet (ADR-001). These tests establish the
/// supported patterns for reading providers, overriding dependencies in tests,
/// and releasing provider-owned resources.
void main() {
  group('Riverpod foundation: ProviderContainer', () {
    test('reads a provider value', () {
      final provider = Provider<int>((ref) => 42);
      final container = ProviderContainer.test();

      expect(container.read(provider), 42);
    });

    test('supports overrideWithValue for test doubles', () {
      final provider = Provider<String>((ref) => 'production');
      final container = ProviderContainer.test(
        overrides: [provider.overrideWithValue('test')],
      );

      expect(container.read(provider), 'test');
    });

    test('runs ref.onDispose when the container is disposed', () {
      var disposed = false;
      final provider = Provider<int>((ref) {
        ref.onDispose(() => disposed = true);
        return 1;
      });
      final container = ProviderContainer();

      expect(container.read(provider), 1);
      container.dispose();
      expect(disposed, isTrue);
    });
  });
}
