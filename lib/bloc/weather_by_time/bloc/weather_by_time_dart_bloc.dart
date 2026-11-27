import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import 'package:weather_app/repository/apis/weather_by_time_api.dart';
import 'package:weather_app/repository/models/weather_by_time.dart';

part 'weather_by_time_dart_event.dart';
part 'weather_by_time_dart_state.dart';

class WeatherByTimeDartBloc
    extends Bloc<WeatherByTimeDartEvent, WeatherByTimeDartState> {

  Weather_by_time_Api weather_by_time_Api = Weather_by_time_Api();

  late WeatherByTimeModel weatherByTime;

  WeatherByTimeDartBloc() : super(WeatherByTimeDartInitial()) {

    on<FetchWeatherByTimeEvent>((event, emit) async {

      emit(WeatherByTimeDartLoading());

      try {
        print("1. Calling API");

        weatherByTime = await weather_by_time_Api.getWeather();

        print("2. API parsing completed");

        emit(WeatherByTimeDartLoaded());

        print("3. Loaded state emitted");

      } catch (e, stackTrace) {

        print("ERROR OCCURRED: $e");
        print("STACK TRACE: $stackTrace");

        emit(WeatherByTimeDartError());
      }
    });
  }
}