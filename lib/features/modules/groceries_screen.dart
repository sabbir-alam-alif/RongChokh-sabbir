import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/color_engine/color_math.dart';
import '../../core/services/app_state.dart';

enum _ProduceProfile { autoAny, yellowRedRipe, redRipe, orangeRipe, greenFresh, purpleDark }

class _ProduceItem {
  final String name;
  final _ProduceProfile profile;
  const _ProduceItem(this.name, this.profile);
}

class RipenessReport {
  final String produceName, stageEn, stageBn, adviceBn;
  final double confidence, greenRatio, ripeRatio, darkSpoilRatio;
  final Color dominantColor, statusColor;
  final ColorMatchResult colorMatch;
  final IconData badgeIcon;

  const RipenessReport({
    required this.produceName,
    required this.stageEn,
    required this.stageBn,
    required this.adviceBn,
    required this.confidence,
    required this.greenRatio,
    required this.ripeRatio,
    required this.darkSpoilRatio,
    required this.dominantColor,
    required this.colorMatch,
    required this.badgeIcon,
    required this.statusColor,
  });
}

class GroceriesScreen extends StatefulWidget {
  const GroceriesScreen({super.key});

  @override
  State<GroceriesScreen> createState() => _GroceriesScreenState();
}

class _GroceriesScreenState extends State<GroceriesScreen> {
  static const _fontFamily = 'Times New Roman';
  static const _fontFallback = ['Times', 'Georgia', 'serif'];

  static const List<_ProduceItem> _produceCatalog = [
    _ProduceItem('Auto-Detect (যেকোনো ফল / সবজি)', _ProduceProfile.autoAny),
    _ProduceItem('Mango (আম)', _ProduceProfile.yellowRedRipe),
    _ProduceItem('Banana (কলা)', _ProduceProfile.yellowRedRipe),
    _ProduceItem('Apple (আপেল)', _ProduceProfile.redRipe),
    _ProduceItem('Orange / Malta (কমলা / মাল্টা)', _ProduceProfile.orangeRipe),
    _ProduceItem('Papaya (পেঁপে)', _ProduceProfile.yellowRedRipe),
    _ProduceItem('Guava (পেয়ারা)', _ProduceProfile.greenFresh),
    _ProduceItem('Watermelon (তরমুজ)', _ProduceProfile.redRipe),
    _ProduceItem('Pineapple (আনারস)', _ProduceProfile.yellowRedRipe),
    _ProduceItem('Strawberry (স্ট্রবেরি)', _ProduceProfile.redRipe),
    _ProduceItem('Grapes (আঙুর)', _ProduceProfile.purpleDark),
    _ProduceItem('Pomegranate (ডালিম)', _ProduceProfile.redRipe),
    _ProduceItem('Dragon Fruit (ড্রাগন ফল)', _ProduceProfile.purpleDark),
    _ProduceItem('Lychee (লিচু)', _ProduceProfile.redRipe),
    _ProduceItem('Jackfruit (কাঁঠাল)', _ProduceProfile.yellowRedRipe),
    _ProduceItem('Lemon / Lime (লেবু)', _ProduceProfile.greenFresh),
    _ProduceItem('Avocado (অ্যাভোকাডো)', _ProduceProfile.greenFresh),
    _ProduceItem('Kiwi (কিউই)', _ProduceProfile.greenFresh),
    _ProduceItem('Blueberry / Jamun (জাম / ব্লুবেরি)', _ProduceProfile.purpleDark),
    _ProduceItem('Peach / Plum (পিচ / আলুবোখারা)', _ProduceProfile.redRipe),
    _ProduceItem('Pear (নাশপাতি)', _ProduceProfile.greenFresh),
    _ProduceItem('Cherry (চেরি)', _ProduceProfile.redRipe),
    _ProduceItem('Tomato (টমেটো)', _ProduceProfile.redRipe),
    _ProduceItem('Carrot (গাজর)', _ProduceProfile.orangeRipe),
    _ProduceItem('Cucumber (শসা)', _ProduceProfile.greenFresh),
    _ProduceItem('Eggplant / Brinjal (বেগুন)', _ProduceProfile.purpleDark),
    _ProduceItem('Green Chili (কাঁচামরিচ)', _ProduceProfile.greenFresh),
    _ProduceItem('Red Chili (লাল মরিচ)', _ProduceProfile.redRipe),
    _ProduceItem('Capsicum / Bell Pepper (ক্যাপসিকাম)', _ProduceProfile.autoAny),
    _ProduceItem('Spinach / Leafy Greens (শাক)', _ProduceProfile.greenFresh),
    _ProduceItem('Broccoli (ব্রকলি)', _ProduceProfile.greenFresh),
    _ProduceItem('Cabbage (বাঁধাকপি)', _ProduceProfile.greenFresh),
    _ProduceItem('Okra / Lady Finger (ঢেঁড়স)', _ProduceProfile.greenFresh),
    _ProduceItem('Bitter Gourd (করলা)', _ProduceProfile.greenFresh),
    _ProduceItem('Bottle Gourd (লাউ)', _ProduceProfile.greenFresh),
    _ProduceItem('Pumpkin (মিষ্টি কুমড়া)', _ProduceProfile.orangeRipe),
    _ProduceItem('Beetroot (বিটরুট)', _ProduceProfile.purpleDark),
    _ProduceItem('Potato (আলু)', _ProduceProfile.autoAny),
    _ProduceItem('Onion (পেঁয়াজ)', _ProduceProfile.purpleDark),
    _ProduceItem('Corn (ভুট্টা)', _ProduceProfile.yellowRedRipe),
    _ProduceItem('Green Beans / Peas (শিম / মটরশুঁটি)', _ProduceProfile.greenFresh),
  ];

  _ProduceItem _selectedItem = _produceCatalog.first;
  Uint8List? _imageBytes;
  img.Image? _decoded;
  Offset? _tapNormalized;
  RipenessReport? _report;

  TextStyle _tnr({double? size, FontWeight? weight, Color? color, double? height}) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  Future<void> _capture(ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source, maxWidth: 800);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return;

    setState(() {
      _imageBytes = bytes;
      _decoded = decoded;
      _tapNormalized = const Offset(0.5, 0.5);
    });
    _analyzeAt(0.5, 0.5, speak: true);
  }

  void _analyzeAt(double nx, double ny, {required bool speak}) {
    final decoded = _decoded;
    if (decoded == null) return;
    final rep = _classifyProduce(decoded, _selectedItem, nx, ny);
    setState(() => _report = rep);
    if (speak && mounted) {
      context.read<AppState>().speak('${rep.stageBn}, রঙ ${rep.colorMatch.match.nameBn}');
    }
  }

  RipenessReport _classifyProduce(img.Image image, _ProduceItem item, double nx, double ny) {
    final cx = (nx * (image.width - 1)).round();
    final cy = (ny * (image.height - 1)).round();
    final halfW = (image.width * 0.16).round().clamp(12, 140);
    final halfH = (image.height * 0.16).round().clamp(12, 140);

    final x0 = (cx - halfW).clamp(0, image.width - 1);
    final x1 = (cx + halfW).clamp(0, image.width - 1);
    final y0 = (cy - halfH).clamp(0, image.height - 1);
    final y1 = (cy + halfH).clamp(0, image.height - 1);

    int totalValid = 0, greenBins = 0, yellowOrangeBins = 0, redBins = 0, purpleBins = 0, darkSpoilBins = 0;
    int sumR = 0, sumG = 0, sumB = 0, allCount = 0;

    for (int y = y0; y <= y1; y += 2) {
      for (int x = x0; x <= x1; x += 2) {
        final px = image.getPixel(x, y);
        final r = px.r.toInt(), g = px.g.toInt(), b = px.b.toInt();
        sumR += r;
        sumG += g;
        sumB += b;
        allCount++;

        final hsv = HSVColor.fromColor(Color.fromARGB(255, r, g, b));
        if (hsv.saturation < 0.12 && hsv.value > 0.85) continue;

        totalValid++;
        final h = hsv.hue;
        if (hsv.value < 0.25 || (h >= 12 && h <= 42 && hsv.value < 0.42 && hsv.saturation > 0.25)) {
          darkSpoilBins++;
        } else if (h >= 65 && h <= 165) {
          greenBins++;
        } else if (h >= 22 && h < 65) {
          yellowOrangeBins++;
        } else if (h < 22 || h >= 330) {
          redBins++;
        } else if (h >= 250 && h < 330) {
          purpleBins++;
        }
      }
    }

    if (allCount == 0) allCount = 1;
    if (totalValid == 0) totalValid = 1;

    final dominantColor = Color.fromARGB(
      255,
      (sumR / allCount).round().clamp(0, 255),
      (sumG / allCount).round().clamp(0, 255),
      (sumB / allCount).round().clamp(0, 255),
    );
    final colorMatch = ColorMath.identifyColor(dominantColor);

    final greenRatio = greenBins / totalValid;
    final yellowOrangeRatio = yellowOrangeBins / totalValid;
    final redRatio = redBins / totalValid;
    final purpleRatio = purpleBins / totalValid;
    final darkSpoilRatio = darkSpoilBins / totalValid;

    double ripeRatio, conf;
    String stageEn, stageBn, adviceBn;
    IconData icon;
    Color statusColor;

    if (item.profile == _ProduceProfile.greenFresh) {
      ripeRatio = greenRatio;
      if (darkSpoilRatio >= 0.35) {
        stageEn = 'Overripe / Spoiled';
        stageBn = 'নষ্ট বা দাগযুক্ত';
        adviceBn = 'গাঢ় দাগ বেশি দেখা যাচ্ছে — কেনার আগে ভালো করে যাচাই করুন।';
        icon = Icons.warning_amber_rounded;
        statusColor = const Color(0xFFDC2626);
        conf = (0.72 + darkSpoilRatio * 0.25).clamp(0.70, 0.96);
      } else if (greenRatio >= 0.45) {
        stageEn = 'Fresh & Crisp';
        stageBn = 'তাজা ও সবুজ';
        adviceBn = 'উজ্জ্বল সবুজ রঙ পাওয়া গেছে — এটি খাওয়ার জন্য একদম তাজা।';
        icon = Icons.check_circle_rounded;
        statusColor = const Color(0xFF10B981);
        conf = (0.75 + greenRatio * 0.22).clamp(0.72, 0.98);
      } else {
        stageEn = 'Yellowing / Aging';
        stageBn = 'হলদেটে বা বাসি';
        adviceBn = 'সবুজ ভাব কমে গেছে — এটি সম্ভবত পুরোনো বা অতিরিক্ত পেকে গেছে।';
        icon = Icons.timelapse_rounded;
        statusColor = const Color(0xFFF59E0B);
        conf = 0.78;
      }
    } else if (item.profile == _ProduceProfile.purpleDark) {
      ripeRatio = purpleRatio + redRatio * 0.5;
      if (ripeRatio >= 0.35) {
        stageEn = 'Fresh & Ripe';
        stageBn = 'তাজা ও পাকা';
        adviceBn = 'স্বাভাবিক গাঢ় বেগুনি/লালচে রঙ পাওয়া গেছে — এটি ভালো অবস্থায় আছে।';
        icon = Icons.check_circle_rounded;
        statusColor = const Color(0xFF7C3AED);
        conf = (0.74 + ripeRatio * 0.22).clamp(0.72, 0.97);
      } else if (greenRatio >= 0.40) {
        stageEn = 'Unripe';
        stageBn = 'কাঁচা';
        adviceBn = 'এখনো সবুজ ভাব বেশি — পুরোপুরি পাকতে আরও সময় লাগবে।';
        icon = Icons.eco_rounded;
        statusColor = const Color(0xFF059669);
        conf = (0.72 + greenRatio * 0.22).clamp(0.70, 0.95);
      } else {
        stageEn = 'Moderate / Check Surface';
        stageBn = 'মাঝারি অবস্থা';
        adviceBn = 'ভালো আলোতে আরও কাছ থেকে স্ক্যান করলে আরও সঠিক ফল পাবেন।';
        icon = Icons.timelapse_rounded;
        statusColor = const Color(0xFFF59E0B);
        conf = 0.75;
      }
    } else {
      ripeRatio = item.profile == _ProduceProfile.redRipe
          ? (redRatio + 0.45 * yellowOrangeRatio)
          : (yellowOrangeRatio + redRatio + 0.3 * purpleRatio);

      if (darkSpoilRatio >= 0.40) {
        stageEn = 'Overripe / Bruised';
        stageBn = 'অতিরিক্ত পাকা বা দাগযুক্ত';
        adviceBn = 'অতিরিক্ত গাঢ়/বাদামি অংশ পাওয়া গেছে — নরম বা নষ্ট হতে পারে।';
        icon = Icons.warning_amber_rounded;
        statusColor = const Color(0xFFDC2626);
        conf = (0.72 + darkSpoilRatio * 0.24).clamp(0.70, 0.96);
      } else if (ripeRatio >= 0.48) {
        stageEn = 'Ripe & Ready';
        stageBn = 'পাকা ও তাজা';
        adviceBn = 'উজ্জ্বল পাকা রঙ শনাক্ত হয়েছে — এটি খাওয়ার জন্য উপযুক্ত।';
        icon = Icons.check_circle_rounded;
        statusColor = const Color(0xFF10B981);
        conf = (0.74 + ripeRatio * 0.23).clamp(0.72, 0.98);
      } else if (greenRatio >= 0.48) {
        stageEn = item.profile == _ProduceProfile.autoAny ? 'Green / Fresh or Unripe' : 'Unripe';
        stageBn = item.profile == _ProduceProfile.autoAny ? 'সবুজ (তাজা সবজি বা কাঁচা ফল)' : 'কাঁচা';
        adviceBn = item.profile == _ProduceProfile.autoAny
            ? 'সবুজ রঙ প্রধান — এটি সবুজ সবজি হলে তাজা, আর ফল হলে কাঁচা।'
            : 'সবুজ রঙ বেশি — এটি এখনো কাঁচা অবস্থায় আছে।';
        icon = Icons.eco_rounded;
        statusColor = const Color(0xFF059669);
        conf = (0.74 + greenRatio * 0.22).clamp(0.72, 0.97);
      } else {
        stageEn = 'Half-Ripe';
        stageBn = 'আধাপাকা';
        adviceBn = 'কাঁচা ও পাকা রঙের মিশ্রণ রয়েছে — ১-২ দিনের মধ্যে পুরো পাকবে।';
        icon = Icons.timelapse_rounded;
        statusColor = const Color(0xFFF59E0B);
        conf = 0.78;
      }
    }

    return RipenessReport(
      produceName: item.name,
      stageEn: stageEn,
      stageBn: stageBn,
      adviceBn: adviceBn,
      confidence: conf,
      greenRatio: greenRatio.clamp(0.0, 1.0),
      ripeRatio: ripeRatio.clamp(0.0, 1.0),
      darkSpoilRatio: darkSpoilRatio.clamp(0.0, 1.0),
      dominantColor: dominantColor,
      colorMatch: colorMatch,
      badgeIcon: icon,
      statusColor: statusColor,
    );
  }

  @override
  Widget build(BuildContext context) {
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
              child: const Icon(Icons.shopping_basket_rounded, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Real-Time Groceries & Ripeness',
                overflow: TextOverflow.ellipsis,
                style: _tnr(size: 20.5, weight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
        actions: [
          if (_imageBytes != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: ElevatedButton.icon(
                onPressed: () => setState(() {
                  _imageBytes = null;
                  _decoded = null;
                  _tapNormalized = null;
                  _report = null;
                }),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text('Clear', style: _tnr(size: 14, weight: FontWeight.bold)),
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
            colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF0F766E), Color(0xFF4C1D95)],
            stops: [0.0, 0.35, 0.72, 1.0],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 30, offset: const Offset(0, 14)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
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
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DropdownButtonFormField<_ProduceItem>(
                              value: _selectedItem,
                              isExpanded: true,
                              style: _tnr(size: 16, weight: FontWeight.w600, color: const Color(0xFF0F172A)),
                              decoration: InputDecoration(
                                labelText: 'ফল বা সবজি নির্বাচন করুন (Select Any Fruit / Vegetable)',
                                labelStyle: _tnr(size: 14.5, weight: FontWeight.bold, color: const Color(0xFF1E3A8A)),
                                prefixIcon: const Icon(Icons.eco_rounded, color: Color(0xFF059669)),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.3),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFF059669), width: 2),
                                ),
                              ),
                              items: _produceCatalog
                                  .map((item) => DropdownMenuItem(
                                        value: item,
                                        child: Text(item.name, overflow: TextOverflow.ellipsis, style: _tnr(size: 15.5)),
                                      ))
                                  .toList(),
                              onChanged: (v) {
                                if (v == null) return;
                                setState(() => _selectedItem = v);
                                if (_decoded != null && _tapNormalized != null) {
                                  _analyzeAt(_tapNormalized!.dx, _tapNormalized!.dy, speak: false);
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _gradientBtn(
                                    label: 'Scan Fruit / Veg',
                                    icon: Icons.camera_alt_rounded,
                                    colors: const [Color(0xFF059669), Color(0xFF0F766E)],
                                    onTap: () => _capture(ImageSource.camera),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _gradientBtn(
                                    label: 'From Gallery',
                                    icon: Icons.photo_library_rounded,
                                    colors: const [Color(0xFF1D4ED8), Color(0xFF6D28D9)],
                                    onTap: () => _capture(ImageSource.gallery),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            if (_imageBytes != null && _decoded != null)
                              _buildInteractiveImageStage()
                            else
                              _buildWelcomeGuideCard(),
                            if (_report != null) ...[
                              const SizedBox(height: 18),
                              _buildReportCard(_report!),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gradientBtn({
    required String label,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(colors: colors),
        boxShadow: [BoxShadow(color: colors.first.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 5))],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: Icon(icon, color: Colors.white),
        label: Text(label, style: _tnr(size: 16, weight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget _buildWelcomeGuideCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFECFDF5), Color(0xFFEFF6FF)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF059669), Color(0xFF2563EB)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'যেকোনো ফল বা সবজির ছবি দিন (Real-Time Color & Ripeness)',
                  style: _tnr(size: 16, weight: FontWeight.bold, color: const Color(0xFF065F46)),
                ),
                const SizedBox(height: 6),
                Text(
                  'উপরে "Auto-Detect" অথবা পছন্দের ফল/সবজি নির্বাচন করে ক্যামেরা বা গ্যালারি থেকে ছবি দিন। ছবির যেকোনো অংশে ট্যাপ করলে সেই অংশের আসল রঙ (বাংলা + ইংরেজি) এবং কাঁচা/পাকা/তাজা অবস্থা দেখাবে।',
                  style: _tnr(size: 13.8, color: const Color(0xFF334155), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveImageStage() {
    final aspect = _decoded!.width / _decoded!.height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFA7F3D0)),
          ),
          child: Row(
            children: [
              const Icon(Icons.touch_app_rounded, size: 18, color: Color(0xFF059669)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ফল বা সবজির ঠিক মাঝখানে ট্যাপ করুন — আসল রঙ ও পাকা/কাঁচা অবস্থা আপডেট হবে:',
                  style: _tnr(size: 13.5, weight: FontWeight.w600, color: const Color(0xFF065F46)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: AspectRatio(
              aspectRatio: aspect,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onTapDown: (d) {
                      final nx = (d.localPosition.dx / constraints.maxWidth).clamp(0.05, 0.95);
                      final ny = (d.localPosition.dy / constraints.maxHeight).clamp(0.05, 0.95);
                      setState(() => _tapNormalized = Offset(nx, ny));
                      _analyzeAt(nx, ny, speak: true);
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(_imageBytes!, fit: BoxFit.fill),
                        ),
                        if (_tapNormalized != null)
                          Positioned(
                            left: _tapNormalized!.dx * constraints.maxWidth - 26,
                            top: _tapNormalized!.dy * constraints.maxHeight - 26,
                            child: IgnorePointer(
                              child: Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 3),
                                  boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
                                ),
                                child: const Center(child: Icon(Icons.add_rounded, color: Colors.white, size: 22)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportCard(RipenessReport rep) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [rep.statusColor.withValues(alpha: 0.08), const Color(0xFFF8FAFC)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rep.statusColor.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: rep.statusColor, borderRadius: BorderRadius.circular(14)),
                child: Icon(rep.badgeIcon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${rep.stageEn} (${rep.stageBn})',
                        style: _tnr(size: 20, weight: FontWeight.bold, color: const Color(0xFF0F172A))),
                    const SizedBox(height: 3),
                    Text(rep.adviceBn, style: _tnr(size: 13.5, color: const Color(0xFF475569))),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: rep.statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${(rep.confidence * 100).round()}%',
                    style: _tnr(size: 15, weight: FontWeight.bold, color: rep.statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: rep.dominantColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(color: rep.dominantColor.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Real-Time Color: ${rep.colorMatch.match.nameEn} (${rep.colorMatch.match.nameBn})',
                        style: _tnr(size: 15.5, weight: FontWeight.bold, color: const Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'HEX: ${ColorMath.toHex(rep.dominantColor)}  •  Item: ${rep.produceName}',
                        style: _tnr(size: 13, color: const Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Speak Result',
                  onPressed: () =>
                      context.read<AppState>().speak('${rep.stageBn}, রঙ ${rep.colorMatch.match.nameBn}'),
                  icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF2563EB)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _ratioBar('Green / Fresh Hue', rep.greenRatio, const Color(0xFF10B981)),
          const SizedBox(height: 8),
          _ratioBar('Ripe / Vibrant Hue (Yellow, Orange, Red)', rep.ripeRatio, const Color(0xFFF59E0B)),
          if (rep.darkSpoilRatio > 0.05) ...[
            const SizedBox(height: 8),
            _ratioBar('Dark / Bruised Spots', rep.darkSpoilRatio, const Color(0xFFDC2626)),
          ],
        ],
      ),
    );
  }

  Widget _ratioBar(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: _tnr(size: 13.5, weight: FontWeight.w600, color: const Color(0xFF334155))),
            Text('${(value * 100).round()}%', style: _tnr(size: 13.5, weight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}