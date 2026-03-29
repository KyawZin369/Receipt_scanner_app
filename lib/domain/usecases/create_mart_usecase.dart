import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../entities/mart.dart';
import '../repositories/mart_repository.dart';
import 'base_usecase.dart';

class CreateMartParams extends Equatable {
  const CreateMartParams({
    required this.name,
    required this.description,
    this.logoBytes,
    this.logoFilename,
  });

  final String name;
  final String description;
  final Uint8List? logoBytes;
  final String? logoFilename;

  @override
  List<Object?> get props => [name, description, logoBytes, logoFilename];
}

class CreateMartUseCase extends UseCase<Mart, CreateMartParams> {
  CreateMartUseCase(this._repository);

  final MartRepository _repository;

  @override
  Future<Either<Failure, Mart>> call(CreateMartParams params) {
    return _repository.createMart(
      name: params.name,
      description: params.description,
      logoBytes: params.logoBytes,
      logoFilename: params.logoFilename,
    );
  }
}
