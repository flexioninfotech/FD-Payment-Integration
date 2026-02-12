import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class StripeDualDemo extends StatefulWidget {
  const StripeDualDemo({super.key});

  @override
  State<StripeDualDemo> createState() => _StripeDualDemoState();
}

class _StripeDualDemoState extends State<StripeDualDemo> {
  Map<String, dynamic>? paymentIntentData;
  CardFieldInputDetails? _card;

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
          "Stripe Payment",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 💰 AMOUNT CARD
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal.shade700, Colors.teal.shade500],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.teal.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8)),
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
                        child: Text(
                          "10.00",
                          style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 🎴 CARD INPUT FIELD
            const Text(
              "Enter Card Details",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: CardField(
                onCardChanged: (card) => setState(() => _card = card),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Card Number • MM/YY • CVC",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // 🟦 PAYMENT SHEET BUTTON
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: payWithSDK,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade600,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                icon: const Icon(Icons.payment, color: Colors.white),
                label: const Text(
                  "Pay with Stripe SDK (PaymentSheet)",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ⚙️ MANUAL API PAYMENT BUTTON
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: payWithAPI,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade700,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                icon: const Icon(Icons.settings, color: Colors.white),
                label: const Text(
                  "Pay with API (Manual Card Flow)",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // 🔐 SECURITY NOTICE
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_outline, color: Colors.green.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your card details are encrypted and processed securely via Stripe.',
                      style: TextStyle(fontSize: 12, color: Colors.green.shade800),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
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
  //       title: Text("Stripe Integration", style: TextStyle(color: Colors.white)),
  //     ),
  //     body: Padding(
  //       padding: const EdgeInsets.all(20.0),
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           ElevatedButton(onPressed: payWithSDK, child: const Text("💳 Pay with Stripe SDK (PaymentSheet)")),
  //           const SizedBox(height: 40),
  //           CardField(onCardChanged: (card) => setState(() => _card = card)),
  //           const SizedBox(height: 20),
  //           ElevatedButton(onPressed: payWithAPI, child: const Text("⚙️ Pay with API (Manual Card Flow)")),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Future<void> payWithSDK() async {
    try {
      paymentIntentData = await _createPaymentIntent('1000', 'usd');

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntentData!['client_secret'],
          merchantDisplayName: 'Stripe Demo Store',
          style: ThemeMode.light,
        ),
      );

      await Stripe.instance.presentPaymentSheet();

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment Successful (SDK)")));
      paymentIntentData = null;
    } catch (e) {
      print("Payment Failed: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Payment Failed: $e")));
    }
  }

  // Direct API + CardField integration
  Future<void> payWithAPI() async {
    try {
      if (_card == null || !_card!.complete) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter valid card details")));
        return;
      }

      // 1️⃣ Create PaymentIntent
      final intent = await _createPaymentIntent('1000', 'usd');
      final clientSecret = intent['client_secret'];

      // 2️⃣ Confirm payment using card details from CardField
      final paymentResult = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: PaymentMethodParams.card(paymentMethodData: const PaymentMethodData()),
      );

      if (paymentResult.status == PaymentIntentsStatus.Succeeded) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment Successful (API)")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment Failed")));
        print("Payment Failed");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      print("Error : $e");
    }
  }

  // 🔧 Helper: Create PaymentIntent using Stripe API
  Future<Map<String, dynamic>> _createPaymentIntent(String amount, String currency) async {
    try {
      final body = {'amount': (int.parse(amount)).toString(), 'currency': currency, 'payment_method_types[]': 'card'};

      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        body: body,
        headers: {
          'Authorization':
              'Bearer sk_test_51SQkx1Jtewc5tS57BFYEztRD2l1NJwlYfd5tXXhETYRodKF2yiWqqdYvVnFFhKpbHUuJIv5gdFf01RL842EUrTZ800hA6x0ugF',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      return jsonDecode(response.body);
    } catch (err) {
      throw Exception(err.toString());
    }
  }
}
