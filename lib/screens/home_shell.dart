import 'package:flutter/material.dart';

import '../services/advisory_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/consultant_auth_dialog.dart';
import 'consultants_hub_screen.dart';
import 'customer_window_screen.dart';
import 'tax_calculator_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.repository,
  });

  final AdvisoryRepository repository;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.repository,
      builder: (context, _) {
        final activeConsultant = widget.repository.activeConsultant;
        final isWide = MediaQuery.of(context).size.width >= 840;

        final screens = [
          CustomerWindowScreen(
            repository: widget.repository,
            onOpenCalculator: () => setState(() => _selectedIndex = 2),
            onOpenHub: () => setState(() => _selectedIndex = 1),
          ),
          ConsultantsHubScreen(repository: widget.repository),
          TaxCalculatorScreen(repository: widget.repository),
        ];

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppTheme.goldAccent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Accord Advisory Group',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        'Multi-City Tax Advisory & FBR Portal',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFFC5D5E8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              if (isWide) ...[
                _TopNavButton(
                  label: 'Customer Window',
                  icon: Icons.storefront_rounded,
                  selected: _selectedIndex == 0,
                  onTap: () => setState(() => _selectedIndex = 0),
                ),
                _TopNavButton(
                  label: 'Consultants Hub',
                  icon: Icons.hub_rounded,
                  selected: _selectedIndex == 1,
                  onTap: () => setState(() => _selectedIndex = 1),
                ),
                _TopNavButton(
                  label: 'Tax Calculator',
                  icon: Icons.calculate_rounded,
                  selected: _selectedIndex == 2,
                  onTap: () => setState(() => _selectedIndex = 2),
                ),
                const SizedBox(width: 8),
              ],
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.icon(
                  onPressed: () => showConsultantAuthDialog(
                    context: context,
                    repository: widget.repository,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: activeConsultant != null
                        ? AppTheme.emeraldAccent
                        : Colors.white.withValues(alpha: 0.16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  icon: Icon(
                    activeConsultant != null
                        ? Icons.verified_user_rounded
                        : Icons.login_rounded,
                    size: 17,
                  ),
                  label: Text(
                    activeConsultant != null
                        ? activeConsultant.name.split(' ').first
                        : 'Consultant Login',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: _selectedIndex,
            children: screens,
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (idx) =>
                      setState(() => _selectedIndex = idx),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.storefront_outlined),
                      selectedIcon: Icon(Icons.storefront_rounded),
                      label: 'Customer',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.hub_outlined),
                      selectedIcon: Icon(Icons.hub_rounded),
                      label: 'Consultants',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.calculate_outlined),
                      selectedIcon: Icon(Icons.calculate_rounded),
                      label: 'Tax Calc',
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _TopNavButton extends StatelessWidget {
  const _TopNavButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: selected ? const Color(0xFF7BE3C4) : Colors.white,
        backgroundColor:
            selected ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
