import '../../../../core/network/http_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/database_helper.dart';
import '../models/task_model.dart';

/// Repositorio de tareas con persistencia local (SQLite).
class TaskRepository {
  final ApiClient _apiClient;

  TaskRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Obtiene tareas del usuario (prioriza local, si no hay trae de API)
  Future<List<TaskModel>> getTasks(int userId) async {
    // 1. Intentar obtener de la base de datos local
    final localTasks = await DatabaseHelper.instance.getTasks(userId);
    
    if (localTasks.isNotEmpty) {
      return localTasks;
    }

    // 2. Si no hay locales, traer de la API (solo la primera vez)
    try {
      final data = await _apiClient.get(
        '${AppConstants.todosEndpoint}?userId=$userId&_limit=10',
      );
      final List list = data as List;
      final apiTasks = list.map((json) => TaskModel.fromJson(json)).toList();
      
      // Guardar en local para futuras ocasiones
      for (var task in apiTasks) {
        await DatabaseHelper.instance.insertTask(task);
      }
      
      return apiTasks;
    } catch (e) {
      return [];
    }
  }

  /// Crea una tarea nueva y la guarda localmente
  Future<TaskModel> createTask(String title, int userId) async {
    // Simulamos en la API
    final data = await _apiClient.post(
      AppConstants.todosEndpoint,
      {
        'title': title,
        'userId': userId,
        'completed': false,
      },
    );

    final newTask = TaskModel.fromJson(data);
    
    // GUARDAR EN BASE DE DATOS LOCAL
    await DatabaseHelper.instance.insertTask(newTask);
    
    return newTask;
  }

  /// Actualiza una tarea localmente
  Future<TaskModel> updateTask(TaskModel task) async {
    // Simulamos en la API
    await _apiClient.put(
      '${AppConstants.todosEndpoint}/${task.id}',
      task.toJson(),
    );

    // ACTUALIZAR EN BASE DE DATOS LOCAL
    await DatabaseHelper.instance.insertTask(task);
    
    return task;
  }

  /// Elimina una tarea localmente
  Future<void> deleteTask(int id) async {
    // Simulamos en la API
    await _apiClient.delete('${AppConstants.todosEndpoint}/$id');
    
    // ELIMINAR DE BASE DE DATOS LOCAL
    await DatabaseHelper.instance.deleteTask(id);
  }
}
