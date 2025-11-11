# Dark Mode Toggle Implementation Plan

## Information Gathered
- The settings screen currently has a basic dark mode toggle that switches between light and dark themes.
- The theme provider saves the theme as a boolean in SharedPreferences.
- The app supports light and dark themes defined in AppTheme.
- To improve the implementation, we can add a system theme option and change the UI to a dropdown for better UX.

## Plan
- [x] Update `theme_provider.dart` to support ThemeMode.system and save/load theme mode as string instead of boolean.
- [x] Modify `settings_screen.dart` to replace the SwitchListTile with a ListTile containing a DropdownButton for light, dark, and system options.

## Dependent Files to be edited
- `lib/core/providers/theme_provider.dart`
- `lib/features/settings/presentation/screens/settings_screen.dart`

## Followup steps
- [ ] Test theme switching for all three modes (light, dark, system).
- [ ] Verify persistence across app restarts.
- [ ] Ensure proper theme application in MaterialApp.
