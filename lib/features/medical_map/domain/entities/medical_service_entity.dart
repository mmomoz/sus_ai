import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class MedicalServiceEntity extends Equatable {
  final String id;
  final String code;
  final String name;
  final String description;
  final String voiceDescription;
  final List<String> keywords;
  final String requiredLevel;
  final int priority;
  final IconData icon;
  final Color color;

  const MedicalServiceEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.voiceDescription,
    required this.keywords,
    required this.requiredLevel,
    required this.priority,
    required this.icon,
    required this.color,
  });

  @override
  List<Object?> get props => [id, code, name];
}
