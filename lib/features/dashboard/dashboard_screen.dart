import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/app_state.dart';
import '../modules/color_detection_screen.dart';
import '../modules/electronics_screen.dart';
import '../modules/graph_chart_screen.dart';
import '../modules/groceries_screen.dart';
import '../modules/map_helper_screen.dart';
import '../modules/personalized_accessibility_screen.dart';
import '../modules/ui_check_screen.dart';

class _ModuleItem {
  final String number;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final Color bgTint;
  final Widget screen;

  const _ModuleItem({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.bgTint,
    required this.screen,
  });
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const String _fontFamily = 'Times New Roman';
  static const List<String> _fontFallback = ['Times', 'Georgia', 'serif'];

  TextStyle _tnr({
    double? size,
    FontWeight? weight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  Color _severityColor(int pct) {
    if (pct < 20) return const Color(0xFF10B981);
    if (pct < 50) return const Color(0xFFF59E0B);
    if (pct < 75) return const Color(0xFFEA580C);
    return const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.currentUser!;
    final vp = user.visionProfile;
    final severityPct = (vp.severityScore * 100).round();
    final sevColor = _severityColor(severityPct);

    const modules = <_ModuleItem>[
      _ModuleItem(
        number: '01',
        title: 'Color Detection',
        subtitle: 'CIELAB + CIEDE2000 রঙ শনাক্তকরণ',
        icon: Icons.colorize_rounded,
        gradient: [Color(0xFF2563EB), Color(0xFF06B6D4)],
        bgTint: Color(0xFFEFF6FF),
        screen: ColorDetectionScreen(),
      ),
      _ModuleItem(
        number: '02',
        title: 'Personalized Filter',
        subtitle: 'লাইভ 3×3 কারেকশন ও ম্যানুয়াল স্লাইডার',
        icon: Icons.tune_rounded,
        gradient: [Color(0xFF7C3AED), Color(0xFFEC4899)],
        bgTint: Color(0xFFF5F3FF),
        screen: PersonalizedAccessibilityScreen(),
      ),
      _ModuleItem(
        number: '03',
        title: 'Real-Time Groceries',
        subtitle: 'আম, কলা, টমেটোর কাঁচা/পাকা নির্ণয়',
        icon: Icons.shopping_basket_rounded,
        gradient: [Color(0xFF059669), Color(0xFF10B981)],
        bgTint: Color(0xFFECFDF5),
        screen: GroceriesScreen(),
      ),
      _ModuleItem(
        number: '04',
        title: 'Map Helper',
        subtitle: 'ঢাকা মেট্রো রেল অফলাইন রুট ও প্যাটার্ন',
        icon: Icons.map_rounded,
        gradient: [Color(0xFFD97706), Color(0xFFF59E0B)],
        bgTint: Color(0xFFFFFBEB),
        screen: MapHelperScreen(),
      ),
      _ModuleItem(
        number: '05',
        title: 'Electronics',
        subtitle: 'রেজিস্টর ওহম মান ও তারের রঙ',
        icon: Icons.memory_rounded,
        gradient: [Color(0xFFDC2626), Color(0xFFF97316)],
        bgTint: Color(0xFFFEF2F2),
        screen: ElectronicsScreen(),
      ),
      _ModuleItem(
        number: '06',
        title: 'Graph & Charts',
        subtitle: 'হ্যাচ প্যাটার্ন ও টেক্সট লেবেল ওভারলে',
        icon: Icons.bar_chart_rounded,
        gradient: [Color(0xFF0F766E), Color(0xFF14B8A6)],
        bgTint: Color(0xFFF0FDFA),
        screen: GraphChartScreen(),
      ),
      _ModuleItem(
        number: '07',
        title: 'Website & App UI',
        subtitle: 'CVD সিমুলেশন ও অ্যাক্সেসিবিলিটি চেক',
        icon: Icons.web_asset_rounded,
        gradient: [Color(0xFF4F46E5), Color(0xFF3B82F6)],
        bgTint: Color(0xFFEEF2FF),
        screen: UiCheckScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 2,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.remove_red_eye_rounded,
                size: 22,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'RongChokh (রংচোখ)',
              style: _tnr(
                size: 21,
                weight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: ElevatedButton.icon(
              onPressed: () => appState.toggleVoice(!appState.voiceEnabled),
              style: ElevatedButton.styleFrom(
                backgroundColor: appState.voiceEnabled
                    ? const Color(0xFF0F766E)
                    : Colors.white.withValues(alpha: 0.18),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(
                appState.voiceEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                size: 18,
              ),
              label: Text(
                appState.voiceEnabled ? 'Voice ON' : 'Voice OFF',
                style: _tnr(size: 13.5, weight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 14, top: 9, bottom: 9),
            child: ElevatedButton.icon(
              onPressed: () => appState.logout(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                elevation: 2,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(
                'Logout',
                style: _tnr(size: 14, weight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E3A8A),
              Color(0xFF0F766E),
              Color(0xFF4C1D95),
            ],
            stops: [0.0, 0.35, 0.72, 1.0],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Hero User Vision Profile Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 26,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Column(
                        children: [
                          // Signature 6-color spectrum bar
                          Container(
                            height: 6,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFF2563EB),
                                  Color(0xFF06B6D4),
                                  Color(0xFF10B981),
                                  Color(0xFFF59E0B),
                                  Color(0xFFEC4899),
                                  Color(0xFF7C3AED),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFF2563EB),
                                            Color(0xFF7C3AED),
                                            Color(0xFFEC4899),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF4F46E5)
                                                .withValues(alpha: 0.3),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        user.name.isNotEmpty
                                            ? user.name[0].toUpperCase()
                                            : 'U',
                                        style: _tnr(
                                          size: 24,
                                          weight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'স্বাগতম, ${user.name}',
                                            style: _tnr(
                                              size: 22,
                                              weight: FontWeight.bold,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 6,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: sevColor.withValues(
                                                      alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  border: Border.all(
                                                    color: sevColor.withValues(
                                                        alpha: 0.45),
                                                  ),
                                                ),
                                                child: Text(
                                                  '${vp.cvdType.label} • ${vp.severityCategory} ($severityPct%)',
                                                  style: _tnr(
                                                    size: 13.5,
                                                    weight: FontWeight.bold,
                                                    color: sevColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF1D4ED8),
                                            Color(0xFF6D28D9),
                                          ],
                                        ),
                                      ),
                                      child: ElevatedButton.icon(
                                        onPressed: () =>
                                            appState.requestRetakeTest(),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.refresh_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        label: Text(
                                          'Retake Test',
                                          style: _tnr(
                                            size: 14.5,
                                            weight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                const Divider(
                                    height: 1, color: Color(0xFFE2E8F0)),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 8,
                                  children: [
                                    _statChip(
                                      icon: Icons.tune_rounded,
                                      color: const Color(0xFF2563EB),
                                      label:
                                          'Intensity: ${(vp.customPreferences.intensitySlider * 100).round()}%',
                                    ),
                                    _statChip(
                                      icon: Icons.contrast_rounded,
                                      color: const Color(0xFF7C3AED),
                                      label:
                                          'Contrast: ${vp.customPreferences.contrastBoost.toStringAsFixed(2)}x',
                                    ),
                                    _statChip(
                                      icon: Icons.verified_rounded,
                                      color: const Color(0xFF0F766E),
                                      label: 'Offline GLSL Engine Active',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 2. Section Heading
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 24,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF38BDF8), Color(0xFFF472B6)],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'মূল ৭টি ফিচার (Core Accessibility Modules)',
                        style: _tnr(
                          size: 20,
                          weight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 3. Responsive Colorful Module Cards Grid
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 680;
                      if (!isWide) {
                        return Column(
                          children: [
                            for (final m in modules) ...[
                              _buildModuleCard(context, m),
                              const SizedBox(height: 12),
                            ],
                          ],
                        );
                      }

                      return GridView.builder(
                        itemCount: modules.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 108,
                        ),
                        itemBuilder: (context, index) =>
                            _buildModuleCard(context, modules[index]),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statChip({
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: _tnr(
              size: 13.5,
              weight: FontWeight.bold,
              color: const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(BuildContext context, _ModuleItem m) {
    final accent = m.gradient.first;
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(20),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        splashColor: accent.withValues(alpha: 0.16),
        hoverColor: m.bgTint,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => m.screen),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: accent.withValues(alpha: 0.35),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // Gradient Icon Badge
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: m.gradient,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.32),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(m.icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              // Title & Subtitle
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            m.number,
                            style: _tnr(
                              size: 11.5,
                              weight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            m.title,
                            overflow: TextOverflow.ellipsis,
                            style: _tnr(
                              size: 17.5,
                              weight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      m.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _tnr(
                        size: 13.5,
                        color: const Color(0xFF475569),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: m.bgTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}