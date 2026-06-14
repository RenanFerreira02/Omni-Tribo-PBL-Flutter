import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/alerts_repository.dart';
import '../repositories/user_repository.dart';
import '../screens/notifications_screen.dart';
import '../theme/app_colors.dart';

class OmniTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final bool darkBackground;

  const OmniTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.darkBackground = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final bg = darkBackground ? greenDark : Colors.white;
    final fg = darkBackground ? Colors.white : ink;
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final naoLidos = context.select<AlertsRepository, int>((r) => r.naoLidos);
    final initials = context.select<UserRepository, String>((r) {
      final words = r.profile.name.split(' ');
      return words.take(2).map((w) => w.isNotEmpty ? w[0] : '').join('');
    });

    return Material(
      color: bg,
      child: SizedBox(
        height: kToolbarHeight + statusBarHeight,
        child: Padding(
          padding: EdgeInsets.only(top: statusBarHeight, left: 4, right: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: onBack != null
                    ? IconButton(
                        onPressed: onBack,
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.arrow_back, color: fg),
                      )
                    : Center(
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: greenLight,
                            shape: BoxShape.circle,
                            border: Border.all(color: greenPrimary, width: 1.5),
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: fg,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
              SizedBox(
                width: 44,
                height: 44,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.notifications_outlined, color: fg, size: 24),
                      if (naoLidos > 0)
                        Positioned(
                          top: 8,
                          right: 7,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                            decoration: BoxDecoration(
                              color: coral,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: bg, width: 1.5),
                            ),
                            child: Text(
                              naoLidos > 9 ? '9+' : '$naoLidos',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: greenLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: greenPrimary, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: greenDark,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
