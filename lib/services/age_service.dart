import 'package:supabase_flutter/supabase_flutter.dart';

/// Tranche d'âge calculée par le serveur (cf. migration age_gate).
/// Compte à partir de 13 ans ; Naxçi et le classement à partir de 15 ans.
enum AgeBand { unknown, under13, under15, ok }

/// L'App ne garde rien sur l'appareil : le serveur fait foi, et c'est lui qui
/// refuse Naxçi et retire du classement.
class AgeService {
  AgeService._();

  static const _timeout = Duration(seconds: 10);

  static AgeBand? parse(Object? raw) => switch (raw) {
        'unknown' => AgeBand.unknown,
        'under13' => AgeBand.under13,
        'under15' => AgeBand.under15,
        'ok' => AgeBand.ok,
        _ => null,
      };

  /// `null` si le serveur n'a pas pu répondre (hors-ligne…).
  static Future<AgeBand?> fetch() async {
    try {
      final raw = await Supabase.instance.client
          .rpc('my_age_band')
          .timeout(_timeout);
      return parse(raw);
    } catch (_) {
      return null;
    }
  }

  /// Enregistre le mois et l'année de naissance (définitifs).
  static Future<AgeBand?> save(int year, int month) async {
    try {
      final raw = await Supabase.instance.client.rpc('set_birth_date',
          params: {'p_year': year, 'p_month': month}).timeout(_timeout);
      return parse(raw);
    } catch (_) {
      return null;
    }
  }

  /// Suppression du compte, que le serveur n'accepte que sous 13 ans.
  static Future<bool> deleteAccount() async {
    try {
      await Supabase.instance.client
          .rpc('delete_underage_account')
          .timeout(_timeout);
      return true;
    } catch (_) {
      return false;
    }
  }
}
