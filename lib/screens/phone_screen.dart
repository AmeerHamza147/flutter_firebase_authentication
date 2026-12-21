import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});
  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final form = GlobalKey<FormState>();
  final phone = TextEditingController(), code = TextEditingController();
  final auth = AuthService();
  String? verificationId;
  bool busy = false;
  @override
  void dispose() {
    phone.dispose();
    code.dispose();
    super.dispose();
  }

  void fail(Object e) {
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(auth.error(e))));
  }

  Future<void> send() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      await auth.sendOtp(
        phone.text,
        completed: (credential) async {
          try {
            await auth.auth.signInWithCredential(credential);
            if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
          } catch (e) {
            fail(e);
          }
        },
        failed: fail,
        sent: (id, token) {
          if (mounted)
            setState(() {
              verificationId = id;
              busy = false;
            });
        },
      );
    } catch (e) {
      fail(e);
    }
  }

  Future<void> verify() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      await auth.verify(verificationId!, code.text);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      fail(e);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(verificationId == null ? 'Phone Sign In' : 'Verify OTP'),
    ),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (verificationId == null) ...[
                    TextFormField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Phone (03XXXXXXXXX)',
                        prefixIcon: Icon(Icons.phone),
                      ),
                      validator: Validators.phone,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: busy ? null : send,
                      child: const Text('Send OTP'),
                    ),
                  ] else ...[
                    Text('Enter the code sent to ${phone.text}'),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: code,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      decoration: const InputDecoration(
                        labelText: '6-digit OTP',
                      ),
                      validator: Validators.otp,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: busy ? null : verify,
                      child: const Text('Verify OTP'),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              verificationId = null;
                              code.clear();
                            }),
                      child: const Text('Change number / request new code'),
                    ),
                  ],
                  if (busy) const Center(child: CircularProgressIndicator()),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
