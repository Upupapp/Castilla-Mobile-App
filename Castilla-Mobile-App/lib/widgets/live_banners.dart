import 'package:flutter/material.dart';
import '../utils/app_image.dart';

import '../screens/home/root_shell.dart';
import '../services/api_client.dart';
import '../services/json_read.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'service_launcher_menu.dart';

/// A banner staff publish to the dashboard (Communications, Banners on the
/// web admin), from the public `GET /banners`. The server sends only the
/// banners that are published and inside their date window - and, given the
/// resident's token, for their audience. The app showed none of them before
/// (QA run 2026-10-05).
class LiveBanner {
  final int? id;
  final String title;
  final String? subtitle;
  final String? ctaLabel;
  final String? ctaRoute;
  final String? theme;

  /// An inline signed `/api/v1/media/...` link, like a Balita photo's.
  final String? imageUrl;

  /// What a screen reader says for the picture (2026-10-21).
  final String? altText;

  const LiveBanner({
    this.id,
    required this.title,
    this.subtitle,
    this.ctaLabel,
    this.ctaRoute,
    this.theme,
    this.imageUrl,
    this.altText,
  });

  /// The picture's spoken label: its alt text, or the banner's title.
  String get imageLabel => altText ?? title;

  static LiveBanner fromApi(Map<String, dynamic> json) => LiveBanner(
    id: JsonRead.integer(json['id']),
    title: JsonRead.nonEmpty(json['title']) ?? '',
    subtitle: JsonRead.nonEmpty(json['subtitle']),
    ctaLabel: JsonRead.nonEmpty(json['cta_label']),
    ctaRoute: JsonRead.nonEmpty(json['cta_route']),
    theme: JsonRead.nonEmpty(json['theme']),
    // Resolved against the API's origin, as Balita's photos are.
    imageUrl: JsonRead.mediaUrl(json['image_url']),
    altText: JsonRead.nonEmpty(json['alt_text']),
  );

  /// The live banners; none when the list cannot be read, since Home has no
  /// error state for a teaser (like its events preview).
  static Future<List<LiveBanner>> load() async {
    try {
      return await fetch();
    } on ApiException {
      return const [];
    }
  }

  /// [load], throwing when the list cannot be read: a live refresh keeps the
  /// banners shown then (Home, 2026-11-15).
  static Future<List<LiveBanner>> fetch() async {
    final res = await api.get('/banners');
    return JsonRead.rows(res.list, LiveBanner.fromApi).where((b) => b.title.isNotEmpty).toList();
  }

  /// The web admin's theme ("from-purple-600 to-navy-900") in app colours.
  List<Color> get colors => switch (theme) {
    'from-purple-600 to-navy-900' => const [AppColors.purple700, AppColors.navy900],
    'from-emerald-600 to-teal-800' => const [AppColors.emerald700, AppColors.teal700],
    'from-gold-500 to-orange-700' => const [AppColors.gold500, AppColors.orange700],
    'from-rose-600 to-navy-900' => const [AppColors.rose600, AppColors.navy900],
    'from-slate-700 to-navy-950' => const [AppColors.slate700, AppColors.navy950],
    _ => const [AppColors.brand600, AppColors.navy800],
  };

  /// Where the button leads in the app; none for the web dashboard, which on
  /// the phone is this screen.
  void Function(BuildContext)? get action => switch (ctaRoute) {
    'citizen.document-requests' => (c) => RootShell.openService(c, ServiceLauncherTarget.dokyu),
    'citizen.assistance-requests' => (c) => RootShell.openService(c, ServiceLauncherTarget.tulong),
    'citizen.announcements' => (c) => RootShell.jumpTo(c, 1),
    'citizen.events' => (c) => RootShell.jumpTo(c, 2),
    _ => null,
  };
}

/// The live banners as swipeable cards, with dots when there are several.
class LiveBannersStrip extends StatefulWidget {
  final List<LiveBanner> banners;
  const LiveBannersStrip({super.key, required this.banners});

  @override
  State<LiveBannersStrip> createState() => _LiveBannersStripState();
}

class _LiveBannersStripState extends State<LiveBannersStrip> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    return Column(
      children: [
        SizedBox(
          // Grows with the text size, so a two-line title, subtitle and
          // button still fit at a large accessibility setting.
          height: MediaQuery.textScalerOf(context).scale(banners.any((b) => b.imageUrl != null) ? 262 : 172),
          child: PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _BannerCard(banner: banners[i]),
            ),
          ),
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < banners.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _page ? AppColors.brand600 : AppColors.slate300,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  final LiveBanner banner;
  const _BannerCard({required this.banner});

  @override
  Widget build(BuildContext context) {
    final action = banner.action;
    final image = banner.imageUrl;
    // With a photo (2026-12 redesign): the photo on top and the words below
    // it on white, so the text never sits on the picture. Without one, the
    // banner's own colours fill it as before.
    if (image != null) {
      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.navy900.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 112,
              child: appImage(
                image,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                semanticLabel: banner.imageLabel,
                errorBuilder: (_, _, _) => ColoredBox(color: banner.colors.first),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            banner.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTypography.display,
                              fontSize: AppTextSize.card,
                              fontWeight: FontWeight.w600,
                              color: AppColors.navy900,
                              height: 1.25,
                            ),
                          ),
                          if (banner.subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              banner.subtitle!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: AppTextSize.helper, color: AppColors.textBody, height: 1.35),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (banner.ctaLabel != null && action != null) ...[
                      const SizedBox(width: AppSpacing.md),
                      _Cta(label: banner.ctaLabel!, onTap: () => action(context), filled: true),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(colors: banner.colors)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                banner.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: AppTextSize.card, fontWeight: FontWeight.w700, color: AppColors.surface, height: 1.25),
              ),
              if (banner.subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  banner.subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: AppTextSize.helper, color: AppColors.surface.withValues(alpha: 0.92), height: 1.35),
                ),
              ],
              if (banner.ctaLabel != null && action != null) ...[
                const SizedBox(height: AppSpacing.md),
                _Cta(label: banner.ctaLabel!, onTap: () => action(context), filled: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A banner's button: Castilla Deep on the white card, white on a coloured one.
class _Cta extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;
  const _Cta({required this.label, required this.onTap, required this.filled});

  @override
  Widget build(BuildContext context) {
    final ink = filled ? AppColors.surface : AppColors.navy900;
    return Material(
      color: filled ? AppColors.navy900 : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: TextStyle(fontSize: AppTextSize.helper, fontWeight: FontWeight.w700, color: ink)),
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 16, color: ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
