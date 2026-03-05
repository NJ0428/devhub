import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class ColorPaletteScreen extends StatefulWidget {
  const ColorPaletteScreen({super.key});

  @override
  State<ColorPaletteScreen> createState() => _ColorPaletteScreenState();
}

class _ColorPaletteScreenState extends State<ColorPaletteScreen> {
  Color _baseColor = const Color(0xFF6366F1);
  String _harmonyType = 'complementary';
  List<Color> _palette = [];

  final TextEditingController _hexController = TextEditingController();

  final List<Map<String, dynamic>> _harmonyTypes = [
    {'id': 'complementary', 'name': '보색', 'icon': Icons.contrast},
    {'id': 'analogous', 'name': '유사색', 'icon': Icons.gradient},
    {'id': 'triadic', 'name': '삼원색', 'icon': Icons.change_history},
    {'id': 'split', 'name': '분할보색', 'icon': Icons.call_split},
    {'id': 'tetradic', 'name': '사각배색', 'icon': Icons.crop_square},
    {'id': 'monochromatic', 'name': '단색조', 'icon': Icons.tonality},
    {'id': 'shades', 'name': '명도 변화', 'icon': Icons.brightness_6},
    {'id': 'random', 'name': '무작위', 'icon': Icons.shuffle},
  ];

  @override
  void initState() {
    super.initState();
    _hexController.text = _colorToHex(_baseColor);
    _generatePalette();
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      return Color(int.parse('FF$hex', radix: 16));
    }
    return _baseColor;
  }

  HSLColor _colorToHsl(Color color) {
    return HSLColor.fromColor(color);
  }

  Color _hslToColor(double h, double s, double l) {
    return HSLColor.fromAHSL(1.0, h % 360, s.clamp(0.0, 1.0), l.clamp(0.0, 1.0)).toColor();
  }

  void _generatePalette() {
    final hsl = _colorToHsl(_baseColor);
    final h = hsl.hue;
    final s = hsl.saturation;
    final l = hsl.lightness;

    List<Color> colors = [];

    switch (_harmonyType) {
      case 'complementary':
        colors = [
          _baseColor,
          _hslToColor(h + 180, s, l),
          _hslToColor(h, s, l * 0.7),
          _hslToColor(h + 180, s, l * 0.7),
          _hslToColor(h, s * 0.5, l * 1.2),
        ];
        break;

      case 'analogous':
        colors = [
          _hslToColor(h - 30, s, l),
          _hslToColor(h - 15, s, l),
          _baseColor,
          _hslToColor(h + 15, s, l),
          _hslToColor(h + 30, s, l),
        ];
        break;

      case 'triadic':
        colors = [
          _baseColor,
          _hslToColor(h + 120, s, l),
          _hslToColor(h + 240, s, l),
          _hslToColor(h, s * 0.6, l * 1.1),
          _hslToColor(h + 120, s * 0.6, l * 1.1),
        ];
        break;

      case 'split':
        colors = [
          _baseColor,
          _hslToColor(h + 150, s, l),
          _hslToColor(h + 210, s, l),
          _hslToColor(h, s * 0.7, l * 0.8),
          _hslToColor(h + 180, s * 0.5, l * 1.1),
        ];
        break;

      case 'tetradic':
        colors = [
          _baseColor,
          _hslToColor(h + 90, s, l),
          _hslToColor(h + 180, s, l),
          _hslToColor(h + 270, s, l),
          _hslToColor(h + 45, s * 0.7, l * 1.1),
        ];
        break;

      case 'monochromatic':
        colors = [
          _hslToColor(h, s, 0.9),
          _hslToColor(h, s, 0.7),
          _baseColor,
          _hslToColor(h, s, 0.4),
          _hslToColor(h, s, 0.25),
        ];
        break;

      case 'shades':
        colors = [
          _hslToColor(h, s * 0.3, 0.95),
          _hslToColor(h, s * 0.5, 0.8),
          _hslToColor(h, s * 0.7, 0.6),
          _hslToColor(h, s * 0.85, 0.45),
          _hslToColor(h, s, 0.3),
        ];
        break;

      case 'random':
        final random = Random();
        colors = List.generate(5, (_) {
          return Color.fromRGBO(
            random.nextInt(256),
            random.nextInt(256),
            random.nextInt(256),
            1,
          );
        });
        break;
    }

    setState(() => _palette = colors);
  }

  void _onHexChanged(String value) {
    if (value.length == 7 && value.startsWith('#')) {
      try {
        final color = _hexToColor(value);
        setState(() => _baseColor = color);
        _generatePalette();
      } catch (_) {}
    }
  }

  void _randomizeBaseColor() {
    final random = Random();
    setState(() {
      _baseColor = Color.fromRGBO(
        random.nextInt(256),
        random.nextInt(256),
        random.nextInt(256),
        1,
      );
      _hexController.text = _colorToHex(_baseColor);
    });
    _generatePalette();
  }

  void _copyColor(Color color, String format) {
    String text;
    switch (format) {
      case 'hex':
        text = _colorToHex(color);
        break;
      case 'rgb':
        text = 'rgb(${color.red}, ${color.green}, ${color.blue})';
        break;
      case 'hsl':
        final hsl = _colorToHsl(color);
        text = 'hsl(${hsl.hue.round()}, ${(hsl.saturation * 100).round()}%, ${(hsl.lightness * 100).round()}%)';
        break;
      default:
        text = _colorToHex(color);
    }

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$text 복사됨'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _copyAllColors() {
    final hexCodes = _palette.map(_colorToHex).join(', ');
    Clipboard.setData(ClipboardData(text: hexCodes));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('모든 색상 복사됨'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  double _getLuminance(Color color) {
    return color.computeLuminance();
  }

  Color _getTextColor(Color background) {
    return _getLuminance(background) > 0.5 ? Colors.black : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.palette,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '색상 팔레트 생성기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '조화로운 색상 팔레트를 생성합니다',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Base Color Selection
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '기본 색상',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // Color preview
                      GestureDetector(
                        onTap: _randomizeBaseColor,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: _baseColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: _baseColor.withValues(alpha: 0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.refresh,
                            color: _getTextColor(_baseColor),
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Hex input
                      Expanded(
                        child: TextField(
                          controller: _hexController,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            labelText: 'HEX 코드',
                            labelStyle: const TextStyle(color: AppColors.textSecondary),
                            prefixIcon: const Icon(Icons.tag, color: AppColors.textSecondary),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          onChanged: _onHexChanged,
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _randomizeBaseColor,
                        icon: const Icon(Icons.shuffle, size: 18),
                        label: const Text('랜덤'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Color sliders
                  _buildColorSlider(
                    'Hue',
                    _colorToHsl(_baseColor).hue,
                    0,
                    360,
                    (value) {
                      final hsl = _colorToHsl(_baseColor);
                      setState(() {
                        _baseColor = _hslToColor(value, hsl.saturation, hsl.lightness);
                        _hexController.text = _colorToHex(_baseColor);
                      });
                      _generatePalette();
                    },
                    _buildHueGradient(),
                  ),
                  const SizedBox(height: 12),
                  _buildColorSlider(
                    'Saturation',
                    _colorToHsl(_baseColor).saturation * 100,
                    0,
                    100,
                    (value) {
                      final hsl = _colorToHsl(_baseColor);
                      setState(() {
                        _baseColor = _hslToColor(hsl.hue, value / 100, hsl.lightness);
                        _hexController.text = _colorToHex(_baseColor);
                      });
                      _generatePalette();
                    },
                    _buildSaturationGradient(),
                  ),
                  const SizedBox(height: 12),
                  _buildColorSlider(
                    'Lightness',
                    _colorToHsl(_baseColor).lightness * 100,
                    0,
                    100,
                    (value) {
                      final hsl = _colorToHsl(_baseColor);
                      setState(() {
                        _baseColor = _hslToColor(hsl.hue, hsl.saturation, value / 100);
                        _hexController.text = _colorToHex(_baseColor);
                      });
                      _generatePalette();
                    },
                    _buildLightnessGradient(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Harmony Type Selection
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '색상 조화 유형',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _harmonyTypes.map((type) {
                      final isSelected = _harmonyType == type['id'];
                      return InkWell(
                        onTap: () {
                          setState(() => _harmonyType = type['id']);
                          _generatePalette();
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                type['icon'],
                                size: 16,
                                color: isSelected ? Colors.white : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                type['name'],
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Generated Palette
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '생성된 팔레트',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _generatePalette,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('재생성'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _copyAllColors,
                        icon: const Icon(Icons.copy_all, size: 16),
                        label: const Text('전체 복사'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Palette display
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: _palette.asMap().entries.map((entry) {
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => _showColorDetails(entry.value),
                            child: Container(
                              height: 120,
                              color: entry.value,
                              child: Center(
                                child: Text(
                                  _colorToHex(entry.value),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'monospace',
                                    color: _getTextColor(entry.value),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Color cards
                  ...(_palette.asMap().entries.map((entry) {
                    return _buildColorCard(entry.value, entry.key);
                  })),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // CSS Export
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'CSS 변수 내보내기',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () {
                          final css = _generateCssVariables();
                          Clipboard.setData(ClipboardData(text: css));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('CSS 변수 복사됨'),
                              backgroundColor: AppColors.primary,
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: const Text('복사'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      _generateCssVariables(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: AppColors.textPrimary,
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

  Widget _buildColorSlider(
    String label,
    double value,
    double min,
    double max,
    void Function(double) onChanged,
    Gradient gradient,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 24,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 24,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                trackShape: const RoundedRectSliderTrackShape(),
                activeTrackColor: Colors.transparent,
                inactiveTrackColor: Colors.transparent,
                thumbColor: Colors.white,
                overlayColor: Colors.white24,
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            value.round().toString(),
            style: const TextStyle(
              fontSize: 12,
              fontFamily: 'monospace',
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  LinearGradient _buildHueGradient() {
    return const LinearGradient(
      colors: [
        Color(0xFFFF0000),
        Color(0xFFFFFF00),
        Color(0xFF00FF00),
        Color(0xFF00FFFF),
        Color(0xFF0000FF),
        Color(0xFFFF00FF),
        Color(0xFFFF0000),
      ],
    );
  }

  LinearGradient _buildSaturationGradient() {
    final hsl = _colorToHsl(_baseColor);
    return LinearGradient(
      colors: [
        _hslToColor(hsl.hue, 0, hsl.lightness),
        _hslToColor(hsl.hue, 1, hsl.lightness),
      ],
    );
  }

  LinearGradient _buildLightnessGradient() {
    final hsl = _colorToHsl(_baseColor);
    return LinearGradient(
      colors: [
        Colors.black,
        _hslToColor(hsl.hue, hsl.saturation, 0.5),
        Colors.white,
      ],
    );
  }

  Widget _buildColorCard(Color color, int index) {
    final hsl = _colorToHsl(color);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Color ${index + 1}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'H: ${hsl.hue.round()}° S: ${(hsl.saturation * 100).round()}% L: ${(hsl.lightness * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _buildCopyButton('HEX', () => _copyColor(color, 'hex')),
          const SizedBox(width: 4),
          _buildCopyButton('RGB', () => _copyColor(color, 'rgb')),
          const SizedBox(width: 4),
          _buildCopyButton('HSL', () => _copyColor(color, 'hsl')),
        ],
      ),
    );
  }

  Widget _buildCopyButton(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  void _showColorDetails(Color color) {
    final hsl = _colorToHsl(color);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              '색상 상세',
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('HEX', _colorToHex(color)),
            _buildDetailRow('RGB', 'rgb(${color.red}, ${color.green}, ${color.blue})'),
            _buildDetailRow('HSL', 'hsl(${hsl.hue.round()}, ${(hsl.saturation * 100).round()}%, ${(hsl.lightness * 100).round()}%)'),
            _buildDetailRow('Luminance', '${(_getLuminance(color) * 100).toStringAsFixed(1)}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _baseColor = color;
                _hexController.text = _colorToHex(color);
              });
              _generatePalette();
              Navigator.pop(context);
            },
            child: const Text('기본색으로 설정'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$value 복사됨'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              child: Text(
                value,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const Icon(Icons.copy, size: 14, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  String _generateCssVariables() {
    final buffer = StringBuffer();
    buffer.writeln(':root {');
    for (int i = 0; i < _palette.length; i++) {
      buffer.writeln('  --color-${i + 1}: ${_colorToHex(_palette[i])};');
    }
    buffer.writeln('}');
    return buffer.toString();
  }
}
