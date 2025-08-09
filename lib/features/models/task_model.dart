enum TaskStatus { notStarted, started, completed }

class Task {
  String id;
  String title;
  String description;
  String assignedTo;
  DateTime startDate;
  DateTime completeDate;
  TaskStatus status;
  bool isHighPriority;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.startDate,
    required this.completeDate,
    required this.status,
    this.isHighPriority = false,
  });
  
  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? assignedTo,
    DateTime? startDate,
    DateTime? completeDate,
    TaskStatus? status,
    bool? isHighPriority,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      startDate: startDate ?? this.startDate,
      completeDate: completeDate?? this.completeDate,
      status: status ?? this.status,
      isHighPriority: isHighPriority ?? this.isHighPriority,
    );
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      assignedTo: json['assignedTo'],
      startDate: DateTime.parse(json['startDate']),
      completeDate: DateTime.parse(json['completeDate']),
      status: TaskStatus.values[json['status']],
      isHighPriority: json['isHighPriority'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'assignedTo': assignedTo,
        'startDate': startDate.toIso8601String(),
        'completeDate':completeDate.toIso8601String(),
        'status': status.index,
        'isHighPriority': isHighPriority,
      };
}
