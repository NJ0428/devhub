import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:file_picker/file_picker.dart';
import '../theme/app_theme.dart';

class ImageBase64Screen extends StatefulWidget {
  const ImageBase64Screen({super.key});

  @override
  State<ImageBase64Screen> createState() => _ImageBase64ScreenState();
}

class _ImageBase64ScreenState extends State<ImageBase64Screen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Image to Base64
  Uint8List? _selectedImageBytes;
  String _selectedFileName = '';
  String _selectedFileSize = '';
  String _selectedFileMimeType = '';
  String _generatedBase64 = '';
  bool _includeDataUri = true;

  // Base64 to Image
  final _base64InputController = TextEditingController();
  Uint8List? _decodedImageBytes;
  String _decodeError = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _base64InputController.dispose();
    super.dispose();
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'bmp':
        return 'image/bmp';
      case 'svg':
        return 'image/svg+xml';
      case 'ico':
        return 'image/x-icon';
      default:
        return 'image/png';
    }
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes != null) {
          final extension = file.extension ?? 'png';
          setState(() {
            _selectedImageBytes = file.bytes;
            _selectedFileName = file.name;
            _selectedFileSize = _formatFileSize(file.bytes!.length);
            _selectedFileMimeType = _getMimeType(extension);
            _generateBase64();
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('이미지 선택 실패: $e')),
      );
    }
  }

  void _generateBase64() {
    if (_selectedImageBytes == null) return;

    final base64String = base64Encode(_selectedImageBytes!);

    setState(() {
      if (_includeDataUri) {
        _generatedBase64 = 'data:$_selectedFileMimeType;base64,$base64String';
      } else {
        _generatedBase64 = base64String;
      }
    });
  }

  void _copyBase64() {
    if (_generatedBase64.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 이미지를 선택해주세요')),
      );
      return;
    }
    Clipboard.setData(ClipboardData(text: _generatedBase64));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Base64가 복사되었습니다')),
    );
  }

  void _decodeBase64() {
    final input = _base64InputController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Base64 문자열을 입력해주세요')),
      );
      return;
    }

    try {
      String base64String = input;

      // Remove data URI prefix if present
      if (input.contains(',')) {
        base64String = input.split(',').last;
      }

      // Remove whitespace and newlines
      base64String = base64String.replaceAll(RegExp(r'\s'), '');

      final bytes = base64Decode(base64String);

      setState(() {
        _decodedImageBytes = bytes;
        _decodeError = '';
      });
    } catch (e) {
      setState(() {
        _decodedImageBytes = null;
        _decodeError = '유효하지 않은 Base64 형식입니다: $e';
      });
    }
  }

  void _clearImageToBase64() {
    setState(() {
      _selectedImageBytes = null;
      _selectedFileName = '';
      _selectedFileSize = '';
      _selectedFileMimeType = '';
      _generatedBase64 = '';
    });
  }

  void _clearBase64ToImage() {
    setState(() {
      _base64InputController.clear();
      _decodedImageBytes = null;
      _decodeError = '';
    });
  }

  void _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      setState(() {
        _base64InputController.text = data!.text!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            Expanded(
              child: _buildMainContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF06B6D4).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.image, color: Color(0xFF06B6D4), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('이미지 Base64 변환', style: AppTextStyles.heading3),
              Text(
                '이미지를 Base64로 인코딩하거나 Base64를 이미지로 디코딩합니다',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF06B6D4),
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: const Color(0xFF06B6D4),
            tabs: const [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(FontAwesomeIcons.arrowRight, size: 12),
                    SizedBox(width: 8),
                    Text('이미지 → Base64'),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(FontAwesomeIcons.arrowLeft, size: 12),
                    SizedBox(width: 8),
                    Text('Base64 → 이미지'),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildImageToBase64Tab(),
                _buildBase64ToImageTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageToBase64Tab() {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildImageSelector()),
                const SizedBox(width: 16),
                Expanded(child: _buildBase64Output()),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildImageSelector(),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 400,
                    child: _buildBase64Output(),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildImageSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FaIcon(FontAwesomeIcons.upload, size: 14, color: Color(0xFF06B6D4)),
              const SizedBox(width: 8),
              Text('이미지 선택', style: AppTextStyles.heading4),
              const Spacer(),
              if (_selectedImageBytes != null)
                TextButton.icon(
                  onPressed: _clearImageToBase64,
                  icon: const FaIcon(FontAwesomeIcons.trashCan, size: 12),
                  label: const Text('초기화'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Drop zone / Image preview
          InkWell(
            onTap: _pickImage,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF06B6D4).withValues(alpha: 0.3),
                  style: BorderStyle.solid,
                  width: 2,
                ),
              ),
              child: _selectedImageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(
                        _selectedImageBytes!,
                        fit: BoxFit.contain,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.cloudArrowUp,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '클릭하여 이미지 선택',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'PNG, JPG, GIF, WEBP, BMP 지원',
                          style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.7), fontSize: 12),
                        ),
                      ],
                    ),
            ),
          ),

          // File info
          if (_selectedImageBytes != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildInfoRow('파일명', _selectedFileName),
                  const SizedBox(height: 8),
                  _buildInfoRow('크기', _selectedFileSize),
                  const SizedBox(height: 8),
                  _buildInfoRow('타입', _selectedFileMimeType),
                ],
              ),
            ),
          ],

          // Options
          const SizedBox(height: 16),
          CheckboxListTile(
            value: _includeDataUri,
            onChanged: (value) {
              setState(() {
                _includeDataUri = value ?? true;
                _generateBase64();
              });
            },
            title: const Text('Data URI 형식 포함', style: TextStyle(fontSize: 13)),
            subtitle: Text(
              'data:image/png;base64,... 형식',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildBase64Output() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FaIcon(FontAwesomeIcons.code, size: 14, color: Color(0xFF06B6D4)),
              const SizedBox(width: 8),
              Text('Base64 출력', style: AppTextStyles.heading4),
              const Spacer(),
              if (_generatedBase64.isNotEmpty)
                IconButton(
                  onPressed: _copyBase64,
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  color: AppColors.textMuted,
                  tooltip: '복사',
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _generatedBase64.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.fileCode,
                          size: 40,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Base64가 여기에 표시됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        _generatedBase64,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: Color(0xFFD4D4D4),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
          ),
          if (_generatedBase64.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '길이: ${_generatedBase64.length} 문자',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBase64ToImageTab() {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildBase64Input()),
                const SizedBox(width: 16),
                Expanded(child: _buildImageOutput()),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildBase64Input(),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 400,
                    child: _buildImageOutput(),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildBase64Input() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FaIcon(FontAwesomeIcons.code, size: 14, color: Color(0xFF06B6D4)),
              const SizedBox(width: 8),
              Text('Base64 입력', style: AppTextStyles.heading4),
              const Spacer(),
              IconButton(
                onPressed: _pasteFromClipboard,
                icon: const FaIcon(FontAwesomeIcons.paste, size: 14),
                color: AppColors.textMuted,
                tooltip: '붙여넣기',
              ),
              IconButton(
                onPressed: _clearBase64ToImage,
                icon: const FaIcon(FontAwesomeIcons.trashCan, size: 14),
                color: AppColors.textMuted,
                tooltip: '초기화',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TextField(
              controller: _base64InputController,
              maxLines: null,
              expands: true,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Base64 문자열을 입력하세요...\n\n예: data:image/png;base64,iVBORw0KGgo...\n또는: iVBORw0KGgo...',
                hintStyle: TextStyle(
                  color: AppColors.textMuted.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
                filled: true,
                fillColor: AppColors.cardBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF06B6D4)),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _decodeBase64,
              icon: const FaIcon(FontAwesomeIcons.image, size: 14),
              label: const Text('이미지로 변환'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF06B6D4),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageOutput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FaIcon(FontAwesomeIcons.image, size: 14, color: Color(0xFF06B6D4)),
              const SizedBox(width: 8),
              Text('이미지 미리보기', style: AppTextStyles.heading4),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _decodeError.isNotEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const FaIcon(
                          FontAwesomeIcons.circleExclamation,
                          size: 40,
                          color: Color(0xFFEF4444),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _decodeError,
                          style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : _decodedImageBytes != null
                    ? Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: Image.memory(
                            _decodedImageBytes!,
                            fit: BoxFit.contain,
                          ),
                        ),
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FaIcon(
                              FontAwesomeIcons.image,
                              size: 40,
                              color: AppColors.textMuted.withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '이미지가 여기에 표시됩니다',
                              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
          ),
          if (_decodedImageBytes != null) ...[
            const SizedBox(height: 12),
            Text(
              '크기: ${_formatFileSize(_decodedImageBytes!.length)}',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}
