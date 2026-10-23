import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/ledger_entry.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// The person's own sentences, newest first (FR-LED-07). Each shows its
/// sentence, the day it was written and the plan saved with it when there is
/// one. Nothing here combines entries: no total, average, longest or count
/// (CON-13), and no screen text says how many there are.
///
/// Deleting one is two steps on the row, no dialog: "Delete" asks, "Delete it"
/// deletes, "Keep it" leaves it (DR-04). Nothing is required; leaving goes back
/// to Settings.
class LedgerScreen extends StatefulWidget {
  const LedgerScreen({
    super.key,
    required this.controller,
    required this.reduceMotion,
    this.migrationPending = false,
  });

  final SessionController controller;
  final bool reduceMotion;

  /// The migration has not completed: say the earlier sentences are still on
  /// the device. A line of text, no control.
  final bool migrationPending;

  /// The entry's own day, like "3 Oct 2026".
  static String dateOf(int createdAtMs) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final d = DateTime.fromMillisecondsSinceEpoch(createdAtMs);
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  late Future<List<LedgerEntry>> _entries = widget.controller.ledgerEntries();

  /// The entry whose delete is being confirmed; null when none.
  String? _asking;

  Future<void> _delete(String id) async {
    await widget.controller.deleteEntry(id);
    if (!mounted) return;
    setState(() {
      _asking = null;
      _entries = widget.controller.ledgerEntries();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SessionFrame(
      reduceMotion: widget.reduceMotion,
      child: FutureBuilder<List<LedgerEntry>>(
        future: _entries,
        builder: (context, snapshot) {
          // Date order, newest first, whatever order the store keeps them in.
          final entries = [...?snapshot.data]..sort((a, b) {
              final byDate = b.createdAtMs.compareTo(a.createdAtMs);
              return byDate != 0 ? byDate : b.id.compareTo(a.id);
            });
          return ListView(
            padding: const EdgeInsets.fromLTRB(32, 12, 32, 32),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SpecControl(
                  id: 'ledger.back',
                  child: TextLink(
                    label: Copy.ledgerBack.text,
                    onTap: () => widget.controller.exit(),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(Copy.ledgerTitle.text, style: t.displaySmall),
              if (widget.migrationPending) ...[
                const SizedBox(height: 12),
                Text(
                  Copy.settingsMigration.text,
                  style: t.bodyMedium?.copyWith(color: Palette.neutral.textDim),
                ),
              ],
              const SizedBox(height: 24),
              if (snapshot.hasData && entries.isEmpty)
                Text(Copy.ledgerEmpty.text, style: t.bodyLarge),
              for (final e in entries) _row(context, e),
            ],
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, LedgerEntry e) {
    final t = Theme.of(context).textTheme;
    const p = Palette.neutral;
    final plan = e.planSnapshot.trim();
    return Padding(
      key: ValueKey(e.id),
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LedgerScreen.dateOf(e.createdAtMs),
            style: t.bodyMedium?.copyWith(color: p.textDim),
          ),
          const SizedBox(height: 6),
          Text(e.text, style: t.titleLarge),
          if (plan.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              Copy.ledgerPlan.text.replaceFirst('{plan}', plan),
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
          ],
          const SizedBox(height: 4),
          if (_asking == e.id) ...[
            Text(
              Copy.ledgerDeleteAsk.text,
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
            const SizedBox(height: 8),
            SpecControl(
              id: 'ledger.deleteKeep',
              child: PrimaryButton(
                label: Copy.ledgerDeleteKeep.text,
                onTap: () => setState(() => _asking = null),
              ),
            ),
            SpecControl(
              id: 'ledger.deleteConfirm',
              child: TextLink(
                label: Copy.ledgerDeleteConfirm.text,
                onTap: () => _delete(e.id),
              ),
            ),
          ] else
            Align(
              alignment: Alignment.centerLeft,
              child: SpecControl(
                id: 'ledger.delete',
                child: TextLink(
                  label: Copy.ledgerDelete.text,
                  onTap: () => setState(() => _asking = e.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
