// ─────────────────────────────────────────────────────────────────────────────
// WHAT IS AN API?
// ─────────────────────────────────────────────────────────────────────────────
// API = Application Programming Interface
// Think of it like a waiter in a restaurant:
//   - YOU (the app) are the customer.
//   - The SERVER (mockapi.io) is the kitchen where data is stored.
//   - The API is the waiter — you tell it what you want, it goes to the kitchen
//     and brings back the result.
//
// In this file we use HTTP — the same protocol your browser uses to load websites.
// Every request you send gets a RESPONSE with:
//   • statusCode  → a number that tells you if it worked (200 = OK, 404 = Not Found…)
//   • body        → the actual data, usually in JSON format
//
// ─────────────────────────────────────────────────────────────────────────────
// THE 4 MAIN HTTP METHODS (CRUD):
// ─────────────────────────────────────────────────────────────────────────────
//   GET    → Read   / fetch data from the server      (no body needed)
//   POST   → Create / send new data to the server     (body = new object)
//   PUT    → Update / replace existing data            (body = updated object)
//   DELETE → Delete / remove data from the server     (no body needed)
//
// ─────────────────────────────────────────────────────────────────────────────
// WHAT IS JSON?
// ─────────────────────────────────────────────────────────────────────────────
// JSON (JavaScript Object Notation) is a text format for data:
//   { "id": "1", "title": "Buy milk", "completed": false }
//
// • jsonDecode(text)  → converts JSON string  →  Dart Map/List
// • jsonEncode(map)   → converts Dart Map/List →  JSON string
//
// ─────────────────────────────────────────────────────────────────────────────
// WHAT IS A MODEL?
// ─────────────────────────────────────────────────────────────────────────────
// Raw API data comes as Map<String, dynamic> — hard to work with and unsafe.
// A Model class (Todomodel) wraps that raw data into a typed Dart object.
//
// Todomodel.fromJson(map) → converts raw API response  → Todomodel object
// todomodel.toJson()      → converts Todomodel object  → Map ready to send to API
//
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert'; // for jsonDecode & jsonEncode
import 'package:http/http.dart' as http; // the HTTP client package
import 'package:studentapp/model/todoModel.dart'; // our typed model

class TodoService {
  // ───────────────────────────────────────────────────────────────────────────
  // BASE URL
  // ───────────────────────────────────────────────────────────────────────────
  // This is the address of our fake (mock) REST API server.
  // Every request goes to this address, sometimes with an ID appended:
  //   List all:   GET    https://.../todo
  //   Create:     POST   https://.../todo
  //   Update one: PUT    https://.../todo/42
  //   Delete one: DELETE https://.../todo/42
  static const String _baseUrl =
      'https://6a4b42b6f5eab0bb6b627757.mockapi.io/todo/v1/todo';

  // ─────────────────────────────────────────────────────────────────────────
  // GET — Fetch ALL todos
  // ─────────────────────────────────────────────────────────────────────────
  // Returns: List<Todomodel>  (a typed list, not raw dynamic)
  //
  // HOW IT WORKS:
  //   1. We send an HTTP GET request to _baseUrl.
  //   2. The server responds with a JSON array:
  //        [ {"id":"1","title":"Buy milk","completed":false}, ... ]
  //   3. jsonDecode turns that string into a Dart List<dynamic>.
  //   4. We map each item through Todomodel.fromJson() to get typed objects.
  Future<List<Todomodel>> getAllTodo() async {
    // Step 1 → Send GET request. 'await' pauses here until the server replies.
    final response = await http.get(Uri.parse(_baseUrl));

    // Step 2 → Check if the server accepted our request.
    //   200 = HTTP OK (everything went fine)
    if (response.statusCode == 200) {
      // Step 3 → response.body is a raw JSON string. We decode it to a Dart List.
      final List<dynamic> jsonList = jsonDecode(response.body);

      // Step 4 → Convert each Map in the list into a Todomodel object.
      //   .map() iterates over every item.
      //   Todomodel.fromJson(item) reads the map and fills our model fields.
      //   .toList() collects the results into a proper List.
      return jsonList.map((item) => Todomodel.fromJson(item)).toList();
    }

    // If statusCode was anything other than 200, something went wrong.
    throw Exception(
        'Failed to fetch todos. Status code: ${response.statusCode}');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // POST — Create a new todo
  // ─────────────────────────────────────────────────────────────────────────
  // Returns: Todomodel  (the newly created item, including the server-assigned ID)
  //
  // HOW IT WORKS:
  //   1. We send an HTTP POST request with a JSON body.
  //   2. The server creates the record, assigns it an ID, and returns it.
  //   3. We decode the response and wrap it in a Todomodel.
  Future<Todomodel> uploadTodo({

    required String title,
    required bool completed,
  }) async {
    // Step 1 → Send POST request.
    final response = await http.post(
      Uri.parse(_baseUrl),

      // HEADERS tell the server what kind of data we're sending.
      // 'Content-Type: application/json' means "the body is JSON".
      headers: {
        'Content-Type': 'application/json',
      },

      // BODY is the actual data we want to create on the server.
      // jsonEncode converts our Dart map → JSON string.
      body: jsonEncode({
        'title': title,
        'completed': completed,
      }),
    );

    // Step 2 → 201 = HTTP Created (new resource was successfully created)
    if (response.statusCode == 201) {
      // Step 3 → The server returns the full object (now with a server ID).
      return Todomodel.fromJson(jsonDecode(response.body));
    }

    throw Exception(
        'Failed to create todo. Status code: ${response.statusCode}');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PUT — Update an existing todo
  // ─────────────────────────────────────────────────────────────────────────
  // Returns: Todomodel  (the updated item from the server)
  //
  // HOW IT WORKS:
  //   1. We append the todo's ID to the URL → the server knows WHICH item to update.
  //   2. We send the full updated object in the body.
  //   3. The server saves the changes and returns the updated object.
  Future<Todomodel> editTodo({
    required String id, // Which todo to update (the server-assigned ID)
    required String title,
    required bool completed,
  }) async {
    // Step 1 → '$_baseUrl/$id' targets a specific todo, e.g. ".../todo/42"
    final response = await http.put(
      Uri.parse('$_baseUrl/$id'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'title': title,
        'completed': completed,
      }),
    );

    // Step 2 → 200 = OK (update was successful)
    if (response.statusCode == 200) {
      return Todomodel.fromJson(jsonDecode(response.body));
    }

    throw Exception(
        'Failed to update todo. Status code: ${response.statusCode}');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // DELETE — Remove a todo permanently
  // ─────────────────────────────────────────────────────────────────────────
  // Returns: void  (nothing — we just care that it succeeded)
  //
  // HOW IT WORKS:
  //   1. We append the ID to the URL so the server knows what to delete.
  //   2. The server deletes the record and responds with 200 OK.
  //   3. There's no useful body to decode, so we return void.
  Future<void> deleteTodo(String id) async {
    // Step 1 → Target the specific todo by ID
    final response = await http.delete(
      Uri.parse('$_baseUrl/$id'),
    );

    // Step 2 → 200 = deleted successfully.
    //   If the status is anything else, throw so the caller knows it failed.
    if (response.statusCode != 200) {
      throw Exception(
          'Failed to delete todo. Status code: ${response.statusCode}');
    }
    // No return value needed — the todo is gone.
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HOW TO USE THIS SERVICE IN A WIDGET / BLOC (quick reference):
  // ─────────────────────────────────────────────────────────────────────────
  //
  //  final service = TodoService();
  //
  //  // Fetch all
  //  List<Todomodel> todos = await service.getAllTodo();
  //
  //  // Create
  //  Todomodel created = await service.uploadTodo(title: 'Buy milk', completed: false);
  //
  //  // Update
  //  Todomodel updated = await service.editTodo(id: '1', title: 'Buy eggs', completed: true);
  //
  //  // Delete
  //  await service.deleteTodo('1');
  //
  // Always wrap in try/catch in your UI so you can show errors gracefully:
  //
  //  try {
  //    final todos = await service.getAllTodo();
  //  } catch (e) {
  //    print('Error: $e');
  //  }
  // ─────────────────────────────────────────────────────────────────────────
}