import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/consultant.dart';
import '../services/advisory_repository.dart';
import '../theme/app_theme.dart';

Future<void> showConsultantContactSheet({
  required BuildContext context,
  required Consultant consultant,
  required AdvisoryRepository repository,
  String? prefilledTopic,
  String? prefilledMessage,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _ContactSheetBody(
      consultant: consultant,
      repository: repository,
      prefilledTopic: prefilledTopic,
      prefilledMessage: prefilledMessage,
    ),
  );
}

class _ContactSheetBody extends StatefulWidget {
  const _ContactSheetBody({
    required this.consultant,
    required this.repository,
    this.prefilledTopic,
    this.prefilledMessage,
  });

  final Consultant consultant;
  final AdvisoryRepository repository;
  final String? prefilledTopic;
  final String? prefilledMessage;

  @override
  State<_ContactSheetBody> createState() => _ContactSheetBodyState();
}

class _ContactSheetBodyState extends State<_ContactSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  late final TextEditingController _topicCtrl;
  late final TextEditingController _msgCtrl;
  bool _submitting = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _topicCtrl = TextEditingController(
      text: widget.prefilledTopic ?? 'Income Tax Return & Advisory',
    );
    _msgCtrl = TextEditingController(text: widget.prefilledMessage ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _topicCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _launchUri(Uri uri, String fallbackLabel) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open $fallbackLabel.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$fallbackLabel: ${uri.toString()}')),
        );
      }
    }
  }

  Future<void> _submitInquiry() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    await widget.repository.submitInquiry(
      customerName: _nameCtrl.text,
      customerPhone: _phoneCtrl.text,
      customerCity: _cityCtrl.text.isEmpty ? widget.consultant.city : _cityCtrl.text,
      targetConsultant: widget.consultant,
      topic: _topicCtrl.text,
      message: _msgCtrl.text,
    );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.consultant;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor:
                      c.isCeo ? AppTheme.goldAccent : AppTheme.navyPrimary,
                  child: Text(
                    c.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              c.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          if (c.isCeo) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.goldAccent.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'CEO',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF8A6315),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${c.role} • ${c.city}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Direct Contact Options',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    final text = Uri.encodeComponent(
                      'Assalam-o-Alaikum ${c.name}, I found you on Accord Advisory Group and need tax consultation.',
                    );
                    _launchUri(
                      Uri.parse('https://wa.me/${c.whatsapp}?text=$text'),
                      'WhatsApp',
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF128C7E),
                  ),
                  icon: const Icon(Icons.chat, size: 18),
                  label: const Text('WhatsApp'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      _launchUri(Uri.parse('tel:${c.phone}'), 'Phone'),
                  icon: const Icon(Icons.call, size: 18),
                  label: Text(c.phone),
                ),
                OutlinedButton.icon(
                  onPressed: () => _launchUri(
                    Uri.parse(
                      'mailto:${c.email}?subject=${Uri.encodeComponent('Tax Advisory Inquiry - Accord Advisory Group')}',
                    ),
                    'Email',
                  ),
                  icon: const Icon(Icons.email_outlined, size: 18),
                  label: const Text('Email'),
                ),
              ],
            ),
            const Divider(height: 28),
            if (_submitted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.emeraldAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.emeraldAccent.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: AppTheme.emeraldAccent),
                        SizedBox(width: 8),
                        Text(
                          'Request Sent Successfully!',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppTheme.emeraldAccent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your consultation request has been logged for ${c.name} (${c.city}). You can also message directly on WhatsApp above for an instant reply.',
                      style: const TextStyle(color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              )
            else
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Send Direct Request to ${c.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Your Name *',
                              hintText: 'e.g. Ali Raza',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Phone / WhatsApp *',
                              hintText: '0300-1234567',
                            ),
                            validator: (v) => (v == null || v.trim().length < 7)
                                ? 'Valid number required'
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _cityCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Your City',
                              hintText: 'e.g. Lahore',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _topicCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Service / Topic *',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _msgCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Message / Tax Query *',
                        hintText:
                            'Share your tax question (NTN, Salaried/Business Return, PSEB, Audit, etc.)',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter a short message'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submitting ? null : _submitInquiry,
                        icon: _submitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                        label: Text(
                          _submitting
                              ? 'Sending...'
                              : 'Send Consultation Request',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
