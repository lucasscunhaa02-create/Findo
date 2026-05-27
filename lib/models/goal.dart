import 'package:flutter/material.dart';

class Goal {
  final String id;
  final String userId;
  final String title;
  final double targetAmount;
  final double savedAmount;

  /// Stored as [IconData.codePoint] in sqflite.
  final IconData icon;

  /// Stored as [color.toARGB32()] in sqflite.
  final Color color;

  final DateTime? deadline;

  Goal({
    required this.id,
    required this.userId,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.icon,
    required this.color,
    this.deadline,
  });

  // ── Computed ───────────────────────────────────────────────────────────────

  /// Progress fraction between 0.0 and 1.0 (capped at 1.0).
  double get progress =>
      targetAmount > 0 ? (savedAmount / targetAmount).clamp(0.0, 1.0) : 0.0;

  bool get isCompleted => savedAmount >= targetAmount;

  double get remainingAmount => (targetAmount - savedAmount).clamp(0.0, double.infinity);

  // ── sqflite serialization ──────────────────────────────────────────────────

  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'] as String,
      userId: (map['user_id'] as String?) ?? '',
      title: map['title'] as String,
      targetAmount: (map['target_amount'] as num).toDouble(),
      savedAmount: (map['saved_amount'] as num).toDouble(),
      icon: _iconFromCodePoint(map['icon_code'] as int),
      color: Color(map['color_value'] as int),
      deadline: map['deadline'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['deadline'] as int)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'target_amount': targetAmount,
      'saved_amount': savedAmount,
      'icon_code': icon.codePoint,
      'color_value': color.toARGB32(),
      'deadline': deadline?.millisecondsSinceEpoch,
    };
  }

  // ── Immutable copy ─────────────────────────────────────────────────────────

  Goal copyWith({
    String? id,
    String? userId,
    String? title,
    double? targetAmount,
    double? savedAmount,
    IconData? icon,
    Color? color,
    DateTime? deadline,
    bool clearDeadline = false,
  }) {
    return Goal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      deadline: clearDeadline ? null : (deadline ?? this.deadline),
    );
  }

  @override
  String toString() =>
      'Goal(id: $id, title: $title, saved: $savedAmount / $targetAmount)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Goal && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// Helper: constructs IconData from a runtime codePoint (from sqflite).
IconData _iconFromCodePoint(int codePoint) =>
    IconData(codePoint, fontFamily: 'MaterialIcons'); // ignore: non_const_argument_for_const_parameter
