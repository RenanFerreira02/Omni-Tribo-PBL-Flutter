class WeatherDto {
  final double temperature;
  final int weatherCode;

  const WeatherDto({required this.temperature, required this.weatherCode});

  factory WeatherDto.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return WeatherDto(
      temperature: (current['temperature_2m'] as num).toDouble(),
      weatherCode: (current['weathercode'] as num).toInt(),
    );
  }

  String get description {
    if (weatherCode == 0) return 'Céu limpo';
    if (weatherCode <= 3) return 'Parcialmente nublado';
    if (weatherCode <= 48) return 'Nublado/névoa';
    if (weatherCode <= 67) return 'Chuva';
    if (weatherCode <= 77) return 'Neve';
    if (weatherCode <= 82) return 'Pancadas de chuva';
    return 'Trovoada';
  }

  String get icon {
    if (weatherCode == 0) return '☀️';
    if (weatherCode <= 3) return '⛅';
    if (weatherCode <= 48) return '🌫️';
    if (weatherCode <= 67) return '🌧️';
    if (weatherCode <= 77) return '❄️';
    if (weatherCode <= 82) return '🌦️';
    return '⛈️';
  }
}
