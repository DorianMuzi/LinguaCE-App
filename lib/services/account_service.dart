import 'dart:developer' as developer;
import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'lexeme_audio.dart';

/// Suppression du compte de l'utilisateur connecté (cf. migration
/// delete_account). Les étapes sont injectables pour les tests.
class AccountService {
  AccountService._();

  /// Limite de l'API Storage pour un même appel.
  static const maxPathsPerRemove = 1000;

  /// Retire d'abord les fichiers audio (enregistreurs seulement), puis le
  /// compte. `false` si une étape échoue : le compte existe alors toujours.
  static Future<bool> deleteAccount({
    Future<List<String>> Function() recordingPaths = _recordingPaths,
    Future<void> Function(List<String> paths) removeFiles = _removeFiles,
    Future<void> Function() deleteUser = _deleteUser,
  }) async {
    try {
      final paths = await recordingPaths();
      for (var i = 0; i < paths.length; i += maxPathsPerRemove) {
        await removeFiles(
            paths.sublist(i, min(i + maxPathsPerRemove, paths.length)));
      }
      await deleteUser();
      return true;
    } catch (e) {
      developer.log('Suppression du compte impossible',
          name: 'AccountService', error: e);
      return false;
    }
  }

  static Future<List<String>> _recordingPaths() async {
    final paths =
        await Supabase.instance.client.rpc('my_recording_paths') as List;
    return paths.cast<String>();
  }

  static Future<void> _removeFiles(List<String> paths) async {
    await Supabase.instance.client.storage
        .from(LexemeAudio.bucket)
        .remove(paths);
  }

  static Future<void> _deleteUser() async {
    await Supabase.instance.client.rpc('delete_my_account');
  }
}
