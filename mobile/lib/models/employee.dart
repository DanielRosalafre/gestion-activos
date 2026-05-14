class Employee {
  const Employee({
    this.id,
    required this.fullName,
    required this.email,
    required this.department,
  });

  final int? id;
  final String fullName;
  final String email;
  final String department;

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as int?,
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      department: json['department'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'department': department,
    };
  }
}
