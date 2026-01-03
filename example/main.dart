import 'package:flutter/material.dart';
import 'package:lpe/lpe.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'LPE Example',
      home: HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('LPE Example')),
      body: Center(
        child: ElevatedButton(
          child: const Text('Show Pay Sheet'),
          onPressed: () async {
            final sp = await Paysheet.instance.present(
              context,
              method: 'card',
              amount: '10.00',
            );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(sp?.success == true
                      ? 'Payment succeeded!'
                      : 'Payment failed: ${sp?.errorMessage ?? sp?.error ?? 'Unknown error'}'),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
