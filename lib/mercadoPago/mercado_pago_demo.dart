import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;

class MercadoPagoPublicDemo extends StatefulWidget {
  const MercadoPagoPublicDemo({super.key});

  @override
  State<MercadoPagoPublicDemo> createState() => _MercadoPagoPublicDemoState();
}

class _MercadoPagoPublicDemoState extends State<MercadoPagoPublicDemo> {
  bool isLoading = false;
  bool isProcessing = false;
  String? checkoutUrl;
  String? error;

  late TextEditingController amountController;
  late TextEditingController emailController;
  late TextEditingController nameController;

  final List<double> presetAmounts = [10.0, 25.0, 50.0, 100.0, 250.0];
  final String sandboxAccessToken = 'TEST-381938673345433-031910-7e7d1ecf574c39abbe15f6f0bd33a11e-2324373457';

  late final WebViewController _webViewController;

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController(text: '10.0');
    emailController = TextEditingController(text: 'test_user_83022133@testuser.com');
    nameController = TextEditingController(text: 'John Doe');

    _initializeWebView();
  }

  @override
  void dispose() {
    amountController.dispose();
    emailController.dispose();
    nameController.dispose();
    super.dispose();
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (req) {
            final url = req.url;
            print("Navigation URL: $url");

            if (url.contains('success')) {
              _showSuccessDialog();
              return NavigationDecision.prevent;
            } else if (url.contains('failure')) {
              _showSnackbar('❌ Payment Failed', Colors.red);
              return NavigationDecision.prevent;
            } else if (url.contains('pending')) {
              _showSnackbar('⏳ Payment Pending', Colors.orange);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageFinished: (String url) {
            setState(() => isProcessing = false);
          },
        ),
      );
  }

  Future<void> _createPreference() async {
    if (amountController.text.isEmpty || emailController.text.isEmpty) {
      _showSnackbar('Please fill all fields', Colors.red);
      return;
    }

    setState(() {
      isLoading = true;
      isProcessing = true;
      error = null;
    });

    try {
      final double amount = double.parse(amountController.text);

      final response = await http.post(
        Uri.parse('https://api.mercadopago.com/checkout/preferences'),
        headers: {'Authorization': 'Bearer $sandboxAccessToken', 'Content-Type': 'application/json'},
        body: jsonEncode({
          "items": [
            {"title": "Mercado Pago Payment", "quantity": 1, "currency_id": "ARS", "unit_price": amount},
          ],
          "payer": {"email": emailController.text},
          "back_urls": {
            "success": "https://example.com/success",
            "failure": "https://example.com/failure",
            "pending": "https://example.com/pending",
          },
          "auto_return": "approved",
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final sandboxUrl = data['sandbox_init_point'];

        print("Sandbox URL: $sandboxUrl");
        setState(() => checkoutUrl = sandboxUrl);
        _webViewController.loadRequest(Uri.parse(sandboxUrl));
      } else {
        setState(() => error = 'Failed: ${response.statusCode}');
        _showSnackbar('Error creating preference', Colors.red);
      }
    } catch (e) {
      setState(() => error = 'Error: $e');
      _showSnackbar('Error: $e', Colors.red);
    }

    setState(() => isLoading = false);
  }

  void _showSnackbar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: Colors.green.withAlpha(25), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle, color: Colors.green, size: 50),
            ),
            const SizedBox(height: 20),
            const Text(
              'Payment Successful!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  _buildDetailRow('Amount', '\$${amountController.text}'),
                  const SizedBox(height: 12),
                  _buildDetailRow('Currency', 'ARS (Argentine Peso)'),
                  const SizedBox(height: 12),
                  _buildDetailRow('Status', 'Completed', isStatus: true),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isStatus ? Colors.green : Colors.black87),
        ),
      ],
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
          'Mercado Pago',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: isProcessing
          ? Stack(
              children: [
                WebViewWidget(controller: _webViewController),
                Container(
                  color: Colors.black.withAlpha(30),
                  child: const Center(
                    child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                  ),
                ),
              ],
            )
          : (checkoutUrl != null)
          ? WebViewWidget(controller: _webViewController)
          : Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Amount Section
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '\$',
                                  style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: amountController,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 40,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: '0.00',
                                      hintStyle: TextStyle(color: Colors.white30, fontSize: 40),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text('ARS - Argentine Peso', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Quick Amount Selection
                      const Text(
                        'Quick Select Amount',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: presetAmounts.map((amount) {
                          final isSelected = amountController.text == amount.toStringAsFixed(1);
                          return GestureDetector(
                            onTap: () => setState(() => amountController.text = amount.toStringAsFixed(1)),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.teal.shade600 : Colors.white,
                                border: Border.all(
                                  color: isSelected ? Colors.teal.shade600 : Colors.grey.shade300,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: Colors.teal.withAlpha(80),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Text(
                                '\$${amount.toStringAsFixed(1)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isSelected ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 28),

                      // Customer Details Section
                      const Text(
                        'Customer Information',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(controller: nameController, label: 'Full Name', icon: Icons.person_outline),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: emailController,
                        label: 'Email Address',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 28),

                      // Payment Info Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.teal.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.teal.shade600, size: 20),
                                const SizedBox(width: 12),
                                const Text(
                                  'Payment Information',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '✓ Sandbox mode enabled\n✓ Secure encrypted transaction\n✓ Currency: ARS (Argentine Peso)\n✓ Test cards available',
                              style: TextStyle(fontSize: 12, color: Colors.teal.shade700, height: 1.6),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Payment Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _createPreference,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal.shade600,
                            disabledBackgroundColor: Colors.grey.shade300,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 4,
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text(
                                  'Proceed to Checkout',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                if (error != null)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      color: Colors.red.shade100,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red.shade600),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  error!,
                                  style: TextStyle(color: Colors.red.shade600, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.teal.shade600),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.teal.shade600, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import 'package:http/http.dart' as http;

// class MercadoPagoPublicDemo extends StatefulWidget {
//   const MercadoPagoPublicDemo({super.key});

//   @override
//   State<MercadoPagoPublicDemo> createState() => _MercadoPagoPublicDemoState();
// }

// class _MercadoPagoPublicDemoState extends State<MercadoPagoPublicDemo> {
//   bool isLoading = false;
//   String? checkoutUrl;
//   String? error;
//   final double amount = 10.0;

//   // ✅ Public Argentina sandbox test access token
//   final String sandboxAccessToken = 'TEST-381938673345433-031910-7e7d1ecf574c39abbe15f6f0bd33a11e-2324373457';

//   late final WebViewController _webViewController;

//   @override
//   void initState() {
//     super.initState();

//     _webViewController = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onNavigationRequest: (req) {
//             final url = req.url;
//             print("url :: $url");
//             if (url.contains('success')) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Payment Success')));
//               return NavigationDecision.prevent;
//             } else if (url.contains('failure')) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Payment Failed')));
//               return NavigationDecision.prevent;
//             } else if (url.contains('pending')) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('⏳ Payment Pending')));
//               return NavigationDecision.prevent;
//             }
//             return NavigationDecision.navigate;
//           },
//         ),
//       );

//     createPreference();
//   }

//   Future<void> createPreference() async {
//     setState(() {
//       isLoading = true;
//       error = null;
//     });

//     try {
//       final response = await http.post(
//         Uri.parse('https://api.mercadopago.com/checkout/preferences'),
//         headers: {
//           'Authorization':
//               'Bearer TEST-381938673345433-031910-7e7d1ecf574c39abbe15f6f0bd33a11e-2324373457', // use fresh test token
//           'Content-Type': 'application/json',
//         },
//         body: jsonEncode({
//           "items": [
//             {"title": "Flutter Public Sandbox Demo", "quantity": 1, "currency_id": "ARS", "unit_price": amount},
//           ],
//           "payer": {"email": "test_user_83022133@testuser.com"},
//           "back_urls": {
//             "success": "https://example.com/success",
//             "failure": "https://example.com/failure",
//             "pending": "https://example.com/pending",
//           },
//           "auto_return": "approved",
//         }),
//       );

//       if (response.statusCode == 201) {
//         final data = jsonDecode(response.body);
//         final sandboxUrl = data['sandbox_init_point']; // ✅ safest redirect URL

//         print("Sandbox URL: $sandboxUrl");
//         setState(() => checkoutUrl = sandboxUrl);
//         _webViewController.loadRequest(Uri.parse(sandboxUrl));
//       } else {
//         setState(() => error = 'Failed: ${response.statusCode}\n${response.body}');
//       }
//     } catch (e) {
//       setState(() => error = 'Error creating preference: $e');
//     }

//     setState(() => isLoading = false);
//   }

//   // Future<void> createPreference() async {
//   //   setState(() {
//   //     isLoading = true;
//   //     error = null;
//   //   });

//   //   try {
//   //     final response = await http.post(
//   //       Uri.parse('https://api.mercadopago.com/checkout/preferences'),
//   //       headers: {'Authorization': 'Bearer $sandboxAccessToken', 'Content-Type': 'application/json'},
//   //       body: jsonEncode({
//   //         "items": [
//   //           {"title": "Flutter Public Sandbox Demo", "quantity": 1, "currency_id": "ARS", "unit_price": amount},
//   //         ],
//   //         "payer": {"email": "test_user_315625434@testuser.com"},
//   //         "back_urls": {
//   //           "success": "https://example.com/success",
//   //           "failure": "https://example.com/failure",
//   //           "pending": "https://example.com/pending",
//   //         },
//   //         "auto_return": "approved",
//   //       }),
//   //     );

//   //     if (response.statusCode == 201) {
//   //       final data = jsonDecode(response.body);
//   //       final preferenceId = data['id'];

//   //       final sandboxUrl = 'https://sandbox.mercadopago.com.ar/checkout/v1/redirect?pref_id=$preferenceId';

//   //       setState(() => checkoutUrl = sandboxUrl);

//   //       _webViewController.loadRequest(Uri.parse(sandboxUrl));
//   //     } else {
//   //       setState(() => error = 'Failed to create preference: ${response.statusCode}\n${response.body}');
//   //     }
//   //   } catch (e) {
//   //     setState(() => error = 'Error creating preference: $e');
//   //   }

//   //   setState(() => isLoading = false);
//   // }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Mercado Pago Argentina Demo'), backgroundColor: Colors.teal),
//       body: Column(
//         children: [
//           if (error != null)
//             Container(
//               color: Colors.red.shade100,
//               margin: const EdgeInsets.all(8),
//               padding: const EdgeInsets.all(8),
//               child: Text(error!, style: const TextStyle(color: Colors.red)),
//             ),
//           Expanded(
//             child: isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : checkoutUrl == null
//                 ? Center(
//                     child: ElevatedButton(onPressed: createPreference, child: const Text('Create Preference')),
//                   )
//                 : WebViewWidget(controller: _webViewController),
//           ),
//         ],
//       ),
//     );
//   }
// }
