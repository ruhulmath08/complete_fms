import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';

/// Local pick preview and/or authenticated remote cow image.
class CowImagePanel extends StatefulWidget {
  const CowImagePanel({
    super.key,
    this.remoteBytes,
    this.loadingRemote = false,
    this.remoteFailed = false,
    this.localPath,
    this.onLocalPathChanged,
    this.canPick = true,
    this.imageWidth,
    this.imageHeight = 160,
    this.semanticsLabel,
  });

  final Uint8List? remoteBytes;
  final bool loadingRemote;
  final bool remoteFailed;
  final String? localPath;
  final ValueChanged<String?>? onLocalPathChanged;
  final bool canPick;
  final double? imageWidth;
  final double imageHeight;
  final String? semanticsLabel;

  @override
  State<CowImagePanel> createState() => _CowImagePanelState();
}

class _CowImagePanelState extends State<CowImagePanel> {
  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      widget.onLocalPathChanged?.call(file?.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.imagePickFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    final localPath = widget.localPath;

    final width = widget.imageWidth ?? double.infinity;
    final height = widget.imageHeight;
    final label = widget.semanticsLabel ?? l10n.cowImage;

    Widget preview;
    if (localPath != null) {
      preview = Image.file(
        File(localPath),
        height: height,
        width: width,
        fit: BoxFit.cover,
      );
    } else if (widget.loadingRemote) {
      preview = SizedBox(
        height: height,
        width: width,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else if (widget.remoteBytes != null) {
      preview = Image.memory(
        widget.remoteBytes!,
        height: height,
        width: width,
        fit: BoxFit.cover,
      );
    } else {
      preview = Semantics(
        label: l10n.cowNoPhoto,
        image: true,
        child: Container(
          height: height,
          width: width,
          alignment: Alignment.center,
          color: tokens.border.withValues(alpha: 0.35),
          child: Text(
            widget.remoteFailed ? l10n.cowImageUnavailable : l10n.cowNoPhoto,
            style: TextStyle(color: tokens.muted),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          child: Semantics(label: label, image: true, child: preview),
        ),
        if (widget.canPick) ...[
          SizedBox(height: tokens.space2),
          OutlinedButton(onPressed: _pick, child: Text(l10n.pickCowImage)),
        ],
      ],
    );
  }
}
