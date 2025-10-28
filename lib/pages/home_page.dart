import 'package:flutter/material.dart';
import '../models/grade_model.dart';
import '../services/grade_storage.dart';
import '../widgets/homework_list.dart';

class GradeHomePage extends StatefulWidget {
  const GradeHomePage({super.key});

  @override
  State<GradeHomePage> createState() => _GradeHomePageState();
}

class _GradeHomePageState extends State<GradeHomePage> with SingleTickerProviderStateMixin {
  final TextEditingController participationCtrl = TextEditingController();
  final TextEditingController presentationCtrl = TextEditingController();
  final TextEditingController mid1Ctrl = TextEditingController();
  final TextEditingController mid2Ctrl = TextEditingController();
  final TextEditingController finalCtrl = TextEditingController();

  List<double> homeworks = [];
  double? _result;
  late AnimationController _fadeAnim;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fadeAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _loadData();
  }

  Future<void> _loadData() async {
    final model = await GradeStorage.load();
    participationCtrl.text = model.participation.toStringAsFixed(0);
    presentationCtrl.text = model.presentation.toStringAsFixed(0);
    mid1Ctrl.text = model.mid1.toStringAsFixed(0);
    mid2Ctrl.text = model.mid2.toStringAsFixed(0);
    finalCtrl.text = model.finalProject.toStringAsFixed(0);
    homeworks = List<double>.from(model.homeworks);
    setState(() => _loading = false);
    _fadeAnim.forward();
  }

  @override
  void dispose() {
    participationCtrl.dispose();
    presentationCtrl.dispose();
    mid1Ctrl.dispose();
    mid2Ctrl.dispose();
    finalCtrl.dispose();
    _fadeAnim.dispose();
    super.dispose();
  }

  double _parseOrDefault(TextEditingController c) {
    final t = c.text.trim();
    if (t.isEmpty) return 100.0;
    return double.tryParse(t)!.clamp(0.0, 100.0);
  }

  void _calculate() {
    final model = GradeModel(
      participation: _parseOrDefault(participationCtrl),
      homeworks: homeworks,
      presentation: _parseOrDefault(presentationCtrl),
      mid1: _parseOrDefault(mid1Ctrl),
      mid2: _parseOrDefault(mid2Ctrl),
      finalProject: _parseOrDefault(finalCtrl),
    );
    final res = model.calculateFinal();
    setState(() {
      _result = res;
    });
    GradeStorage.save(model);
  }

  void _save() {
    final model = GradeModel(
      participation: _parseOrDefault(participationCtrl),
      homeworks: homeworks,
      presentation: _parseOrDefault(presentationCtrl),
      mid1: _parseOrDefault(mid1Ctrl),
      mid2: _parseOrDefault(mid2Ctrl),
      finalProject: _parseOrDefault(finalCtrl),
    );
    GradeStorage.save(model);
  }

  void _resetAll() {
    participationCtrl.text = '100';
    presentationCtrl.text = '100';
    mid1Ctrl.text = '100';
    mid2Ctrl.text = '100';
    finalCtrl.text = '100';
    homeworks = List<double>.filled(4, 100.0);
    _result = null;
    GradeStorage.clear();
    setState(() {});
  }

  Widget _gradeField(String label, TextEditingController ctrl) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF7C4DFF)),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: Colors.white, fontFamily: 'RobotoMono'),
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          suffixText: '%',
          suffixStyle: const TextStyle(color: Colors.white54),
        ),
        onChanged: (_) => _save(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Final Grade Calculator'),
        actions: [
          IconButton(onPressed: _resetAll, icon: const Icon(Icons.delete_forever)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _gradeField('Participation (10%)', participationCtrl),
              const SizedBox(height: 12),
              HomeworkList(values: homeworks, onChanged: (v) { setState(() => homeworks = v); _save(); }),
              const SizedBox(height: 12),
              _gradeField('Group Presentation (10%)', presentationCtrl),
              const SizedBox(height: 12),
              _gradeField('Midterm Exam 1 (10%)', mid1Ctrl),
              const SizedBox(height: 12),
              _gradeField('Midterm Exam 2 (20%)', mid2Ctrl),
              const SizedBox(height: 12),
              _gradeField('Final Project (30%)', finalCtrl),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.calculate),
                label: const Text('CALCULATE'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C4DFF), // neon purple
                  foregroundColor: Colors.white,             // text and icon color
                  textStyle: const TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.bold),
                ),
                onPressed: _calculate,
              ),

              const SizedBox(height: 20),
              Center(
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(colors: [Color(0xFF7C4DFF), Color(0xFF0D0D0D)]),
                    boxShadow: [
                      BoxShadow(color: Colors.purpleAccent.withAlpha((0.5 * 255).toInt()), blurRadius: 20, spreadRadius: 5),
                      BoxShadow(color: Colors.cyanAccent.withAlpha((0.3 * 255).toInt()), blurRadius: 30, spreadRadius: 10),
                    ],

                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _result?.toStringAsFixed(2) ?? '--',
                        style: const TextStyle(fontSize: 32, color: Colors.white, fontFamily: 'RobotoMono'),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _result == null ? '--' : GradeModel.letterGrade(_result!),
                        style: const TextStyle(fontSize: 18, color: Colors.cyanAccent, fontFamily: 'RobotoMono'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
