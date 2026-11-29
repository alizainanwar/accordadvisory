import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/site_controller.dart';
import '../widgets/contact_form.dart';
import '../widgets/reveal.dart';
import '../widgets/service_card.dart';

const _bg = Color(0xFF0B1220);
const _panel = Color(0xFF111C2E);
const _gold = Color(0xFFC9A227);
const _white = Color(0xFFF4F6F8);
const _muted = Color(0xFF94A3B8);

/// The Accord Advisory company site: hero, services, about, process,
/// contact form, footer. One screen, sections reached from the AppBar.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<SiteController>();
    final servicesKey = GlobalKey();
    final aboutKey = GlobalKey();
    final processKey = GlobalKey();
    final contactKey = GlobalKey();

    void scrollTo(GlobalKey key) {
      final ctx = key.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    }

    final width = MediaQuery.of(context).size.width;
    final wide = width >= 900;
    final contentWidth = wide ? 1080.0 : width;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _gold,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'A',
                style: TextStyle(
                  color: _bg,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'ACCORD ADVISORY',
              style: TextStyle(
                color: _white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        actions: [
          if (wide) ...[
            _navLink('Services', () => scrollTo(servicesKey)),
            _navLink('About', () => scrollTo(aboutKey)),
            _navLink('Process', () => scrollTo(processKey)),
            _navLink('Contact', () => scrollTo(contactKey)),
            const SizedBox(width: 16),
          ],
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: SizedBox(
            width: contentWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HERO
                  const SizedBox(height: 56),
                  Reveal(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: _gold.withOpacity(.5)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'BUSINESS • TAX • FINANCE',
                            style: TextStyle(
                              color: _gold,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Clear advice for\ngrowing businesses.',
                          style: TextStyle(
                            color: _white,
                            fontSize: wide ? 48 : 34,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Accord Advisory helps small and growing businesses make confident decisions — with practical guidance, honest numbers and a plan you can actually follow.',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 17,
                            height: 1.7,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            FilledButton(
                              onPressed: () => scrollTo(servicesKey),
                              style: FilledButton.styleFrom(
                                backgroundColor: _gold,
                                foregroundColor: _bg,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 18,
                                ),
                              ),
                              child: const Text(
                                'Our Services',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () => scrollTo(contactKey),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _white,
                                side: const BorderSide(color: Colors.white24),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 18,
                                ),
                              ),
                              child: const Text('Get in Touch'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // SERVICES
                  const SizedBox(height: 96),
                  Reveal(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        KeyedSubtree(
                          key: servicesKey,
                          child: _label('01 / WHAT WE DO'),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Services',
                          style: TextStyle(
                            color: _white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Everything a growing business needs, under one roof.',
                          style: TextStyle(color: _muted, fontSize: 15),
                        ),
                        const SizedBox(height: 32),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final twoCol = constraints.maxWidth >= 700;
                            final cardWidth = twoCol
                                ? (constraints.maxWidth - 24) / 2
                                : constraints.maxWidth;
                            return Wrap(
                              spacing: 24,
                              runSpacing: 24,
                              children: c.services.map((s) {
                                return SizedBox(
                                  width: cardWidth,
                                  child: ServiceCard(
                                    icon: s.$1,
                                    title: s.$2,
                                    description: s.$3,
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // ABOUT / WHY
                  const SizedBox(height: 96),
                  Reveal(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        KeyedSubtree(
                          key: aboutKey,
                          child: _label('02 / WHY ACCORD'),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Advice that works in the real world.',
                          style: TextStyle(
                            color: _white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'We are a small advisory firm, on purpose. You get senior attention, straight answers and work done properly — not passed down a chain.',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 15,
                            height: 1.7,
                          ),
                        ),
                        const SizedBox(height: 32),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final twoCol = constraints.maxWidth >= 700;
                            final cardWidth = twoCol
                                ? (constraints.maxWidth - 24) / 2
                                : constraints.maxWidth;
                            return Wrap(
                              spacing: 24,
                              runSpacing: 24,
                              children: c.why.map((w) {
                                return SizedBox(
                                  width: cardWidth,
                                  child: ServiceCard(
                                    icon: w.$1,
                                    title: w.$2,
                                    description: w.$3,
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // PROCESS
                  const SizedBox(height: 96),
                  Reveal(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        KeyedSubtree(
                          key: processKey,
                          child: _label('03 / HOW WE WORK'),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Three steps. No surprises.',
                          style: TextStyle(
                            color: _white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 32),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final threeCol = constraints.maxWidth >= 800;
                            final cardWidth = threeCol
                                ? (constraints.maxWidth - 48) / 3
                                : constraints.maxWidth;
                            return Wrap(
                              spacing: 24,
                              runSpacing: 24,
                              children: c.steps.map((s) {
                                return SizedBox(
                                  width: cardWidth,
                                  child: Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: _panel,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.white10,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.$1,
                                          style: const TextStyle(
                                            color: _gold,
                                            fontSize: 28,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          s.$2,
                                          style: const TextStyle(
                                            color: _white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          s.$3,
                                          style: const TextStyle(
                                            color: _muted,
                                            fontSize: 14,
                                            height: 1.6,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // CONTACT
                  const SizedBox(height: 96),
                  Reveal(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        KeyedSubtree(
                          key: contactKey,
                          child: _label('04 / CONTACT'),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Tell us about your business.',
                          style: TextStyle(
                            color: _white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Send a message and we will get back to you. Your details stay private.',
                          style: TextStyle(color: _muted, fontSize: 15),
                        ),
                        const SizedBox(height: 32),
                        const ContactForm(),
                      ],
                    ),
                  ),

                  // FOOTER
                  const SizedBox(height: 96),
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 24),
                  const Center(
                    child: Column(
                      children: [
                        Text(
                          'ACCORD ADVISORY',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '© 2026 Accord Advisory — Built with Flutter',
                          style: TextStyle(
                            color: Colors.white30,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: _gold,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
    );
  }

  Widget _navLink(String label, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(color: _white, fontSize: 14),
      ),
    );
  }
}
