import 'package:flutter/material.dart';
import 'fraud_sdk.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, 
      home: FraudDetectionEngineScreen(),
    );
  }
}

class FraudDetectionEngineScreen extends StatefulWidget {
  const FraudDetectionEngineScreen({super.key});

  @override
  State<FraudDetectionEngineScreen> createState() => _FraudDetectionEngineScreenState();
}

class _FraudDetectionEngineScreenState extends State<FraudDetectionEngineScreen> {
  final fraudDetectionEngine = FraudDetectionEngineSDK(
    apiUrl: 'http://127.0.0.1:8000', 
    clientApiKey: 'test_fintech_key_123',
  );

  final TextEditingController _usernameController = TextEditingController();
  bool _wasPasted = false;
  String _debugResults = "Type in the box below to test the SDK...";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fraud Detection Engine SDK Test Card')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              color: Colors.grey[200],
              width: double.infinity,
              child: Text(_debugResults, style: const TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 30),
            
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Type or Paste Username / Card Number',
              ),
              onChanged: (text) {
                fraudDetectionEngine.recordKeystroke(text);
              },
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                double speed = fraudDetectionEngine.calculateTypingSpeed();
                
                setState(() {
                  _debugResults = "Results collected by SDK:\n\n"
                      "• Typing Speed: ${speed.toStringAsFixed(2)} characters/sec\n"
                      "• Paste Detected: $_wasPasted\n\n"
                      "Sending data package to Django backend...";
                });

                fraudDetectionEngine.logEvent(
                  accountId: "test_user_account_777",
                  eventType: "SESSION_START",
                  description: "User submitted the login input field",
                  pasteDetected: _wasPasted,
                  typingSpeed: speed,
                );
                _wasPasted = false;
              },
              child: const Text('Simulate Form Submit'),
            ),

            const SizedBox(height: 12), // Add a little space below the first button

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, // Makes it bright red so you know it's a test trigger
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _debugResults = "🚨 SIMULATING BOT ATTACK:\n\n"
                    "• Force Typing Speed: 95.00 chars/sec\n"
                    "• Force Paste Detected: true\n\n"
                    "Firing malicious payload to Django backend...";
              });

              fraudDetectionEngine.logEvent(
                accountId: "hacker_account_999",
                eventType: "TRANSACTION_VERIFICATION",
                description: "Automated brute-force card injection test",
                pasteDetected: true, 
                typingSpeed: 95.1,
              );
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('🚨 Force Simulate Bot Attack (Test Alerts)'),
            ),
          ),
          ],
        ),
      ),
    );
  }
}
