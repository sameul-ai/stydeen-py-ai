import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';

/// G6 Souvenirs
class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  List<dynamic> _memories = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await apiClient.dio.get('/memories');
      if (mounted) setState(() => _memories = (res.data as List?) ?? []);
    } catch (_) {}
  }

  Future<void> _deleteOne(String id) async {
    await apiClient.dio.delete('/memories/$id');
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Souvenirs')),
      body: _memories.isEmpty
          ? Center(child: Text('Aucun souvenir enregistre.', style: TextStyle(color: c.text2)))
          : ListView.builder(
              itemCount: _memories.length,
              itemBuilder: (_, i) {
                final m = _memories[i] as Map<String, dynamic>;
                return ListTile(
                  title: Text((m['text'] as String?) ?? ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteOne(m['id'] as String),
                  ),
                );
              },
            ),
    );
  }
}
