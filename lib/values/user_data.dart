import 'package:irish_holiday/values/sp_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserData {

  static Future<bool?> getLoggedIn() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    return preferences.getBool(SpKeys.isLoggedIn) ?? false;
  }

  static void setLoggedIn(bool newValue) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    preferences.setBool(SpKeys.isLoggedIn, newValue);
  }

  static Future<int?> getUserId() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    return preferences.getInt(SpKeys.spUserId) ?? 0;
  }

  static void setUserId(int newValue) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    preferences.setInt(SpKeys.spUserId, newValue);
  }



 




}
