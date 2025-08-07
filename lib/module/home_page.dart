import 'package:flutter/material.dart';
import 'package:weatherapp/module/data/weatherdata.dart';
import '../constants/colors.dart';
import '../constants/icons_weather.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? temperature;
  String? condition;
  String? place;
  bool isLoading = true;
  String? iconString;
  String? error;
  Map<String, dynamic>? forecast;
  String? cityName;

  @override
  void initState() {
    super.initState();

    getCurrentCity()
        .then((city) {
        //  print('Current city: $city');

          setState(() {
            cityName = city; // <-- set here so loading screen can display it
          });

          if (city != null) {
            fetchWeather(city: city).then((_) {
              setState(() {
                isLoading = false;
              });
            });
          } else {
            setState(() {
              error = 'Unable to detect city.';
              isLoading = false;
            });
          }
        })
        .catchError((e) {
          print('Error getting city: $e');
          setState(() {
            error = 'Failed to get location.';
            isLoading = false;
          });
        });
  }

  Future<String?> getCurrentCity() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled
      return null;
    }

    // Check permission status
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are permanently denied
      return null;
    }

    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Reverse geocode the coordinates
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isNotEmpty) {
      return placemarks[0].locality; // this is the city name
    }

    return null;
  }

  Future<void> fetchWeather({city}) async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final weather = await WeatherData.fetchWeather(city);
      final fetchedPlace = weather['location']['region'];

      setState(() {
        temperature = '${weather['current']['temp_c']}';
        condition = weather['current']['condition']['text'];
        iconString = weather['current']['condition']['icon'];
        place = fetchedPlace;
      });

      await fetchForecast(fetchedPlace);
    } catch (e, stackTrace) {
      print('Error fetching weather: $e');
      print('StackTrace: $stackTrace');
      setState(() {
        error = 'Failed to load weather';
        isLoading = false;
      });
    }
  }

  Future<void> fetchForecast(String city) async {
    int days = 8;

    if (city.isEmpty) {
      setState(() {
        error = 'City not available for forecast';
        isLoading = false;
      });
      return;
    }

    try {
      final fetchedForecast = await WeatherData.fetchForecast(city, days);
      setState(() {
        forecast = fetchedForecast;
        isLoading = false;
      });
    } catch (e, stackTrace) {
      print('Error fetching forecast: $e');
      print('StackTrace: $stackTrace');
      setState(() {
        error = 'Failed to load forecast for $city';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF000918),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Loader
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  strokeWidth: 6,
                  color: Colors.lightBlueAccent,
                ),
              ),
              SizedBox(height: 24),

              // Fetching Text
              Text(
                cityName != null
                    ? 'Fetching weather for $cityName...'
                    : 'Locating your city...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 20,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF000918),
        body: Center(
          child: Text(
            error!,
            style: TextStyle(color: Colors.redAccent, fontSize: 18),
          ),
        ),
      );
    }
    return Scaffold(
      body:
          isLoading
              ? CircularProgressIndicator()
              : error != null
              ? Text(error!)
              : RefreshIndicator(
              onRefresh: _handleRefresh,
              color: Colors.lightBlueAccent,
              backgroundColor: Color(0xFF000918),
              child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),

                child: Container(
                  color: const Color(0xFF000918),
                  height: MediaQuery.of(context).size.height,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        height: 400,
                        width: double.infinity,
                        decoration: BoxDecoration(),
                        child: Material(
                          elevation: 8,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(40),
                            bottomRight: Radius.circular(40),
                          ),
                          shadowColor: getDominantColor(
                            double.tryParse(temperature ?? '0') ?? 0,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: getTemperatureGradient(
                                double.tryParse(temperature ?? '0') ?? 0,
                              ),
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(40),
                                bottomRight: Radius.circular(40),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Location Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      place ?? 'Unknown Location',
                                      style: TextStyle(
                                        fontSize: 24,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 20),

                                // Main Weather Row: Icon and Right-side Info (Today, Temp, Condition)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Weather icon
                                    Icon(
                                      WeatherIconHelper.getWeatherIcon(
                                        (condition ?? '').toLowerCase(),
                                      ),
                                      color: Colors.white,
                                      size: 120,
                                    ),
                                    SizedBox(width: 16),

                                    // Right side column: Today, Temp, Condition
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // "Today" label
                                        Text(
                                          'Today',
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 8),

                                        // Max / Min Temperature
                                        RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${(forecast?['forecast']['forecastday'][0]['day']['maxtemp_c'] as num?)?.round() ?? '--'}',
                                                style: TextStyle(
                                                  fontSize: 60,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              TextSpan(
                                                text: '/',
                                                style: TextStyle(
                                                  fontSize: 44,
                                                  fontWeight: FontWeight.w400,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    '${(forecast?['forecast']['forecastday'][0]['day']['mintemp_c'] as num?)?.round() ?? '--'}°',
                                                style: TextStyle(
                                                  fontSize: 44,
                                                  fontWeight: FontWeight.w400,
                                                  color: Colors.white
                                                      .withOpacity(0.6),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        SizedBox(height: 8),

                                        // Condition
                                        Text(
                                          '$condition',
                                          style: TextStyle(
                                            fontSize: 20,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                SizedBox(height: 16),

                                // Divider
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Divider(
                                    color: Colors.white24,
                                    thickness: 1,
                                    indent: 16,
                                    endIndent: 16,
                                    height: 32,
                                  ),
                                ),

                                // Weather stats: Wind, Feels Like, Humidity
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    // Wind Speed
                                    Column(
                                      children: [
                                        Icon(
                                          Icons.air,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          '${forecast?['current']['wind_kph'] ?? '0'} kph',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white,
                                                                        fontWeight: FontWeight.w500,

                                          ),
                                        ),
                                      ],
                                    ),

                                    // Feels Like
                                    Column(
                                      children: [
                                        Icon(
                                          Icons.thermostat,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          '${forecast?['current']['feelslike_c'] ?? '0'} °C',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white,
                                                                        fontWeight: FontWeight.w500,

                                          ),
                                        ),
                                      ],
                                    ),

                                    // Humidity
                                    Column(
                                      children: [
                                        Icon(
                                          Icons.water_drop,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          '${forecast?['current']['humidity'] ?? '0'}%',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white,
                                                                        fontWeight: FontWeight.w500,

                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 20),
                      forecast != null
                          ? buildForecastList(forecast!)
                          : CircularProgressIndicator(),
                    ],
                  ),
                ),
              ),
              ),
    );
  }

  Widget buildForecastList(Map<String, dynamic> forecast) {
    final List<dynamic> forecastDays = forecast["forecast"]["forecastday"];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: forecastDays.length,
        itemBuilder: (context, index) {
          // Skip the first item
          if (index == 0) {
            return SizedBox.shrink();
          }

          //remove first index
                    

          final day = forecastDays[index];
          final date = DateTime.parse(day["date"]);
          final weekday = getWeekdayAbbreviation(date.weekday);
          final iconUrl = "https:${day['day']['condition']['icon']}";
          final condition = day['day']['condition']['text'];
          final maxTemp = day['day']['maxtemp_c'];
          final minTemp = day['day']['mintemp_c'];

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        right: 20.0,
                      ), // ← margin-right equivalent
                      child: Text(
                        weekday,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),

                    Row(
                      children: [
                        Image.network(iconUrl, width: 36),
                        SizedBox(width: 8),
                        Text(
                          condition,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: 16),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${maxTemp.toStringAsFixed(0)}°',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(
                            text: ' / ',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(
                            text: '${minTemp.toStringAsFixed(0)}°',
                            style: TextStyle(
                              color: Colors.white70.withOpacity(
                                0.5,
                              ), // Less opacity
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Divider(
                  color: const Color.fromARGB(59, 92, 92, 92),
                  height: 20,
                  thickness: 1,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Helper to convert int weekday to "Mon", "Tue", etc.
  String getWeekdayAbbreviation(int weekday) {
    const List<String> weekdays = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    return weekdays[weekday - 1 % 7];
  }

Future<void> _handleRefresh() async {

  setState(() {
    isLoading = true;
    error = null;
  });

  getCurrentCity()
        .then((city) {
          print('Current city: $city');

          setState(() {
            cityName = city; // <-- set here so loading screen can display it
          });

          if (city != null) {
            fetchWeather(city: city).then((_) {
              setState(() {
                isLoading = false;
              });
            });
          } else {
            setState(() {
              error = 'Unable to detect city.';
              isLoading = false;
            });
          }
        })
        .catchError((e) {
          print('Error getting city: $e');
          setState(() {
            error = 'Failed to get location.';
            isLoading = false;
          });
        });
}

}
