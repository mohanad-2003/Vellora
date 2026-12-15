import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:vellora/core/di/environments.dart';
import 'package:vellora/core/network/api_endpoints.dart';
import 'package:vellora/features/checkout/domain/payment_session.dart';
import 'package:vellora/features/orders/domain/place_order_request.dart';

abstract class PaymentRemoteDataSource {
  Future<PaymentSession> createCheckoutSession(PlaceOrderRequest request);
}

@apiOnly
@LazySingleton(as: PaymentRemoteDataSource)
class ApiPaymentRemoteDataSource implements PaymentRemoteDataSource {
  ApiPaymentRemoteDataSource(this._dio);
  final Dio _dio;
  @override
  Future<PaymentSession> createCheckoutSession(
    PlaceOrderRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.paymentSession,
      options: Options(headers: {'Idempotency-Key': request.idempotencyKey}),
      data: {
        'items': [
          for (final item in request.items)
            {
              'productId': item.productId,
              'quantity': item.quantity,
              if (item.color != null) 'color': item.color,
              if (item.size != null) 'size': item.size,
            },
        ],
        if (request.promoCode != null) 'promoCode': request.promoCode,
        'delivery': request.express ? 'express' : 'standard',
        'address': {
          'recipient': request.recipient,
          if (request.phone != null) 'phone': request.phone,
          'line': request.addressLine,
          'city': request.city,
        },
      },
    );
    return PaymentSession.fromJson(response.data!);
  }
}
