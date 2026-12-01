import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  final String id;
  final String name;
  final String email;
  final String nim;
  final String faculty;
  final String major;
  final String campus;
  final int tokenBalance; // selalu 3 pada initial grant (SKPL-SKW-F01)
  final int trustScore; // 100 poin

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.nim,
    this.faculty = 'Fakultas Ilmu Komputer',
    this.major = 'Teknik Informatika S1',
    this.campus = 'UDINUS',
    this.tokenBalance = 3,
    this.trustScore = 100,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        nim,
        faculty,
        major,
        campus,
        tokenBalance,
        trustScore,
      ];
}
