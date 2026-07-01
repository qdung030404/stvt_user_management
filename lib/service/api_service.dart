import 'dart:async';
import 'package:stvt_user_management/models/user.dart';

class ApiService {
  //  mock database
  final List<User> _mockDb = [
    User(id: '1', name: 'Nguyen Van A', email: 'vana@stvt.gmail.com', role: 'Admin', isActive: true),
    User(id: '2', name: 'Tran Thi B', email: 'thib@gmail.com', role: 'Manager', isActive: true),
    User(id: '3', name: 'Le Van C', email: 'vanc@gmail.com', role: 'User', isActive: false),
    User(id: '4', name: 'Pham Minh D', email: 'minhd@gmail.com', role: 'User', isActive: true),
    User(id: '5', name: 'Hoang Thi E', email: 'thie@gmail.com', role: 'Manager', isActive: false),
  ];

  // network delay
  final Duration _delay = const Duration(milliseconds: 600);

  Future<List<User>> getUsers() async {
    await Future.delayed(_delay);
    // Return a new list copy to avoid reference leakage issues
    return List.from(_mockDb);
  }

  Future<User> createUser(User user) async {
    await Future.delayed(_delay);
    
    // Simple email collision check for realism
    final emailExists = _mockDb.any((u) => u.email.toLowerCase() == user.email.toLowerCase());
    if (emailExists) {
      throw Exception('Email already exists in system.');
    }

    // Generate unique ID if not provided
    final String newId = user.id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : user.id;
    final newUser = user.copyWith(id: newId);
    
    _mockDb.add(newUser);
    return newUser;
  }

  Future<User> updateUser(User user) async {
    await Future.delayed(_delay);
    
    final index = _mockDb.indexWhere((u) => u.id == user.id);
    if (index == -1) {
      throw Exception('User not found.');
    }

    // Email collision ignore self
    final emailExists = _mockDb.any((u) => u.id != user.id && u.email.toLowerCase() == user.email.toLowerCase());
    if (emailExists) {
      throw Exception('Email already exists in system.');
    }

    _mockDb[index] = user;
    return user;
  }

  Future<void> deleteUser(String id) async {
    await Future.delayed(_delay);
    
    final index = _mockDb.indexWhere((u) => u.id == id);
    if (index == -1) {
      throw Exception('User not found.');
    }
    
    _mockDb.removeAt(index);
  }
}
