// 📍 Emplacement : lib/models/app_models.dart
// ⚠️ ATTENTION : Si vous avez déjà des classes dans ce fichier, NE LE REMPLACEZ PAS !
// Au lieu de ça, AJOUTEZ uniquement les classes manquantes à la fin de votre fichier existant.

import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════════════
// ENUMS
// ═══════════════════════════════════════════════════════════════════════════

enum DemandStatus {
  pending,      // En attente
  accepted,     // Acceptée
  rejected,     // Rejetée
  inProgress,   // En cours
  completed,    // Terminée
}

enum ReportStatus {
  sent,         // Envoyé
  read,         // Lu
  archived,     // Archivé
}

// ═══════════════════════════════════════════════════════════════════════════
// CHILD MODEL (Enfant)
// ═══════════════════════════════════════════════════════════════════════════

class Child {
  final String id;
  final String firstName;
  final String lastName;
  final String classe;
  final int age;
  final String? photoUrl;
  final List<TeacherAssignment> teachers;

  Child({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.classe,
    required this.age,
    this.photoUrl,
    this.teachers = const [],
  });

  // Propriétés calculées
  String get fullName => '$firstName $lastName';
  String get name => fullName;
  String get grade => classe;

  // Copie avec modification
  Child copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? classe,
    int? age,
    String? photoUrl,
    List<TeacherAssignment>? teachers,
  }) {
    return Child(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      classe: classe ?? this.classe,
      age: age ?? this.age,
      photoUrl: photoUrl ?? this.photoUrl,
      teachers: teachers ?? this.teachers,
    );
  }

  // Conversion vers Map (pour Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'classe': classe,
      'age': age,
      'photoUrl': photoUrl,
    };
  }

  // Création depuis Map (depuis Firebase)
  factory Child.fromMap(Map<String, dynamic> map) {
    return Child(
      id: map['id'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      classe: map['classe'] ?? '',
      age: map['age'] ?? 0,
      photoUrl: map['photoUrl'],
      teachers: [],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TEACHER MODEL (Professeur)
// ═══════════════════════════════════════════════════════════════════════════

class Teacher {
  final String id;
  final String firstName;
  final String lastName;
  final String? subject;
  final String? level;
  final double? rating;
  final int? totalReviews;
  final double? pricePerHour;
  final String? location;
  final String? profileImageUrl;
  final List<String>? specialties;
  final String? bio;
  final bool? isVerified;
  final int? completedSessions;

  Teacher({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.subject,
    this.level,
    this.rating,
    this.totalReviews,
    this.pricePerHour,
    this.location,
    this.profileImageUrl,
    this.specialties,
    this.bio,
    this.isVerified,
    this.completedSessions,
  });

  // Propriétés calculées
  String get fullName => '$firstName $lastName';
  String get name => fullName;

  // Conversion vers Map (pour Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'subject': subject,
      'level': level,
      'rating': rating,
      'totalReviews': totalReviews,
      'pricePerHour': pricePerHour,
      'location': location,
      'profileImageUrl': profileImageUrl,
      'specialties': specialties,
      'bio': bio,
      'isVerified': isVerified,
      'completedSessions': completedSessions,
    };
  }

  // Création depuis Map (depuis Firebase)
  factory Teacher.fromMap(Map<String, dynamic> map) {
    return Teacher(
      id: map['id'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      subject: map['subject'],
      level: map['level'],
      rating: map['rating']?.toDouble(),
      totalReviews: map['totalReviews'],
      pricePerHour: map['pricePerHour']?.toDouble(),
      location: map['location'],
      profileImageUrl: map['profileImageUrl'],
      specialties: map['specialties'] != null 
          ? List<String>.from(map['specialties']) 
          : null,
      bio: map['bio'],
      isVerified: map['isVerified'],
      completedSessions: map['completedSessions'],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TEACHER ASSIGNMENT MODEL (Attribution professeur)
// ═══════════════════════════════════════════════════════════════════════════

class TeacherAssignment {
  final String? id;
  final String? teacherId;
  final Teacher? teacher;
  final String? subjectName;
  final int? completedSessions;
  final int? totalSessions;
  final double? progress;
  final DateTime? startDate;
  final DateTime? assignedDate;
  final DateTime? nextSessionDate;

  TeacherAssignment({
    this.id,
    this.teacherId,
    this.teacher,
    this.subjectName,
    this.completedSessions,
    this.totalSessions,
    this.progress,
    this.startDate,
    this.assignedDate,
    this.nextSessionDate,
  });

  // Getters sûrs (évitent les null)
  int get safeCompletedSessions => completedSessions ?? 0;
  int get safeTotalSessions => totalSessions ?? 0;
  DateTime get safeAssignedDate => assignedDate ?? DateTime.now();

  // Conversion vers Map (pour Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teacherId': teacherId,
      'subjectName': subjectName,
      'completedSessions': completedSessions,
      'totalSessions': totalSessions,
      'progress': progress,
      'startDate': startDate?.toIso8601String(),
      'assignedDate': assignedDate?.toIso8601String(),
      'nextSessionDate': nextSessionDate?.toIso8601String(),
    };
  }

  // Création depuis Map (depuis Firebase)
  factory TeacherAssignment.fromMap(Map<String, dynamic> map) {
    return TeacherAssignment(
      id: map['id'],
      teacherId: map['teacherId'],
      subjectName: map['subjectName'],
      completedSessions: map['completedSessions'],
      totalSessions: map['totalSessions'],
      progress: map['progress']?.toDouble(),
      startDate: map['startDate'] != null 
          ? DateTime.parse(map['startDate']) 
          : null,
      assignedDate: map['assignedDate'] != null 
          ? DateTime.parse(map['assignedDate']) 
          : null,
      nextSessionDate: map['nextSessionDate'] != null 
          ? DateTime.parse(map['nextSessionDate']) 
          : null,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TEACHER REPORT MODEL (Rapport professeur)
// ═══════════════════════════════════════════════════════════════════════════

class TeacherReport {
  final String? id;
  final String? childId;
  final String? teacherId;
  final Teacher? teacher;
  final Child? child;
  final String? subjectName;
  final String? reportContent;
  final String? content;
  final double? studentProgress;
  final String? strengths;
  final String? areasToImprove;
  final String? weaknesses;
  final String? recommendations;
  final DateTime? reportDate;
  final ReportStatus? status;
  final int? sessionNumber;

  TeacherReport({
    this.id,
    this.childId,
    this.teacherId,
    this.teacher,
    this.child,
    this.subjectName,
    this.reportContent,
    this.content,
    this.studentProgress,
    this.strengths,
    this.areasToImprove,
    this.weaknesses,
    this.recommendations,
    this.reportDate,
    this.status,
    this.sessionNumber,
  });

  // Getters sûrs
  String get actualContent => content ?? reportContent ?? '';
  DateTime get safeReportDate => reportDate ?? DateTime.now();

  // Conversion vers Map (pour Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'childId': childId,
      'teacherId': teacherId,
      'subjectName': subjectName,
      'reportContent': reportContent,
      'content': content,
      'studentProgress': studentProgress,
      'strengths': strengths,
      'areasToImprove': areasToImprove,
      'weaknesses': weaknesses,
      'recommendations': recommendations,
      'reportDate': reportDate?.toIso8601String(),
      'status': status?.name,
      'sessionNumber': sessionNumber,
    };
  }

  // Création depuis Map (depuis Firebase)
  factory TeacherReport.fromMap(Map<String, dynamic> map) {
    return TeacherReport(
      id: map['id'],
      childId: map['childId'],
      teacherId: map['teacherId'],
      subjectName: map['subjectName'],
      reportContent: map['reportContent'],
      content: map['content'],
      studentProgress: map['studentProgress']?.toDouble(),
      strengths: map['strengths'],
      areasToImprove: map['areasToImprove'],
      weaknesses: map['weaknesses'],
      recommendations: map['recommendations'],
      reportDate: map['reportDate'] != null 
          ? DateTime.parse(map['reportDate']) 
          : null,
      status: map['status'] != null 
          ? ReportStatus.values.firstWhere((e) => e.name == map['status']) 
          : null,
      sessionNumber: map['sessionNumber'],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// COURSE DEMAND MODEL (Demande de cours)
// ═══════════════════════════════════════════════════════════════════════════

class CourseDemand {
  final String? id;
  final Child? child;
  final String? subjectName;
  final String? motivation;
  final String? currentLevel;
  final DateTime? createdAt;
  final DemandStatus? status;

  CourseDemand({
    this.id,
    this.child,
    this.subjectName,
    this.motivation,
    this.currentLevel,
    this.createdAt,
    this.status,
  });

  // Getter sûr
  DateTime get safeCreatedAt => createdAt ?? DateTime.now();

  // Conversion vers Map (pour Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'childId': child?.id,
      'subjectName': subjectName,
      'motivation': motivation,
      'currentLevel': currentLevel,
      'createdAt': createdAt?.toIso8601String(),
      'status': status?.name,
    };
  }

  // Création depuis Map (depuis Firebase)
  factory CourseDemand.fromMap(Map<String, dynamic> map) {
    return CourseDemand(
      id: map['id'],
      subjectName: map['subjectName'],
      motivation: map['motivation'],
      currentLevel: map['currentLevel'],
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : null,
      status: map['status'] != null 
          ? DemandStatus.values.firstWhere((e) => e.name == map['status']) 
          : null,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// EXTENSIONS POUR LES ENUMS
// ═══════════════════════════════════════════════════════════════════════════

extension DemandStatusExtension on DemandStatus {
  String get label {
    switch (this) {
      case DemandStatus.pending:
        return 'En attente';
      case DemandStatus.accepted:
        return 'Acceptée';
      case DemandStatus.rejected:
        return 'Rejetée';
      case DemandStatus.inProgress:
        return 'En cours';
      case DemandStatus.completed:
        return 'Terminée';
    }
  }

  Color get color {
    switch (this) {
      case DemandStatus.pending:
        return Colors.orange;
      case DemandStatus.accepted:
        return Colors.green;
      case DemandStatus.rejected:
        return Colors.red;
      case DemandStatus.inProgress:
        return Colors.blue;
      case DemandStatus.completed:
        return Colors.grey;
    }
  }

  IconData get icon {
    switch (this) {
      case DemandStatus.pending:
        return Icons.schedule;
      case DemandStatus.accepted:
        return Icons.check_circle;
      case DemandStatus.rejected:
        return Icons.cancel;
      case DemandStatus.inProgress:
        return Icons.play_circle;
      case DemandStatus.completed:
        return Icons.task_alt;
    }
  }
}

extension ReportStatusExtension on ReportStatus {
  String get label {
    switch (this) {
      case ReportStatus.sent:
        return 'Envoyé';
      case ReportStatus.read:
        return 'Lu';
      case ReportStatus.archived:
        return 'Archivé';
    }
  }

  Color get color {
    switch (this) {
      case ReportStatus.sent:
        return Colors.blue;
      case ReportStatus.read:
        return Colors.green;
      case ReportStatus.archived:
        return Colors.grey;
    }
  }
}