import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:http/http.dart' as http;
import 'package:savemom/api/api_routes.dart';

class UrlCheckerBottomSheet extends StatefulWidget {
  final String correctPassword;

  const UrlCheckerBottomSheet({
    Key? key,
    this.correctPassword = "admin123", // Default password
  }) : super(key: key);

  @override
  State<UrlCheckerBottomSheet> createState() => _UrlCheckerBottomSheetState();
}

class _UrlCheckerBottomSheetState extends State<UrlCheckerBottomSheet> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _urlController = TextEditingController(text: Get.find<Apiroutes>().baseUrl);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  bool _isPasswordCorrect = false;
  bool _isObscured = true;
  bool _isLoading = false;
  String _statusMessage = '';
  Color _statusColor = Colors.grey;

  @override
  void dispose() {
    _passwordController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _checkPassword() {
    if (_passwordController.text == widget.correctPassword) {
      setState(() {
        _isPasswordCorrect = true;
        _statusMessage = 'Password correct! Enter a URL to check.';
        _statusColor = Colors.green;
      });
    } else {
      setState(() {
        _statusMessage = 'Incorrect password. Please try again.';
        _statusColor = Colors.red;
      });
      
      // Clear password field on wrong entry
      _passwordController.clear();
    }
  }

  bool urlworking = false;

  _setUrl(){
    Get.find<Apiroutes>().baseUrl = _urlController.text;
    Get.back();
  }

  Future<void> _checkUrl() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _statusMessage = 'Checking URL...';
      _statusColor = Colors.orange;
    });

    try {
      String url = _urlController.text.trim();
      
      // Add http:// if no protocol is specified
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'https://$url';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'Flutter URL Checker'},
      ).timeout(const Duration(seconds: 10));

      setState(() {
        _isLoading = false;
        if (response.statusCode >= 200 && response.statusCode < 300) {
          _statusMessage = 'SUCCESS: $url (Status: ${response.statusCode})';
          _statusColor = Colors.green;
          print('URL Check Success: $url - Status Code: ${response.statusCode}');
          urlworking = true;

        } else {
          _statusMessage = 'URL accessible but returned status: ${response.statusCode}';
          _statusColor = Colors.orange;
          urlworking = true;
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error: Unable to reach URL - ${e.toString().split(': ').last}';
        _statusColor = Colors.red;
      });
    }
  }

  String? _validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a URL';
    }
    
    String url = value.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    
    try {
      Uri.parse(url);
      return null;
    } catch (e) {
      return 'Please enter a valid URL';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          Text(
            _isPasswordCorrect ? 'URL'.tr : 'Enter Password'.tr,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 20),
          
          if (!_isPasswordCorrect) ...[
            // Password input section
            TextField(
              controller: _passwordController,
              obscureText: _isObscured,
              decoration: InputDecoration(
                labelText: 'Password'.tr,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(_isObscured ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      _isObscured = !_isObscured;
                    });
                  },
                ),
              ),
              onSubmitted: (_) => _checkPassword(),
            ),
            
            const SizedBox(height: 16),
            
            ElevatedButton(
              onPressed: _checkPassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child:  Text('Submit Password'.tr),
            ),
          ] else ...[
            // URL input section
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _urlController,
                decoration:  InputDecoration(
                  labelText: 'Enter URL'.tr,
                  hintText: 'example.com or https://example.com',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.link),
                ),
                validator: _validateUrl,
                onFieldSubmitted: (_) => _checkUrl(),
              ),
            ),
            
            const SizedBox(height: 16),
            
            ElevatedButton(
              onPressed: _isLoading ? null : _checkUrl,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isLoading
                  ?  Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text('Checking...'.tr),
                      ],
                    )
                  :  Text('Check'.tr),
            ),


            if(urlworking)
            ...[const SizedBox(height: 16),
            
            ElevatedButton(
              onPressed: _isLoading ? null : _setUrl,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isLoading
                  ?  Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text('Set URL'.tr),
                      ],
                    )
                  :  Text('Set URL'.tr),
            ),]

          ],
          
          if (_statusMessage.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _statusColor.withOpacity(0.1),
                border: Border.all(color: _statusColor.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _statusMessage.tr,
                style: TextStyle(
                  color: _statusColor,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Usage example - how to show the bottom sheet
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title:  Text('URL Checker Demo'.tr),
        ),
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: const UrlCheckerBottomSheet(
                    correctPassword: "admin123", // Set your password here
                  ),
                ),
              );
            },
            child:  Text('Open URL Checker'.tr),
          ),
        ),
      ),
    );
  }
}
