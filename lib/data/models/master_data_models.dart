/// Master Data Models

class MasterJob {
  final int id;
  final String name;

  MasterJob({
    required this.id,
    required this.name,
  });

  factory MasterJob.fromJson(Map<String, dynamic> json) {
    return MasterJob(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

class MasterEducationLevel {
  final int id;
  final String name;

  MasterEducationLevel({
    required this.id,
    required this.name,
  });

  factory MasterEducationLevel.fromJson(Map<String, dynamic> json) {
    return MasterEducationLevel(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

class MasterMaritalStatus {
  final int id;
  final String name;

  MasterMaritalStatus({
    required this.id,
    required this.name,
  });

  factory MasterMaritalStatus.fromJson(Map<String, dynamic> json) {
    return MasterMaritalStatus(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

class MasterFamilyPosition {
  final int id;
  final String name;

  MasterFamilyPosition({
    required this.id,
    required this.name,
  });

  factory MasterFamilyPosition.fromJson(Map<String, dynamic> json) {
    return MasterFamilyPosition(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}
