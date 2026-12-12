import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'supabase/supabase_config.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  await _loadFonts();
  runApp(const FrancisInteriorApp());
}

/// Waits briefly for the brand fonts so the first screen does not appear in
/// a fallback font. The app still starts if they cannot be downloaded.
Future<void> _loadFonts() async {
  try {
    buildAppTheme(); // Asks google_fonts for every font the theme uses.
    await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 3));
  } catch (_) {
    // Offline or slow: carry on with the fallback font.
  }
}
