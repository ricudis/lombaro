/// Theme toggle widget for switching between light, dark, and system themes

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/theme_service.dart';

// Provider for theme service
final themeServiceProvider = ChangeNotifierProvider<ThemeService>((ref) {
  return ThemeService();
});

/// Widget for toggling between light, dark, and system themes
class ThemeToggleWidget extends ConsumerWidget {
  final bool showLabel;
  final IconData? customIcon;
  
  const ThemeToggleWidget({
    super.key,
    this.showLabel = false,
    this.customIcon,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeService = ref.watch(themeServiceProvider);
    
    return PopupMenuButton<ThemeMode>(
      icon: Icon(customIcon ?? Icons.brightness_6),
      tooltip: 'Change theme',
      onSelected: (ThemeMode mode) async {
        await themeService.setThemeMode(mode);
        // Provide haptic feedback
        if (themeService.useHapticFeedback) {
          HapticFeedback.lightImpact();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: ThemeMode.system,
          child: Row(
            children: [
              const Icon(Icons.settings_system_daydream),
              if (showLabel) ...[
                const SizedBox(width: 8),
                const Text('System'),
              ],
            ],
          ),
        ),
        PopupMenuItem(
          value: ThemeMode.light,
          child: Row(
            children: [
              const Icon(Icons.wb_sunny),
              if (showLabel) ...[
                const SizedBox(width: 8),
                const Text('Light'),
              ],
            ],
          ),
        ),
        PopupMenuItem(
          value: ThemeMode.dark,
          child: Row(
            children: [
              const Icon(Icons.nightlight_round),
              if (showLabel) ...[
                const SizedBox(width: 8),
                const Text('Dark'),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Settings widget for theme and accessibility preferences
class ThemeSettingsWidget extends ConsumerWidget {
  const ThemeSettingsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeService = ref.watch(themeServiceProvider);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.palette),
                const SizedBox(width: 8),
                const Text(
                  'Theme & Accessibility',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Theme mode selection
            ListTile(
              leading: const Icon(Icons.brightness_6),
              title: const Text('Theme Mode'),
              subtitle: Text(_getThemeModeText(themeService.themeMode)),
              trailing: ThemeToggleWidget(showLabel: false),
            ),
            
            // Haptic feedback toggle
            SwitchListTile(
              secondary: const Icon(Icons.vibration),
              title: const Text('Haptic Feedback'),
              subtitle: const Text('Provide tactile feedback for interactions'),
              value: themeService.useHapticFeedback,
              onChanged: (value) async {
                await themeService.toggleHapticFeedback();
                if (themeService.useHapticFeedback) {
                  HapticFeedback.lightImpact();
                }
              },
            ),
            
            // Animations toggle
            SwitchListTile(
              secondary: const Icon(Icons.animation),
              title: const Text('Animations'),
              subtitle: const Text('Enable smooth transitions and animations'),
              value: themeService.useAnimations,
              onChanged: (value) async {
                await themeService.toggleAnimations();
                if (themeService.useHapticFeedback) {
                  HapticFeedback.lightImpact();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
  
  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Follow system setting';
      case ThemeMode.light:
        return 'Light theme';
      case ThemeMode.dark:
        return 'Dark theme';
    }
  }
}

/// Quick theme toggle button for app bar
class QuickThemeToggle extends ConsumerWidget {
  const QuickThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeService = ref.watch(themeServiceProvider);
    
    return IconButton(
      icon: _getThemeIcon(themeService.themeMode),
      onPressed: () async {
        // Cycle through themes: system -> light -> dark -> system
        ThemeMode nextMode;
        switch (themeService.themeMode) {
          case ThemeMode.system:
            nextMode = ThemeMode.light;
            break;
          case ThemeMode.light:
            nextMode = ThemeMode.dark;
            break;
          case ThemeMode.dark:
            nextMode = ThemeMode.system;
            break;
        }
        
        await themeService.setThemeMode(nextMode);
        if (themeService.useHapticFeedback) {
          HapticFeedback.lightImpact();
        }
      },
      tooltip: 'Toggle theme (${_getThemeModeText(themeService.themeMode)})',
    );
  }
  
  Icon _getThemeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return const Icon(Icons.settings_system_daydream);
      case ThemeMode.light:
        return const Icon(Icons.wb_sunny);
      case ThemeMode.dark:
        return const Icon(Icons.nightlight_round);
    }
  }
  
  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }
}

/// Animated theme toggle with smooth transitions
class AnimatedThemeToggle extends ConsumerStatefulWidget {
  const AnimatedThemeToggle({super.key});

  @override
  ConsumerState<AnimatedThemeToggle> createState() => _AnimatedThemeToggleState();
}

class _AnimatedThemeToggleState extends ConsumerState<AnimatedThemeToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final themeService = ref.watch(themeServiceProvider);
    
    return AnimatedBuilder(
      animation: _rotationAnimation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _rotationAnimation.value * 2 * 3.14159,
          child: IconButton(
            icon: _getThemeIcon(themeService.themeMode),
            onPressed: () async {
              _controller.forward().then((_) => _controller.reset());
              
              // Cycle through themes
              ThemeMode nextMode;
              switch (themeService.themeMode) {
                case ThemeMode.system:
                  nextMode = ThemeMode.light;
                  break;
                case ThemeMode.light:
                  nextMode = ThemeMode.dark;
                  break;
                case ThemeMode.dark:
                  nextMode = ThemeMode.system;
                  break;
              }
              
                             await themeService.setThemeMode(nextMode);
               if (themeService.useHapticFeedback) {
                 HapticFeedback.lightImpact();
               }
            },
            tooltip: 'Toggle theme (${_getThemeModeText(themeService.themeMode)})',
          ),
        );
      },
    );
  }
  
  Icon _getThemeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return const Icon(Icons.settings_system_daydream);
      case ThemeMode.light:
        return const Icon(Icons.wb_sunny);
      case ThemeMode.dark:
        return const Icon(Icons.nightlight_round);
    }
  }
  
  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }
}
