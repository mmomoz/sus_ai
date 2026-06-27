import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class BottomAction {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool outlined;

  const BottomAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.outlined = false,
  });
}

class AccessibleBottomActions extends StatelessWidget {
  final List<BottomAction> actions;

  const AccessibleBottomActions({super.key, required this.actions});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      decoration: const BoxDecoration(
        color: AppColors.backgroundWarm,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: actions.map(_buildAction).toList(),
      ),
    );
  }

  Widget _buildAction(BottomAction action) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: action.onTap,
        child: Container(
          width: double.infinity,
          height: 68,
          decoration: BoxDecoration(
            color: action.outlined ? Colors.transparent : action.color,
            border: action.outlined ? Border.all(color: action.color, width: 2.5) : null,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(action.icon, color: action.outlined ? action.color : Colors.white, size: 26),
              const SizedBox(width: 12),
              Text(
                action.label,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: action.outlined ? action.color : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
