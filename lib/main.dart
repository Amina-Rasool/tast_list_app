import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Naya import

import 'firebase_options.dart';
import 'sign_in_screen.dart';
import 'map_screen.dart';
import 'weather_screen.dart';
import 'contact_screen.dart';
import 'custom_button.dart';
import 'task_cubit.dart'; // Jo Cubit file humne banayi

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(
    // Cubit ko poori App mein provide karna
    BlocProvider(
      create: (context) => TaskCubit(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        cardTheme: const CardThemeData(elevation: 2),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return snapshot.hasData ? const TaskListScreen() : const SignInScreen();
        },
      ),
    );
  }
}

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> with WidgetsBindingObserver {
  final TextEditingController _taskController = TextEditingController();
  VideoPlayerController? _videoController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDraftTask();
    _initVideo();
    _setupPushNotifications();
  }

  void _setupPushNotifications() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    String? token = await messaging.getToken();
    print("FCM Token: $token");

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null && mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(message.notification!.title ?? "Notification"),
            content: Text(message.notification!.body ?? ""),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
          ),
        );
      }
    });
  }

  void _initVideo() {
    _videoController = VideoPlayerController.networkUrl(
      Uri.parse('https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'),
    )..initialize().then((_) {
      if (mounted) setState(() { _isInitialized = true; _videoController?.play(); _videoController?.setLooping(true); });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _videoController?.dispose();
    _taskController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _videoController?.pause();
      _saveDraftTask();
    } else if (state == AppLifecycleState.resumed) {
      _videoController?.play();
    }
  }

  void _saveDraftTask() async {
    if (_taskController.text.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('task_draft', _taskController.text);
    }
  }

  void _loadDraftTask() async {
    final prefs = await SharedPreferences.getInstance();
    String? draft = prefs.getString('task_draft');
    if (draft != null && mounted) setState(() => _taskController.text = draft);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Task Manager", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut())],
      ),
      body: Column(
        children: [
          // 1. Video Player Section
          if (_isInitialized)
            SizedBox(
              height: 200,
              width: double.infinity,
              child: AspectRatio(aspectRatio: _videoController!.value.aspectRatio, child: VideoPlayer(_videoController!)),
            ),

          // 2. Input Section
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: InputDecoration(
                      hintText: "Enter new task...",
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Normal Task Add
                IconButton.filled(
                  onPressed: () {
                    context.read<TaskCubit>().addTask(_taskController.text, 'Normal');
                    _taskController.clear();
                  },
                  icon: const Icon(Icons.add),
                ),
                // Urgent Task Add
                IconButton.filled(
                  onPressed: () {
                    context.read<TaskCubit>().addTask(_taskController.text, 'Urgent');
                    _taskController.clear();
                  },
                  icon: const Icon(Icons.bolt),
                  style: IconButton.styleFrom(backgroundColor: Colors.red),
                ),
              ],
            ),
          ),

          // 3. Task List Section (Managed UI)
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('tasks').orderBy('timestamp', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index].data() as Map<String, dynamic>;
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        title: Text(data['title'] ?? ""),
                        subtitle: Text("Priority: ${data['priority']}",
                            style: TextStyle(color: data['priority'] == 'Urgent' ? Colors.red : Colors.blue)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => context.read<TaskCubit>().deleteTask(docs[index].id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // 4. Compact Bottom Navigation Style Buttons
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(child: MyMenuButton(title: "Map", icon: Icons.map, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MapScreen())))),
                Expanded(child: MyMenuButton(title: "Weather", icon: Icons.sunny, color: Colors.orange, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WeatherScreen())))),
                Expanded(child: MyMenuButton(title: "Contact", icon: Icons.phone, color: Colors.green, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ContactScreen())))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}