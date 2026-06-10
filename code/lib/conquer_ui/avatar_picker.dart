import 'package:flutter/material.dart';

import 'colors.dart';
import 'fonts.dart';
import '../model/player/player.dart';

Future<int?> showAvatarPicker(BuildContext context, int currentAvatar) {
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: ConquerColors.backgroundBlue,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => AvatarPickerSheet(
      currentAvatar: currentAvatar,
      onSelected: (avatar) => Navigator.pop(context, avatar),
    ),
  );
}

class AvatarPickerSheet extends StatelessWidget {
  const AvatarPickerSheet({
    super.key,
    required this.currentAvatar,
    required this.onSelected,
  });

  final int currentAvatar;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Select Avatar', style: ConquerFonts.sectionTitle),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: List.generate(Player.totalAvatars, (index) {
              final isSelected = index == currentAvatar;
              return GestureDetector(
                onTap: () => onSelected(index),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(
                            color: ConquerColors.primaryGreen,
                            width: 3,
                          )
                        : null,
                  ),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage(Player.getAvatarPath(index)),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
