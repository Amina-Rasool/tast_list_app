import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// States define karein
abstract class TaskState {}
class TaskInitial extends TaskState {}
class TaskLoading extends TaskState {}
class TaskSuccess extends TaskState {}
class TaskError extends TaskState { final String error; TaskError(this.error); }

class TaskCubit extends Cubit<TaskState> {
  TaskCubit() : super(TaskInitial());

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void addTask(String title, String priority) async {
    if (title.isEmpty) return;
    emit(TaskLoading());
    try {
      await _firestore.collection('tasks').add({
        'title': title,
        'priority': priority,
        'timestamp': FieldValue.serverTimestamp(),
      });
      emit(TaskSuccess());
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  void deleteTask(String id) async {
    await _firestore.collection('tasks').doc(id).delete();
  }
}