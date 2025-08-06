import 'package:weatherapp/service/web/http_service.dart';


class WeatherData {
  static const String _apiKey = '3c8c8b57fa1841878a331258232308'; // Consider rotating this key!
  
  // ✅ Changed from http:// to https://
  static final HttpService _httpService = HttpService('https://api.weatherapi.com/v1/');

  /// Fetches current weather data for a given city
  static Future<Map<String, dynamic>> fetchWeather(String city) async {
    final endpoint = 'current.json?key=$_apiKey&q=$city&aqi=no';
    final response = await _httpService.get(endpoint);
    return response as Map<String, dynamic>;
  }

  /// Fetches forecast data for a given city and number of days
  static Future<Map<String, dynamic>> fetchForecast(String city, int days) async {
    final endpoint = 'forecast.json?key=$_apiKey&q=$city&days=$days&aqi=no&alerts=no';
    final response = await _httpService.get(endpoint);
    return response as Map<String, dynamic>;
  }
}
