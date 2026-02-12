import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart' hide Card;
import 'package:payment_integration_demo/homeview.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Stripe.publishableKey =
      'pk_test_51SQkx1Jtewc5tS574w42EvqQLosLxkHIG4W3udkvfjamZLZhU7ONJIGAN1tUlvuiZZlFMqwC6QkRLl4IjkBL3lHE0027jYOiVG';
  // await Stripe.instance.applySettings();
  // await Stripe.instance.applySettings();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<void> _initializeStripe() async {
    await Future.delayed(const Duration(milliseconds: 400)); // give Android native time
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: FutureBuilder(
        future: _initializeStripe(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return const MyHomePage();
        },
      ),
    );
  }
}
