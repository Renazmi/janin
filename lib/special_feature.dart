import 'package:flutter/material.dart';

class SpecialFeatureScreen extends StatefulWidget {
  const SpecialFeatureScreen({super.key});

  @override
  State<SpecialFeatureScreen> createState() => _SpecialFeatureScreenState();
}

class _SpecialFeatureScreenState extends State<SpecialFeatureScreen> {
  final List<String> days = ['MON', 'TUE', 'WED', 'THU', 'FRI'];
  int selectedDayIndex = 0;

  // Each day has its own list of schedules
  final Map<String, List<Map<String, String>>> schedules = {
    'MON': [],
    'TUE': [],
    'WED': [],
    'THU': [],
    'FRI': [],
  };

  void _addSchedule(String day, Map<String, String> newSchedule) {
    setState(() {
      schedules[day]!.add(newSchedule);
    });
  }

  void _editSchedule(String day, int index, Map<String, String> updatedSchedule) {
    setState(() {
      schedules[day]![index] = updatedSchedule;
    });
  }

  void _deleteSchedule(String day, int index) {
    setState(() {
      schedules[day]!.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.purple[100],
      Colors.green[100],
      Colors.blue[100],
      Colors.orange[100],
      Colors.yellow[100],
    ];

    final currentDay = days[selectedDayIndex];
    final currentSchedules = schedules[currentDay]!;

    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text("Class Schedule"),
        centerTitle: true,
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Day Tabs
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(days.length, (index) {
                return GestureDetector(
                  onTap: () => setState(() => selectedDayIndex = index),
                  child: _DayTab(
                    label: days[index],
                    selected: selectedDayIndex == index,
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),

            // Schedule List
            Expanded(
              child: currentSchedules.isEmpty
                  ? const Center(
                      child: Text(
                        'No schedule yet.\nTap the + button to add one!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    )
                  : ListView.builder(
                      itemCount: currentSchedules.length,
                      itemBuilder: (context, index) {
                        final schedule = currentSchedules[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: colors[index % colors.length],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            title: Text(
                              schedule['subject'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            subtitle: Text(
                              '${schedule['time']}\n${schedule['room']}',
                              style: const TextStyle(fontSize: 14, height: 1.4),
                            ),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ScheduleFormScreen(
                                        initialData: schedule,
                                        onSave: (updatedSchedule) =>
                                            _editSchedule(
                                          currentDay,
                                          index,
                                          updatedSchedule,
                                        ),
                                      ),
                                    ),
                                  );
                                } else if (value == 'delete') {
                                  _deleteSchedule(currentDay, index);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ScheduleFormScreen(
                onSave: (newSchedule) => _addSchedule(currentDay, newSchedule),
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// 🔹 Small widget for day tabs
class _DayTab extends StatelessWidget {
  final String label;
  final bool selected;

  const _DayTab({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? Colors.blue[700] : Colors.blue[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : Colors.black87,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// 🔹 Schedule Form Screen
class ScheduleFormScreen extends StatefulWidget {
  final Map<String, String>? initialData;
  final Function(Map<String, String>) onSave;

  const ScheduleFormScreen({super.key, this.initialData, required this.onSave});

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _subjectController;
  late final TextEditingController _timeController;
  late final TextEditingController _roomController;

  @override
  void initState() {
    super.initState();
    _subjectController =
        TextEditingController(text: widget.initialData?['subject'] ?? '');
    _timeController =
        TextEditingController(text: widget.initialData?['time'] ?? '');
    _roomController =
        TextEditingController(text: widget.initialData?['room'] ?? '');
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _timeController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      widget.onSave({
        'subject': _subjectController.text,
        'time': _timeController.text,
        'room': _roomController.text,
      });
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialData != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Schedule' : 'Add Schedule'),
        centerTitle: true,
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(labelText: 'Subject'),
                validator: (value) =>
                    value!.isEmpty ? 'Enter subject name' : null,
              ),
              TextFormField(
                controller: _timeController,
                decoration: const InputDecoration(labelText: 'Time'),
                validator: (value) =>
                    value!.isEmpty ? 'Enter schedule time' : null,
              ),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(labelText: 'Room'),
                validator: (value) =>
                    value!.isEmpty ? 'Enter room name' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                ),
                child: Text(isEditing ? 'Save Changes' : 'Add Schedule'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
