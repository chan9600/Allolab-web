import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/api/requests/languageApi.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/language_dialog.dart';
import 'package:savemom/components/loading_bar.dart';

import 'package:savemom/intl/TranslationService.dart';

class LanguageSearchPage extends StatefulWidget {
  const LanguageSearchPage({Key? key}) : super(key: key);

  @override
  State<LanguageSearchPage> createState() => _LanguageSearchPageState();
}

class _LanguageSearchPageState extends State<LanguageSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  String _searchQuery = '';
  
  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (_searchController.text != _searchQuery) {
        setState(() {
          _searchQuery = _searchController.text;
        });
      }
    });
  }

  // Get flag emoji for language code
  String _getFlagEmoji(String languageCode) {
    final Map<String, String> languageFlags = {
      'en': '🇺🇸', 'es': '🇪🇸', 'fr': '🇫🇷', 'de': '🇩🇪', 'it': '🇮🇹',
      'pt': '🇵🇹', 'ru': '🇷🇺', 'ja': '🇯🇵', 'ko': '🇰🇷', 'zh': '🇨🇳',
      'ar': '🇸🇦', 'hi': '🇮🇳', 'th': '🇹🇭', 'vi': '🇻🇳', 'tr': '🇹🇷',
      'pl': '🇵🇱', 'nl': '🇳🇱', 'sv': '🇸🇪', 'da': '🇩🇰', 'no': '🇳🇴',
      'fi': '🇫🇮', 'el': '🇬🇷', 'he': '🇮🇱', 'cs': '🇨🇿', 'sk': '🇸🇰',
      'hu': '🇭🇺', 'ro': '🇷🇴', 'bg': '🇧🇬', 'hr': '🇭🇷', 'sl': '🇸🇮',
      'et': '🇪🇪', 'lv': '🇱🇻', 'lt': '🇱🇹', 'uk': '🇺🇦', 'be': '🇧🇾',
      'id': '🇮🇩', 'ms': '🇲🇾', 'tl': '🇵🇭', 'bn': '🇧🇩', 'ta': '🇮🇳',
      'te': '🇮🇳', 'mr': '🇮🇳', 'gu': '🇮🇳', 'kn': '🇮🇳', 'ml': '🇮🇳',
      'pa': '🇮🇳', 'ur': '🇵🇰', 'fa': '🇮🇷', 'sw': '🇰🇪', 'am': '🇪🇹',
      'my': '🇲🇲', 'km': '🇰🇭', 'lo': '🇱🇦', 'ka': '🇬🇪', 'hy': '🇦🇲',
      'az': '🇦🇿', 'kk': '🇰🇿', 'ky': '🇰🇬', 'uz': '🇺🇿', 'mn': '🇲🇳',
    };
    return languageFlags[languageCode.toLowerCase()] ?? '🌐';
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title:  Text(
          'Select Language'.tr,
        ),
        bottom: PreferredSize(preferredSize: Size(double.infinity, 75), 
        child:                   Padding(
          padding: const EdgeInsets.symmetric(horizontal:  16.0),
          child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(

                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)
                        ),
          
                        hintText: 'Search languages...'.tr,
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear, color: Colors.grey[400]),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        // border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
        ),
                ),
      ),
      body: Column(
        children: [
          if(_searchQuery=="")
                              Padding(
                                padding: const EdgeInsets.only(top:16.0,left:16.0,right:16.0),
                                child: Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius: BorderRadius.circular(16),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black.withOpacity(0.05),
                                                            blurRadius: 10,
                                                            offset: const Offset(0, 2),
                                                          ),
                                                        ],
                                                      ),
                                                      child: ListTile(
                                                        contentPadding: const EdgeInsets.symmetric(
                                                          horizontal: 20,
                                                          vertical: 8,
                                                        ),
                                                        leading: Container(
                                                          width: 48,
                                                          height: 48,
                                                          decoration: BoxDecoration(
                                                            color: Colors.blue[50],
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                          child: Center(
                                                            child: Text(
                                _getFlagEmoji("en"),
                                style: const TextStyle(fontSize: 24),
                                                            ),
                                                          ),
                                                        ),
                                                        title: Text(
                                                          "English".tr,
                                                          style: const TextStyle(
                                                            fontWeight: FontWeight.w600,
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                        subtitle: Text(
                                                          "EN",
                                                          style: TextStyle(
                                                            color: Colors.grey[600],
                                                            fontSize: 14,
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        ),
                                                    
                                                        onTap: () async {
                                                          Loadingbar.use("Updating Language".tr, () async {
                                                   
                                                            localStorage.setItem("languageData", jsonEncode({
                                "code":"en",
                                "data":{},
                                "name":"English"
                                }));
                                localStorage.setItem("lang", "English");
                                TranslationService.loadDataIntoMemory("en", "English", {});
                                Get.updateLocale(Locale("en"));
                              Get.find<LanguageController>().locale = "English";

                                
                                                          
                                                          Navigator.pop(context);
                                
                                                          });
                                
                                
                                                        },
                                                      ),
                                                    ),
                              ),
                  

          Expanded(
            child: FutureBuilder<APIResponse>(
              future: Languageapi.searchLanguage(_searchQuery),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  );
                }
                
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Something went wrong'.tr,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please try again later'.tr,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                if (!snapshot.hasData || snapshot.data!.items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.language_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No languages found'.tr,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try a different search term'.tr,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                final languages = snapshot.data!.items;
                
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: languages.length,
                  itemBuilder: (context, index) {
                    final language = languages[index];
                    final name = language['name'] as String;
                    final code = language['code'] as String;
                    
                    return 
                    
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              _getFlagEmoji(code),
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                        title: Text(
                          name.tr,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          code.toUpperCase(),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    
                        onTap: () async {
                          Loadingbar.use("Updating Language".tr, () async {

                                                      final req = await Languageapi.getTranslationForLanguage(code);
                          if(req.success){
                            final data = req.item;
                            localStorage.setItem("languageData", jsonEncode({
                              "code":code,
                              "data":data,
                              "name":name
                              }));
                              localStorage.setItem("lang", name);
                              TranslationService.loadDataIntoMemory(code, name, data);
                              Get.updateLocale(Locale(code));

                              Get.find<LanguageController>().locale = name;

                          }
                          Navigator.pop(context, language);

                          });


                        },
                      ),
                    );
                  
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

