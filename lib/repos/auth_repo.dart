import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:irish_holiday/database/local_database.dart';
import 'package:irish_holiday/model/login_model.dart';
import 'package:irish_holiday/model/sign_up_model.dart' as signup;

class AuthRepo {
  final LocalDatabase _database = LocalDatabase.instance;

  Future<LoginModel> login(Map<String, dynamic> data) async {
    final email = data['email'].toString().trim().toLowerCase();
    final user = await _database.getUserByEmail(email);
    final passwordHash = _hash(data['password'].toString());
    if (user == null || user['password_hash'] != passwordHash) {
      return LoginModel(status: 401, message: 'Invalid email or password.');
    }
    return LoginModel(
      status: 200,
      message: 'User logged in successfully.',
      user: User.fromJson({
        'id': user['id'],
        'email': user['email'],
        'created_at': user['created_at'],
      }),
    );
  }

  Future<Map<String, dynamic>> signUpEmailverifcation(
      Map<String, dynamic> data) async {
    final email = data['email'].toString().trim().toLowerCase();
    if (await _database.getUserByEmail(email) != null) {
      return {'status': 409, 'message': 'An account already exists.'};
    }
    return {'status': 200, 'otp': _generateOtp()};
  }

  Future<signup.SignUpModel> signUp(Map<String, dynamic> data) async {
    final email = data['email'].toString().trim().toLowerCase();
    if (await _database.getUserByEmail(email) != null) {
      return signup.SignUpModel(
          status: 409, message: 'An account already exists.');
    }
    final id = await _database.insertUser(
      email: email,
      passwordHash: _hash(data['password'].toString()),
    );
    return signup.SignUpModel(
      status: 200,
      message: 'Account created successfully.',
      user: signup.User(
        id: id,
        email: email,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  Future<Map<String, dynamic>> forgetPasswordEmailverifcation(
      Map<String, dynamic> data) async {
    final email = data['email'].toString().trim().toLowerCase();
    if (await _database.getUserByEmail(email) == null) {
      return {'status': 404, 'message': 'No account found for this email.'};
    }
    return {'status': 200, 'otp': _generateOtp()};
  }

  Future<Map<String, dynamic>> resetPassword(Map<String, dynamic> data) async {
    final email = data['email'].toString().trim().toLowerCase();
    if (await _database.getUserByEmail(email) == null) {
      return {'status': 404, 'message': 'No account found for this email.'};
    }
    await _database.updateUserPassword(
      email: email,
      passwordHash: _hash(data['new_password'].toString()),
    );
    return {'status': 200, 'message': 'Password updated successfully.'};
  }

  String _hash(String value) => sha256.convert(value.codeUnits).toString();

  int _generateOtp() => 1000 + Random().nextInt(9000);
}
