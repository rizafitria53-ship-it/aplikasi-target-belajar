import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/target.dart';

class TargetService {
  static const String _key = 'learning_targets';

  Future<List<Target>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Target.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<Target> targets) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(targets.map((target) => target.toJson()).toList()),
    );
  }

  Future<void> add(Target target) async {
    final items = await getAll();
    items.insert(0, target);
    await _save(items);
  }

  Future<void> update(Target target) async {
    final items = await getAll();
    final index = items.indexWhere((item) => item.id == target.id);
    if (index != -1) {
      items[index] = target;
      await _save(items);
    }
  }

  Future<void> delete(String id) async {
    final items = await getAll();
    items.removeWhere((item) => item.id == id);
    await _save(items);
  }

  Future<void> toggleComplete(Target target) async {
    target.isCompleted = !target.isCompleted;
    await update(target);
  }
}
