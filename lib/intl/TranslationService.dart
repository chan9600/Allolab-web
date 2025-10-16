import 'dart:convert';
import 'dart:ui';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/api/requests/languageApi.dart';
import 'package:savemom/api/response.dart';


class TranslationService extends Translations {


  static List<String> langs = ["English"];
  static List<Locale> locales = [Locale("en")];
  static Map<String, Map<String, String>> dynamicKeys = {"en":{}};

  static final fallbackLocale = Locale('en');

  static Locale locale = fallbackLocale;

  @override
  Map<String, Map<String, String>> get keys => dynamicKeys;


  static Future<void> init() async {

    // APIResponse langResponse = await Languageapi.getLanguages();
    // if (langResponse.success) {
    //   langs = [...langs];
    //   locales = [...locales];

    //   for (var item in langResponse.items) {
    //     langs.add(item['name']);
    //     locales.add(Locale(item['code']));

    //     // Fetch translation map for each language
    //     APIResponse transResponse = await Languageapi.getTranslationForLanguage(item['code']);
    //     if (transResponse.success) {
    //       Map<String, dynamic> translations = transResponse.item;
    //       
    //     }
    //   }
    // }

    final savedData = localStorage.getItem("languageData");
    if(savedData!=null){
      
    final obj = jsonDecode(savedData);
    langs.add(obj["name"]);
    locales.add(Locale(obj['code']));

    dynamicKeys[obj['code']] = Map<String, String>.from(obj["data"]);


    }

    // Load saved language
    final savedLang = localStorage.getItem("lang");
    if (savedLang != null) {
      final localeFromSaved = getLocaleFromLanguage(savedLang);
      if (localeFromSaved != null) {
        locale = localeFromSaved;
        Get.updateLocale(locale);
      }
    }
  }

  static loadDataIntoMemory(code , name , data) {

    langs.add(name);
    locales.add(Locale(code));

    dynamicKeys[code] = Map<String, String>.from(data);
    Get.clearTranslations();

    Get.addTranslations(dynamicKeys);

  }

  static void changeLocale(String lang) {
    final locale = getLocaleFromLanguage(lang);
    if (locale != null) {
      localStorage.setItem("lang", lang);
      TranslationService.locale = locale;
      Get.updateLocale(locale);
    }
  }

  static Locale? getLocaleFromLanguage(String lang) {
    for (int i = 0; i < langs.length; i++) {
      if (lang == langs[i]) return locales[i];
    }
    return fallbackLocale;
  }

  static String? getLanguageFromLocal(String local) {
    for (int i = 0; i < locales.length; i++) {
      if (Locale(local) == locales[i]) return langs[i];
    }
    return null;
  }
}
