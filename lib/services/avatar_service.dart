import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class AvatarService {
  static Future<String> uploadAndSaveAvatar(File file) async {
    final userId = Supabase.instance.client.auth.currentUser!.id;
    final path = '$userId/avatar.jpg';

    await Supabase.instance.client.storage.from('avatars').upload(
          path,
          file,
          fileOptions: const FileOptions(upsert: true),
        );

    final publicUrl = Supabase.instance.client.storage.from('avatars').getPublicUrl(path);

    await Supabase.instance.client.rpc('update_my_avatar_url', params: {'url': publicUrl});

    return publicUrl;
  }

  static Future<String?> getMyAvatarUrl() async {
    final result = await Supabase.instance.client.rpc('get_my_avatar_url');
    return result as String?;
  }
}