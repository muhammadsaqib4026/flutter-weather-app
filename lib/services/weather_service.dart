
import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  Future<Map<String, dynamic>> fetchWeather(String city) async {

    // STEP 1: Convert city name into coordinates
    final geoUrl = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': city,
        'count': '1',
        'language': 'en',
        'format': 'json',
      },
    );

    final geoResponse = await http.get(geoUrl);

    if (geoResponse.statusCode != 200) {
      throw Exception('Failed to find city');
    }

    final geoData = jsonDecode(geoResponse.body);
    final results = geoData['results'];

    if (results == null || results.isEmpty) {
      throw Exception('City not found. Please enter a valid city.');
    }

    final location = results[0];

    final latitude = location['latitude'];
    final longitude = location['longitude'];

    // STEP 2: Get weather using coordinates
    final weatherUrl = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m',
        'timezone': 'auto',
      },
    );

    final weatherResponse = await http.get(weatherUrl);

    if (weatherResponse.statusCode != 200) {
      throw Exception('Failed to load weather data');
    }

    final weatherData = jsonDecode(weatherResponse.body);

    // STEP 3: Return city and weather information
    return {
      'city': location['name'],
      'country': location['country'] ?? '',
      'current': weatherData['current'],
    };
  }
}
