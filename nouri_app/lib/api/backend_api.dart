import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BackendAPI {
  // Backend URL - Update this based on your setup:
  // - Physical device: Use your computer's IP (e.g., 'http://192.168.1.100:3000/api')
  // - Android emulator: 'http://10.0.2.2:3000/api'
  // - iOS simulator: 'http://localhost:3000/api'
  // 
  // To find your computer's IP:
  // Windows: Run `ipconfig` in CMD, look for "IPv4 Address"
  // Mac/Linux: Run `ifconfig` or `ip addr`, look for your network interface IP
  static const String baseUrl = 'http://10.51.206.153:3000/api'; // Your computer's IP address
  
  // Alternative: You can detect platform and use appropriate URL
  // static String get baseUrl {
  //   if (Platform.isAndroid) {
  //     // Check if running on emulator or physical device
  //     return 'http://10.0.2.2:3000/api'; // Emulator
  //     // return 'http://YOUR_COMPUTER_IP:3000/api'; // Physical device
  //   } else if (Platform.isIOS) {
  //     return 'http://localhost:3000/api'; // Simulator
  //     // return 'http://YOUR_COMPUTER_IP:3000/api'; // Physical device
  //   }
  //   return 'http://localhost:3000/api';
  // }

  // Store token key
  static const String _tokenKey = 'auth_token';

  // Get stored token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Save token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Remove token (logout)
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Sign Up
  static Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? imageUrl, // Optional profile image URL
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'name': '$firstName $lastName', // Combine first and last name
          if (imageUrl != null) 'image': imageUrl, // Include image URL if provided
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        // Save token
        if (data['data'] != null && data['data']['token'] != null) {
          await saveToken(data['data']['token']);
        }
        return {
          'success': true,
          'message': data['message'] ?? 'Sign up successful',
          'user': data['data']?['user'],
          'token': data['data']?['token'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Sign up failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Sign In
  static Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/signin'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // Save token
        if (data['data'] != null && data['data']['token'] != null) {
          await saveToken(data['data']['token']);
        }
        return {
          'success': true,
          'message': data['message'] ?? 'Sign in successful',
          'user': data['data']?['user'],
          'token': data['data']?['token'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Sign in failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Get Current User
  static Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final token = await getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No token found. Please sign in.',
        };
      }

      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'user': data['data']?['user'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get user',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Sign Out
  static Future<Map<String, dynamic>> signOut() async {
    try {
      final token = await getToken();
      if (token == null) {
        await removeToken();
        return {'success': true, 'message': 'Signed out'};
      }

      final response = await http.post(
        Uri.parse('$baseUrl/auth/signout'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // Remove token regardless of response
      await removeToken();

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Signed out successfully'};
      } else {
        return {'success': true, 'message': 'Signed out'};
      }
    } catch (e) {
      // Remove token even on error
      await removeToken();
      return {'success': true, 'message': 'Signed out'};
    }
  }
}
