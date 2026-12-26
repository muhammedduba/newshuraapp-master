import 'package:shared_preferences/shared_preferences.dart';

import '../../main.dart';

Future<dynamic> spSetValue(String key, dynamic value) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
    // print('***(Local <sp>) Save $key Successfully : $value');
    logger.i('***(Local <sp>) Save $key Successfully : $value');
  } catch (e) {
    //print('***(Local <sp>) Save $key Failure : $e');
    logger.e('***(Local <sp>) Save $key Failure : $e');
  }
}

Future<dynamic> spGetValue(String key) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.get(key).toString();
   // print('***(Local <sp>) Get $key Successfully : ${value.toString()}');
    logger.i('***(Local <sp>) Get $key Successfully : ${value.toString()}');
    return value;
  } catch (e) {
   // print('***(Local <sp>) Get $key Failure : $e');
    logger.e('***(Local <sp>) Get $key Failure : $e');
  }
}

// Future<dynamic> setDefaultSettingForApp() async {
//   final lang = await spGetValue(Settings.LANGUAGE) ?? '';
//   final fs = await spGetValue(Settings.FONT_SIZE) ?? '1.1';
//   try {
//     //Settings.language = (lang == 'null' ? 'en' : lang);
//     Settings.fontSize = double.parse((fs == 'null') ? '1.1' : fs);
//     // print(Settings.language);
//     print(Settings.fontSize.toString());
//   } catch (e) {
//     print(e);
//   }
// }
