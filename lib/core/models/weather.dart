class Weather {
  final String city;
  final double temp;
  final int humidity;
  final String description;

  Weather({
    required this.city,
    required this.temp,
    required this.humidity,
    required this.description,
  });

  factory Weather.fromJson(
      Map<String,dynamic> json){
    return Weather(
      city: json["name"],
      temp: (json["main"]["temp"] as num).toDouble(),
      humidity: json["main"]["humidity"],
      description:
      json["weather"][0]["description"],
    );
  }
}