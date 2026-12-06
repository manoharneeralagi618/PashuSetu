import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../state/check_draft.dart';
import '../../widgets/common.dart';
import 'check_scaffold.dart';
import 'symptoms_screen.dart';

class PhotosScreen extends StatelessWidget {
  const PhotosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final draft = context.watch<CheckDraft>();

    return CheckScaffold(
      step: 2,
      title: t.takePhotos,
      subtitle: t.photosHint,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrimaryButton(
            label: draft.photos.isEmpty ? t.skipPhotos : t.next,
            icon: Icons.arrow_forward,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SymptomsScreen())),
          ),
        ],
      ),
      children: [
        if (draft.animal != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                AnimalAvatar(url: draft.animal!.photoUrl, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(draft.animal!.displayName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                ),
                Text(t.photosTaken(draft.photos.length),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
          ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.85,
          children: [for (final area in bodyAreas) _PhotoSlot(area: area)],
        ),
      ],
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  final String area;

  const _PhotoSlot({required this.area});

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (file != null && context.mounted) context.read<CheckDraft>().setPhoto(area, file.path);
  }

  void _choose(BuildContext context) {
    final t = context.t;
    final has = context.read<CheckDraft>().photos.containsKey(area);
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(t.camera),
              onTap: () {
                Navigator.pop(ctx);
                _pick(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(t.gallery),
              onTap: () {
                Navigator.pop(ctx);
                _pick(context, ImageSource.gallery);
              },
            ),
            if (has)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.error),
                title: Text(t.remove),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<CheckDraft>().setPhoto(area, null);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<CheckDraft>().photos[area];
    return Material(
      color: path == null ? AppColors.surfaceLow : Colors.black,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _choose(context),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (path != null) Image.file(File(path), fit: BoxFit.cover),
            if (path == null)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.outlineVariant, width: 1.5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(areaIcon(area), size: 36, color: AppColors.primary),
                    const SizedBox(height: 8),
                    const Icon(Icons.add_a_photo_outlined, color: AppColors.onSurfaceVariant),
                  ],
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                color: path == null ? Colors.transparent : Colors.black54,
                child: Row(
                  children: [
                    if (path != null) const Icon(Icons.check_circle, color: AppColors.primaryFixed, size: 16),
                    if (path != null) const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        areaLabel(context.t, area),
                        textAlign: path == null ? TextAlign.center : TextAlign.start,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: path == null ? AppColors.onSurface : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
