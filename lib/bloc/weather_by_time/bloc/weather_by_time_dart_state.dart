part of 'weather_by_time_dart_bloc.dart';

@immutable
sealed class WeatherByTimeDartState {}

final class WeatherByTimeDartInitial extends WeatherByTimeDartState {}
final class WeatherByTimeDartLoading extends WeatherByTimeDartState {}
final class WeatherByTimeDartLoaded extends WeatherByTimeDartState {}
final class WeatherByTimeDartError extends WeatherByTimeDartState {}


