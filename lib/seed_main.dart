// Ejecutar con: flutter run -t lib/seed_main.dart
// Sembrar datos reales de Bolivia en Firestore para el MVP
// Correr UNA SOLA VEZ contra el proyecto Firebase correcto.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SeedApp());
}

class SeedApp extends StatelessWidget {
  const SeedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: _seed,
            child: const Text('Sembrar datos en Firestore'),
          ),
        ),
      ),
    );
  }
}

Future<void> _seed() async {
  final db = FirebaseFirestore.instance;
  debugPrint('Iniciando seed...');
  await _seedCenters(db);
  await _seedSpecialties(db);
  await _seedUsers(db);
  await _seedDoctors(db);
  await _seedAgendas(db);
  debugPrint('Seed completado.');
}

// ─── Centros de Salud ─────────────────────────────────────────────────────────

Future<void> _seedCenters(FirebaseFirestore db) async {
  final centers = [
    {
      'id': 'CS-LPZ-001',
      'name': 'Centro de Salud San Pedro',
      'type': 'Centro de salud',
      'level': 'Primer nivel',
      'department': 'La Paz',
      'municipality': 'La Paz',
      'zone': 'San Pedro',
      'address': 'Calle Héroes del Acre s/n, Zona San Pedro, La Paz',
      'phone': '2-2345678',
      'lat': -16.4897,
      'lng': -68.1193,
      'services': ['Medicina General', 'Enfermería', 'Vacunas', 'Odontología'],
      'openingHours': {'lunes-viernes': '08:00-16:00', 'sábado': '08:00-12:00'},
      'schedule': '08:00 - 16:00',
      'rating': 4.8,
      'emergencyAvailable': false,
      'hasWheelchairAccess': true,
      'isOpen': true,
      'distanceKm': 0.4,
    },
    {
      'id': 'CS-LPZ-002',
      'name': 'Centro de Salud Miraflores',
      'type': 'Centro de salud',
      'level': 'Primer nivel',
      'department': 'La Paz',
      'municipality': 'La Paz',
      'zone': 'Miraflores',
      'address': 'Av. Bush 123, Miraflores, La Paz',
      'phone': '2-2456789',
      'lat': -16.4985,
      'lng': -68.1234,
      'services': ['Medicina General', 'Odontología', 'Laboratorio', 'Farmacia'],
      'openingHours': {'lunes-viernes': '08:00-17:00'},
      'schedule': '08:00 - 17:00',
      'rating': 4.6,
      'emergencyAvailable': false,
      'hasWheelchairAccess': true,
      'isOpen': true,
      'distanceKm': 1.2,
    },
    {
      'id': 'CS-LPZ-003',
      'name': 'Centro de Salud Sopocachi',
      'type': 'Centro de salud',
      'level': 'Primer nivel',
      'department': 'La Paz',
      'municipality': 'La Paz',
      'zone': 'Sopocachi',
      'address': 'Calle 20 de Octubre 543, Sopocachi, La Paz',
      'phone': '2-2567890',
      'lat': -16.5123,
      'lng': -68.1178,
      'services': ['Medicina General', 'Control prenatal', 'Pediatría', 'Enfermería'],
      'openingHours': {'lunes-viernes': '08:00-16:30'},
      'schedule': '08:00 - 16:30',
      'rating': 4.3,
      'emergencyAvailable': false,
      'hasWheelchairAccess': true,
      'isOpen': true,
      'distanceKm': 1.8,
    },
    {
      'id': 'CS-LPZ-004',
      'name': 'Centro de Salud Cotahuma',
      'type': 'Centro de salud',
      'level': 'Primer nivel',
      'department': 'La Paz',
      'municipality': 'La Paz',
      'zone': 'Cotahuma',
      'address': 'Av. Libertador Bolívar 890, Cotahuma, La Paz',
      'phone': '2-2678901',
      'lat': -16.5201,
      'lng': -68.1267,
      'services': ['Medicina General', 'Odontología', 'Vacunas', 'Adulto mayor'],
      'openingHours': {'lunes-viernes': '08:00-16:00'},
      'schedule': '08:00 - 16:00',
      'rating': 4.2,
      'emergencyAvailable': false,
      'hasWheelchairAccess': false,
      'isOpen': true,
      'distanceKm': 2.1,
    },
    {
      'id': 'CS-LPZ-005',
      'name': 'Centro de Salud Periférica Sur',
      'type': 'Centro de salud',
      'level': 'Primer nivel',
      'department': 'La Paz',
      'municipality': 'La Paz',
      'zone': 'Periférica',
      'address': 'Calle Periférica 234, La Paz',
      'phone': '2-2789012',
      'lat': -16.5345,
      'lng': -68.1389,
      'services': ['Medicina General', 'Pediatría', 'Control prenatal', 'Laboratorio'],
      'openingHours': {'lunes-viernes': '08:00-16:00'},
      'schedule': '08:00 - 16:00',
      'rating': 4.0,
      'emergencyAvailable': false,
      'hasWheelchairAccess': false,
      'isOpen': true,
      'distanceKm': 3.5,
    },
    {
      'id': 'HOS-LPZ-001',
      'name': 'Hospital de Clínicas',
      'type': 'Hospital',
      'level': 'Tercer nivel',
      'department': 'La Paz',
      'municipality': 'La Paz',
      'zone': 'Miraflores',
      'address': 'Av. Saavedra s/n, Miraflores, La Paz',
      'phone': '2-2456700',
      'lat': -16.4968,
      'lng': -68.1201,
      'services': ['Emergencia', 'Medicina Interna', 'Cirugía', 'UCI', 'Traumatología'],
      'openingHours': {'lunes-domingo': '00:00-24:00'},
      'schedule': '24 horas',
      'rating': 4.2,
      'emergencyAvailable': true,
      'hasWheelchairAccess': true,
      'isOpen': true,
      'distanceKm': 2.4,
    },
    {
      'id': 'HOS-LPZ-002',
      'name': 'Hospital del Niño',
      'type': 'Hospital',
      'level': 'Tercer nivel',
      'department': 'La Paz',
      'municipality': 'La Paz',
      'zone': 'Miraflores',
      'address': 'Av. Saavedra 2235, Miraflores, La Paz',
      'phone': '2-2244848',
      'lat': -16.4955,
      'lng': -68.1212,
      'services': ['Emergencia', 'Pediatría', 'Neonatología', 'Cirugía Pediátrica'],
      'openingHours': {'lunes-domingo': '00:00-24:00'},
      'schedule': '24 horas',
      'rating': 4.5,
      'emergencyAvailable': true,
      'hasWheelchairAccess': true,
      'isOpen': true,
      'distanceKm': 2.6,
    },
    {
      'id': 'HOS-LPZ-003',
      'name': 'Hospital Obrero N°1',
      'type': 'Hospital',
      'level': 'Segundo nivel',
      'department': 'La Paz',
      'municipality': 'La Paz',
      'zone': 'Miraflores',
      'address': 'Av. Brasil 239, La Paz',
      'phone': '2-2242525',
      'lat': -16.4932,
      'lng': -68.1199,
      'services': ['Emergencia', 'Medicina General', 'Traumatología', 'Laboratorio'],
      'openingHours': {'lunes-domingo': '00:00-24:00'},
      'schedule': '24 horas',
      'rating': 4.0,
      'emergencyAvailable': true,
      'hasWheelchairAccess': true,
      'isOpen': true,
      'distanceKm': 3.1,
    },
    {
      'id': 'CS-CBB-001',
      'name': 'Centro de Salud Cala Cala',
      'type': 'Centro de salud',
      'level': 'Primer nivel',
      'department': 'Cochabamba',
      'municipality': 'Cercado',
      'zone': 'Cala Cala',
      'address': 'Av. América 456, Cala Cala, Cochabamba',
      'phone': '4-4251234',
      'lat': -17.3942,
      'lng': -66.1568,
      'services': ['Medicina General', 'Odontología', 'Vacunas'],
      'openingHours': {'lunes-viernes': '08:00-16:00'},
      'schedule': '08:00 - 16:00',
      'rating': 4.1,
      'emergencyAvailable': false,
      'hasWheelchairAccess': false,
      'isOpen': true,
      'distanceKm': 5.0,
    },
    {
      'id': 'HOS-CBB-001',
      'name': 'Hospital Viedma',
      'type': 'Hospital',
      'level': 'Tercer nivel',
      'department': 'Cochabamba',
      'municipality': 'Cercado',
      'zone': 'Centro',
      'address': 'Av. Aniceto Arce 101, Cochabamba',
      'phone': '4-4254102',
      'lat': -17.3895,
      'lng': -66.1571,
      'services': ['Emergencia', 'Medicina Interna', 'Cirugía', 'UCI'],
      'openingHours': {'lunes-domingo': '00:00-24:00'},
      'schedule': '24 horas',
      'rating': 4.3,
      'emergencyAvailable': true,
      'hasWheelchairAccess': true,
      'isOpen': true,
      'distanceKm': 5.5,
    },
  ];

  final batch = db.batch();
  for (final c in centers) {
    final id = c['id'] as String;
    final ref = db.collection('health_centers').doc(id);
    final data = Map<String, dynamic>.from(c)
      ..['createdAt'] = FieldValue.serverTimestamp()
      ..['updatedAt'] = FieldValue.serverTimestamp();
    batch.set(ref, data);
  }
  await batch.commit();
  debugPrint('✅ ${centers.length} centros creados');
}

// ─── Especialidades ───────────────────────────────────────────────────────────

Future<void> _seedSpecialties(FirebaseFirestore db) async {
  final specialties = [
    {'id': 'SP-01', 'name': 'Medicina General', 'description': 'Consulta médica general'},
    {'id': 'SP-02', 'name': 'Odontología', 'description': 'Atención dental'},
    {'id': 'SP-03', 'name': 'Pediatría', 'description': 'Atención infantil'},
    {'id': 'SP-04', 'name': 'Vacunas', 'description': 'Esquema de vacunación'},
    {'id': 'SP-05', 'name': 'Control prenatal', 'description': 'Seguimiento del embarazo'},
    {'id': 'SP-06', 'name': 'Enfermería', 'description': 'Curación y control'},
    {'id': 'SP-07', 'name': 'Laboratorio', 'description': 'Análisis clínicos'},
    {'id': 'SP-08', 'name': 'Farmacia', 'description': 'Medicamentos SUS'},
    {'id': 'SP-09', 'name': 'Adulto mayor', 'description': 'Control del adulto mayor'},
    {'id': 'SP-10', 'name': 'Emergencia', 'description': 'Atención de emergencias'},
  ];

  final batch = db.batch();
  for (final s in specialties) {
    batch.set(db.collection('specialties').doc(s['id']), s);
  }
  await batch.commit();
  debugPrint('✅ ${specialties.length} especialidades creadas');
}

// ─── Usuarios (pacientes demo) ────────────────────────────────────────────────

Future<void> _seedUsers(FirebaseFirestore db) async {
  final now = DateTime.now();
  final users = [
    // CI: 12345678 | Nacimiento: 15/03/1990 | Teléfono: 76543210
    {
      'uid': 'USR-001',
      'ci': '12345678',
      'fullName': 'María Elena Quispe Mamani',
      'birthDate': Timestamp.fromDate(DateTime(1990, 3, 15)),
      'phone': '76543210',
      'gender': 'F',
      'role': 'patient',
      'municipality': 'La Paz',
      'zone': 'San Pedro',
      'preferredCenter': 'Centro de Salud San Pedro',
      'visionAccessibility': false,
      'hearingAccessibility': false,
      'wheelchairAccessibility': false,
      'chronicDiseases': <String>[],
      'emergencyContact': 'Ana Quispe - 71234567',
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    },
    // CI: 14426615 | Nacimiento: 12/05/1948 | Teléfono: 71234567 (modo accesible)
    {
      'uid': 'USR-002',
      'ci': '14426615',
      'fullName': 'Don Carlos Mamani Flores',
      'birthDate': Timestamp.fromDate(DateTime(1948, 5, 12)),
      'phone': '71234567',
      'gender': 'M',
      'role': 'patient',
      'municipality': 'La Paz',
      'zone': 'San Pedro',
      'preferredCenter': 'Centro de Salud San Pedro',
      'visionAccessibility': true,
      'hearingAccessibility': false,
      'wheelchairAccessibility': false,
      'chronicDiseases': ['Hipertensión', 'Diabetes tipo 2'],
      'emergencyContact': 'Ana Mamani - 76543210',
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    },
    // CI: 98765432 | Nacimiento: 20/07/1985 | Teléfono: 77654321
    {
      'uid': 'USR-003',
      'ci': '98765432',
      'fullName': 'Roberto Choque Condori',
      'birthDate': Timestamp.fromDate(DateTime(1985, 7, 20)),
      'phone': '77654321',
      'gender': 'M',
      'role': 'patient',
      'municipality': 'La Paz',
      'zone': 'Miraflores',
      'preferredCenter': 'Centro de Salud Miraflores',
      'visionAccessibility': false,
      'hearingAccessibility': false,
      'wheelchairAccessibility': false,
      'chronicDiseases': <String>[],
      'emergencyContact': 'Laura Choque - 75432109',
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    },
    // CI: 55667788 | Nacimiento: 05/11/1972 | Teléfono: 78765432
    {
      'uid': 'USR-004',
      'ci': '55667788',
      'fullName': 'Rosa Ticona Huanca',
      'birthDate': Timestamp.fromDate(DateTime(1972, 11, 5)),
      'phone': '78765432',
      'gender': 'F',
      'role': 'patient',
      'municipality': 'La Paz',
      'zone': 'Sopocachi',
      'preferredCenter': 'Centro de Salud Sopocachi',
      'visionAccessibility': false,
      'hearingAccessibility': false,
      'wheelchairAccessibility': false,
      'chronicDiseases': ['Diabetes tipo 2'],
      'emergencyContact': 'Pedro Ticona - 79876543',
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    },
    // CI: 33445566 | Nacimiento: 18/02/2000 | Teléfono: 79876543
    {
      'uid': 'USR-005',
      'ci': '33445566',
      'fullName': 'Alejandro Vargas Mendoza',
      'birthDate': Timestamp.fromDate(DateTime(2000, 2, 18)),
      'phone': '79876543',
      'gender': 'M',
      'role': 'patient',
      'municipality': 'La Paz',
      'zone': 'Cotahuma',
      'preferredCenter': 'Centro de Salud Cotahuma',
      'visionAccessibility': false,
      'hearingAccessibility': false,
      'wheelchairAccessibility': false,
      'chronicDiseases': <String>[],
      'emergencyContact': 'Carmen Vargas - 72345678',
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    },
  ];

  final batch = db.batch();
  for (final u in users) {
    final uid = u['uid'] as String;
    batch.set(db.collection('users').doc(uid), u);
  }
  await batch.commit();
  debugPrint('✅ ${users.length} usuarios creados');
}

// ─── Doctores ─────────────────────────────────────────────────────────────────

Future<void> _seedDoctors(FirebaseFirestore db) async {
  final doctors = [
    {
      'id': 'DOC-001',
      'fullName': 'Dr. José Luis Aranibar',
      'specialty': 'Medicina General',
      'centerId': 'CS-LPZ-001',
      'matricula': 'MPB-12345',
    },
    {
      'id': 'DOC-002',
      'fullName': 'Dra. Carmen Rosa Flores',
      'specialty': 'Odontología',
      'centerId': 'CS-LPZ-001',
      'matricula': 'MPB-23456',
    },
    {
      'id': 'DOC-003',
      'fullName': 'Dr. Marco Antonio Salinas',
      'specialty': 'Medicina General',
      'centerId': 'CS-LPZ-002',
      'matricula': 'MPB-34567',
    },
    {
      'id': 'DOC-004',
      'fullName': 'Dra. Paola Gutiérrez Pérez',
      'specialty': 'Pediatría',
      'centerId': 'CS-LPZ-003',
      'matricula': 'MPB-45678',
    },
    {
      'id': 'DOC-005',
      'fullName': 'Dr. Fernando Quispe Aliaga',
      'specialty': 'Medicina General',
      'centerId': 'CS-LPZ-004',
      'matricula': 'MPB-56789',
    },
  ];

  final batch = db.batch();
  for (final d in doctors) {
    batch.set(db.collection('doctors').doc(d['id'] as String), d);
  }
  await batch.commit();
  debugPrint('✅ ${doctors.length} doctores creados');
}

// ─── Agendas (slots disponibles) ─────────────────────────────────────────────

Future<void> _seedAgendas(FirebaseFirestore db) async {
  final now = DateTime.now();
  final batch = db.batch();
  int count = 0;

  final centerDoctorMap = {
    'CS-LPZ-001': ['DOC-001', 'DOC-002'],
    'CS-LPZ-002': ['DOC-003'],
    'CS-LPZ-003': ['DOC-004'],
    'CS-LPZ-004': ['DOC-005'],
  };

  final standardTimes = [
    '08:00', '08:30', '09:00', '09:30', '10:00', '10:30',
    '11:00', '11:30', '14:00', '14:30', '15:00', '15:30',
  ];

  for (final entry in centerDoctorMap.entries) {
    final centerId = entry.key;
    for (final doctorId in entry.value) {
      // Crear agenda para los próximos 7 días hábiles
      for (int day = 1; day <= 7; day++) {
        final date = now.add(Duration(days: day));
        if (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday) {
          continue;
        }
        final dateOnly = DateTime(date.year, date.month, date.day);
        final agendaId = 'AGD-$centerId-$doctorId-${dateOnly.toIso8601String().substring(0, 10)}';

        batch.set(db.collection('agendas').doc(agendaId), {
          'id': agendaId,
          'centerId': centerId,
          'doctorId': doctorId,
          'date': Timestamp.fromDate(dateOnly),
          'availableSlots': standardTimes,
          'bookedSlots': <String>[],
          'createdAt': FieldValue.serverTimestamp(),
        });
        count++;
      }
    }
  }

  await batch.commit();
  debugPrint('✅ $count agendas creadas');
}
