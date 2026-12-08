import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() => runApp(const AndroidFlowApp());

class AndroidFlowApp extends StatelessWidget {
  const AndroidFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AndroidFlow',
      theme: ThemeData(
        useMaterial3: false, // Enforces Material 2 design specs
        primarySwatch: Colors.indigo,
        accentColor: Colors.tealAccent,
      ),
      home: const BuilderWorkspace(),
    );
  }
}

class BuilderWorkspace extends StatefulWidget {
  const BuilderWorkspace({super.key});

  @override
  State<BuilderWorkspace> createState() => _BuilderWorkspaceState();
}

class _BuilderWorkspaceState extends State<BuilderWorkspace> {
  final TextEditingController _promptController = TextEditingController();
  String _buildStatus = 'Ready to generate Material 2 Android app.';

  Future<void> _generateApp() async {
    setState(() => _buildStatus = 'Synthesizing NovaFlow graph & M2 UI...');
    
    final response = await http.post(
      Uri.parse('http://localhost:8080/api/v1/build'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'prompt': _promptController.text, 'design_system': 'material2'}),
    );

    if (response.statusCode == 200) {
      setState(() => _buildStatus = 'APK & .datflow compiled: ${response.body}');
    } else {
      setState(() => _buildStatus = 'Build failed (${response.statusCode})');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AndroidFlow — NovaFlow AI Builder')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _promptController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Describe your Android app & dataflows',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            RaisedButton(
              color: Colors.indigo,
              textColor: Colors.white,
              onPressed: _generateApp,
              child: const Text('BUILD ANDROID APP'),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(_buildStatus),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
