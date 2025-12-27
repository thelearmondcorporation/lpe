import 'package:flutter_test/flutter_test.dart';

import 'package:lpe/lpe.dart';

void main() {
  test('StripePaymentResult constructs', () {
    final result = StripePaymentResult(success: true, status: 'succeeded');
    expect(result.success, true);
    expect(result.status, 'succeeded');
  });
}
