import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/climate_data.dart';
import '../domain/disease_finding.dart';
import '../domain/incompatibility.dart';
import '../domain/protocols.dart';
import '../domain/string_normalizer.dart';
import '../domain/treatment.dart';
import '../domain/treatment_plan.dart';
import 'climate_guidance.dart';
import 'climate_severity_adjuster.dart';
import 'incompatibility_checker.dart';

class JsonTreatmentRepository implements TreatmentRepository {
  static const double _minCoveragePct = 5.0;
  static const List<String> _levels = [
    'minima',
    'leve',
    'moderada',
    'severa',
    'critica',
  ];

  final Map<String, dynamic> _catalog;
  final IncompatibilityChecker _checker;
  final Map<String, dynamic> _windows;
  final ClimateSeverityAdjuster _adjuster = ClimateSeverityAdjuster();

  JsonTreatmentRepository._(this._catalog, this._checker, this._windows);

  static Future<JsonTreatmentRepository> load() async {
    final root = jsonDecode(
      await rootBundle.loadString('assets/data/tratamientos.json'),
    ) as Map<String, dynamic>;
    final meta = root['_meta'] as Map<String, dynamic>;
    final incompatibilities = (meta['incompatibilities'] as List)
        .map((e) => Incompatibility.fromJson(e as Map<String, dynamic>))
        .toList();
    return JsonTreatmentRepository._(
      root,
      IncompatibilityChecker(incompatibilities),
      meta['application_windows'] as Map<String, dynamic>,
    );
  }

  @override
  TreatmentPlan buildComposite({
    required List<DiseaseFinding> findings,
    ClimateData? climate,
  }) {
    final priorities = findings
        .where((f) => f.coveragePct >= _minCoveragePct)
        .map((f) => _buildPriority(f, climate))
        .whereType<TreatmentPriority>()
        .toList()
      ..sort(
          (a, b) => _rank(b.severityLevel).compareTo(_rank(a.severityLevel)));
    return TreatmentPlan(
      priorities: priorities,
      warnings: _checker.findWarnings(priorities),
      applicationWindow: priorities.isEmpty
          ? null
          : _windows[priorities.first.severityLevel] as String?,
      climateGuidance: climate == null ? null : climateGuidance(climate),
    );
  }

  TreatmentPriority? _buildPriority(
      DiseaseFinding finding, ClimateData? climate) {
    final key = normalizeKey(finding.pathogenClass);
    final body = _catalog[key] as Map<String, dynamic>?;
    if (body == null) return null;
    final level = _adjuster.adjust(finding.severityLevel, key, climate);
    final entry = body['por_severidad'][level] as Map<String, dynamic>;
    return TreatmentPriority(
      pathogenClass: key,
      severityLevel: level,
      rationale:
          _rationale(finding, _rank(level) > _rank(finding.severityLevel)),
      actions: TreatmentActions(
        chemical: entry['quimico'] as String,
        cultural: entry['cultural'] as String,
        biological: entry['biologico'] as String,
        preventive: entry['preventivo'] as String,
        references: (body['references'] as List)
            .map((f) => Reference.fromJson(f as Map<String, dynamic>))
            .toList(),
      ),
    );
  }

  String _rationale(DiseaseFinding f, bool raisedByClimate) {
    final base = '${f.coveragePct.toStringAsFixed(0)}% del área foliar · '
        'severidad promedio ${f.avgSeverityPct.toStringAsFixed(1)}%';
    return raisedByClimate ? '$base · urgencia elevada por el clima' : base;
  }

  int _rank(String level) => _levels.indexOf(level);
}
