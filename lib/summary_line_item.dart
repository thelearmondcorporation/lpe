/// Lightweight representation of a merchant summary line item.
///
/// Use `SummaryLineItem(label: 'Subtotal', amountCents: 1000)` to add lines to
/// the merchant summary that appears above the payment element in the paysheet.
class SummaryLineItem {
  final String label;
  final int amountCents;
  final String? sublabel;

  const SummaryLineItem({
    required this.label,
    required this.amountCents,
    this.sublabel,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'amountCents': amountCents,
        if (sublabel != null) 'sublabel': sublabel,
      };
}
