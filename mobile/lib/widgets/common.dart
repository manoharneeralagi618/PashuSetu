import 'package:flutter/material.dart';

import '../core/labels.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_decorations.dart';
import 'pashusetu_emblem.dart';

const _font = 'Plus Jakarta Sans';

/// Top bar used on every tab: emblem, title, optional subtitle and location line.
class PashuHeader extends StatelessWidget {
  final String? subtitle;
  final String? location;
  final Widget? trailing;

  const PashuHeader({super.key, this.subtitle, this.location, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PashuSetuEmblem(size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          context.t.appName,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onSurface,
                            letterSpacing: -0.5,
                            fontFamily: _font,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'KISAN',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondary,
                              letterSpacing: 0.5,
                              fontFamily: _font,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      subtitle ?? context.t.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant, fontFamily: _font),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          if ((location ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    location!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurfaceVariant,
                      fontFamily: _font,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: AppDecorations.tactileCard(
        color: color,
        border: borderColor == null ? null : Border.all(color: borderColor!, width: 1.2),
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: AppDecorations.cardRadius, child: content),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
                fontFamily: _font,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Coloured pill showing a risk level, status or other short label.
class Pill extends StatelessWidget {
  final String label;
  final Color fill;
  final Color border;
  final Color content;
  final bool dot;

  const Pill({
    super.key,
    required this.label,
    required this.fill,
    required this.border,
    required this.content,
    this.dot = true,
  });

  factory Pill.risk(BuildContext context, String? level) {
    final s = riskStyle(level);
    return Pill(label: riskLabel(context.t, level), fill: s.fill, border: s.border, content: s.content);
  }

  factory Pill.status(BuildContext context, String status) {
    final Color fill, border, content;
    switch (status) {
      case 'confirmed':
        fill = AppColors.urgentFill;
        border = AppColors.urgentBorder;
        content = AppColors.urgentContent;
        break;
      case 'vet_review':
      case 'lab_pending':
        fill = AppColors.tertiaryFixed;
        border = AppColors.tertiaryFixedDim;
        content = AppColors.onTertiaryFixed;
        break;
      case 'closed':
        fill = AppColors.surfaceHigh;
        border = AppColors.outlineVariant;
        content = AppColors.onSurfaceVariant;
        break;
      default:
        fill = AppColors.healthyFill;
        border = AppColors.healthyBorder;
        content = AppColors.healthyContent;
    }
    return Pill(label: caseStatusLabel(context.t, status), fill: fill, border: border, content: content);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(width: 6, height: 6, decoration: BoxDecoration(color: content, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: content, fontSize: 11, fontWeight: FontWeight.w700, fontFamily: _font),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animal photo with a species icon when there is no photo.
class AnimalAvatar extends StatelessWidget {
  final String? url;
  final double size;

  const AnimalAvatar({super.key, this.url, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: size,
      height: size,
      color: AppColors.surfaceHigh,
      child: Icon(Icons.pets, color: AppColors.primary, size: size * 0.45),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: url == null
          ? placeholder
          : Image.network(
              url!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;

  const EmptyState({super.key, required this.icon, required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.outlineVariant),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant, fontFamily: _font),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const OfflineBanner({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.monitorFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.monitorBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: 18, color: AppColors.monitorContent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.t.serverUnreachable,
              style: const TextStyle(fontSize: 12, color: AppColors.monitorContent, fontFamily: _font),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(context.t.retry)),
        ],
      ),
    );
  }
}

/// Wide green action button used for the main step on each screen.
class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool busy;

  const PrimaryButton({super.key, required this.label, this.icon, this.onPressed, this.busy = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: busy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryContainer,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.outlineVariant,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, fontFamily: _font),
        ),
        child: busy
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                  Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                ],
              ),
      ),
    );
  }
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));
}
