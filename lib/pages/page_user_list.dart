import 'package:flutter/material.dart';
import 'package:flutter_ecommerce_docker/pages/page_user_detail.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class PageUserList extends StatefulWidget {
  const PageUserList({super.key});

  @override
  State<PageUserList> createState() => _PageUserListState();
}

class _PageUserListState extends State<PageUserList> {
  final UserService _userService = UserService();
  late Future<List<User>> _futureUsers;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _roleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _futureUsers = _userService.getUsers();
  }

  void _showAddUserDialog() {
    _nameController.clear();
    _emailController.clear();
    _roleController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah User'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: _roleController, decoration: const InputDecoration(labelText: 'Role')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _userService.addUser(
                  _nameController.text,
                  _emailController.text,
                  _roleController.text,
                );
                setState(() {
                  _futureUsers = _userService.getUsers();
                });
                Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gagal tambah user')),
                );
              }
            },
            child: const Text('Tambah'),
          )
        ],
      ),
    );
  }

  Widget _buildUserCard(User user) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.brown[200],
          child: const Icon(Icons.person, color: Colors.white),
        ),
        title: Text(
          user.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text('${user.email} - ${user.role}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PageUserDetail(user: user)),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDEBCF),
      appBar: AppBar(
        backgroundColor: Colors.brown,
        title: const Text('List User'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Tambah User',
            onPressed: _showAddUserDialog,
          ),
        ],
      ),
      body: FutureBuilder<List<User>>(
        future: _futureUsers,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final users = snapshot.data;
          if (users == null || users.isEmpty) {
            return const Center(child: Text('Tidak ada user'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: users.length,
            itemBuilder: (context, index) => _buildUserCard(users[index]),
          );
        },
      ),
    );
  }
}
