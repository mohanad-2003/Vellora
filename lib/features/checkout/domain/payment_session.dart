import 'package:equatable/equatable.dart';

class PaymentSession extends Equatable {
  const PaymentSession({
    required this.id,
    required this.checkoutUrl,
    this.expiresAt,
  });
  final String id;
  final Uri checkoutUrl;
  final DateTime? expiresAt;

  factory PaymentSession.fromJson(Map<String, dynamic> json) {
    final url = Uri.parse(json['checkoutUrl'] as String);
    if (!url.hasScheme || !url.hasAuthority) {
      throw const FormatException('Invalid checkout URL');
    }
    return PaymentSession(
      id: json['id'] as String,
      checkoutUrl: url,
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
    );
  }
  @override
  List<Object?> get props => [id, checkoutUrl, expiresAt];
}
