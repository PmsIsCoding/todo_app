import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/user_model.dart';
import '../models/todo_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Headers par défaut pour les requêtes
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // === AUTHENTIFICATION ===

  /// Inscription d'un nouvel utilisateur
  Future<ApiResponse<User>> register(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse(AppConfig.registerUrl),
            headers: _headers,
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(AppConfig.syncTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (responseData['data'] == 'Inscription Reussie') {
          // Création d'un objet User basique (l'API ne retourne pas l'ID)
          final user = User(email: email);
          return ApiResponse.success(user);
        } else {
          return ApiResponse.error(
              responseData['error'] ?? 'Erreur d\'inscription');
        }
      } else {
        return ApiResponse.error(
            responseData['error'] ?? AppConfig.serverErrorMessage);
      }
    } on SocketException {
      return ApiResponse.error(AppConfig.networkErrorMessage);
    } on HttpException {
      return ApiResponse.error(AppConfig.serverErrorMessage);
    } catch (e) {
      return ApiResponse.error('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Connexion utilisateur
  Future<ApiResponse<User>> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse(AppConfig.loginUrl),
            headers: _headers,
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(AppConfig.syncTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (responseData.containsKey('account_id') ||
            responseData['data'] != null) {
          // Extraire l'ID utilisateur de la réponse
          int? accountId;
          if (responseData.containsKey('account_id')) {
            accountId = int.tryParse(responseData['account_id'].toString());
          }

          final user = User(
            id: accountId,
            email: email,
          );
          return ApiResponse.success(user);
        } else {
          return ApiResponse.error(
              responseData['error'] ?? AppConfig.authErrorMessage);
        }
      } else {
        return ApiResponse.error(
            responseData['error'] ?? AppConfig.authErrorMessage);
      }
    } on SocketException {
      return ApiResponse.error(AppConfig.networkErrorMessage);
    } on HttpException {
      return ApiResponse.error(AppConfig.serverErrorMessage);
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: ${e.toString()}');
    }
  }

  // === GESTION DES TÂCHES ===

  /// Récupérer toutes les tâches d'un utilisateur
  Future<ApiResponse<List<Todo>>> getTodos(int accountId) async {
    try {
      final response = await http
          .post(
            Uri.parse(AppConfig.todosUrl),
            headers: _headers,
            body: jsonEncode({
              'account_id': accountId.toString(),
            }),
          )
          .timeout(AppConfig.syncTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData is List) {
          final todos =
              responseData.map((todoJson) => Todo.fromJson(todoJson)).toList();
          return ApiResponse.success(todos);
        } else if (responseData is Map && responseData.containsKey('data')) {
          final List<dynamic> todosData = responseData['data'] ?? [];
          final todos =
              todosData.map((todoJson) => Todo.fromJson(todoJson)).toList();
          return ApiResponse.success(todos);
        } else {
          return ApiResponse.success([]); // Aucune tâche
        }
      } else {
        final responseData = jsonDecode(response.body);
        return ApiResponse.error(
            responseData['error'] ?? AppConfig.serverErrorMessage);
      }
    } on SocketException {
      return ApiResponse.error(AppConfig.networkErrorMessage);
    } catch (e) {
      return ApiResponse.error(
          'Erreur lors de la récupération: ${e.toString()}');
    }
  }

  /// Créer une nouvelle tâche
  Future<ApiResponse<Todo>> createTodo(Todo todo) async {
    try {
      final response = await http
          .post(
            Uri.parse(AppConfig.insertTodoUrl),
            headers: _headers,
            body: jsonEncode(todo.toJson()),
          )
          .timeout(AppConfig.syncTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['data'] != null ||
            responseData.containsKey('todo_id')) {
          // Extraire l'ID de la tâche créée
          int? todoId;
          if (responseData.containsKey('todo_id')) {
            todoId = int.tryParse(responseData['todo_id'].toString());
          }

          final createdTodo = todo.copyWith(
            id: todoId,
            isSynced: true,
          );
          return ApiResponse.success(createdTodo);
        } else {
          return ApiResponse.error(
              responseData['error'] ?? 'Erreur lors de la création');
        }
      } else {
        final responseData = jsonDecode(response.body);
        return ApiResponse.error(
            responseData['error'] ?? AppConfig.serverErrorMessage);
      }
    } on SocketException {
      return ApiResponse.error(AppConfig.networkErrorMessage);
    } catch (e) {
      return ApiResponse.error('Erreur lors de la création: ${e.toString()}');
    }
  }

  /// Mettre à jour une tâche
  Future<ApiResponse<Todo>> updateTodo(Todo todo) async {
    try {
      final response = await http
          .post(
            Uri.parse(AppConfig.updateTodoUrl),
            headers: _headers,
            body: jsonEncode(todo.toJson()),
          )
          .timeout(AppConfig.syncTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['data'] != null || responseData['success'] == true) {
          final updatedTodo = todo.copyWith(isSynced: true);
          return ApiResponse.success(updatedTodo);
        } else {
          return ApiResponse.error(
              responseData['error'] ?? 'Erreur lors de la mise à jour');
        }
      } else {
        final responseData = jsonDecode(response.body);
        return ApiResponse.error(
            responseData['error'] ?? AppConfig.serverErrorMessage);
      }
    } on SocketException {
      return ApiResponse.error(AppConfig.networkErrorMessage);
    } catch (e) {
      return ApiResponse.error(
          'Erreur lors de la mise à jour: ${e.toString()}');
    }
  }

  /// Supprimer une tâche
  Future<ApiResponse<bool>> deleteTodo(int todoId) async {
    try {
      final response = await http
          .post(
            Uri.parse(AppConfig.deleteTodoUrl),
            headers: _headers,
            body: jsonEncode({
              'todo_id': todoId.toString(),
            }),
          )
          .timeout(AppConfig.syncTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['data'] != null || responseData['success'] == true) {
          return ApiResponse.success(true);
        } else {
          return ApiResponse.error(
              responseData['error'] ?? 'Erreur lors de la suppression');
        }
      } else {
        final responseData = jsonDecode(response.body);
        return ApiResponse.error(
            responseData['error'] ?? AppConfig.serverErrorMessage);
      }
    } on SocketException {
      return ApiResponse.error(AppConfig.networkErrorMessage);
    } catch (e) {
      return ApiResponse.error(
          'Erreur lors de la suppression: ${e.toString()}');
    }
  }

  // === MÉTHODES UTILITAIRES ===

  /// Vérifier la connectivité avec l'API
  Future<bool> checkConnectivity() async {
    try {
      final response = await http
          .get(
            Uri.parse(AppConfig.baseUrl),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

/// Classe pour encapsuler les réponses de l'API
class ApiResponse<T> {
  final bool isSuccess;
  final T? data;
  final String? error;

  ApiResponse._({
    required this.isSuccess,
    this.data,
    this.error,
  });

  factory ApiResponse.success(T data) {
    return ApiResponse._(
      isSuccess: true,
      data: data,
    );
  }

  factory ApiResponse.error(String error) {
    return ApiResponse._(
      isSuccess: false,
      error: error,
    );
  }

  @override
  String toString() {
    if (isSuccess) {
      return 'ApiResponse.success($data)';
    } else {
      return 'ApiResponse.error($error)';
    }
  }
}
