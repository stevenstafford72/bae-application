import 'package:supabase_flutter/supabase_flutter.dart';

class MessagingService {
  static Future<String?> getPartnerPhoneNumber() async {
    final result = await Supabase.instance.client.rpc('get_my_partner_phone');
    return result as String?;
  }

  static Future<void> savePartnerPhoneNumber(String phone) async {
    await Supabase.instance.client.rpc('set_my_partner_phone', params: {'phone': phone});
  }
}