import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/task_viewmodel.dart';
import '../models/task.dart';

class TaskPage extends StatefulWidget {
  final String title;
  const TaskPage({super.key, required this.title});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<TaskViewModel>();
      vm.load();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTask() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<TaskViewModel>().add(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskViewModel>();

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'Nova tarefa',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onSubmitted: (_) => _addTask(),
                textInputAction: TextInputAction.done,
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: _addTask, child: const Text('Adicionar')),
          ]),
          const SizedBox(height: 12),
          if (vm.loading) const Center(child: CircularProgressIndicator()),
          if (vm.error.isNotEmpty) Text('Erro: \${vm.error}', style: const TextStyle(color: Colors.red)),
          Expanded(
            child: vm.tasks.isEmpty
                ? const Center(child: Text('Nenhuma tarefa'))
                : ListView.separated(
                    itemCount: vm.tasks.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final t = vm.tasks[index];
                      return ListTile(
                        leading: Checkbox(
                          value: t.done,
                          onChanged: (_) => vm.toggle(t),
                        ),
                        title: Text(
                          t.title,
                          style: TextStyle(decoration: t.done ? TextDecoration.lineThrough : null),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => vm.remove(t),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
