import 'dart:convert';

import 'package:http/http.dart';
import 'package:weather_app/repository/models/weather_by_time.dart';

import 'api_client.dart';

class Weather_by_time_Api {
  ApiClient apiClient = ApiClient();

  Future<WeatherByTimeModel> getWeather() async {

  String trendingpath =
      'https://open-weather13.p.rapidapi.com/fivedaysforcast?latitude=40.730610&longitude=-73.935242&lang=EN';

  var body = {};

  Response response =
      await apiClient.invokeAPI(trendingpath, 'GET', body);

  print("STATUS CODE: ${response.statusCode}");
  print("RESPONSE BODY: ${response.body}");

  try {
    final jsonData = jsonDecode(response.body);

    print("JSON DECODE SUCCESS");

    return WeatherByTimeModel.fromJson(jsonData);

  } catch (e, stackTrace) {

    print("JSON PARSING ERROR: $e");
    print(stackTrace);

    rethrow;
  }
}
}
