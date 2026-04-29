import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myweather/Provider/theme_provider.dart';
import 'package:myweather/Service/api_service.dart';

class WeatherApplicationScreen extends ConsumerStatefulWidget {
  const WeatherApplicationScreen({super.key});
  @override
  ConsumerState<WeatherApplicationScreen> createState() =>
      _WeatherApplicationScreenState();
}

class _WeatherApplicationScreenState
    extends ConsumerState<WeatherApplicationScreen> {
  final _weatherService = weatherApiService();
  String city = "surkhet";
  String country = '';
  Map<String, dynamic> currentValue = {};
  List<dynamic> hourly = [];
  List<dynamic> pastWeek = [];
  List<dynamic> next7days = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() {
      isLoading = true;
    });
    try {
      final forcast = await _weatherService.getHourlyForcast(city);
      final past = await _weatherService.getPastSevenDaysWeather(city);

      setState(() {
        currentValue = forcast['current'] ?? ();
        hourly =
            forcast['forcast']?['forecastday']?[0]?['hour'] ?? ['hour'] ?? [];

        next7days =
            forcast['forcast']?['forecastday'] ?? ['hour'] ?? ['hour'] ?? [];

        pastWeek = past;
        city = forcast['location']?['name'] ?? city;
        country = forcast['location']?['country'] ?? '';
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        currentValue = {};
        hourly = [];
        pastWeek = [];
        next7days = [];
        isLoading = false;
      });
    }
    // final weatherData = await getWeather(city: city, country: country);
    // setState(() {
    //   currentValue = weatherData['current'];
    //   hourly = weatherData['hourly'];
    //   pastWeek = weatherData['pastweek'];
    //   next7days = weatherData['next7days'];
    //   isLoading = false;
    // });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeNotifierProvider);
    final notifier = ref.read(themeNotifierProvider.notifier);
    final isDark = themeMode == ThemeMode.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          SizedBox(width: 25),
          SizedBox(
            width: 280,
            height: 50,
            child: TextField(
              decoration: InputDecoration(
                labelText: "Search city",
                labelStyle: TextStyle(color: Theme.of(context).primaryColor),

                prefixIcon: Icon(
                  Icons.search,
                  color: Theme.of(context).primaryColor,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.surface,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.surface,
                  ),
                ),
              ),
            ),
          ),
          Spacer(),
          GestureDetector(
            onTap: notifier.toggleTheme,
            child: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          SizedBox(width: 25),
        ],
      ),
    );
  }
}
