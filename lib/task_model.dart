// --- Task Model (Generative & Named Constructors) ---
class Task {
  String title;
  String priority;
  bool isDone;

  // 1. Generative Constructor
  Task({required this.title, this.priority = "Normal", this.isDone = false});

  // 2. Named Constructor
  Task.urgent(String title)
      : title = title,
        priority = "URGENT 🔥",
        isDone = false;
}

// --- Task Manager (Factory/Singleton Constructor) ---
class TaskManager {
  static final TaskManager _instance = TaskManager._internal();

  // 3. Factory Constructor
  factory TaskManager() => _instance;

  TaskManager._internal();

  List<Task> tasks = [];

  void addTask(String title) {
    tasks.add(Task(title: title));
  }

  void addUrgentTask(String title) {
    tasks.add(Task.urgent(title));
  }
}