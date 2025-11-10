// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cv_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CVModelAdapter extends TypeAdapter<CVModel> {
  @override
  final int typeId = 0;

  @override
  CVModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CVModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      fileName: fields[2] as String,
      extractedText: fields[3] as String,
      skills: (fields[4] as List).cast<String>(),
      uploadedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CVModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.fileName)
      ..writeByte(3)
      ..write(obj.extractedText)
      ..writeByte(4)
      ..write(obj.skills)
      ..writeByte(5)
      ..write(obj.uploadedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CVModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
