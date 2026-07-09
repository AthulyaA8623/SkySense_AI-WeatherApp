// ignore_for_file: constant_identifier_names
import 'package:flutter/material.dart';


class AppColors {
  // Premium light blue/sky backgrounds
  static const Color backgroundLightStart = Color(0xFFD2E8FF);
  static const Color backgroundLightEnd = Color(0xFFF4F9FF);
  
  static const Color bgDarkStart = Color(0xFFD2E8FF);
  static const Color bgDarkEnd = Color(0xFFF4F9FF);

  // Soft blue-grey gradient accents
  static const Color primaryBlue = Color(0xFF3B7CEA);
  static const Color primaryLightBlue = Color(0xFF4DB6FF);
  
  // Accent colors
  static const Color accentSunny = Color(0xFFFFB300);
  static const Color accentRainy = Color(0xFF4DB6FF);
  static const Color accentCloudy = Color(0xFF78909C);
  static const Color accentSnowy = Color(0xFFB0BEC5);
  static const Color accentStormy = Color(0xFF7E57C2);

  // Card background with premium glassmorphism opacity (light theme)
  static const Color cardBgDark = Color(0xCCFFFFFF); // 80% white
  static const Color cardBgLight = Color(0xE6FFFFFF); // 90% white
  static const Color cardBorderColor = Color(0x1F000000); // 12% black subtle border

  // Text Colors (slate dark colors for light theme contrast)
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  // Legacy definitions to maintain compatibility with existing code
  static const Color c_ff00695c = Color(0xFF00695C);
  static const Color c_ff0077ff = Color(0xFF0077FF);
  static const Color c_ff00b0ff = Color(0xFF00B0FF);
  static const Color c_ff00e5ff = Color(0xFF00E5FF);
  static const Color c_ffffffff = Color(0xFFFFFFFF);
  static const Color c_ff3e7b99 = Color(0xFF3E7B99);
  static const Color c_ff00f0ff = Color(0xFF00F0FF);
  static const Color c_ff062810 = Color(0xFF062810);
  static const Color c_ff072630 = Color(0xFF072630);
  static const Color c_ff081c34 = Color(0xFF081C34);
  static const Color c_ff0a0e3a = Color(0xFF0A0E3A);
  static const Color c_ff0a1128 = Color(0xFF0A1128);
  static const Color c_ff0a1628 = Color(0xFF0A1628);
  static const Color c_ff0b1528 = Color(0xFF0B1528);
  static const Color c_ff0b1628 = Color(0xFF0B1628);
  static const Color c_ff0c1a3d = Color(0xFF0C1A3D);
  static const Color c_ff0c1e48 = Color(0xFF0C1E48);
  static const Color c_ff0e2a54 = Color(0xFF0E2A54);
  static const Color c_ff0f172a = Color(0xFF0F172A);
  static const Color c_ff0f1b38 = Color(0xFF0F1B38);
  static const Color c_ff0f2248 = Color(0xFF0F2248);
  static const Color c_ff101e3c = Color(0xFF101E3C);
  static const Color c_ff122452 = Color(0xFF122452);
  static const Color c_ff1565c0 = Color(0xFF1565C0);
  static const Color c_ff162544 = Color(0xFF162544);
  static const Color c_ff1a1a2e = Color(0xFF1A1A2E);
  static const Color c_ff1a2b7b = Color(0xFF1A2B7B);
  static const Color c_ff1a306a = Color(0xFF1A306A);
  static const Color c_ff1a3a8a = Color(0xFF1A3A8A);
  static const Color c_ff1b3a72 = Color(0xFF1B3A72);
  static const Color c_ff1e355d = Color(0xFF1E355D);
  static const Color c_ff200e30 = Color(0xFF200E30);
  static const Color c_ff2196f3 = Color(0xFF2196F3);
  static const Color c_ff26a69a = Color(0xFF26A69A);
  static const Color c_ff26c6da = Color(0xFF26C6DA);
  static const Color c_ff29b6f6 = Color(0xFF29B6F6);
  static const Color c_ff2e1f00 = Color(0xFF2E1F00);
  static const Color c_ff2e7d32 = Color(0xFF2E7D32);
  static const Color c_ff38bdf8 = Color(0xFF38BDF8);
  static const Color c_ff3b5b8e = Color(0xFF3B5B8E);
  static const Color c_ff3b7cea = Color(0xFF3B7CEA);
  static const Color c_ff42a5f5 = Color(0xFF42A5F5);
  static const Color c_ff4466dd = Color(0xFF4466DD);
  static const Color c_ff4ade80 = Color(0xFF4ADE80);
  static const Color c_ff4db6ff = Color(0xFF4DB6FF);
  static const Color c_ff64b5f6 = Color(0xFF64B5F6);
  static const Color c_ff66bb6a = Color(0xFF66BB6A);
  static const Color c_ff6a1b9a = Color(0xFF6A1B9A);
  static const Color c_ff6b8eff = Color(0xFF6B8EFF);
  static const Color c_ff6dd5fa = Color(0xFF6DD5FA);
  static const Color c_ff80ffe8 = Color(0xFF80FFE8);
  static const Color c_ff81d4fa = Color(0xFF81D4FA);
  static const Color c_ff90caf9 = Color(0xFF90CAF9);
  static const Color c_ffa8c4ff = Color(0xFFA8C4FF);
  static const Color c_ffa8d4ff = Color(0xFFA8D4FF);
  static const Color c_ffab47bc = Color(0xFFAB47BC);
  static const Color c_ffb3e5fc = Color(0xFFB3E5FC);
  static const Color c_ffbbdefb = Color(0xFFBBDEFB);
  static const Color c_ffbf360c = Color(0xFFBF360C);
  static const Color c_ffc62828 = Color(0xFFC62828);
  static const Color c_ffd6ecff = Color(0xFFD6ECFF);
  static const Color c_ffe3f2fd = Color(0xFFE3F2FD);
  static const Color c_ffe65100 = Color(0xFFE65100);
  static const Color c_ffef5350 = Color(0xFFEF5350);
  static const Color c_ffff6b6b = Color(0xFFFF6B6B);
  static const Color c_ffff6d00 = Color(0xFFFF6D00);
  static const Color c_ffff7043 = Color(0xFFFF7043);
  static const Color c_ffff8a65 = Color(0xFFFF8A65);
  static const Color c_ffff8f00 = Color(0xFFFF8F00);
  static const Color c_ffff9800 = Color(0xFFFF9800);
  static const Color c_ffffb300 = Color(0xFFFFB300);
  static const Color c_ffffcc02 = Color(0xFFFFCC02);
  static const Color c_ffffd54f = Color(0xFFFFD54F);
  static const Color c_ffffe082 = Color(0xFFFFE082);
}
