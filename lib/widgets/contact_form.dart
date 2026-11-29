import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/site_controller.dart';

const _gold = Color(0xFFC9A227);
const _panel = Color(0xFF111C2E);
const _white = Color(0xFFF4F6F8);
const _muted = Color(0xFF94A3B8);

/// Contact form. Sends the message to the Firestore `contacts` collection.
class ContactForm extends StatelessWidget {
  const ContactForm({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<SiteController>();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Obx(() {
        if (c.sent.value) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle_outline, color: _gold, size: 36),
              SizedBox(height: 12),
              Text(
                'Message sent — thank you.',
                style: TextStyle(
                  color: _white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'We will get back to you within one business day.',
                style: TextStyle(color: _muted, fontSize: 14, height: 1.6),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(c.nameController, 'Your name'),
            const SizedBox(height: 12),
            _field(
              c.emailController,
              'Email address',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            _field(c.messageController, 'How can we help?', maxLines: 4),
            const SizedBox(height: 16),
            if (c.error.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  c.error.value,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            FilledButton(
              onPressed: c.submitting.value ? null : c.submit,
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: const Color(0xFF0B1220),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                c.submitting.value ? 'Sending…' : 'Send Message',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: _white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _muted),
        filled: true,
        fillColor: const Color(0xFF0B1220),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _gold),
        ),
      ),
    );
  }
}
