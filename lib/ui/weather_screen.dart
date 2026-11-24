import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';
import 'package:weather_app/bloc/weather/bloc/weather_bloc.dart';
import 'package:weather_app/repository/models/weather_model.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}
late WeatherModal response;
class _WeatherScreenState extends State<WeatherScreen> {
  @override
  void initState() {
    BlocProvider.of<WeatherBloc>(context).add(FetchWeatherEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) {
          if (state is WeatherLoading) {
            return Center(child: CircularProgressIndicator());
          }
          if (state is WeatherError) {
            return Center(child: Text("ERROR"));
          }
          if (state is WeatherLoaded) {
            response = BlocProvider.of<WeatherBloc>(context).weatherModal;
          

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
                // Background clouds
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
                            horizontal: 35,
                            vertical: 65,
                          ),
                          child: Row(
                            children: [
                                Text(
                                  response.name ?? "unknown",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.tune,
                                color: Colors.white,
                                size: 35,
                              ),
                              const SizedBox(width: 30),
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
                            response.weather![0].main ?? 'unknown',
                          style: TextStyle(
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
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "30",
                              style: TextStyle(
                                fontSize: 155,
                                height: 1,
                                color: Colors.white,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 15),
                              child: Text(
                                "*c",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 35),
                        SizedBox(
                          height: 220,
                          width: double.infinity,
                          child: CustomPaint(painter: TemperaturePainter()),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 25),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              hourlyItem('now', true),
                              hourlyItem("13:00", false),
                              hourlyItem("15:00", false),
                              hourlyItem("17:00", false),
                              hourlyItem("17:58", true, sunset: true),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.white54,
                          size: 35,
                        ),

                        const SizedBox(height: 20),

                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 35),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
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
          } else {
            return SizedBox();
          }
        },
      ),
    );
  }

  Widget hourlyItem(String time, bool selected, {bool sunset = false}) {
    return Column(
      children: [
        Icon(
          sunset ? Icons.wb_twilight : Icons.cloud,
          color: sunset ? Colors.amber : Colors.white,
          size: 35,
        ),
        SizedBox(height: 12),
        Text(
          time,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white60,
            fontSize: 19,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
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
      padding: EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Text(
            date,
            style: TextStyle(
              color: faded ? Colors.white38 : Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(width: 12),

          Expanded(
            child: Text(
              day,
              style: TextStyle(
                color: faded ? Colors.white38 : Colors.white70,
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const Icon(Icons.cloud, color: Colors.white, size: 30),

          const SizedBox(width: 65),

          Text(
            min,
            style: TextStyle(
              color: faded ? Colors.white38 : Colors.white60,
              fontSize: 19,
            ),
          ),

          const SizedBox(width: 22),

          Text(
            max,
            style: TextStyle(
              color: faded ? Colors.white38 : Colors.white,
              fontSize: 19,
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

    final point = Offset(size.width * 0.10, size.height * 0.67);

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
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        point.dx - textPainter.width / 2,
        point.dy - textPainter.height / 2,
      ),
    );
    final maxPoint = Offset(size.width * 0.31, size.height * 0.36);

    canvas.drawCircle(maxPoint, 7, Paint()..color = const Color(0xffff755f));

    final maxText = TextPainter(
      text: const TextSpan(
        text: "32",
        style: TextStyle(color: Color(0xffff8a78), fontSize: 23),
      ),
      textDirection: TextDirection.ltr,
    );

    maxText.layout();
    maxText.paint(canvas, Offset(maxPoint.dx - 15, maxPoint.dy - 40));
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
