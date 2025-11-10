// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evaluation_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EvaluationModelAdapter extends TypeAdapter<EvaluationModel> {
  @override
  final int typeId = 4;

  @override
  EvaluationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EvaluationModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      interviewId: fields[2] as String,
      strengths: (fields[3] as List).cast<String>(),
      weaknesses: (fields[4] as List).cast<String>(),
      recommendations: (fields[5] as List).cast<String>(),
      overallScore: fields[6] as double,
      createdAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, EvaluationModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.interviewId)
      ..writeByte(3)
      ..write(obj.strengths)
      ..writeByte(4)
      ..write(obj.weaknesses)
      ..writeByte(5)
      ..write(obj.recommendations)
      ..writeByte(6)
      ..write(obj.overallScore)
      ..writeByte(7)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvaluationModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
