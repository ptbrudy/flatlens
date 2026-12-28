import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n_helpers.dart';
import '../l10n/app_localizations.dart';
import '../models/visit.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class PhotoGalleryScreen extends StatefulWidget {
  const PhotoGalleryScreen({
    super.key,
    required this.visitId,
    required this.controller,
  });

  final String visitId;
  final AppController controller;

  @override
  State<PhotoGalleryScreen> createState() => _PhotoGalleryScreenState();
}

class _PhotoGalleryScreenState extends State<PhotoGalleryScreen> {
  final ImagePicker _picker = ImagePicker();
  PhotoTag _captureTag = PhotoTag.living;
  PhotoTag? _filterTag;

  Future<void> _capture(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (file == null) return;
      await widget.controller.addPhoto(
        visitId: widget.visitId,
        sourcePath: file.path,
        tag: _captureTag,
      );
    } catch (_) {
      // Ignore permission cancel/camera unavailability cleanly.
    }
  }

  void _openViewer(VisitPhoto photo) {
    final l10n = AppLocalizations.of(context)!;
    final noteCtrl = TextEditingController(text: photo.note);
    final dateFmt = DateFormat('yyyy-MM-dd HH:mm');

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _PhotoImage(path: photo.filePath, height: 280),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Chip(
                    label: Text(l10n.photoTagLabel(photo.tag)),
                    visualDensity: VisualDensity.compact,
                  ),
                  Text(
                    dateFmt.format(photo.capturedAt),
                    style: TextStyle(fontSize: 11.5, color: FlatLensColors.mutedOf(ctx)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                decoration: InputDecoration(hintText: l10n.photoNoteHint),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: FlatLensColors.terraOf(ctx)),
                    onPressed: () async {
                      await widget.controller.deletePhoto(widget.visitId, photo.id);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    onPressed: () async {
                      await widget.controller.updatePhotoNote(
                        widget.visitId,
                        photo.id,
                        noteCtrl.text.trim(),
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final terra = FlatLensColors.terraOf(context);
    final muted = FlatLensColors.mutedOf(context);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final visit = widget.controller.findById(widget.visitId);
        if (visit == null) {
          return Scaffold(appBar: AppBar(title: Text(l10n.photosTitle)));
        }

        final photos = _filterTag == null
            ? visit.photos
            : visit.photos.where((p) => p.tag == _filterTag).toList();

        return Scaffold(
          appBar: AppBar(title: Text(l10n.photosTitle)),
          body: Column(
            children: <Widget>[
              // Filter bar
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text('${l10n.filterAll} (${visit.photos.length})'),
                        selected: _filterTag == null,
                        onSelected: (_) => setState(() => _filterTag = null),
                      ),
                    ),
                    ...PhotoTag.values.map((tag) {
                      final count = visit.photos.where((p) => p.tag == tag).length;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(count > 0 ? '${l10n.photoTagLabel(tag)} ($count)' : l10n.photoTagLabel(tag)),
                          selected: _filterTag == tag,
                          onSelected: (_) => setState(() => _filterTag = _filterTag == tag ? null : tag),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Grid
              Expanded(
                child: photos.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(Icons.photo_camera_outlined, size: 48, color: muted),
                              const SizedBox(height: 12),
                              Text(
                                l10n.noPhotosYet,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: muted, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.92,
                        ),
                        itemCount: photos.length,
                        itemBuilder: (context, index) {
                          final photo = photos[index];
                          final isDefect = photo.tag == PhotoTag.defect;
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _openViewer(photo),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: <Widget>[
                                  _PhotoImage(path: photo.filePath),
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isDefect
                                            ? terra.withValues(alpha: 0.92)
                                            : Colors.black.withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        l10n.photoTagLabel(photo.tag),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (photo.note.isNotEmpty)
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        color: Colors.black.withValues(alpha: 0.62),
                                        child: Text(
                                          photo.note,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 11),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Bottom quick-tag capture dock
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                decoration: BoxDecoration(
                  color: FlatLensColors.cardOf(context),
                  border: Border(top: BorderSide(color: FlatLensColors.borderOf(context))),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: PhotoTag.values.map((tag) {
                            final selected = _captureTag == tag;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(l10n.photoTagLabel(tag)),
                                selected: selected,
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) => setState(() => _captureTag = tag),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _capture(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined, size: 18),
                              label: Text(l10n.pickGallery),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _capture(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_rounded, size: 18),
                              label: Text('${l10n.takePhoto} · ${l10n.photoTagLabel(_captureTag)}'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PhotoImage extends StatelessWidget {
  const _PhotoImage({required this.path, this.height});

  final String path;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    if (!file.existsSync()) {
      return Container(
        height: height,
        color: FlatLensColors.borderOf(context).withValues(alpha: 0.4),
        child: const Center(child: Icon(Icons.broken_image_outlined, size: 28)),
      );
    }
    return Image.file(
      file,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }
}
