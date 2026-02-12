import 'package:flutter/material.dart';
import 'package:payment_integration_demo/flutterwave/flutter_wave_payment.dart';
import 'package:payment_integration_demo/mercadoPago/mercado_pago_demo.dart';
import 'package:payment_integration_demo/payfast/payfast.dart';
import 'package:payment_integration_demo/paypal/paypal_demo.dart';
import 'package:payment_integration_demo/paystack/patstack_demo.dart';
import 'package:payment_integration_demo/phonepe/phonepe_sdk_demo.dart';
import 'package:payment_integration_demo/stripe/stripe_demo.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          "Payment intergration",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(20.0),
        physics: BouncingScrollPhysics(),
        children: [
          _buildListTile(
            context,
            "Flutter wave",
            "assets/images/flutterwave.png",
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return FlutterwaveDemo();
                  },
                ),
              );
            },
          ),
          // _buildListTile(context, "Stripe", "assets/images/stripe.png", () {
          //   Navigator.push(
          //     context,
          //     MaterialPageRoute(
          //       builder: (context) {
          //         return StripeDualDemo();
          //       },
          //     ),
          //   );
          // }),
          _buildListTile(context, "Paystack", "assets/images/paystack.png", () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return PaystackDemoScreen();
                },
              ),
            );
          }),
          // _buildListTile(context, "Paypal", "assets/images/paypal.png", () {
          //   Navigator.push(
          //     context,
          //     MaterialPageRoute(
          //       builder: (context) {
          //         return PayPalDemo();
          //       },
          //     ),
          //   );
          // }),
          _buildListTile(context, "PayFast", "assets/images/payfast.png", () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return PayFastAPIDemo();
                },
              ),
            );
          }),
          _buildListTile(context, "Phonepe", "assets/images/phonepe.png", () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return PhonepeSdkDemo();
                },
              ),
            );
          }),
          // _buildListTile(
          //   context,
          //   "MercadoPago",
          //   "assets/images/mercadopago.png",
          //   () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (context) {
          //           return MercadoPagoPublicDemo();
          //         },
          //       ),
          //     );
          //   },
          // ),
        ],
      ),
    );
  }

  Card _buildListTile(
    BuildContext context,
    String title,
    String image,
    Function() onTap,
  ) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(title),
        leading: Container(
          clipBehavior: Clip.hardEdge,
          height: 50.0,
          width: 50.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.white,
            // image: DecorationImage(image: AssetImage(image)),
          ),
          child: Image.asset(image, fit: BoxFit.contain),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
        minLeadingWidth: 60.0,
      ),
    );
  }
}
