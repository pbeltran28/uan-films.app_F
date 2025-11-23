// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: (json['id'] as num?)?.toInt(),
  email: json['email'] as String,
  passwordHash: json['password_hash'] as String?,
  fullName: json['full_name'] as String,
  photoUrl: json['photo_url'] as String?,
  authProvider: $enumDecode(_$AuthProviderEnumMap, json['auth_provider']),
  googleId: json['google_id'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  isDeleted: json['is_deleted'] as bool? ?? false,
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'password_hash': instance.passwordHash,
  'full_name': instance.fullName,
  'photo_url': instance.photoUrl,
  'auth_provider': _$AuthProviderEnumMap[instance.authProvider]!,
  'google_id': instance.googleId,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'is_deleted': instance.isDeleted,
};

const _$AuthProviderEnumMap = {
  AuthProvider.email: 'email',
  AuthProvider.google: 'google',
};
