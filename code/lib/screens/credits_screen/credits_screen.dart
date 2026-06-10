import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../conquer_ui/colors.dart';
import '../../conquer_ui/button.dart';
import '../../conquer_ui/fonts.dart';
import '../../conquer_ui/old_tv_effect.dart';
import '../../conquer_ui/routes.dart';
import '../../conquer_ui/scrollable_screen.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeOutOnExit(
      child: Scaffold(
        backgroundColor: ConquerColors.backgroundBlue,
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        floatingActionButton: _buildBackButton(context),
        body: Stack(children: [_buildContent(), const OldTvEffect()]),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;
    final buttonSize = isSmartphone ? 44.0 : 60.0;
    final iconSize = isSmartphone ? 20.0 : 24.0;
    final buttonPadding = isSmartphone ? 12.0 : 16.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: buttonPadding),
      child: PrimaryButton(
        onPressed: () {
          Navigator.pop(context);
        },
        width: buttonSize,
        height: buttonSize,
        child: Icon(Icons.arrow_back, color: Colors.white, size: iconSize),
      ),
    );
  }

  Widget _buildContent() {
    return ScrollableScreen(
      controller: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Text('Credits', style: ConquerFonts.screenTitle)),
          const SizedBox(height: 40),
          _buildDevelopersSection(),
          const SizedBox(height: 40),
          _buildAssetsSection(),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildDevelopersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Developers', style: ConquerFonts.sectionTitle),
        const SizedBox(height: 16),
        Card(
          color: Colors.black.withValues(alpha: 0.2),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Icon(Icons.code, color: ConquerColors.primaryGreen),
                const SizedBox(width: 12),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () =>
                              _launchUrl('https://github.com/simon-gardier/'),
                          child: Text(
                            'Simon Gardier',
                            style: ConquerFonts.fieldLabel.copyWith(
                              decoration: TextDecoration.underline,
                              decorationColor: ConquerColors.primaryGreen,
                            ),
                          ),
                        ),
                        Text(
                          ', Lei Yang, Marzouk Ouro-Gomma',
                          style: ConquerFonts.fieldLabel,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssetsSection() {
    const assets = [
      _AssetLink(
        name: '32x32 Pixel Art Dice',
        url: 'https://jaytwo-games.itch.io/32x32-pixel-dice',
      ),
      _AssetLink(
        name: 'Cyberpunk Character Portraits',
        url:
            'https://the-outlander.itch.io/free-pixel-art-cyberpunk-character-portraits-pack',
      ),
      _AssetLink(
        name: 'Shapeforms Audio Free SFX',
        url: 'https://shapeforms.itch.io/shapeforms-audio-free-sfx',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Assets', style: ConquerFonts.sectionTitle),
        const SizedBox(height: 16),
        Card(
          color: Colors.black.withValues(alpha: 0.2),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...assets.map((asset) => _buildAssetLinkTile(asset)),
                const SizedBox(height: 8),
                Text(
                  'Other assets were created with Nano Banana.',
                  style: ConquerFonts.labelSmall.copyWith(
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssetLinkTile(_AssetLink asset) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: InkWell(
        onTap: () => _launchUrl(asset.url),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  asset.name,
                  style: ConquerFonts.labelSmall.copyWith(
                    color: Colors.white,
                    decoration: TextDecoration.underline,
                    decorationColor: ConquerColors.primaryGreen,
                  ),
                ),
              ),
              const Icon(
                Icons.open_in_new,
                color: ConquerColors.primaryGreen,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _AssetLink {
  const _AssetLink({required this.name, required this.url});
  final String name;
  final String url;
}
