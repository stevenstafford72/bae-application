import 'package:supabase_flutter/supabase_flutter.dart';

class PairingService {
  static Future<bool> isPaired() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return false;

    final result = await Supabase.instance.client.rpc('get_pairing_status');
    return result as bool;
  }
}