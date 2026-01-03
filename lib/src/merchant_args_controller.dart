// Helper to build and normalize merchantArgs passed to paysheet and native pay.

import 'summary_line_item.dart';

class MerchantArgsController {
  final Map<String, dynamic> _args;

  MerchantArgsController._(this._args);

  factory MerchantArgsController({
    String? merchantId,
    String? merchantName,
    String? merchantInfo,
    String? gatewayMerchantId,
    List<SummaryLineItem>? summaryItems,
  }) {
    final m = <String, dynamic>{};
    if (merchantId != null && merchantId.isNotEmpty) {
      m['merchantId'] = merchantId;
    }
    if (merchantName != null && merchantName.isNotEmpty) {
      m['merchantName'] = merchantName;
    }
    if (merchantInfo != null && merchantInfo.isNotEmpty) {
      m['merchantInfo'] = merchantInfo;
    }
    if (gatewayMerchantId != null && gatewayMerchantId.isNotEmpty) {
      m['gatewayMerchantId'] = gatewayMerchantId;
    }
    if (summaryItems != null && summaryItems.isNotEmpty) {
      m['summaryItems'] = summaryItems.map((s) => s.toJson()).toList();
    }
    return MerchantArgsController._(m);
  }

  factory MerchantArgsController.fromMap(Map<String, dynamic>? map) {
    if (map == null) return MerchantArgsController._({});
    return MerchantArgsController._(Map<String, dynamic>.from(map));
  }

  /// Merge other values into this controller. Values in [other] overwrite existing ones.
  void merge(Map<String, dynamic>? other) {
    if (other == null || other.isEmpty) return;
    _args.addAll(other);
  }

  /// Returns the normalized map or null if empty.
  Map<String, dynamic>? toMap() =>
      _args.isEmpty ? null : Map<String, dynamic>.from(_args);

  @override
  String toString() => _args.toString();
}
