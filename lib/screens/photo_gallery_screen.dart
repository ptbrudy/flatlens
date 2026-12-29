import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n_helpers.dart';
import '../l10n/app_localizations.dart';
import '../models/visit.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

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
    final message = AppLocalizations.of(context)!.photoError;
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (file == null) return;
      // The controller reports storage problems itself.
      await widget.controller.addPhoto(
        visitId: widget.visitId,
        sourcePath: file.path,
        tag: _captureTag,
      );
    } catch (_) {
      if (mounted) showMessage(context, message);
    }
  }

  void _openViewer(VisitPhoto photo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _PhotoViewer(photo: photo, controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                                style: TextStyle(color: muted, fontSize: 16),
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
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => _openViewer(photo),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: <Widget>[
                                  PhotoImage(photo: photo),
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isDefect
                                            ? FlatLensColors.bad
                                            : Colors.black.withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        l10n.photoTagLabel(photo.tag),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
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
                                          style: const TextStyle(color: Colors.white, fontSize: 13),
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
                  color: FlatLensColors.sheetOf(context),
                  border: Border(top: BorderSide(color: FlatLensColors.lineOf(context))),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        height: 46,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: PhotoTag.values.map((tag) {
                            final selected = _captureTag == tag;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(l10n.photoTagLabel(tag)),
                                selected: selected,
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
                              label: Text(l10n.takePhoto),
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

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.photo, required this.controller});

  final VisitPhoto photo;
  final AppController controller;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late VisitPhoto _photo = widget.photo;

  void _update(VisitPhoto photo) {
    setState(() => _photo = photo);
    widget.controller.updatePhoto(photo);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDelete(
      context,
      message: l10n.photoDeleteConfirm,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
    );
    if (!confirmed) return;
    await widget.controller.deletePhoto(_photo);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visit = widget.controller.findById(_photo.visitId);
    final isCover = visit?.coverPhoto?.id == _photo.id;
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('yyyy-MM-dd HH:mm').format(_photo.capturedAt)),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.delete,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: <Widget>[
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.5,
            child: InteractiveViewer(
              maxScale: 5,
              child: PhotoImage(photo: _photo, fit: BoxFit.contain, fullSize: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  children: <Widget>[
                    for (final tag in PhotoTag.values)
                      ChoiceChip(
                        label: Text(l10n.photoTagLabel(tag)),
                        selected: _photo.tag == tag,
                        onSelected: (_) => _update(_photo.copyWith(tag: tag)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                SavedTextField(
                  value: _photo.note,
                  hint: l10n.photoNoteHint,
                  maxLines: 4,
                  onChanged: (text) => _update(_photo.copyWith(note: text)),
                ),
                const SizedBox(height: 12),
                if (visit != null && !isCover)
                  OutlinedButton.icon(
                    onPressed: () async {
                      await widget.controller.upsertVisit(visit.copyWith(coverPhotoId: _photo.id));
                      if (mounted) setState(() {});
                    },
                    icon: const Icon(Icons.wallpaper_rounded),
                    label: Text(l10n.setAsCover),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PhotoImage extends StatelessWidget {
  const PhotoImage({
    super.key,
    required this.photo,
    this.fit = BoxFit.cover,
    this.fullSize = false,
  });

  final VisitPhoto photo;
  final BoxFit fit;
  final bool fullSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = photo.note.isEmpty
        ? l10n.photoTagLabel(photo.tag)
        : '${l10n.photoTagLabel(photo.tag)}: ${photo.note}';
    return Image.file(
      File(photo.filePath),
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      cacheWidth: fullSize ? null : 500,
      semanticLabel: label,
      errorBuilder: (_, _, _) => ColoredBox(
        color: FlatLensColors.lineOf(context),
        child: Center(
          child: Icon(Icons.broken_image_outlined, semanticLabel: l10n.photoMissing),
        ),
      ),
    );
  }
}
