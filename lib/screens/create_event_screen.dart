import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/countdown_event.dart';
import '../providers/events_provider.dart';
import '../theme/app_colors.dart';

class CreateEventScreen extends ConsumerStatefulWidget {
  final CountdownEvent? event;

  const CreateEventScreen({super.key, this.event});

  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  
  late DateTime _selectedDate;
  TimeOfDay? _selectedTime;
  int _selectedColorIndex = 0;
  String _selectedIcon = 'event';
  bool _isYearlyRepeat = false;
  List<ReminderType> _selectedReminders = [];

  bool get isEditing => widget.event != null;

  static const List<String> _iconNames = [
    'event',
    'celebration',
    'cake',
    'flight_takeoff',
    'favorite',
    'school',
    'work',
    'home',
    'star',
    'pets',
    'sports_soccer',
    'music_note',
  ];

  static const Map<String, IconData> _iconMap = {
    'event': Icons.event_rounded,
    'celebration': Icons.celebration_rounded,
    'cake': Icons.cake_rounded,
    'flight_takeoff': Icons.flight_takeoff_rounded,
    'favorite': Icons.favorite_rounded,
    'school': Icons.school_rounded,
    'work': Icons.work_rounded,
    'home': Icons.home_rounded,
    'star': Icons.star_rounded,
    'pets': Icons.pets_rounded,
    'sports_soccer': Icons.sports_soccer_rounded,
    'music_note': Icons.music_note_rounded,
  };

  @override
  void initState() {
    super.initState();
    if (widget.event != null) {
      _nameController.text = widget.event!.name;
      _selectedDate = widget.event!.targetDate;
      if (widget.event!.targetHour != null && widget.event!.targetMinute != null) {
        _selectedTime = TimeOfDay(
          hour: widget.event!.targetHour!,
          minute: widget.event!.targetMinute!,
        );
      }
      _selectedColorIndex = AppColors.eventColors.indexWhere(
        (c) => c.toARGB32() == widget.event!.colorValue,
      );
      if (_selectedColorIndex == -1) _selectedColorIndex = 0;
      _selectedIcon = widget.event!.iconName;
      _isYearlyRepeat = widget.event!.isYearlyRepeat;
      _selectedReminders = List.from(widget.event!.reminders);
    } else {
      _selectedDate = DateTime.now().add(const Duration(days: 7));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primaryPurple,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primaryPurple,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _saveEvent() {
    if (_formKey.currentState!.validate()) {
      final event = CountdownEvent(
        id: widget.event?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        targetDate: _selectedDate,
        targetHour: _selectedTime?.hour,
        targetMinute: _selectedTime?.minute,
        iconName: _selectedIcon,
        colorValue: AppColors.eventColors[_selectedColorIndex].toARGB32(),
        isYearlyRepeat: _isYearlyRepeat,
        reminders: _selectedReminders,
        createdAt: widget.event?.createdAt,
      );

      if (isEditing) {
        ref.read(eventsProvider.notifier).updateEvent(event);
      } else {
        ref.read(eventsProvider.notifier).addEvent(event);
      }

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Event' : 'New Countdown'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _saveEvent,
            child: Text(
              isEditing ? 'Save' : 'Create',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          physics: const BouncingScrollPhysics(),
          children: [
            Text(
              'Event Name',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              autofocus: !isEditing,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g., Birthday, Wedding, Vacation',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an event name';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            Text(
              'Date',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      color: AppColors.primaryPurple,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      DateFormat('EEEE, MMMM d, y').format(_selectedDate),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'Time (Optional)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectTime,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      color: AppColors.primaryPurple,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _selectedTime != null
                          ? _selectedTime!.format(context)
                          : 'Add a time',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: _selectedTime == null
                            ? (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)
                            : null,
                      ),
                    ),
                    const Spacer(),
                    if (_selectedTime != null)
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () {
                          setState(() {
                            _selectedTime = null;
                          });
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Color',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(
                AppColors.eventColors.length,
                (index) {
                  final isSelected = _selectedColorIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColorIndex = index;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.eventColors[index],
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: isDark ? Colors.white : Colors.black,
                                width: 3,
                              )
                            : null,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.eventColors[index].withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 22,
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Icon',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _iconNames.map((iconName) {
                final isSelected = _selectedIcon == iconName;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIcon = iconName;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.eventColors[_selectedColorIndex]
                          : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.eventColors[_selectedColorIndex]
                            : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                    ),
                    child: Icon(
                      _iconMap[iconName],
                      color: isSelected
                          ? Colors.white
                          : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      size: 24,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.repeat_rounded,
                    color: AppColors.primaryPurple,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Repeat Yearly',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          'For birthdays and anniversaries',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isYearlyRepeat,
                    onChanged: (value) {
                      setState(() {
                        _isYearlyRepeat = value;
                      });
                    },
                    activeThumbColor: AppColors.primaryPurple,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'Reminders',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 12),
            _buildReminderTile(ReminderType.oneDay, '1 day before'),
            const SizedBox(height: 8),
            _buildReminderTile(ReminderType.oneWeek, '1 week before'),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderTile(ReminderType type, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _selectedReminders.contains(type);

    return InkWell(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedReminders.remove(type);
          } else {
            _selectedReminders.add(type);
          }
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryPurple
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.notifications_active_rounded : Icons.notifications_outlined,
              color: isSelected ? AppColors.primaryPurple : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const Spacer(),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryPurple : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primaryPurple : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 16,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

