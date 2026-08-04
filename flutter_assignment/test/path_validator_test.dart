import 'package:flutter_assignment/features/simulations/services/path_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PathValidator', () {
    test('accepts a valid nested path', () {
      expect(
        PathValidator.isSafeRelativePath('respiratory_system/models/lungs.glb'),
        isTrue,
      );
    });

    test('rejects parent directory traversal', () {
      expect(PathValidator.isSafeRelativePath('../private/file.txt'), isFalse);
    });

    test('rejects nested traversal segments', () {
      expect(
        PathValidator.isSafeRelativePath('simulation/../../file.txt'),
        isFalse,
      );
    });

    test('rejects absolute Unix paths', () {
      expect(PathValidator.isSafeRelativePath('/data/file.html'), isFalse);
    });

    test('rejects empty paths', () {
      expect(PathValidator.isSafeRelativePath(''), isFalse);
    });
  });
}
