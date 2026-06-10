import 'package:flutter/material.dart';

import 'button.dart';
import 'colors.dart';
import 'fonts.dart';

enum PopupTheme { success, error, settings, info }

typedef _PopupConfig = ({
  Color primaryColor,
  Color backgroundColor,
  bool showOverlay,
  IconData icon,
  Color iconColor,
});

const _themeConfigs = <PopupTheme, _PopupConfig>{
  PopupTheme.success: (
    primaryColor: ConquerColors.primaryGreen,
    backgroundColor: ConquerColors.backgroundBlue,
    showOverlay: true,
    icon: Icons.check_circle_outline,
    iconColor: ConquerColors.primaryGreen,
  ),
  PopupTheme.error: (
    primaryColor: ConquerColors.primaryRed,
    backgroundColor: ConquerColors.backgroundBlue,
    showOverlay: true,
    icon: Icons.warning_amber_rounded,
    iconColor: ConquerColors.primaryRed,
  ),
  PopupTheme.settings: (
    primaryColor: ConquerColors.cardBorder,
    backgroundColor: ConquerColors.black,
    showOverlay: false,
    icon: Icons.settings,
    iconColor: ConquerColors.primaryOrange,
  ),
  PopupTheme.info: (
    primaryColor: ConquerColors.cardBorder,
    backgroundColor: ConquerColors.black,
    showOverlay: false,
    icon: Icons.question_mark,
    iconColor: ConquerColors.primaryOrange,
  ),
};

const _closeIcon = Icon(Icons.close, color: Colors.white, size: 18);

Future<T?> _showAnimatedDialog<T>({
  required BuildContext context,
  required Widget child,
  bool barrierDismissible = true,
  Duration transitionDuration = const Duration(milliseconds: 200),
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: '',
    barrierColor: ConquerColors.blackBarrier,
    transitionDuration: transitionDuration,
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (_, animation, __, ___) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      );
      return ScaleTransition(
        scale: curved,
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

class _PopupHeader extends StatelessWidget {
  const _PopupHeader({
    required this.icon,
    required this.title,
    this.iconColor = Colors.white,
    this.isSmartphone = false,
  });
  final IconData icon;
  final String title;
  final Color iconColor;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: iconColor, size: isSmartphone ? 18 : 24),
      SizedBox(width: isSmartphone ? 8 : 12),
      Expanded(
        child: Text(
          title,
          style: ConquerFonts.sectionTitle.copyWith(
            color: Colors.white,
            fontSize: isSmartphone ? 14 : 18,
          ),
        ),
      ),
    ],
  );
}

class _PopupContainer extends StatelessWidget {
  const _PopupContainer({
    required this.child,
    required this.borderColor,
    this.backgroundColor = ConquerColors.black,
    this.showColoredOverlay = false,
    this.overlayColor,
    this.borderWidth = 2.0,
    this.borderRadius = 12.0,
    this.minWidth = 280.0,
    this.onClose,
    this.closeButtonBuilder,
  });

  final Widget child;
  final Color borderColor;
  final Color backgroundColor;
  final bool showColoredOverlay;
  final Color? overlayColor;
  final double borderWidth;
  final double borderRadius;
  final double minWidth;
  final VoidCallback? onClose;
  final Widget Function(VoidCallback onPressed)? closeButtonBuilder;

  @override
  Widget build(BuildContext context) {
    final effectiveOverlayColor = overlayColor ?? borderColor;
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              constraints: BoxConstraints(maxWidth: 400, minWidth: minWidth),
              margin: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(color: borderColor, width: borderWidth),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: showColoredOverlay
                      ? effectiveOverlayColor.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(borderRadius - 2),
                ),
                child: child,
              ),
            ),
            if (onClose != null)
              Positioned(
                top: 4,
                right: 4,
                child:
                    closeButtonBuilder?.call(onClose!) ??
                    ErrorButton(
                      onPressed: onClose!,
                      width: 40,
                      height: 40,
                      child: _closeIcon,
                    ),
              ),
          ],
        ),
      ),
    );
  }
}

void showPopup(BuildContext context, String message, PopupTheme theme) {
  _showAnimatedDialog(
    context: context,
    child: _Popup(message: message, theme: theme),
  );
}

void showErrorPopup(BuildContext context, String message) {
  showPopup(context, message, PopupTheme.error);
}

void showSettingsPopup(BuildContext context) {
  _showAnimatedDialog(context: context, child: const _SettingsPopup());
}

Future<void> showDicePopup(BuildContext context, Widget child) {
  return _showAnimatedDialog(
    context: context,
    child: _DicePopup(child: child),
  );
}

class _DicePopup extends StatelessWidget {
  const _DicePopup({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _PopupContainer(
      borderColor: ConquerColors.cardBorder,
      onClose: () => Navigator.of(context).pop(),
      child: child,
    );
  }
}

Future<void> showGameOverPopup(
  BuildContext context, {
  required String winnerName,
  required String winnerAvatarPath,
  required Color winnerColor,
  required String reason,
}) {
  return _showAnimatedDialog(
    context: context,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 300),
    child: _GameOverPopup(
      winnerName: winnerName,
      winnerAvatarPath: winnerAvatarPath,
      winnerColor: winnerColor,
      reason: reason,
    ),
  );
}

class _GameOverPopup extends StatelessWidget {
  const _GameOverPopup({
    required this.winnerName,
    required this.winnerAvatarPath,
    required this.winnerColor,
    required this.reason,
  });

  final String winnerName;
  final String winnerAvatarPath;
  final Color winnerColor;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;

    final titleFontSize = isSmartphone ? 16.0 : 24.0;
    final reasonFontSize = isSmartphone ? 10.0 : 12.0;
    final avatarRadius = isSmartphone ? 32.0 : 48.0;
    final avatarBorderWidth = isSmartphone ? 3.0 : 4.0;
    final buttonHeight = isSmartphone ? 40.0 : 50.0;
    final spacingSmall = isSmartphone ? 6.0 : 12.0;
    final spacingLarge = isSmartphone ? 16.0 : 24.0;

    return _PopupContainer(
      borderColor: ConquerColors.cardBorder,
      backgroundColor: ConquerColors.black,
      showColoredOverlay: false,
      borderWidth: 2,
      borderRadius: isSmartphone ? 12 : 16,
      minWidth: isSmartphone ? 260 : 300,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: winnerColor,
                          width: avatarBorderWidth,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: avatarRadius,
                        backgroundImage: AssetImage(winnerAvatarPath),
                      ),
                    ),
                    SizedBox(height: spacingSmall),
                    Text(
                      '$winnerName has won!',
                      style: ConquerFonts.screenTitle.copyWith(
                        fontSize: titleFontSize,
                        letterSpacing: isSmartphone ? 1 : 2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: spacingSmall),
                    Text(
                      reason,
                      style: ConquerFonts.fieldLabel.copyWith(
                        fontSize: reasonFontSize,
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: spacingLarge),
                  ],
                ),
              ),
            ),
            SizedBox(height: spacingLarge),
            PrimaryButton(
              text: 'Return to Menu',
              onPressed: () =>
                  Navigator.of(context).popUntil(ModalRoute.withName('/')),
              width: double.infinity,
              height: buttonHeight,
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> showLeaveGamePopup(BuildContext context) async {
  final result = await _showAnimatedDialog<bool>(
    context: context,
    child: const _LeaveGamePopup(),
  );
  return result ?? false;
}

class _SettingsPopup extends StatelessWidget {
  const _SettingsPopup();

  @override
  Widget build(BuildContext context) {
    return _PopupContainer(
      borderColor: ConquerColors.cardBorder,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _PopupHeader(
            icon: Icons.settings,
            title: 'Settings',
            iconColor: ConquerColors.primaryOrange,
          ),
          const SizedBox(height: 20),
          ErrorButton(
            text: 'Leave Game',
            onPressed: () =>
                Navigator.of(context).popUntil(ModalRoute.withName('/')),
            width: double.infinity,
            height: 50,
          ),
        ],
      ),
    );
  }
}

class _LeaveGamePopup extends StatelessWidget {
  const _LeaveGamePopup();

  @override
  Widget build(BuildContext context) {
    return _PopupContainer(
      borderColor: ConquerColors.cardBorder,
      onClose: () => Navigator.of(context).pop(false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Leave Game?\nProgress will be lost.',
            style: ConquerFonts.fieldLabel,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  text: 'Stay',
                  onPressed: () => Navigator.of(context).pop(false),
                  height: 50,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ErrorButton(
                  text: 'Leave',
                  onPressed: () => Navigator.of(context).pop(true),
                  height: 50,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> showHelpPopup(BuildContext context, Widget child) {
  return _showAnimatedDialog(
    context: context,
    child: _HelpPopup(child: child),
  );
}

class _HelpPopup extends StatelessWidget {
  const _HelpPopup({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _PopupContainer(
      borderColor: ConquerColors.cardBorder,
      onClose: () => Navigator.of(context).pop(),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 400),
        child: SingleChildScrollView(child: child),
      ),
    );
  }
}

Future<void> showCardsPopup(
  BuildContext context,
  Widget child,
  String playerName,
) {
  return _showAnimatedDialog(
    context: context,
    child: _CardsPopup(playerName: playerName, child: child),
  );
}

class _CardsPopup extends StatelessWidget {
  const _CardsPopup({required this.child, required this.playerName});
  final Widget child;
  final String playerName;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;
    final closeButtonSize = isSmartphone ? 32.0 : 40.0;
    final spacing = isSmartphone ? 12.0 : 20.0;

    return _PopupContainer(
      borderColor: ConquerColors.cardBorder,
      onClose: () => Navigator.of(context).pop(),
      closeButtonBuilder: (onPressed) => PrimaryButton(
        onPressed: onPressed,
        width: closeButtonSize,
        height: closeButtonSize,
        color: ConquerColors.primaryRed,
        shadowColor: ConquerColors.secondaryRed,
        child: Icon(
          Icons.close,
          color: Colors.white,
          size: isSmartphone ? 14 : 18,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PopupHeader(
            icon: Icons.style,
            title: 'Cards ($playerName)',
            isSmartphone: isSmartphone,
          ),
          SizedBox(height: spacing),
          child,
        ],
      ),
    );
  }
}

class _Popup extends StatelessWidget {
  const _Popup({required this.message, required this.theme});
  final String message;
  final PopupTheme theme;

  _PopupConfig get _config => _themeConfigs[theme]!;

  @override
  Widget build(BuildContext context) {
    return _PopupContainer(
      borderColor: _config.primaryColor,
      backgroundColor: _config.backgroundColor,
      showColoredOverlay: _config.showOverlay,
      onClose: () => Navigator.of(context).pop(),
      closeButtonBuilder: (onPressed) =>
          _CloseButton(onPressed: onPressed, theme: theme),
      child: Row(
        children: [
          Icon(_config.icon, color: _config.iconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: ConquerFonts.fieldLabel.copyWith(
                fontStyle: FontStyle.normal,
                fontWeight: FontWeight.normal,
                letterSpacing: 0.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onPressed, required this.theme});
  final VoidCallback onPressed;
  final PopupTheme theme;

  @override
  Widget build(BuildContext context) {
    return theme == PopupTheme.success
        ? PrimaryButton(
            onPressed: onPressed,
            width: 40,
            height: 40,
            child: _closeIcon,
          )
        : ErrorButton(
            onPressed: onPressed,
            width: 40,
            height: 40,
            child: _closeIcon,
          );
  }
}
