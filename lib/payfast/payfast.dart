import 'package:flutter/material.dart';
import 'package:payfast/payfast.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

class PayFastAPIDemo extends StatefulWidget {
  const PayFastAPIDemo({super.key});

  @override
  State<PayFastAPIDemo> createState() => _PayFastAPIDemoState();
}

class _PayFastAPIDemoState extends State<PayFastAPIDemo> {
  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController emailController;
  late TextEditingController amountController;
  late TextEditingController itemNameController;

  final List<double> presetAmounts = [10.00, 25.00, 50.00, 100.00, 250.00];
  bool isLoading = false;

  final String merchantId = '10043534';
  final String merchantKey = 'sxxjslho3el0y';
  final String passPhrase = 'asdfghjklasdfg';

  @override
  void initState() {
    super.initState();
    firstNameController = TextEditingController(text: 'Yung');
    lastNameController = TextEditingController(text: 'Cet');
    emailController = TextEditingController(text: 'yungcet@permanentlink.co.za');
    amountController = TextEditingController(text: '10.00');
    itemNameController = TextEditingController(text: 'Subscription');
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    amountController.dispose();
    itemNameController.dispose();
    super.dispose();
  }

  void _initiatePayment() {
    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        emailController.text.isEmpty ||
        amountController.text.isEmpty) {
      _showSnackbar('Please fill all required fields', Colors.red);
      return;
    }

    setState(() => isLoading = true);

    showCupertinoModalBottomSheet(
      expand: true,
      bounce: true,
      enableDrag: true,
      context: context,
      backgroundColor: Colors.white,
      builder: (context) => PayFast(
        data: {
          'merchant_id': merchantId,
          'merchant_key': merchantKey,
          'name_first': firstNameController.text,
          'name_last': lastNameController.text,
          'email_address': emailController.text,
          'm_payment_id': DateTime.now().millisecondsSinceEpoch.toString(),
          'amount': amountController.text,
          'item_name': itemNameController.text,
        },
        passPhrase: passPhrase,
        useSandBox: true,
        onsiteActivationScriptUrl: 'https://youngcet.github.io/sandbox_payfast_onsite_payments/',
        onPaymentCancelled: _paymentCancelled,
        onPaymentCompleted: _paymentCompleted,
      ),
    ).then((_) {
      setState(() => isLoading = false);
    });
  }

  void _paymentCompleted(Map<String, dynamic> data) {
    debugPrint('Payment Data: $data');
    setState(() => isLoading = false);
    _showSuccessDialog(data);
  }

  void _paymentCancelled() {
    debugPrint('Payment Cancelled');
    setState(() => isLoading = false);
    _showSnackbar('Payment Cancelled', Colors.orange);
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

  void _showSuccessDialog(Map<String, dynamic> data) {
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
                  _buildDetailRow('Amount', 'R${amountController.text}'),
                  const SizedBox(height: 12),
                  _buildDetailRow('Item', itemNameController.text),
                  const SizedBox(height: 12),
                  _buildDetailRow('Customer', '${firstNameController.text} ${lastNameController.text}'),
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

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          backgroundColor: Colors.teal,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          title: const Text(
            'PayFast Payment',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
          ),
          centerTitle: true,
        ),
        body: SizedBox.expand(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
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
                              'R',
                              style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: amountController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  hintText: '0.00',
                                  hintStyle: TextStyle(color: Colors.white30, fontSize: 40),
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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: presetAmounts.map((amount) {
                      final isSelected = amountController.text == amount.toStringAsFixed(2);
                      return GestureDetector(
                        onTap: () => setState(() => amountController.text = amount.toStringAsFixed(2)),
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
                            'R${amount.toStringAsFixed(2)}',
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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: firstNameController,
                          label: 'First Name',
                          icon: Icons.person_outline,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: lastNameController,
                          label: 'Last Name',
                          icon: Icons.person_outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: emailController,
                    label: 'Email Address',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 28),

                  // Item Details Section
                  const Text(
                    'Item Details',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: itemNameController,
                    label: 'Item Name',
                    icon: Icons.shopping_bag_outlined,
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
                          '✓ Sandbox mode enabled for testing\n✓ Your payment is secure and encrypted\n✓ No actual charges will be made',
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
                      onPressed: isLoading ? null : _initiatePayment,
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
                              'Complete Payment',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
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

// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:payfast/payfast.dart';
// import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

// class PayFastAPIDemo extends StatefulWidget {
//   const PayFastAPIDemo({super.key});

//   @override
//   State<PayFastAPIDemo> createState() => _PayFastAPIDemoState();
// }

// class _PayFastAPIDemoState extends State<PayFastAPIDemo> {
//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: Colors.blue,
//           leading: IconButton(
//             onPressed: () {
//               Navigator.pop(context);
//             },
//             icon: Icon(Icons.arrow_back, color: Colors.white),
//           ),
//           title: Text("PayFast", style: TextStyle(color: Colors.white)),
//         ),
//         body: SizedBox.expand(
//           child: Center(
//             child: SingleChildScrollView(
//               primary: true,
//               child: SafeArea(
//                 bottom: false,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   mainAxisSize: MainAxisSize.min,
//                   children: <Widget>[
//                     Center(
//                       child: ElevatedButton(
//                         onPressed: () => showCupertinoModalBottomSheet(
//                           expand: true,
//                           bounce: true,
//                           enableDrag: true,
//                           context: context,
//                           backgroundColor: Colors.white,
//                           builder: (context) => PayFast(
//                             data: {
//                               'merchant_id': '10043534',
//                               'merchant_key': 'sxxjslho3el0y',
//                               'name_first': 'Yung',
//                               'name_last': 'Cet',
//                               'email_address': 'yungcet@permanentlink.co.za',
//                               'm_payment_id': DateTime.now().millisecondsSinceEpoch.toString(),
//                               'amount': '10.00',
//                               'item_name': 'Subscription',
//                             },
//                             passPhrase: 'asdfghjklasdfg',
//                             useSandBox: true,
//                             onsiteActivationScriptUrl: 'https://youngcet.github.io/sandbox_payfast_onsite_payments/',
//                             onPaymentCancelled: paymentCancelled,
//                             onPaymentCompleted: paymentCompleted,
//                           ),
//                         ),
//                         child: Text("Pay with patFast"),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void paymentCompleted(Map<String, dynamic> data) {
//     print(data);
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text('Payment Successful!'), behavior: SnackBarBehavior.floating));
//   }

//   void paymentCancelled() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Payment Cancelled!'),
//         behavior: SnackBarBehavior.floating,
//         backgroundColor: Colors.red,
//       ),
//     );
//   }
// }
