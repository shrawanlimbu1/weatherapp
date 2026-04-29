import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:myweather/Service/api_service.dart';


const String apiKey = "c1fdf884e414461cb9871540262704";

class weatherApiService {
  final String _baseUrl = "https://www.weatherapi.com/v1";
  Future<Map<String, dynamic>> getHourlyForcast(String location) async {
    // TODO: implement fetchWeatherData
    final url = Uri.parse(
      "_baseUrl/forcast.json?key=$apiKey&q=$location&days=7",
    );
    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw Exception("Failed to load data: ${res.body}");
    }
    final data = json.decode(res.body);

    if (data.containsKey('error')) {
      throw Exception(data['error']['message'] ?? 'invalid location');
    }
    return data;
  }

  Future<List<Map<String, dynamic>>> getPastSevenDaysWeather(
    String location,
  ) async {
    final List<Map<String, dynamic>> pastWeather = [];
    final today = DateTime.now();
    for (int i = 1; i <= 7; i++) {
      final data = today.subtract(Duration(days: i));
      final formattedDate =
          "${data.year}-${data.month.toString().padLeft(2, '0')}-${data.day.toString().padLeft(2, '0')}";

      final url = Uri.parse(
        "$_baseUrl/history.json?key=$apiKey&q=location&dt=$formattedDate",
      );
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = json.decode(res.body);

        if (data.containsKey('error')) {
          throw Exception(data['error']['message'] ?? 'invalid location');
        }
        if (data['forecast']?['forecastday'] != null) {
          pastWeather.add(data);
        }
      } else {
        debugPrint('failed to fetch past data for $formattedDate: ${res.body}');
      }
    }
    return pastWeather;
  }
}
