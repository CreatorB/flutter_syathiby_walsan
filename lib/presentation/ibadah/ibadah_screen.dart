import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:go_router/go_router.dart';
import 'package:muslim_core/muslim_core.dart';
import 'package:rabbaanii_portal/presentation/home/menu_home.dart';
import 'package:rabbaanii_portal/presentation/webview/chrome_safari_browser.dart';
import 'package:rabbaanii_portal/res/strings.dart';
import 'package:rabbaanii_portal/routing/app_router.dart';
import 'package:responsive_grid/responsive_grid.dart';
import 'package:url_launcher/url_launcher.dart';

class IbadahScreen extends StatelessWidget {
  const IbadahScreen({super.key});

  static const String masjidTerdekatUrl =
      'https://www.google.com/maps/search/?api=1&query=masjid+terdekat';

  @override
  Widget build(BuildContext context) {
    final config = MuslimCoreScope.of(context);
    final tiles = <Widget>[
      ...config.entries.map(
        (entry) => _IbadahTile(
          title: entry.title,
          icon: entry.icon,
          onTap: () => _openMuslimCore(context, config, entry),
        ),
      ),
      ..._menusWalsan(context).map(
        (menu) => _IbadahTile(
          title: menu.title,
          icon: menu.iconData as IconData,
          onTap: menu.onClicked ?? () => context.goNamed(menu.goToRouteName),
        ),
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ibadah',
        ),
      ),
      body: ResponsiveGridRow(
        children: tiles
            .map(
              (tile) => ResponsiveGridCol(
                lg: 2,
                md: 3,
                sm: 3,
                xs: 4,
                child: tile,
              ),
            )
            .toList(),
      ),
    );
  }

  List<MenuGrid> _menusWalsan(BuildContext context) {
    return <MenuGrid>[
      MenuGrid(
        title: 'Masjid Terdekat',
        iconData: Icons.mosque,
        goToRouteName: '',
        onClicked: () => openMasjidTerdekat(context),
      ),
      MenuGrid(
        title: AppConstant.youtubeChannelName,
        iconData: Icons.live_tv,
        goToRouteName: AppRoute.tv.name,
      ),
    ];
  }

  void _openMuslimCore(
    BuildContext context,
    MuslimCoreConfig config,
    MuslimMenuEntry entry,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MuslimCoreNavigator(
          config: config,
          initialRoute: entry.routeId,
          initialExtra: entry.extra,
        ),
      ),
    );
  }

  Future<void> openMasjidTerdekat(BuildContext context) async {
    if (kIsWeb) {
      await launchUrl(
        Uri.parse(masjidTerdekatUrl),
        mode: LaunchMode.externalApplication,
      );
      return;
    }
    final browser = MyChromeSafariBrowser();
    await browser.open(
      url: WebUri(masjidTerdekatUrl),
      settings: ChromeSafariBrowserSettings(
        shareState: CustomTabsShareState.SHARE_STATE_OFF,
        barCollapsingEnabled: true,
      ),
    );
  }
}

class _IbadahTile extends StatelessWidget {
  const _IbadahTile({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: Card(
              elevation: 4,
              color: colors.primaryContainer,
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  color: colors.primary,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: colors.primary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
