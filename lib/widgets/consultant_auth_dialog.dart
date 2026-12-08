import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../services/advisory_repository.dart';
import '../theme/app_theme.dart';

Future<void> showConsultantAuthDialog({
  required BuildContext context,
  required AdvisoryRepository repository,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _ConsultantAuthDialog(repository: repository),
  );
}

class _ConsultantAuthDialog extends StatefulWidget {
  const _ConsultantAuthDialog({required this.repository});
  final AdvisoryRepository repository;

  @override
  State<_ConsultantAuthDialog> createState() => _ConsultantAuthDialogState();
}

class _ConsultantAuthDialogState extends State<_ConsultantAuthDialog> {
  int _mode = 0; // 0 = Quick Demo Switch, 1 = Firebase Sign In, 2 = Register
  final _formKey = GlobalKey<FormState>();

  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController(text: 'Tax Consultant');
  final _phoneCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _clientsCtrl = TextEditingController(text: '15');
  String _selectedCity = 'Lahore';

  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    _clientsCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitEmailAuth() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    String? err;
    if (_mode == 1) {
      err = await widget.repository.signInWithEmail(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    } else {
      err = await widget.repository.registerConsultant(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        city: _selectedCity,
        role: _roleCtrl.text,
        phone: _phoneCtrl.text,
        bio: _bioCtrl.text.isEmpty
            ? 'Tax & Corporate Advisor at Accord Advisory Group ($_selectedCity).'
            : _bioCtrl.text,
        specialties: ['Income Tax', 'FBR Compliance', 'Advisory'],
        initialClients: int.tryParse(_clientsCtrl.text.trim()) ?? 0,
      );
    }

    if (!mounted) return;
    if (err != null) {
      setState(() {
        _busy = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cities = SeedData.pakistaniCities
        .where((c) => c != 'All Cities')
        .toList();

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_user, color: AppTheme.navyPrimary),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Consultant Portal Access',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Quick Access')),
                    ButtonSegment(value: 1, label: Text('Sign In')),
                    ButtonSegment(value: 2, label: Text('Join Team')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) {
                    setState(() {
                      _mode = s.first;
                      _error = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      _error!,
                      style: TextStyle(color: Colors.red.shade800, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_mode == 0) ...[
                  const Text(
                    'Select a consultant profile to test posting updates & client counts immediately:',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  ...widget.repository.consultants.map(
                    (c) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: c.isCeo
                              ? AppTheme.goldAccent
                              : AppTheme.navyPrimary,
                          child: Text(
                            c.initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        title: Text(
                          c.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${c.role} • ${c.city}'),
                        trailing: const Icon(Icons.login_rounded),
                        onTap: () {
                          widget.repository.signInAsDemoConsultant(c);
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ),
                ] else
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (_mode == 2) ...[
                          TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Full Name *',
                              hintText: 'e.g. Tariq Mahmood',
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedCity,
                                  decoration: const InputDecoration(
                                    labelText: 'City *',
                                  ),
                                  items: cities
                                      .map(
                                        (city) => DropdownMenuItem(
                                          value: city,
                                          child: Text(city),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _selectedCity = v);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _clientsCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Clients Served',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _roleCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Designation / Role *',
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
                                    hintText: '+923001234567',
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().length < 7)
                                          ? 'Valid phone required'
                                          : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address *',
                            hintText: 'consultant@accordadvisorygroup.com',
                          ),
                          validator: (v) =>
                              (v == null || !v.contains('@')) ? 'Valid email required' : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _passwordCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password *',
                          ),
                          validator: (v) =>
                              (v == null || v.length < 6) ? 'Min 6 characters' : null,
                        ),
                        if (_mode == 2) ...[
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _bioCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Short Bio / Expertise',
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _busy ? null : _submitEmailAuth,
                            child: _busy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _mode == 1
                                        ? 'Sign In with Firebase'
                                        : 'Register as Consultant',
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
