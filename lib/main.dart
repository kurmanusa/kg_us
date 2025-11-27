import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ============================================
  // VISUAL DEBUGGING - How to see padding/margins:
  // ============================================
  // 
  // METHOD 1 (Easiest): Press 'p' in terminal while app is running
  //   - This toggles debug paint mode showing all widget boundaries
  // 
  // METHOD 2: Use Flutter DevTools Widget Inspector
  //   - Run: flutter pub global activate devtools
  //   - Then: flutter pub global run devtools
  //   - Open Widget Inspector -> Enable "Debug Paint" button
  // 
  // METHOD 3: Uncomment the line below to enable by default:
  // import 'package:flutter/rendering.dart' show debugPaintSizeEnabled;
  // debugPaintSizeEnabled = true;  // Shows widget boundaries and padding
  // ============================================

  // Initialize Supabase
  try {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
  } catch (e) {
    debugPrint('Failed to initialize Supabase: $e');
    // Continue anyway - app will work with mock data if Supabase fails
  }

  runApp(const MyApp());
}
