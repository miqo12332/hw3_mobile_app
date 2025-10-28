import 'package:flutter/material.dart';

class HomeworkList extends StatefulWidget {
  final List<double> values;
  final ValueChanged<List<double>> onChanged;

  const HomeworkList({
    super.key,
    required this.values,
    required this.onChanged,
  });

  @override
  State<HomeworkList> createState() => _HomeworkListState();
}

class _HomeworkListState extends State<HomeworkList> with SingleTickerProviderStateMixin {
  late List<TextEditingController> _controllers;
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _buildControllers();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _anim.forward();
  }

  void _buildControllers() {
    _controllers = widget.values.map((v) => TextEditingController(text: v.toStringAsFixed(0))).toList();
  }

  @override
  void didUpdateWidget(covariant HomeworkList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values.length != widget.values.length) {
      for (var c in _controllers) c.dispose();
      _buildControllers();
      setState(() {});
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    _anim.dispose();
    super.dispose();
  }

  void _addHomework() {
    if (widget.values.length >= 4) return;
    final newList = List<double>.from(widget.values)..add(100.0);
    widget.onChanged(newList);
  }

  void _removeHomework(int index) {
    final newList = List<double>.from(widget.values)..removeAt(index);
    widget.onChanged(newList);
  }

  void _resetHomeworks() {
    final newList = List<double>.filled(4, 100.0);
    widget.onChanged(newList);
  }

  void _onFieldChanged(int index, String text) {
    final parsed = double.tryParse(text) ?? 100.0;
    final clamped = parsed.clamp(0.0, 100.0);
    final newList = List<double>.from(widget.values);
    newList[index] = clamped;
    widget.onChanged(newList);
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = const Color(0xFF7C4DFF);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Homeworks (20% total)', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
            ),
            IconButton(
              onPressed: widget.values.length >= 4 ? null : _addHomework,
              icon: const Icon(Icons.add_circle_outline),
              color: Colors.cyanAccent,
              tooltip: 'Add homework (max 4)',
            ),
            IconButton(
              onPressed: _resetHomeworks,
              icon: const Icon(Icons.refresh),
              color: Colors.white24,
              tooltip: 'Reset homeworks to 100',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Column(
          children: List.generate(widget.values.length, (i) {
            if (i >= _controllers.length) {
              _controllers.add(TextEditingController(text: widget.values[i].toStringAsFixed(0)));
            }
            final ctrl = _controllers[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizeTransition(
                sizeFactor: CurvedAnimation(parent: _anim, curve: Curves.easeInOut),
                axisAlignment: 0.0,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor.withOpacity(0.25)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Homework ${i + 1}',
                            border: InputBorder.none,
                            suffixText: '%',
                            suffixStyle: const TextStyle(color: Colors.white54),
                          ),
                          onChanged: (v) => _onFieldChanged(i, v),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          ctrl.text = '100';
                          _onFieldChanged(i, '100');
                        },
                        icon: const Icon(Icons.check_circle_outline),
                        color: Colors.cyanAccent,
                      ),
                      IconButton(
                        onPressed: () => _removeHomework(i),
                        icon: const Icon(Icons.remove_circle_outline),
                        color: Colors.redAccent,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
