import 'dart:convert';
import 'dart:developer';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';
import 'package:http/http.dart' as http;

class PhonepeSdkDemo extends StatefulWidget {
  const PhonepeSdkDemo({super.key});

  @override
  State<PhonepeSdkDemo> createState() => _PhonepeSdkDemoState();
}

class _PhonepeSdkDemoState extends State<PhonepeSdkDemo> {
  // PhonePe Configuration
  final String environment = 'SANDBOX';
  final String appId = '';
  final String merchantId = 'PGTESTPAYUAT86';
  final String saltKey = '96434309-7796-489d-8924-ab56988a6076';
  final String saltIndex = '1';
  final String callbackUrl =
      'https://webhook.site/29d7866e-9727-44f1-9904-d5e19067cdda';
  final String apiEndPoint = '/pg/v1/pay';

  late String merchantTransactionId;
  String checksum = '';
  String body = '';
  bool isLoading = false;
  String paymentStatus = '';
  String paymentMessage = '';

  // Form Controllers
  late TextEditingController amountController;
  late TextEditingController phoneController;
  late TextEditingController userIdController;

  final List<int> presetAmounts = [100, 250, 500, 1000, 2500];

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController(text: '100');
    phoneController = TextEditingController(text: '9999999999');
    userIdController = TextEditingController(text: 'MUID123');

    _initializePhonePe();
    merchantTransactionId = DateTime.now().millisecondsSinceEpoch.toString();
  }

  @override
  void dispose() {
    amountController.dispose();
    phoneController.dispose();
    userIdController.dispose();
    super.dispose();
  }

  void _initializePhonePe() {
    PhonePePaymentSdk.init(environment, appId, merchantId, true)
        .then((val) {
          log('PhonePe SDK Initialized - $val');
          _showSnackbar('PhonePe SDK Initialized', Colors.green);
        })
        .catchError((error) {
          log('PhonePe Init Error: $error');
          _showSnackbar('Initialization Error: $error', Colors.red);
        });
  }

  String _getChecksum() {
    merchantTransactionId = DateTime.now().millisecondsSinceEpoch.toString();

    final requestData = {
      "merchantId": merchantId,
      "merchantTransactionId": merchantTransactionId,
      "merchantUserId": userIdController.text,
      "amount": int.parse(amountController.text) * 100, // Convert to paise
      "callbackUrl": callbackUrl,
      "mobileNumber": phoneController.text,
      "paymentInstrument": {"type": "PAY_PAGE"},
    };

    String base64Body = base64.encode(utf8.encode(json.encode(requestData)));
    checksum =
        '${sha256.convert(utf8.encode(base64Body + apiEndPoint + saltKey)).toString()}###$saltIndex';

    log('Checksum Generated: $checksum');
    return base64Body;
  }

  void _startPayment() {
    if (amountController.text.isEmpty || phoneController.text.isEmpty) {
      _showSnackbar('Please fill all fields', Colors.red);
      return;
    }

    setState(() => isLoading = true);
    body = _getChecksum();

    PhonePePaymentSdk.startTransaction(body, callbackUrl, checksum, '')
        .then((response) {
          log('Payment Response: $response');

          if (response != null) {
            String status = response['status'].toString();

            if (status == 'SUCCESS') {
              log('Payment Initiated Successfully');
              setState(() => paymentStatus = 'Processing');
              _checkPaymentStatus();
            } else {
              setState(() {
                isLoading = false;
                paymentMessage = 'Payment failed: $status';
              });
              _showSnackbar('Payment Failed', Colors.red);
            }
          } else {
            setState(() {
              isLoading = false;
              paymentMessage = 'No response from PhonePe';
            });
            _showSnackbar('No response received', Colors.red);
          }
        })
        .catchError((error) {
          setState(() => isLoading = false);
          log('Payment Error: $error');
          _showSnackbar('Error: $error', Colors.red);
        });
  }

  Future<void> _checkPaymentStatus() async {
    try {
      await Future.delayed(const Duration(seconds: 2));

      String apiUrl =
          'https://api-preprod.phonepe.com/apis/pg-sandbox/pg/v1/status/$merchantId/$merchantTransactionId';

      String concatString =
          '/pg/v1/status/$merchantId/$merchantTransactionId$saltKey';
      var bytes = utf8.encode(concatString);
      var digest = sha256.convert(bytes).toString();
      String xverify = '$digest###$saltIndex';

      Map<String, String> headers = {
        "Content-Type": "application/json",
        "X-VERIFY": xverify,
        "X-MERCHANT-ID": merchantId,
      };

      final response = await http.get(Uri.parse(apiUrl), headers: headers);

      if (response.statusCode == 200) {
        Map<String, dynamic> responseData = jsonDecode(response.body);

        log('Payment Status: $responseData');

        setState(() {
          isLoading = false;
          if (responseData['success'] &&
              responseData['code'] == 'PAYMENT_SUCCESS' &&
              responseData['data']['state'] == 'COMPLETED') {
            paymentStatus = 'COMPLETED';
            paymentMessage = responseData['message'] ?? 'Payment Successful!';
            _showSuccessDialog();
          } else {
            paymentStatus = 'FAILED';
            paymentMessage =
                responseData['message'] ?? 'Payment verification failed';
            _showSnackbar(paymentMessage, Colors.red);
          }
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      log('Status Check Error: $e');
      _showSnackbar('Error checking status: $e', Colors.red);
    }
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
                  _buildDetailRow('Amount', '₹${amountController.text}'),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    'Transaction ID',
                    merchantTransactionId,
                    isCopyable: true,
                  ),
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

  Widget _buildDetailRow(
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
                  onTap: () =>
                      _showSnackbar('Transaction ID copied!', Colors.blue),
                  child: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.copy, size: 16, color: Colors.blue),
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
          'PhonePe Payment',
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
                            '₹',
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
                          '₹$amount',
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
                  'Payment Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: phoneController,
                  label: 'Mobile Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: userIdController,
                  label: 'User ID',
                  icon: Icons.person_outline,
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
                          Icon(
                            Icons.info_outline,
                            color: Colors.teal.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Payment Information',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '✓ Sandbox mode enabled\n✓ Secure and encrypted transaction\n✓ Fast payment processing\n✓ Multiple payment options available',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.teal.shade700,
                          height: 1.6,
                        ),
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
                    onPressed: isLoading ? null : _startPayment,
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
                            'Make Payment',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}

// import 'dart:convert';
// import 'dart:developer';

// import 'package:crypto/crypto.dart';
// import 'package:flutter/material.dart';
// import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';
// import 'package:http/http.dart' as http;

// //***Phonepe with flutter sdk***//
// class PhonepeSdkDemo extends StatefulWidget {
//   const PhonepeSdkDemo({super.key});

//   @override
//   State<PhonepeSdkDemo> createState() => _PhonepeSdkDemoState();
// }

// class _PhonepeSdkDemoState extends State<PhonepeSdkDemo> {
//   String enviornment = 'SANDBOX';
//   String appId = '';
//   String merchantId = 'PGTESTPAYUAT86';
//   String merchantTransactionId = DateTime.now().millisecondsSinceEpoch.toString();
//   bool enableLogging = true;
//   String checksum = '';
//   String saltKey = '96434309-7796-489d-8924-ab56988a6076';
//   String saltIndex = '1';
//   String callbackurl = 'https://webhook.site/29d7866e-9727-44f1-9904-d5e19067cdda';
//   String body = '';
//   Object? result;
//   String apiEndPoint = '/pg/v1/pay';

//   phonepeInit() {
//     PhonePePaymentSdk.init(enviornment, appId, merchantId, enableLogging)
//         .then(
//           (val) => {
//             setState(() {
//               result = 'PhonePe SDK Initialized - $val';
//             }),
//           },
//         )
//         .catchError((error) {
//           handleError(error);
//           return <dynamic>{};
//         });
//   }

//   getChecksum() {
//     final requestData = {
//       "merchantId": merchantId,
//       "merchantTransactionId": merchantTransactionId,
//       "merchantUserId": "MUID123",
//       "amount": 1000,
//       "callbackUrl": callbackurl,
//       "mobileNumber": "9999999999",
//       "paymentInstrument": {"type": "PAY_PAGE"},
//     };

//     String base64Body = base64.encode(utf8.encode(json.encode(requestData)));

//     checksum = '${sha256.convert(utf8.encode(base64Body + apiEndPoint + saltKey)).toString()}###$saltIndex';

//     return base64Body;
//   }

//   startPgTransaction() {
//     PhonePePaymentSdk.startTransaction(body, callbackurl, checksum, '')
//         .then(
//           (response) => {
//             setState(() {
//               if (response != null) {
//                 log('startPgTransaction() response ----------------------> $response');

//                 String status = response['status'].toString();
//                 // String error = response['error'].toString();
//                 if (status == 'SUCCESS') {
//                   log('Success Hogya oye!!! :)');

//                   // "Flow Completed - Status: Success!";

//                   checkStatus();
//                 } else {
//                   log('Error Occured!!!');

//                   // "Flow Completed - Status: $status and Error: $error";
//                 }
//               } else {
//                 log('Response is null!!!');

//                 // "Flow Incomplete";
//               }
//             }),
//           },
//         )
//         .catchError((error) {
//           // handleError(error)
//           return <dynamic>{};
//         });
//   }

//   checkStatus() async {
//     try {
//       String apiUrl = 'https://api-preprod.phonepe.com/apis/pg-sandbox/pg/v1/status/$merchantId/$merchantTransactionId';

//       String concatString = '/pg/v1/status/$merchantId/$merchantTransactionId$saltKey';

//       var bytes = utf8.encode(concatString);

//       var digest = sha256.convert(bytes).toString();

//       String xverify = '$digest###$saltIndex';

//       Map<String, String> headers = {
//         "Content-Type": "application/json",
//         "X-VERIFY": xverify,
//         "X-MERCHANT-ID": merchantId,
//       };

//       await http.get(Uri.parse(apiUrl), headers: headers).then((value) async {
//         Map<String, dynamic> responseData = jsonDecode(value.body);

//         log('checkStatus() responseData -------------------> $responseData');

//         if (responseData['success'] &&
//             responseData['code'] == 'PAYMENT_SUCCESS' &&
//             responseData['data']['state'] == 'COMPLETED') {
//           log('checkStatus() response message ------------------------> ${responseData['message']}');
//           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${responseData['message']}')));
//         } else {
//           log('checkStatus() else statement message -----------------------> ${responseData['message']}');
//         }
//       });
//     } catch (e) {
//       print('checkStatus ERROR: $e');
//     }
//   }

//   handleError(error) {
//     setState(() {
//       result = {'error': error};
//     });
//   }

//   @override
//   void initState() {
//     super.initState();

//     phonepeInit();

//     body = getChecksum().toString();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('PhonePe Payment Gateway')),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             ElevatedButton(
//               onPressed: () {
//                 print('checksum: $checksum');
//                 print('body: $body');

//                 startPgTransaction();
//               },
//               child: const Text('Make Payment!!!'),
//             ),
//             const SizedBox(height: 20),
//             Text('Result: $result'),
//           ],
//         ),
//       ),
//     );
//   }
// }
