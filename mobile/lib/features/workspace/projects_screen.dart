import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';

/// G1 Projets
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<dynamic> _projects = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await apiClient.dio.get('/projects');
      if (mounted) setState(() => _projects = (res.data as List?) ?? []);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Projets')),
      body: _projects.isEmpty
          ? Center(child: Text('Aucun projet pour l instant.', style: TextStyle(color: c.text2)))
          : ListView.builder(
              itemCount: _projects.length,
              itemBuilder: (_, i) {
                final p = _projects[i] as Map<String, dynamic>;
                return ListTile(
                  title: Text((p['name'] as String?) ?? ''),
                  subtitle: Text((p['description'] as String?) ?? ''),
                );
              },
            ),
    );
  }
}
