import 'package:flutter/widgets.dart';
import 'package:modern_divination_hub/app/app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://rbtmfrvlzruxgoscmlyq.supabase.co',
);
const _supabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue:
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJidG1mcnZsenJ1eGdvc2NtbHlxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY0OTkzNzksImV4cCI6MjA5MjA3NTM3OX0.Nml57DtbNF7tkXTHsHtle54PTgaWPtacT5QpeVZdSLA',
);
const _supabaseRedirectUrl = String.fromEnvironment(
  'SUPABASE_REDIRECT_URL',
  defaultValue: 'com.example.fatelab://login-callback/',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (_supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );

    runApp(
      DivinationHubApp(
        supabaseClient: Supabase.instance.client,
        supabaseRedirectUrl: _supabaseRedirectUrl,
      ),
    );
    return;
  }

  runApp(const DivinationHubApp());
}
