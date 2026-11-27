import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/bloc/weather/bloc/weather_bloc.dart';
import 'package:weather_app/bloc/weather_by_time/bloc/weather_by_time_dart_bloc.dart';
import 'package:weather_app/repository/models/weather_by_time.dart';
import 'package:intl/intl.dart';


import 'package:weather_app/repository/models/weather_model.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {


  @override
  void initState() {
    super.initState();
    context.read<WeatherBloc>().add(FetchWeatherEvent());
    context.read<WeatherByTimeDartBloc>().add(FetchWeatherByTimeEvent());
  }

  @override
  Widget build(BuildContext context) {

String formatTime(String? dateTime) {
  if (dateTime == null || dateTime.isEmpty) return '';

  DateTime date = DateTime.parse(dateTime);
  return DateFormat('HH:mm ').format(date);
}


List<ForecastEntry> getTodayForecast(List<ForecastEntry>? forecastList) {
  if (forecastList == null) return [];

  final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

  return forecastList.where((item) {
    if (item.dtTxt == null) return false;

    final forecastDate = DateFormat('yyyy-MM-dd')
        .format(DateTime.parse(item.dtTxt!));

    return forecastDate == today;
  }).toList();
}

    return Scaffold(
      body: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) {
          if (state is WeatherLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is WeatherError) {
            return const Center(
              child: Text(
                "Something went wrong!",
                style: TextStyle(color: Colors.red),
              ),
            );
          }

          if (state is WeatherLoaded) {
            final WeatherModal response = context
                .read<WeatherBloc>()
                .weatherModal;

            final weatherName = response.weather?.isNotEmpty == true
                ? response.weather!.first.main ?? "Unknown"
                : "Unknown";

            return Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromARGB(255, 58, 143, 228),
                    Color(0xff8eb9d8),
                    Color(0xff3675b5),
                    Color.fromARGB(255, 7, 44, 87),
                  ],
                ),
              ),

              child: Stack(
                children: [
                  Positioned(
                    top: 20,
                    left: -40,
                    right: -40,
                    height: 250,
                    child: CustomPaint(painter: CloudPainter()),
                  ),

                  SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Header
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 40,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    response.name ?? "Unknown",
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const Icon(
                                  Icons.tune,
                                  color: Colors.white,
                                  size: 30,
                                ),

                                const SizedBox(width: 20),

                                const Icon(
                                  Icons.more_vert,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            weatherName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            "25 ~ 32°C  Feels like 36°C",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          // Temperature
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "30",
                                style: TextStyle(
                                  fontSize: 145,
                                  height: 1,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),

                              const Padding(
                                padding: EdgeInsets.only(top: 15),
                                child: Text(
                                  "°C",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 35,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 25),

                          SizedBox(
                            height: 200,
                            width: double.infinity,
                            child: CustomPaint(painter: TemperaturePainter()),
                          ),

                          SizedBox(
                            height: 100,
                            child:
                                BlocBuilder<
                                  WeatherByTimeDartBloc,
                                  WeatherByTimeDartState
                                >(
                                  builder: (context, state) {
                                    if (state is WeatherByTimeDartLoading) {
                                      return const Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    }

                                    if (state is WeatherByTimeDartError) {
                                      return const Center(
                                        child: Text(
                                          "Something went wrong!",
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      );
                                    }

                                    if (state is WeatherByTimeDartLoaded) {
                                      final response = context
                                          .read<WeatherByTimeDartBloc>()
                                          .weatherByTime;

                                      final data = response.list ?? [];
                                      final todayForecast = getTodayForecast(data);
                                      

                                      return ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        itemCount: todayForecast.length,
                                        itemBuilder: (context, index) {
                                           final item = todayForecast[index];
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 25,
                                            ),
                                            child: _hourlyItem(formatTime(item.dtTxt??''),item.weather![0].description??'',false,weatherIcon: item.weather![0].icon ??'')
                                          );
                                        },
                                      );
                                    }

                                    return const SizedBox.shrink();
                                  },
                                ),
                          ),

                          const SizedBox(height: 25),

                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white54,
                            size: 35,
                          ),

                          const SizedBox(height: 20),

                          // Daily forecast
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 15,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xff16477f).withOpacity(0.35),
                              borderRadius: BorderRadius.circular(30),
                            ),

                            child: Column(
                              children: [
                                dailyItem(
                                  "11/17",
                                  "Yesterday",
                                  "25",
                                  "31",
                                  faded: true,
                                ),

                                dailyItem("11/18", "Today", "25", "32"),

                                dailyItem("11/19", "Tomorrow", "24", "33"),

                                dailyItem("11/20", "Fri", "24", "32"),

                                dailyItem("11/21", "Sat", "24", "32"),
                              ],
                            ),
                          ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  // Hourly item
 
static Widget _hourlyItem(
  String time,
  String type,
  bool selected, {
  required String weatherIcon,
}) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Image.network(
        'https://openweathermap.org/img/wn/$weatherIcon@2x.png',
        width: 50,
        height: 50,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.cloud,
            color: Colors.white,
            size: 35,
          );
        },
      ),
    

      Text(
        type,
        style: TextStyle(
          color:  Colors.white ,
          fontSize: 10,
          fontWeight: selected
              ? FontWeight.w600
              : FontWeight.normal,
        ),
      ),

      const SizedBox(height: 6),

      Text(
        time,
        style: TextStyle(
          color:  Colors.white ,
          fontSize: 17,
          fontWeight: selected
              ? FontWeight.w600
              : FontWeight.normal,
        ),
      ),
    ],
  );
}


  Widget dailyItem(
    String date,
    String day,
    String min,
    String max, {
    bool faded = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Text(
            date,
            style: TextStyle(
              color: faded ? Colors.white38 : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              day,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: faded ? Colors.white38 : Colors.white70,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const Icon(Icons.cloud, color: Colors.white, size: 27),

          const SizedBox(width: 20),

          Text(
            min,
            style: TextStyle(
              color: faded ? Colors.white38 : Colors.white60,
              fontSize: 17,
            ),
          ),

          const SizedBox(width: 15),

          Text(
            max,
            style: TextStyle(
              color: faded ? Colors.white38 : Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    final clouds = [
      Rect.fromCircle(center: Offset(size.width * 0.15, 100), radius: 65),
      Rect.fromCircle(center: Offset(size.width * 0.28, 75), radius: 75),
      Rect.fromCircle(center: Offset(size.width * 0.45, 100), radius: 65),
      Rect.fromCircle(center: Offset(size.width * 0.75, 85), radius: 85),
      Rect.fromCircle(center: Offset(size.width * 0.95, 120), radius: 70),
    ];

    for (final cloud in clouds) {
      canvas.drawOval(cloud, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class TemperaturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();

    path.moveTo(0, size.height * 0.75);

    path.cubicTo(
      size.width * 0.12,
      size.height * 0.75,
      size.width * 0.20,
      size.height * 0.30,
      size.width * 0.35,
      size.height * 0.38,
    );

    path.cubicTo(
      size.width * 0.55,
      size.height * 0.32,
      size.width * 0.78,
      size.height * 0.40,
      size.width,
      size.height * 0.70,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [Color(0xffffd35c), Color(0xffff754f), Color(0xffffd35c)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path, paint);

    final dottedPaint = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 7) {
      canvas.drawLine(
        Offset(x, size.height * 0.52),
        Offset(x + 3, size.height * 0.52),
        dottedPaint,
      );
    }

    final point = Offset(size.width * 0.10, size.height * 0.62);

    canvas.drawCircle(point, 25, Paint()..color = Colors.white);

    canvas.drawCircle(
      point,
      23,
      Paint()
        ..color = const Color(0xffffb45b)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final textPainter = TextPainter(
      text: const TextSpan(
        text: "30",
        style: TextStyle(
          color: Colors.black,
          fontSize: 21,
          fontWeight: FontWeight.w500,
        ),
      ),
      // textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        point.dx - textPainter.width / 2,
        point.dy - textPainter.height / 2,
      ),
    );
    final maxPoint = Offset(size.width * 0.31, size.height * 0.35);

    canvas.drawCircle(maxPoint, 7, Paint()..color = const Color(0xffff755f));

    final maxText = TextPainter(
      text: const TextSpan(
        text: "32",
        style: TextStyle(color: Color(0xffff8a78), fontSize: 23),
      ),
      // textDirection: TextDirection.ltr,
    );

    maxText.layout();
    maxText.paint(canvas, Offset(maxPoint.dx - 15, maxPoint.dy - 40));
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
