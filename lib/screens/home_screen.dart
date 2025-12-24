import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';
import '../services/ml_api_service.dart';
import '../services/firestore_service.dart';
import '../widgets/index.dart';
import 'clinical_data_screen.dart';
import 'medical_documents_screen.dart';
import 'medical_history_screen.dart';
import 'medical_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final MLApiService _mlApiService = MLApiService();
  final FirestoreService _firestoreService = FirestoreService();
  int _selectedIndex = 0;
  String? _userEmail;
  bool _backendHealthy = false;

  @override
  void initState() {
    super.initState();
    _checkBackendHealth();
    _loadUserEmail();
  }

  Future<void> _checkBackendHealth() async {
    try {
      final isHealthy = await _mlApiService.checkBackendHealth();
      setState(() => _backendHealthy = isHealthy);
    } catch (e) {
      setState(() => _backendHealthy = false);
    }
  }

  List<Widget> get _pages => [
    _DashboardPage(
      userEmail: _userEmail,
      onNavigate: (index) {
        setState(() => _selectedIndex = index);
      },
    ),
    const ClinicalDataScreen(),
    const MedicalDocumentsScreen(),
    const MedicalHistoryScreen(),
  ];

  Future<void> _loadUserEmail() async {
    final email = await _authService.getCurrentUserEmail();
    setState(() => _userEmail = email);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Hospital'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Check Backend',
            onPressed: _checkBackendHealth,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () async {
              await _authService.signOut();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_backendHealthy)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.orange.shade50,
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.orange.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'ML Backend unavailable',
                      style: TextStyle(
                        color: Colors.orange.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: isMobile
                ? _pages[_selectedIndex]
                : Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (index) {
                          setState(() => _selectedIndex = index);
                        },
                        extended: MediaQuery.of(context).size.width > 1024,
                        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                        useIndicator: true,
                        indicatorColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.1),
                        destinations: [
                          NavigationRailDestination(
                            icon: const Icon(Icons.dashboard_outlined),
                            selectedIcon: const Icon(Icons.dashboard),
                            label: const Text('Dashboard'),
                          ),
                          NavigationRailDestination(
                            icon:
                                const Icon(Icons.medical_information_outlined),
                            selectedIcon:
                                const Icon(Icons.medical_information),
                            label: const Text('Clinical Data'),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.file_present_outlined),
                            selectedIcon: const Icon(Icons.file_present),
                            label: const Text('Documents'),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.history_outlined),
                            selectedIcon: const Icon(Icons.history),
                            label: const Text('History'),
                          ),
                        ],
                      ),
                      Expanded(child: _pages[_selectedIndex]),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard_outlined),
                  activeIcon: Icon(Icons.dashboard),
                  label: 'Dashboard',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.medical_information_outlined),
                  activeIcon: Icon(Icons.medical_information),
                  label: 'Clinical Data',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.file_present_outlined),
                  activeIcon: Icon(Icons.file_present),
                  label: 'Documents',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.history_outlined),
                  activeIcon: Icon(Icons.history),
                  label: 'History',
                ),
              ],
            )
          : null,
    );
  }
}

class _DashboardPage extends StatelessWidget {
  final String? userEmail;
  final Function(int)? onNavigate;
  const _DashboardPage({super.key, this.userEmail, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.person_outline,
                            color: Theme.of(context).colorScheme.primary,
                            size: 28,
                          ),
                        ).animate().scale(delay: 200.ms, duration: 400.ms, curve: Curves.easeOutBack),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome Back',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                              ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.2),
                              const SizedBox(height: 4),
                              Text(
                                userEmail ?? 'User',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.2),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
            const SizedBox(height: 32),
            Text(
              'Quick Access',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.2),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                int columns = isMobile ? 1 : 2;
                if (constraints.maxWidth > 1200) columns = 4;
                else if (constraints.maxWidth > 900) columns = 3;

                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    StatusCard(
                      title: 'Clinical Data',
                      icon: Icons.medical_information_outlined,
                      color: Theme.of(context).colorScheme.primary,
                      onTap: () => onNavigate?.call(1),
                    ).animate().fadeIn(delay: 600.ms).scale(duration: 400.ms),
                    StatusCard(
                      title: 'Medical Documents',
                      icon: Icons.file_present_outlined,
                      color: Theme.of(context).colorScheme.secondary,
                      onTap: () => onNavigate?.call(2),
                    ).animate().fadeIn(delay: 700.ms).scale(duration: 400.ms),
                    StatusCard(
                      title: 'Medical History',
                      icon: Icons.history_outlined,
                      color: Theme.of(context).colorScheme.tertiary,
                      onTap: () => onNavigate?.call(3),
                    ).animate().fadeIn(delay: 800.ms).scale(duration: 400.ms),
                    StatusCard(
                      title: 'Profile',
                      icon: Icons.settings_outlined,
                      color: Colors.orange,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => MedicalProfileScreen(
                              userId: userEmail ?? '',
                            ),
                          ),
                        );
                      },
                    ).animate().fadeIn(delay: 900.ms).scale(duration: 400.ms),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'About This System',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'This intelligent hospital system uses Machine Learning (KNN algorithm) to provide preliminary medical diagnosis based on clinical and laboratory data.',
                      style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                                height: 1.6,
                              ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.red.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'This system provides PRELIMINARY DIAGNOSIS ONLY. Always consult with a qualified medical professional.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.red.shade700,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.2),
          ],
        ),
      ),
    );
  }
}
