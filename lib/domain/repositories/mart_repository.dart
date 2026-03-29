import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/mart.dart';

abstract class MartRepository {
  Future<Either<Failure, List<Mart>>> getMarts();

  Future<Either<Failure, Mart>> createMart({
    required String name,
    required String description,
    Uint8List? logoBytes,
    String? logoFilename,
  });
}
