import 'package:shared_preferences/shared_preferences.dart';

class ClientProfileStore {
  ClientProfileStore(this._prefs);

  final SharedPreferences _prefs;

  static const _nameKey = 'client_name';
  static const _phoneKey = 'client_phone';

  String get name => _prefs.getString(_nameKey) ?? '';
  String get phone => _prefs.getString(_phoneKey) ?? '';

  Future<void> save({required String name, required String phone}) async {
    await _prefs.setString(_nameKey, name.trim());
    await _prefs.setString(_phoneKey, phone.trim());
  }
}
