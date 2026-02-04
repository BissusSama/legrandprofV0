import 'package:flutter/material.dart';

/// États possibles d'une mission pour déterminer l'action suivante
enum MissionActionState {
  /// Mission nouvellement acceptée - besoin de définir la date du 1er cours
  needsFirstCourseDate,
  
  /// Premier cours déclaré comme effectué - besoin de rédiger le rapport
  needsFirstReport,
  
  /// Premier rapport soumis - besoin de programmer les séances futures
  needsProgramming,
  
  /// Tout est configuré - mission en cours normal
  active,
  
  /// Cours déclaré - en attente de rapport
  awaitingReport,
}

/// Modèle pour représenter une mission avec son état
class MissionCard {
  final String id;
  final String studentName;
  final String studentInitials;
  final String studentLevel;
  final String subject;
  final MissionActionState actionState;
  final DateTime? firstCourseDate;
  final bool hasFirstReport;
  final bool hasProgramming;

  MissionCard({
    required this.id,
    required this.studentName,
    required this.studentInitials,
    required this.studentLevel,
    required this.subject,
    required this.actionState,
    this.firstCourseDate,
    this.hasFirstReport = false,
    this.hasProgramming = false,
  });

  /// Retourne le label à afficher sur la carte (Date, Rapport, Programme)
  String get actionLabel {
    switch (actionState) {
      case MissionActionState.needsFirstCourseDate:
        return 'Date';
      case MissionActionState.needsFirstReport:
      case MissionActionState.awaitingReport:
        return 'Rapport';
      case MissionActionState.needsProgramming:
        return 'Programme';
      case MissionActionState.active:
        return 'Actif';
    }
  }

  /// Retourne la couleur du badge selon l'état
  Color get badgeColor {
    switch (actionState) {
      case MissionActionState.needsFirstCourseDate:
        return const Color(0xFFDE2525); // Rouge - urgent
      case MissionActionState.needsFirstReport:
      case MissionActionState.awaitingReport:
        return const Color(0xFFF59E0B); // Orange - important
      case MissionActionState.needsProgramming:
        return const Color(0xFF6B4CE6); // Violet - à faire
      case MissionActionState.active:
        return const Color(0xFF10B981); // Vert - ok
    }
  }

  /// Détermine l'état suivant après une action
  MissionCard moveToNextState() {
    MissionActionState nextState;
    
    switch (actionState) {
      case MissionActionState.needsFirstCourseDate:
        // Après avoir défini la date, on attend que le cours soit fait puis le rapport
        nextState = MissionActionState.awaitingReport;
        break;
      case MissionActionState.needsFirstReport:
      case MissionActionState.awaitingReport:
        // Après le premier rapport, on doit programmer les séances
        nextState = MissionActionState.needsProgramming;
        break;
      case MissionActionState.needsProgramming:
        // Après la programmation, la mission est active
        nextState = MissionActionState.active;
        break;
      case MissionActionState.active:
        // Reste active
        nextState = MissionActionState.active;
        break;
    }

    return MissionCard(
      id: id,
      studentName: studentName,
      studentInitials: studentInitials,
      studentLevel: studentLevel,
      subject: subject,
      actionState: nextState,
      firstCourseDate: firstCourseDate,
      hasFirstReport: actionState == MissionActionState.needsFirstReport ? true : hasFirstReport,
      hasProgramming: actionState == MissionActionState.needsProgramming ? true : hasProgramming,
    );
  }

  /// Crée une copie avec des modifications
  MissionCard copyWith({
    String? id,
    String? studentName,
    String? studentInitials,
    String? studentLevel,
    String? subject,
    MissionActionState? actionState,
    DateTime? firstCourseDate,
    bool? hasFirstReport,
    bool? hasProgramming,
  }) {
    return MissionCard(
      id: id ?? this.id,
      studentName: studentName ?? this.studentName,
      studentInitials: studentInitials ?? this.studentInitials,
      studentLevel: studentLevel ?? this.studentLevel,
      subject: subject ?? this.subject,
      actionState: actionState ?? this.actionState,
      firstCourseDate: firstCourseDate ?? this.firstCourseDate,
      hasFirstReport: hasFirstReport ?? this.hasFirstReport,
      hasProgramming: hasProgramming ?? this.hasProgramming,
    );
  }
}
