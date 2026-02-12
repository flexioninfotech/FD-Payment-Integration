import 'package:flutter/material.dart';
import 'package:flutter_paypal_payment/flutter_paypal_payment.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PayPalDemo extends StatefulWidget {
  const PayPalDemo({super.key});

  @override
  State<PayPalDemo> createState() => _PayPalDemoState();
}

class _PayPalDemoState extends State<PayPalDemo> {
  bool isLoading = false;
  String checkoutUrl = '';
  String executeUrl = '';
  String accessToken = '';

  final String secret = "EKytHWhBT89yBoFId9QkEbBiwBDwLzzrFE_qHMNmid90cbYnc6WamH7WtzloFtQoM8cFYh_QmZMSjmt8";
  final String clientId = "AehfCf6vl4AsLwyNUvh102yYPoWXoelxyF-Fis_OMWL1uRCS1m5G1S-zS2jDJ2WyWIUT8F5gJO3-oq5L";
  final String returnURL = 'https://example.com/return';
  final String cancelURL = 'https://example.com/cancel';

  late final WebViewController _webViewController;

  @override
  void initState() {
    super.initState();

    // Initialize controller (new webview_flutter API)
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final url = request.url;
            if (url.contains(returnURL)) {
              // PayPal returns payer id in query param PayerID for old v1/payments API
              final payerId = Uri.parse(url).queryParameters['PayerID'];
              if (payerId != null && executeUrl.isNotEmpty) {
                executePayment(executeUrl, payerId);
              }
              return NavigationDecision.prevent;
            }
            if (url.contains(cancelURL)) {
              // user cancelled
              setState(() => checkoutUrl = '');
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment cancelled')));
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageFinished: (url) => debugPrint('Loaded: $url'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.teal,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text(
          "PayPal Payment",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: checkoutUrl.isNotEmpty
          ? WebViewWidget(controller: _webViewController)
          : Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // AMOUNT CARD
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.teal.shade600, Colors.teal.shade400],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.teal.withAlpha(80), blurRadius: 20, offset: const Offset(0, 10)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Payment Amount',
                              style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Text(
                                  '\$',
                                  style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: "10.00",
                                      hintStyle: TextStyle(color: Colors.white30, fontSize: 38),
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 38,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // QUICK SELECT
                      const Text(
                        "Quick Amount",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [5, 10, 20, 50, 100].map((amount) {
                          return GestureDetector(
                            onTap: () {
                              // You can set your amount controller here
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.teal.shade300, width: 1.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "\$$amount",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 28),

                      // INFO BOX
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.teal.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.teal.shade600),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                "Payments are processed securely via PayPal.",
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // BUTTONS
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: isLoading ? null : createPaypalPayment,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal.shade700,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 4,
                              ),
                              icon: const Icon(Icons.account_balance_wallet, color: Colors.white),
                              label: isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : const Text(
                                      "Pay with PayPal (API)",
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // SDK BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _buildPayPalintigrationWithSDK(context);
                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(builder: (_) => _buildPayPalintigrationWithSDK(context)),
                                // );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade700,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.shopping_cart, color: Colors.white),
                              label: const Text(
                                "Pay with PayPal (SDK)",
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // SECURITY
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.lock_outline, color: Colors.green.shade600),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "Your payment is encrypted & 100% secure",
                                style: TextStyle(fontSize: 12, color: Colors.green.shade800),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     appBar: AppBar(
  //       backgroundColor: Colors.teal,
  //       leading: IconButton(
  //         onPressed: () {
  //           Navigator.pop(context);
  //         },
  //         icon: Icon(Icons.arrow_back, color: Colors.white),
  //       ),
  //       title: Text("PayPal Payment Demo", style: TextStyle(color: Colors.white)),
  //     ),
  //     body: Center(
  //       child: isLoading
  //           ? const CircularProgressIndicator()
  //           : checkoutUrl.isEmpty
  //           ? Column(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               crossAxisAlignment: CrossAxisAlignment.center,
  //               children: [
  //                 ElevatedButton(onPressed: createPaypalPayment, child: const Text("Pay with PayPal with api")),
  //                 _buildPayPalintigrationWithSDK(context),
  //               ],
  //             )
  //           : WebViewWidget(controller: _webViewController),
  //     ),
  //   );
  // }

  void _buildPayPalintigrationWithSDK(BuildContext context) {
    // return ElevatedButton(
    //   onPressed: () {
    // Navigate to PayPal checkout screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (BuildContext context) => PaypalCheckoutView(
          sandboxMode: true, // set false for production
          clientId: clientId,
          secretKey: secret,
          // returnURL: "success.snippetcoder.com",
          // cancelURL: "cancel.snippetcoder.com",
          transactions: const [
            {
              "amount": {
                "total": '10.00',
                "currency": "USD",
                "details": {"subtotal": '10.00', "shipping": '0', "shipping_discount": 0},
              },
              "description": "Flutter PayPal Payment Example",
              "item_list": {
                "items": [
                  {"name": "Test Item", "quantity": 1, "price": '10.00', "currency": "USD"},
                ],
              },
            },
          ],
          note: "Thank you for your purchase.",
          onSuccess: (Map params) async {
            debugPrint("✅ onSuccess: $params");
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment Successful")));
          },
          onError: (error) {
            debugPrint("❌ onError: $error");
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Payment Error: $error")));
          },
          onCancel: () {
            debugPrint("🚫 Payment cancelled");
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment Cancelled")));
          },
        ),
      ),
    );
    //   },
    //   child: const Text("Pay with PayPal with SDK"),
    // );
  }

  Future<void> executePayment(String url, String payerId) async {
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $accessToken'},
      body: jsonEncode({"payer_id": payerId}),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment successful!")));
      setState(() => checkoutUrl = '');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment failed.")));
    }
  }

  Future<String> getAccessToken() async {
    // Encode clientId:secret for Basic Auth
    final basicAuth = base64Encode(utf8.encode('$clientId:$secret'));

    final response = await http
        .post(
          Uri.parse('https://api.sandbox.paypal.com/v1/oauth2/token'),
          headers: {
            'Accept': 'application/json',
            'Accept-Language': 'en_US',
            'Authorization': 'Basic $basicAuth',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: 'grant_type=client_credentials',
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      debugPrint('✅ Access token fetched successfully.');
      return data['access_token'];
    } else {
      debugPrint('❌ PayPal token error: ${response.statusCode} ${response.body}');
      throw Exception('Failed to get access token');
    }
  }

  Future<void> createPaypalPayment() async {
    setState(() => isLoading = true);
    try {
      final token = await getAccessToken();
      accessToken = token;

      final response = await http.post(
        Uri.parse('https://api.sandbox.paypal.com/v1/payments/payment'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({
          "intent": "sale",
          "payer": {"payment_method": "paypal"},
          "transactions": [
            {
              "amount": {"total": "10.00", "currency": "USD"},
              "description": "Flutter PayPal Test Payment",
            },
          ],
          "redirect_urls": {"return_url": returnURL, "cancel_url": cancelURL},
        }),
      );

      debugPrint(
        '📦 PayPal create payment response: '
        '${response.statusCode} ${response.body}',
      );

      if (response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final approvalLink = body['links'].firstWhere((link) => link['rel'] == 'approval_url')['href'];
        final executeLink = body['links'].firstWhere((link) => link['rel'] == 'execute')['href'];

        setState(() {
          checkoutUrl = approvalLink;
          executeUrl = executeLink;
        });

        _webViewController.loadRequest(Uri.parse(checkoutUrl));
      } else {
        throw Exception('Failed to create PayPal payment: ${response.body}');
      }
    } catch (e) {
      debugPrint('❌ PayPal error: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment error: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  // Future<String> getAccessToken() async {
  //   final response = await http
  //       .post(
  //         Uri.parse('https://api.sandbox.paypal.com/v1/oauth2/token'),
  //         headers: {'Accept': 'application/json', 'Accept-Language': 'en_US'},
  //         body: {'grant_type': 'client_credentials'},
  //         encoding: Encoding.getByName('utf-8'),
  //         // PayPal requires basic auth for client_id:secret
  //       )
  //       .timeout(const Duration(seconds: 30), onTimeout: () => throw Exception('Timeout'));

  //   if (response.statusCode == 200) {
  //     final data = jsonDecode(response.body);
  //     return data['access_token'];
  //   } else {
  //     throw Exception('Failed to get access token');
  //   }
  // }

  // Future<void> createPaypalPayment() async {
  //   setState(() => isLoading = true);
  //   try {
  //     final token = await getAccessToken();
  //     accessToken = token;

  //     final response = await http.post(
  //       Uri.parse('https://api.sandbox.paypal.com/v1/payments/payment'),
  //       headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
  //       body: jsonEncode({
  //         "intent": "sale",
  //         "payer": {"payment_method": "paypal"},
  //         "transactions": [
  //           {
  //             "amount": {"total": "10.00", "currency": "USD"},
  //             "description": "Flutter PayPal Test Payment",
  //           },
  //         ],
  //         "redirect_urls": {"return_url": returnURL, "cancel_url": cancelURL},
  //       }),
  //     );

  //     if (response.statusCode == 201) {
  //       final body = jsonDecode(response.body);
  //       setState(() {
  //         checkoutUrl = body['links'][1]['href'];
  //         executeUrl = body['links'][2]['href'];
  //       });
  //     } else {
  //       throw Exception('Failed to create PayPal payment');
  //     }
  //   } catch (e) {
  //     print(e);
  //   } finally {
  //     setState(() => isLoading = false);
  //   }
  // }
}
