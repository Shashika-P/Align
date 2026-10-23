import '../../core/settings.dart';
import '../../domain/cue_service.dart';

/// What the Settings screen needs besides the session controller: the stored
/// preferences, the daily reminder, and whether the v3 to v4 migration left the
/// person's earlier sentences unmoved. Built once at the composition root.
class SettingsDeps {
  const SettingsDeps({
    required this.settings,
    required this.cue,
    this.migrationPending = false,
  });

  final Settings settings;
  final CueService cue;

  /// True when the migration has not completed, so Settings and the Ledger
  /// screen say the earlier sentences are still on the device.
  final bool migrationPending;
}
