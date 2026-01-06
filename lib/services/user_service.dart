import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class UserService {
  static const String baseUrl = "http://192.168.1.11:4000"; // ganti sesuai server

  Future<List<User>> getUsers() async {
    final res = await http.get(Uri.parse('$baseUrl/users'));
    if (res.statusCode == 200) {
      List data = json.decode(res.body);
      return data.map((e) => User.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  Future<User> addUser(String name, String email, String role) async {
    final res = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name, 'email': email, 'role': role}),
    );

    if (res.statusCode == 201) {
      return User.fromJson(json.decode(res.body)['user']);
    } else {
      throw Exception('Failed to add user');
    }
  }
}
