import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static Future<String> sendMessageToChatbot(String message) async {
    // Replace with your actual API endpoint
    final String apiUrl = 'https://your-chatbot-api-endpoint.com/message';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({'message': message}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['response']; // Adjust according to your API's response structure
      } else {
        return 'Error: ${response.statusCode}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }
}
