import 'package:flutter/material.dart';

LinearGradient getTemperatureGradient(double temperature) {
  if (temperature <= 0) {
    // Freezing
    return LinearGradient(
      colors: [Colors.blue[900]!, const Color.fromARGB(255, 150, 199, 239)!],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  } else if (temperature <= 15) {
    // Cold
    return LinearGradient(
      colors: [Colors.lightBlue, Colors.cyan],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  } else if (temperature <= 25) {
    // Mild OVERCAST
    return LinearGradient(
      begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Color(0xFFB0BEC5), // Light bluish-gray
    Color(0xFF78909C), // Slate gray
    Color(0xFF455A64), // Darker gray-blue
  ],
    );
  } else if (temperature <= 35) {
    // Warm
    return LinearGradient(
      colors: [Colors.orange, Colors.deepOrange],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  } else {
    // Hot
    return LinearGradient(
      colors: [Colors.red, Colors.deepOrangeAccent],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}

Color getDominantColor(double temperature) {
  if (temperature <= 0) {
    // Freezing: Cold blue
    return const Color(0xFF1E3A8A); // Deep blue
  } else if (temperature <= 15) {
    // Cold: Light blue
    return const Color(0xFF60A5FA); // Sky blue
  } else if (temperature <= 25) {
    // Mild: Grayish (overcast, cloudy, neutral)
    return const Color(0xFF78909C); // Cool gray
  } else if (temperature <= 35) {
    // Warm: Orange/Yellowish
    return const Color(0xFFF59E0B); // Amber
  } else {
    // Hot: Red/Intense
    return const Color(0xFFEF4444); // Warm red
  }
}
