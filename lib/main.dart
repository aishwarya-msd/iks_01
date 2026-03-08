import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<Weather> weather;

  @override
  void initState() {
    super.initState();
    weather = fetchWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Weather")),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: FutureBuilder<Weather>(
          future: weather,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Latitude: ${snapshot.data!.latitude}"),
                  Text("Longitude: ${snapshot.data!.longitude}"),
                  Text("Elevation: ${snapshot.data!.elevation}"),
                  Text("Temperature: ${snapshot.data!.current.temperature_2m} ${snapshot.data!.current_units.temperature_2m}"),
                ],
              );
            } else if (snapshot.hasError) {
              return Text('${snapshot.error}');
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

Future<Weather> fetchWeather() async {
  final response = await http.get(
    Uri.parse(
        'http://api.open-meteo.com/v1/forecast?latitude=52.52&longitude=13.41&current=temperature_2m&forecast_days=1'),
  );

  if (response.statusCode == 200) {
    return Weather.fromJson(jsonDecode(response.body));
  } else {
    throw Exception('Failed to load weather');
  }
}

class Weather {
  final double latitude;
  final double longitude;
  final int utc_offset_seconds;
  final String timezone;
  final String timezone_abbreviation;
  final double elevation;
  final CurrentUnit current_units;
  final Current current;

  Weather({
    required this.latitude,
    required this.longitude,
    required this.utc_offset_seconds,
    required this.timezone,
    required this.timezone_abbreviation,
    required this.elevation,
    required this.current_units,
    required this.current,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      latitude: json['latitude'],
      longitude: json['longitude'],
      utc_offset_seconds: json['utc_offset_seconds'],
      timezone: json['timezone'],
      timezone_abbreviation: json['timezone_abbreviation'],
      elevation: (json['elevation'] as num).toDouble(),
      current_units: CurrentUnit.fromJson(json['current_units']),
      current: Current.fromJson(json['current']),
    );
  }
}

class CurrentUnit {
  final String time;
  final String interval;
  final String temperature_2m;

  CurrentUnit({
    required this.time,
    required this.interval,
    required this.temperature_2m,
  });

  factory CurrentUnit.fromJson(Map<String, dynamic> json) {
    return CurrentUnit(
      time: json['time'],
      interval: json['interval'],
      temperature_2m: json['temperature_2m'],
    );
  }
}

class Current {
  final String time;
  final int interval;
  final double temperature_2m;

  Current({
    required this.time,
    required this.interval,
    required this.temperature_2m,
  });

  factory Current.fromJson(Map<String, dynamic> json) {
    return Current(
      time: json['time'],
      interval: json['interval'],
      temperature_2m: (json['temperature_2m'] as num).toDouble(),
    );
  }
}