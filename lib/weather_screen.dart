import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {

  String temp = "--";
  String condition = "Search City";
  String cityName = "Lahore";
  bool isLoading = false;

  final TextEditingController _cityController = TextEditingController();

  final String apiKey = "5c2c7d2cd75a07c7da106811f9ed7229"; // 🔴 Yahan apni key lagao

  @override
  void initState() {
    super.initState();
    fetchWeather(cityName);
  }

  Future<void> fetchWeather(String city) async {

    if (city.trim().isEmpty) return;

    setState(() {
      isLoading = true;
    });

    try {

      final uri = Uri.https(
        "api.openweathermap.org",
        "/data/2.5/weather",
        {
          "q": city.trim(),
          "appid": apiKey,
          "units": "metric",
        },
      );

      final response = await http.get(uri);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {

        setState(() {
          cityName = data["name"];
          temp = data["main"]["temp"].toString();
          condition = data["weather"][0]["main"];
          isLoading = false;
        });

      } else {

        setState(() {
          temp = "--";
          condition = data["message"] ?? "City Not Found";
          isLoading = false;
        });
      }

    } catch (e) {

      setState(() {
        temp = "--";
        condition = "Network Error";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather Forecast"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => fetchWeather(cityName),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                hintText: "Search City...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (value) {
                fetchWeather(value);
                _cityController.clear();
              },
            ),

            const SizedBox(height: 60),

            isLoading
                ? const CircularProgressIndicator()
                : Column(
              children: [
                Text(
                  cityName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "$temp°C",
                  style: const TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.w200,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  condition,
                  style: const TextStyle(
                    fontSize: 22,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}