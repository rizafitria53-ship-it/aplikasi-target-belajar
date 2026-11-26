import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/target.dart';
import '../services/target_service.dart';
import '../services/session_service.dart';
import '../widgets/target_card.dart';
import '../widgets/target_form_dialog.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _targetService = TargetService();
  final _sessionService = SessionService();
  List<Target> _targets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTargets();
  }

  Future<void> _loadTargets() async {
    final items = await _targetService.getAll();
    if (!mounted) return;
    setState(() {
      _targets = items;
      _loading = false;
    });
  }

  int get _completed => _targets.where((item) => item.isCompleted).length;
  int get _pending => _targets.length - _completed;
  double get _progress => _targets.isEmpty ? 0 : _completed / _targets.length;

  Future<void> _openForm({Target? target}) async {
    final result = await showDialog<Target>(
      context: context,
      builder: (_) => TargetFormDialog(target: target),
    );
    if (result == null) return;
    if (target == null) {
      await _targetService.add(result);
    } else {
      await _targetService.update(result);
    }
    await _loadTargets();
  }

  Future<void> _toggle(Target target) async {
    await _targetService.toggleComplete(target);
    await _loadTargets();
  }

  Future<void> _delete(Target target) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus target?'),
        content: Text('Target "${target.title}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _targetService.delete(target.id);
      await _loadTargets();
    }
  }

  Future<void> _logout() async {
    await _sessionService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (_progress * 100).round();
    return Scaffold(
      appBar: AppBar(
        title: const Text('TargetBelajar',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Target'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadTargets,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            Text('Halo, ${widget.userName} 👋',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Siap mencapai target belajar hari ini?',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                )),
            const SizedBox(height: 22),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text('Ringkasan progres',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                        ),
                        Text('$percent%',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            )),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _StatItem(label: 'Total target', value: '${_targets.length}',
                            icon: Icons.flag_outlined),
                        _StatItem(label: 'Selesai', value: '$_completed',
                            icon: Icons.check_circle_outline),
                        _StatItem(label: 'Belum selesai', value: '$_pending',
                            icon: Icons.pending_outlined),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: Text('Daftar Target',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
                Text(DateFormat('d MMM yyyy', 'id_ID').format(DateTime.now()),
                    style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_targets.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Icon(Icons.auto_awesome_outlined,
                          size: 48, color: theme.colorScheme.primary),
                      const SizedBox(height: 12),
                      const Text('Belum ada target belajar',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('Tekan tombol Tambah Target untuk membuat target pertamamu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              )
            else
              ..._targets.map((target) => TargetCard(
                    target: target,
                    onToggle: () => _toggle(target),
                    onEdit: () => _openForm(target: target),
                    onDelete: () => _delete(target),
                  )),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatItem(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 5),
          Text(value,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
