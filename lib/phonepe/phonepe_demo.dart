import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:webview_flutter/webview_flutter.dart';

//***Phone pe with api***//

// ============ Payment Screen Widget ============
class PhonePePaymentScreen extends StatefulWidget {
  final int amount; // Amount in paise
  final String phoneNumber;
  final String redirectUrl;
  final String callbackUrl;

  const PhonePePaymentScreen({
    Key? key,
    required this.amount,
    required this.phoneNumber,
    required this.redirectUrl,
    required this.callbackUrl,
  }) : super(key: key);

  @override
  State<PhonePePaymentScreen> createState() => _PhonePePaymentScreenState();
}

class _PhonePePaymentScreenState extends State<PhonePePaymentScreen> {
  late WebViewController _webViewController;
  bool isLoading = true;
  String? redirectUrl;
  String? errorMessage;
  String? merchantTransactionId;

  @override
  void initState() {
    super.initState();
    _initializePayment();
  }

  Future<void> _initializePayment() async {
    // Generate unique transaction ID
    merchantTransactionId = 'TXN_${DateTime.now().millisecondsSinceEpoch}';
    final merchantUserId = 'USER_${DateTime.now().millisecondsSinceEpoch}';

    // Create payment request
    final paymentResponse = await PhonePeService.createPaymentRequest(
      merchantTransactionId: merchantTransactionId!,
      merchantUserId: merchantUserId,
      amount: widget.amount,
      phoneNumber: widget.phoneNumber,
      redirectUrl: widget.redirectUrl,
      callbackUrl: widget.callbackUrl,
    );

    if (paymentResponse.success && paymentResponse.redirectUrl != null) {
      setState(() {
        redirectUrl = paymentResponse.redirectUrl;
        isLoading = false;
      });
      _initializeWebView();
    } else {
      setState(() {
        errorMessage = paymentResponse.message;
        isLoading = false;
      });
      print('Error: ${paymentResponse.message}');
    }
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            setState(() => isLoading = false);
            print('Page loaded: $url');
          },
          onWebResourceError: (WebResourceError error) {
            print('WebView Error: ${error.description}');
          },
          onUrlChange: (UrlChange change) {
            print('URL changed: ${change.url}');
            _checkPaymentStatus(change.url ?? '');
          },
        ),
      )
      ..loadRequest(Uri.parse(redirectUrl!));
  }

  Future<void> _checkPaymentStatus(String url) async {
    if (merchantTransactionId == null) return;

    // Check if payment flow is complete
    if (url.contains('success') || url.contains('failure')) {
      // Wait a moment for server-side processing
      await Future.delayed(const Duration(seconds: 1));

      final statusResponse = await PhonePeService.checkPaymentStatus(merchantTransactionId: merchantTransactionId!);

      if (statusResponse.success) {
        if (statusResponse.status == 'COMPLETED') {
          _showSuccess('Payment Successful! Transaction: ${statusResponse.merchantTransactionId}');
        } else if (statusResponse.status == 'FAILED') {
          _showError('Payment Failed. Please try again.');
        } else if (statusResponse.status == 'PENDING') {
          print('Payment is pending, waiting...');
        }
      }
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green, duration: const Duration(seconds: 3)),
    );
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context, true);
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PhonePe Payment'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context, false)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 50),
                    const SizedBox(height: 16),
                    Text('Payment Error', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(errorMessage!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Close')),
                  ],
                ),
              ),
            )
          : redirectUrl != null
          ? WebViewWidget(controller: _webViewController)
          : const Center(child: Text('Initializing payment...')),
    );
  }
}

// ============ Home Screen Example ============
class PhonepePaymentIntegrationWithApi extends StatelessWidget {
  const PhonepePaymentIntegrationWithApi({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PhonePe Payment Gateway'), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Text(
                    '₹10',
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.blue.shade700),
                  ),
                  const SizedBox(height: 8),
                  Text('Test Payment', style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PhonePePaymentScreen(
                      amount: 1000, // ₹100 in paise
                      phoneNumber: '9999999999',
                      redirectUrl: 'https://webhook.site/redirect-url',
                      callbackUrl: 'https://webhook.site/callback-url',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.payment),
              label: const Text('Pay with PhonePe'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

// ============ PhonePe Service Class ============
class PhonePeService {
  // TODO: Update with your credentials
  static const String merchantId = 'PGTESTPAYUAT86'; // Test merchant ID
  static const String saltKey = '96434309-7796-489d-8924-ab56988a6076'; // Test salt key
  static const int saltIndex = 1;

  // Sandbox environment
  static const String baseUrl = 'https://api-preprod.phonepe.com/apis/pg-sandbox';

  /// Generate SHA256 hash
  static String generateHash(String data) {
    return sha256.convert(utf8.encode(data)).toString();
  }

  /// Create payment request using /pg/v1/pay endpoint
  static Future<PaymentResponse> createPaymentRequest({
    required String merchantTransactionId,
    required String merchantUserId,
    required int amount, // Amount in paise
    required String phoneNumber,
    required String redirectUrl,
    required String callbackUrl,
  }) async {
    try {
      // Create payload - MUST match PhonePe's exact format
      final payload = {
        'merchantId': merchantId,
        'merchantTransactionId': merchantTransactionId,
        'merchantUserId': merchantUserId,
        'amount': amount,
        'redirectUrl': redirectUrl,
        'redirectMode': 'REDIRECT',
        'callbackUrl': callbackUrl,
        'mobileNumber': phoneNumber,
        'paymentInstrument': {'type': 'PAY_PAGE'},
      };

      final payloadString = jsonEncode(payload);
      final base64Payload = base64Encode(utf8.encode(payloadString));

      // Checksum calculation: SHA256(base64Payload + "/pg/v1/pay" + saltKey) + "###" + saltIndex
      final checksumString = base64Payload + '/pg/v1/pay' + saltKey;
      final checksum = generateHash(checksumString) + '###$saltIndex';

      print('═══════════════════════════════════════');
      print('PhonePe Payment Request');
      print('═══════════════════════════════════════');
      print('Payload: $payloadString');
      print('Base64 Payload: $base64Payload');
      print('Checksum Input: $checksumString');
      print('Checksum (X-VERIFY): $checksum');
      print('═══════════════════════════════════════');

      // Make API request
      final response = await http.post(
        Uri.parse('$baseUrl/pg/v1/pay'),
        headers: {'Content-Type': 'application/json', 'X-VERIFY': checksum},
        body: jsonEncode({'request': base64Payload}),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          final redirectUrl = responseData['data']['instrumentResponse']['redirectInfo']['url'];

          return PaymentResponse(
            success: true,
            redirectUrl: redirectUrl,
            merchantTransactionId: merchantTransactionId,
            message: 'Payment request created successfully',
          );
        } else {
          return PaymentResponse(
            success: false,
            message: 'API Error: ${responseData['code']} - ${responseData['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        return PaymentResponse(success: false, message: 'HTTP Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      return PaymentResponse(success: false, message: 'Exception: ${e.toString()}');
    }
  }

  /// Check payment status using /pg/v1/status endpoint
  static Future<StatusResponse> checkPaymentStatus({required String merchantTransactionId}) async {
    try {
      // Checksum for status: SHA256("/pg/v1/status/" + merchantId + "/" + merchantTransactionId + saltKey) + "###" + saltIndex
      final checksumString = '/pg/v1/status/$merchantId/$merchantTransactionId$saltKey';
      final checksum = generateHash(checksumString) + '###$saltIndex';

      print('Status Check - Checksum: $checksum');

      final response = await http.get(
        Uri.parse('$baseUrl/pg/v1/status/$merchantId/$merchantTransactionId'),
        headers: {'Content-Type': 'application/json', 'X-VERIFY': checksum, 'X-MERCHANT-ID': merchantId},
      );

      print('Status Response: ${response.statusCode}');
      print('Status Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          final data = responseData['data'];
          return StatusResponse(
            success: true,
            status: data['state'],
            merchantTransactionId: data['merchantTransactionId'],
            amount: data['amount'],
            message: 'Status fetched successfully',
          );
        } else {
          return StatusResponse(success: false, message: 'Status check failed: ${responseData['message']}');
        }
      } else {
        return StatusResponse(success: false, message: 'HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      return StatusResponse(success: false, message: 'Error: ${e.toString()}');
    }
  }
}

// ============ Response Models ============
class PaymentResponse {
  final bool success;
  final String? redirectUrl;
  final String? merchantTransactionId;
  final String message;

  PaymentResponse({required this.success, this.redirectUrl, this.merchantTransactionId, required this.message});
}

class StatusResponse {
  final bool success;
  final String? status;
  final String? merchantTransactionId;
  final int? amount;
  final String message;

  StatusResponse({required this.success, this.status, this.merchantTransactionId, this.amount, required this.message});
}
