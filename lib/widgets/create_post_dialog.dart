import 'package:flutter/material.dart';

import '../models/consultant_post.dart';
import '../services/advisory_repository.dart';
import '../theme/app_theme.dart';

Future<void> showCreatePostDialog({
  required BuildContext context,
  required AdvisoryRepository repository,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _CreatePostDialog(repository: repository),
  );
}

class _CreatePostDialog extends StatefulWidget {
  const _CreatePostDialog({required this.repository});
  final AdvisoryRepository repository;

  @override
  State<_CreatePostDialog> createState() => _CreatePostDialogState();
}

class _CreatePostDialogState extends State<_CreatePostDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _clientsCtrl = TextEditingController(text: '1');
  PostCategory _category = PostCategory.clientMilestone;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _clientsCtrl.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final clientsCount = int.tryParse(_clientsCtrl.text.trim()) ?? 0;
    await widget.repository.createPost(
      category: _category,
      title: _titleCtrl.text,
      content: _contentCtrl.text,
      newClientsCount: clientsCount < 0 ? 0 : clientsCount,
    );

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post published to Accord Consultants Hub!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final author = widget.repository.activeConsultant;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.campaign_rounded,
                          color: AppTheme.emeraldAccent),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Share Consultant Update',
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
                  if (author != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Posting as ${author.name} (${author.city})',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  DropdownButtonFormField<PostCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Update Category',
                    ),
                    items: PostCategory.values
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Headline / What New Did You Achieve? *',
                      hintText:
                          'e.g. Filed 15 Income Tax Returns for IT Professionals',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _clientsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'New Clients Served (adds to your total)',
                      hintText: 'e.g. 10',
                      prefixIcon: Icon(Icons.people_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contentCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Details / Summary *',
                      hintText:
                          'Share key details, FBR compliance notes, or milestone summary...',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _publish,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.publish_rounded),
                      label: Text(_saving ? 'Publishing...' : 'Publish Post'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
