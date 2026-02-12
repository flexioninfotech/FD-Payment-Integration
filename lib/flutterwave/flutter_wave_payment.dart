import 'package:flutter/material.dart';
import 'package:flutterwave_standard/flutterwave.dart';

class FlutterwaveDemo extends StatefulWidget {
  const FlutterwaveDemo({super.key});

  @override
  State<FlutterwaveDemo> createState() => _FlutterwaveDemoState();
}

class _FlutterwaveDemoState extends State<FlutterwaveDemo> {
  bool isLoading = false;
  String selectedAmount = '100';
  late TextEditingController emailController;
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController amountController;

  final List<String> presetAmounts = ['50', '100', '500', '1000', '5000'];

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController(text: 'customer@customer.com');
    nameController = TextEditingController(text: 'Flutterwave Developer');
    phoneController = TextEditingController(text: '1234566677777');
    amountController = TextEditingController(text: '100');
  }

  @override
  void dispose() {
    emailController.dispose();
    nameController.dispose();
    phoneController.dispose();
    amountController.dispose();
    super.dispose();
  }

  void _makePayment() async {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        amountController.text.isEmpty) {
      _showSnackbar('Please fill all fields', Colors.red);
      return;
    }

    setState(() => isLoading = true);

    try {
      final Customer customer = Customer(
        name: nameController.text,
        phoneNumber: phoneController.text,
        email: emailController.text,
      );

      final flutterwave = Flutterwave(
        publicKey: "FLWPUBK_TEST-7a5f1b3421a2c94d3498fe3ff2ad4d3f-X",
        currency: "NGN",
        redirectUrl: "https://google.com",
        txRef: "TX-${DateTime.now().millisecondsSinceEpoch}",
        amount: amountController.text,
        customer: customer,
        paymentOptions: "ussd, card, bank transfer",
        customization: Customization(title: "My Payment"),
        isTestMode: true,
      );

      final response = await flutterwave.charge(context);

      setState(() => isLoading = false);

      debugPrint(
        "Flutterwave response: status=${response.status}, success=${response.success}, txRef=${response.txRef}",
      );

      if (response.success == true ||
          response.status?.toLowerCase() == 'successful') {
        _showSuccessDialog(
          response.transactionId ?? 'N/A',
          amountController.text,
        );
        debugPrint("✅ Payment Successful: ${response.transactionId}");
      } else {
        final String errorMessage =
            response.status?.replaceAll('_', ' ') ?? 'Unknown Error';
        _showSnackbar(
          "❌ Payment Failed or Cancelled: $errorMessage",
          Colors.red,
        );
        debugPrint("❌ Payment Failed or Cancelled: ${response.status}");
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showSnackbar("Error: ${e.toString()}", Colors.red);
      print("Error: $e");
    }
  }

  void _showSnackbar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessDialog(String transactionId, String amount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Amount:',
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        '₦$amount',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Transaction ID:',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      Expanded(
                        child: Text(
                          transactionId,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Done', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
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
          'Flutterwave',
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
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.teal.shade600, Colors.teal.shade400],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment Amount',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '₦',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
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
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: '0',
                                hintStyle: TextStyle(color: Colors.white30),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Amount Selection
                const Text(
                  'Quick Select',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: presetAmounts.map((amount) {
                    final isSelected = amountController.text == amount;
                    return GestureDetector(
                      onTap: () {
                        setState(() => amountController.text = amount);
                      },
                      child: Container(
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
                        ),
                        child: Text(
                          '₦$amount',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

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
                  icon: Icons.person,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: emailController,
                  label: 'Email Address',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 32),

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
                            'Pay with Flutterwave',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                // Info Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.teal.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.teal.shade600, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'This is a test payment. Use test cards for transaction.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.teal.shade700,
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
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutterwave_standard/flutterwave.dart';

// class FlutterwaveDemo extends StatelessWidget {
//   const FlutterwaveDemo({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Flutterwave Demo")),
//       body: Center(
//         child: ElevatedButton(onPressed: () => _makePayment(context), child: const Text("Pay with Flutterwave")),
//       ),
//     );
//   }

//   void _makePayment(BuildContext context) async {
//     final Customer customer = Customer(
//       name: "Flutterwave Developer",
//       phoneNumber: "1234566677777",
//       email: "customer@customer.com",
//     );

//     final flutterwave = Flutterwave(
//       publicKey: "FLWPUBK_TEST-7a5f1b3421a2c94d3498fe3ff2ad4d3f-X",
//       currency: "NGN",
//       redirectUrl: "https://google.com",
//       txRef: "TX-${DateTime.now().millisecondsSinceEpoch}",
//       amount: "100",
//       customer: customer,
//       paymentOptions: "ussd, card, bank transfer",
//       customization: Customization(title: "My Payment"),
//       isTestMode: true,
//     );

//     final response = await flutterwave.charge(context);

//     print("response :: $response");
//     if (response.success == true) {
//       print("✅ Payment Successful: ${response.transactionId}");
//     } else {
//       print("❌ Payment Failed or Cancelled");
//     }
//   }
// }
