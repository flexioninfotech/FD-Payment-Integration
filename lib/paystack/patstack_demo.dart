import 'package:flutter/material.dart';
import 'package:pay_with_paystack/pay_with_paystack.dart';

class PaystackDemoScreen extends StatefulWidget {
  const PaystackDemoScreen({super.key});

  @override
  State<PaystackDemoScreen> createState() => _PaystackDemoScreenState();
}

class _PaystackDemoScreenState extends State<PaystackDemoScreen> {
  bool isLoading = false;
  late TextEditingController emailController;
  late TextEditingController amountController;
  late TextEditingController nameController;
  late TextEditingController phoneController;

  final List<int> presetAmounts = [100, 200, 300, 400, 500];
  final String paystackSecretKey =
      'sk_test_f54cf1ab236d061e0f017f4d90d86e035a671e70';

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController(text: 'customer@example.com');
    amountController = TextEditingController(text: '100');
    nameController = TextEditingController(text: 'John Doe');
    phoneController = TextEditingController(text: '+2348012345678');
  }

  @override
  void dispose() {
    emailController.dispose();
    amountController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _makePayment() async {
    if (emailController.text.isEmpty ||
        amountController.text.isEmpty ||
        nameController.text.isEmpty) {
      _showSnackbar('Please fill all required fields', Colors.red);
      return;
    }

    setState(() => isLoading = true);

    try {
      final int amountInKobo = int.parse(amountController.text);
      String? transactionReference;
      bool isTransactionSuccessful = false;

      final result = await PayWithPayStack().now(
        context: context,
        secretKey: paystackSecretKey,
        customerEmail: emailController.text,
        reference: DateTime.now().millisecondsSinceEpoch.toString(),
        currency: 'NGN',
        amount: amountInKobo.toDouble(),
        callbackUrl: 'https://your-server.com/paystack/callback',
        paymentChannel: ["card", "bank", "ussd"],
        metaData: {
          'customer_name': nameController.text,
          'customer_phone': phoneController.text,
          'payment_type': 'mobile_app',
        },
        transactionCompleted: (data) {
          debugPrint("Transaction Completed: $data");
          isTransactionSuccessful = true;
          transactionReference = data.reference;
          return data;
        },
        transactionNotCompleted: (val) {
          debugPrint("Transaction Not Completed: $val");
          isTransactionSuccessful = false;
        },
      );

      setState(() => isLoading = false);

      if (isTransactionSuccessful || result?.status == true) {
        final finalReference =
            transactionReference ?? result?.reference ?? 'N/A';
        _showSuccessDialog(finalReference, amountController.text);
        debugPrint("✅ Payment Successful: $finalReference");
      } else {
        _showSnackbar('❌ Payment Failed or Cancelled', Colors.red);
        debugPrint("❌ Payment Failed or Cancelled");
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showSnackbar('Error: ${e.toString()}', Colors.red);
      debugPrint('Payment Error: $e');
    }
  }

  void _showSnackbar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessDialog(String reference, String amount) {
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
              decoration: BoxDecoration(
                color: Colors.green.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 50,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Payment Successful!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildSuccessRow('Amount', '₦${amount}'),
                  const SizedBox(height: 12),
                  _buildSuccessRow('Reference', reference, isCopyable: true),
                  const SizedBox(height: 12),
                  _buildSuccessRow('Status', 'Completed', isStatus: true),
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessRow(
    String label,
    String value, {
    bool isCopyable = false,
    bool isStatus = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isStatus ? Colors.green : Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isCopyable)
                GestureDetector(
                  onTap: () {
                    // Copy to clipboard functionality
                    _showSnackbar('Reference copied!', Colors.teal);
                  },
                  child: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.copy, size: 16, color: Colors.teal),
                  ),
                ),
            ],
          ),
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
          'Paystack Payment',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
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
                      BoxShadow(
                        color: Colors.teal.withAlpha(80),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment Amount',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '₦',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: amountController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: '0',
                                hintStyle: TextStyle(
                                  color: Colors.white30,
                                  fontSize: 40,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Quick Amount Selection
                const Text(
                  'Quick Select Amount',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: presetAmounts.map((amount) {
                    final isSelected =
                        amountController.text == amount.toString();
                    return GestureDetector(
                      onTap: () => setState(
                        () => amountController.text = amount.toString(),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.teal.shade600
                              : Colors.white,
                          border: Border.all(
                            color: isSelected
                                ? Colors.teal.shade600
                                : Colors.grey.shade300,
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
                          '₦${amount}',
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
                  'Customer Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: nameController,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                  hintText: 'Enter your full name',
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: emailController,
                  label: 'Email Address',
                  icon: Icons.email_outlined,
                  hintText: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone_outlined,
                  hintText: 'Enter your phone number',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 28),

                // Payment Methods Info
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
                          Icon(
                            Icons.payment,
                            color: Colors.teal.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Available Payment Methods',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildPaymentMethod('💳', 'Card'),
                          _buildPaymentMethod('🏦', 'Bank'),
                          _buildPaymentMethod('📱', 'USSD'),
                        ],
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
                    onPressed: isLoading ? null : _makePayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade600,
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            'Complete Payment',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                // Security Notice
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        color: Colors.green.shade600,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your payment is secure and encrypted',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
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
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: Colors.teal.shade600),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.teal.shade600, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildPaymentMethod(String emoji, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:pay_with_paystack/pay_with_paystack.dart';

// class PaystackDemoScreen extends StatefulWidget {
//   const PaystackDemoScreen({super.key});

//   @override
//   State<PaystackDemoScreen> createState() => _PaystackDemoScreenState();
// }

// class _PaystackDemoScreenState extends State<PaystackDemoScreen> {
//   Future<void> _makePayment() async {
//     // Amount is in **kobo** if NGN (i.e., ₦2000 = 2000 * 100)
//     final result = await PayWithPayStack().now(
//       context: context,
//       secretKey: 'sk_test_f54cf1ab236d061e0f017f4d90d86e035a671e70', // Only for testing! Don’t use in production
//       customerEmail: 'customer@example.com',
//       reference: DateTime.now().millisecondsSinceEpoch.toString(),
//       currency: 'NGN',
//       amount: 100,
//       callbackUrl: 'https://your-server.com/paystack/callback',
//       paymentChannel: ["card", "bank", "ussd"], // optional
//       metaData: {"custom_fields": "Demo payment"},
//       transactionCompleted: (data) {
//         debugPrint("data :: $data");
//         return data;
//       },
//       transactionNotCompleted: (val) {
//         debugPrint("val :: $val");
//       },
//     );

//     if (result?.status == true) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Payment Successful! Ref: ${result?.reference}')));
//       debugPrint("Payment Successful: ${result?.reference}");
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment Failed or Cancelled')));
//       debugPrint("Payment Failed or Cancelled");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.teal,
//         leading: IconButton(
//           onPressed: () {
//             Navigator.pop(context);
//           },
//           icon: Icon(Icons.arrow_back, color: Colors.white),
//         ),
//         title: Text("Paystack Payment Demo", style: TextStyle(color: Colors.white)),
//       ),
//       body: Center(
//         child: ElevatedButton(onPressed: _makePayment, child: const Text("Pay with Paystack")),
//       ),
//     );
//   }
// }
