import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:weather_app/repository/apis/weather_api.dart';
import 'package:weather_app/repository/models/weather_model.dart';

part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
WeatherApi weatherApi=WeatherApi();
  late WeatherModal weatherModal;
  WeatherBloc() : super(WeatherInitial()) {
    on<WeatherEvent>((event, emit)async {
      emit (WeatherLoading());
      try{
        weatherModal=await weatherApi.getWeather();
        emit(WeatherLoaded());
      }
      catch(e){
        print(e);
        emit(WeatherError());
      }
    });
  }
}
