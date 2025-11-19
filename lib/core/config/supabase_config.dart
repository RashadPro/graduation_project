import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://xdpnndzwdwwzhfwihldc.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhkcG5uZHp3ZHd3emhmd2lobGRjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA0MTI0MzMsImV4cCI6MjA3NTk4ODQzM30.8LYeVlamSb02wPjWktcCV60kGpWEBgrRrAn_mhirJC4';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
  static GoTrueClient get auth => Supabase.instance.client.auth;
}
