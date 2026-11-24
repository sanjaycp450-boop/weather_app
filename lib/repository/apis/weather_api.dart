import 'dart:convert';


import 'package:http/http.dart';
import 'package:weather_app/repository/models/weather_model.dart';


import 'api_client.dart';




class WeatherApi {
  ApiClient apiClient = ApiClient();


  Future<WeatherModal> getWeather() async {
    String trendingpath = 'https://open-weather13.p.rapidapi.com/city?city=new%20york&lang=EN';
    
    var body = {
    };
    Response response = await apiClient.invokeAPI(trendingpath, 'GET', body);
    print(response);
    return WeatherModal.fromJson(jsonDecode(response.body));
  
  }

}