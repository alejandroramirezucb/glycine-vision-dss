import '../domain/climate_data.dart';

String? climateGuidance(ClimateData c) {
  final parts = [
    if (c.humidity > 80)
      'Humedad ${c.humidity.toStringAsFixed(0)}% — aplicar al amanecer para evitar dispersión por rocío',
    if (c.tempC > 32)
      'Temperatura ${c.tempC.toStringAsFixed(1)}°C — evitar el mediodía; aplicar antes de las 9h o después de las 17h',
    if (c.precipMm > 3)
      'Lluvia reciente ${c.precipMm.toStringAsFixed(1)} mm — adelantar la aplicación 24h',
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
