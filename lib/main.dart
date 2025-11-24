import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'repos/shared_prefs_repo.dart';
import 'repos/file_repo.dart';
import 'repos/sqlite_repo.dart';
import 'viewmodels/task_viewmodel.dart';
import 'ui/task_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyTasks (3 persistence)',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('MyTasks'),
          bottom: const TabBar(tabs: [
            Tab(text: 'SharedPrefs'),
            Tab(text: 'File JSON'),
            Tab(text: 'SQLite'),
          ]),
        ),
        body: TabBarView(children: [
          ChangeNotifierProvider(
            create: (_) => TaskViewModel(repository: SharedPrefsTaskRepository()),
            child: const TaskPage(title: 'SharedPrefs'),
          ),
          ChangeNotifierProvider(
            create: (_) => TaskViewModel(repository: FileTaskRepository()),
            child: const TaskPage(title: 'File JSON'),
          ),
          ChangeNotifierProvider(
            create: (_) => TaskViewModel(repository: SqliteTaskRepository()),
            child: const TaskPage(title: 'SQLite'),
          ),
        ]),
      ),
    );
  }
}
