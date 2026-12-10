import '../domain/climate_data.dart';

class ClimateEffect {
  final int levelShift;
  final double onsetFactor;
  final String note;

  const ClimateEffect(this.levelShift, this.onsetFactor, this.note);
}

ClimateEffect? climateEffect(String disease, ClimateData c) {
  final t = c.tempC, h = c.humidity, p = c.precipMm;
  return switch (disease) {
    'roya' when h > 80 && t >= 20 && t <= 28 =>
      const ClimateEffect(1, 0.7, 'clima favorable acelera onset'),
    'roya' when h < 50 =>
      const ClimateEffect(-1, 1.3, 'humedad baja desacelera onset'),
    'fungicas' when h > 75 =>
      const ClimateEffect(1, 0.8, 'alta humedad acelera fungicas'),
    'bacterianas' when p > 3 =>
      const ClimateEffect(1, 0.8, 'lluvia favorece dispersion bacteriana'),
    'virales' when t > 28 =>
      const ClimateEffect(1, 0.85, 'temperatura alta favorece vectores'),
    'plagas_insectos' when t >= 24 && t <= 32 =>
      const ClimateEffect(1, 0.75, 'temperatura optima acelera ciclo'),
    _ => null,
  };
}
