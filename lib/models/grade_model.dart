class GradeModel {
  double participation;
  List<double> homeworks;
  double presentation;
  double mid1;
  double mid2;
  double finalProject;

  GradeModel({
    required this.participation,
    required this.homeworks,
    required this.presentation,
    required this.mid1,
    required this.mid2,
    required this.finalProject,
  });

  factory GradeModel.defaults() => GradeModel(
    participation: 100,
    homeworks: List<double>.filled(4, 100.0),
    presentation: 100,
    mid1: 100,
    mid2: 100,
    finalProject: 100,
  );

  Map<String, dynamic> toJson() => {
    'participation': participation,
    'homeworks': homeworks,
    'presentation': presentation,
    'mid1': mid1,
    'mid2': mid2,
    'finalProject': finalProject,
  };

  factory GradeModel.fromJson(Map<String, dynamic> j) {
    List<double> hw = [];
    if (j['homeworks'] is List) {
      for (var e in j['homeworks']) {
        if (e is num) {
          hw.add(e.toDouble());
        } else {
          hw.add(double.tryParse(e.toString()) ?? 100.0);
        }
      }
    }
    if (hw.isEmpty) hw = List<double>.filled(4, 100.0);

    double parseNum(dynamic d, double fallback) {
      if (d is num) return d.toDouble();
      return double.tryParse(d?.toString() ?? '') ?? fallback;
    }

    return GradeModel(
      participation: parseNum(j['participation'], 100.0),
      homeworks: hw,
      presentation: parseNum(j['presentation'], 100.0),
      mid1: parseNum(j['mid1'], 100.0),
      mid2: parseNum(j['mid2'], 100.0),
      finalProject: parseNum(j['finalProject'], 100.0),
    );
  }

  double calculateFinal() {
    final hwAvg = homeworks.isEmpty ? 0.0 : (homeworks.reduce((a, b) => a + b) / homeworks.length);
    final result = participation * 0.10 +
        hwAvg * 0.20 +
        presentation * 0.10 +
        mid1 * 0.10 +
        mid2 * 0.20 +
        finalProject * 0.30;
    return double.parse(result.toStringAsFixed(2));
  }

  void resetToDefaults() {
    final def = GradeModel.defaults();
    participation = def.participation;
    homeworks = List<double>.from(def.homeworks);
    presentation = def.presentation;
    mid1 = def.mid1;
    mid2 = def.mid2;
    finalProject = def.finalProject;
  }

  static String letterGrade(double score) {
    if (score >= 97) return 'A+';
    if (score >= 93) return 'A';
    if (score >= 90) return 'A-';
    if (score >= 87) return 'B+';
    if (score >= 82) return 'B';
    if (score >= 80) return 'B-';
    if (score >= 77) return 'C+';
    if (score >= 72) return 'C';
    if (score >= 70) return 'C-';
    if (score >= 67) return 'D+';
    if (score >= 62) return 'D';
    if (score >= 60) return 'D-';
    return 'F';
  }
}
