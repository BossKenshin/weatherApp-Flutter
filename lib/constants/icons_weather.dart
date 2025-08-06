import 'package:flutter/material.dart';

import 'package:weather_icons/weather_icons.dart';
import 'package:flutter/widgets.dart';

class WeatherIconHelper {
  static IconData getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
      case 'sunny':
        return WeatherIcons.day_sunny;

      case 'partly cloudy':
        return WeatherIcons.day_cloudy;

      case 'overcast':
        return WeatherIcons.cloud;

      case 'rain':
      case 'moderate rain':
      case 'patchy rain nearby':

      case 'showers':
        return WeatherIcons.rain;

      case 'thunderstorm':
      case 'storm':
        return WeatherIcons.thunderstorm;

      case 'snow':
        return WeatherIcons.snow;

      case 'fog':
      case 'mist':
        return WeatherIcons.fog;

      case 'windy':
        return WeatherIcons.strong_wind;

      case 'hail':
        return WeatherIcons.hail;

      case 'night':
      case 'clear night':
        return WeatherIcons.night_clear;

      default:
        return WeatherIcons.na; // Not available or unknown
    }
  }
}
