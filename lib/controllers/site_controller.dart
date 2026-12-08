import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// All content and the contact form for the Accord Advisory site.
class SiteController extends GetxController {
  // Services offered.
  final List<(IconData, String, String)> services = [
    (
      Icons.business_center_outlined,
      'Business Advisory',
      'Practical guidance on growth, structure and the decisions that shape your business.'
    ),
    (
      Icons.receipt_long_outlined,
      'Tax Planning',
      'Plan ahead, not at year end — lawful, clear tax planning that keeps more in the business.'
    ),
    (
      Icons.trending_up_outlined,
      'Financial Consulting',
      'Budgets, forecasts and cash-flow clarity so you always know where the business stands.'
    ),
    (
      Icons.domain_outlined,
      'Company Formation',
      'Company setup, registrations and compliance handled end to end, without the paperwork maze.'
    ),
    (
      Icons.book_outlined,
      'Bookkeeping & Accounts',
      'Clean, up-to-date books and year-end accounts you can rely on.'
    ),
    (
      Icons.rocket_launch_outlined,
      'Startup Support',
      'From first idea to first invoice — structure, registrations and a plan that fits.'
    ),
  ];

  // Why choose Accord.
  final List<(IconData, String, String)> why = [
    (
      Icons.handshake_outlined,
      'Practical, not theoretical',
      'Advice you can act on the same day — no hundred-page reports that gather dust.'
    ),
    (
      Icons.price_check_outlined,
      'Fixed, transparent fees',
      'Scope and fee agreed in writing before work starts. No surprise bills.'
    ),
    (
      Icons.person_outline,
      'One point of contact',
      'You talk to the person doing the work, not a call centre queue.'
    ),
    (
      Icons.store_outlined,
      'Built for small business',
      'We work with owners and founders, not boardrooms — and we speak plain language.'
    ),
  ];

  // How we work.
  final List<(String, String, String)> steps = [
    (
      '01',
      'Free consultation',
      'Tell us where you are and where you want to be — no jargon, no obligation.'
    ),
    (
      '02',
      'A clear plan',
      'Scope, timeline and a fixed fee in writing before any work starts.'
    ),
    (
      '03',
      'Done with you',
      'We handle the work and keep you in control at every step.'
    ),
  ];

  // Contact form.
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final messageController = TextEditingController();
  final submitting = false.obs;
  final sent = false.obs;
  final error = ''.obs;

  Future<void> submit() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final message = messageController.text.trim();
    if (name.isEmpty || email.isEmpty || message.isEmpty) {
      error.value = 'Please fill in your name, email and message.';
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      error.value = 'Please enter a valid email address.';
      return;
    }
    error.value = '';
    submitting.value = true;
    try {
      await FirebaseFirestore.instance.collection('contacts').add({
        'name': name,
        'email': email,
        'message': message,
        'createdAt': FieldValue.serverTimestamp(),
      });
      sent.value = true;
      nameController.clear();
      emailController.clear();
      messageController.clear();
    } catch (_) {
      error.value =
          'Sorry — the message could not be sent. Please try again.';
    } finally {
      submitting.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
