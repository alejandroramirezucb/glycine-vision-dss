class ClimateData {
  final double tempC;
  final double humidity;
  final double precipMm;

  const ClimateData({
    required this.tempC,
    required this.humidity,
    required this.precipMm,
  });

  factory ClimateData.fromJson(Map<String, dynamic> json) => ClimateData(
        tempC: (json['temp_c'] as num).toDouble(),
        humidity: (json['humidity'] as num).toDouble(),
        precipMm: (json['precip_mm'] as num).toDouble(),
      );
}
