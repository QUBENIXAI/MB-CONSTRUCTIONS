// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalPlacesTable extends LocalPlaces
    with TableInfo<$LocalPlacesTable, LocalPlace> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPlacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
      'lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
      'lng', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _geofenceMMeta =
      const VerificationMeta('geofenceM');
  @override
  late final GeneratedColumn<int> geofenceM = GeneratedColumn<int>(
      'geofence_m', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(200));
  @override
  List<GeneratedColumn> get $columns =>
      [id, code, name, type, lat, lng, geofenceM];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_places';
  @override
  VerificationContext validateIntegrity(Insertable<LocalPlace> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
          _latMeta, lat.isAcceptableOrUnknown(data['lat']!, _latMeta));
    }
    if (data.containsKey('lng')) {
      context.handle(
          _lngMeta, lng.isAcceptableOrUnknown(data['lng']!, _lngMeta));
    }
    if (data.containsKey('geofence_m')) {
      context.handle(_geofenceMMeta,
          geofenceM.isAcceptableOrUnknown(data['geofence_m']!, _geofenceMMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPlace map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPlace(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      lat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lat']),
      lng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lng']),
      geofenceM: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}geofence_m'])!,
    );
  }

  @override
  $LocalPlacesTable createAlias(String alias) {
    return $LocalPlacesTable(attachedDatabase, alias);
  }
}

class LocalPlace extends DataClass implements Insertable<LocalPlace> {
  final String id;
  final String code;
  final String name;
  final String type;
  final double? lat;
  final double? lng;
  final int geofenceM;
  const LocalPlace(
      {required this.id,
      required this.code,
      required this.name,
      required this.type,
      this.lat,
      this.lng,
      required this.geofenceM});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    map['geofence_m'] = Variable<int>(geofenceM);
    return map;
  }

  LocalPlacesCompanion toCompanion(bool nullToAbsent) {
    return LocalPlacesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      type: Value(type),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      geofenceM: Value(geofenceM),
    );
  }

  factory LocalPlace.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPlace(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      geofenceM: serializer.fromJson<int>(json['geofenceM']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'geofenceM': serializer.toJson<int>(geofenceM),
    };
  }

  LocalPlace copyWith(
          {String? id,
          String? code,
          String? name,
          String? type,
          Value<double?> lat = const Value.absent(),
          Value<double?> lng = const Value.absent(),
          int? geofenceM}) =>
      LocalPlace(
        id: id ?? this.id,
        code: code ?? this.code,
        name: name ?? this.name,
        type: type ?? this.type,
        lat: lat.present ? lat.value : this.lat,
        lng: lng.present ? lng.value : this.lng,
        geofenceM: geofenceM ?? this.geofenceM,
      );
  LocalPlace copyWithCompanion(LocalPlacesCompanion data) {
    return LocalPlace(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      geofenceM: data.geofenceM.present ? data.geofenceM.value : this.geofenceM,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPlace(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('geofenceM: $geofenceM')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, name, type, lat, lng, geofenceM);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPlace &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.type == this.type &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.geofenceM == this.geofenceM);
}

class LocalPlacesCompanion extends UpdateCompanion<LocalPlace> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> type;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<int> geofenceM;
  final Value<int> rowid;
  const LocalPlacesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.geofenceM = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPlacesCompanion.insert({
    required String id,
    required String code,
    required String name,
    required String type,
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.geofenceM = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        code = Value(code),
        name = Value(name),
        type = Value(type);
  static Insertable<LocalPlace> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? type,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? geofenceM,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (geofenceM != null) 'geofence_m': geofenceM,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPlacesCompanion copyWith(
      {Value<String>? id,
      Value<String>? code,
      Value<String>? name,
      Value<String>? type,
      Value<double?>? lat,
      Value<double?>? lng,
      Value<int>? geofenceM,
      Value<int>? rowid}) {
    return LocalPlacesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      type: type ?? this.type,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      geofenceM: geofenceM ?? this.geofenceM,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (geofenceM.present) {
      map['geofence_m'] = Variable<int>(geofenceM.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPlacesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('geofenceM: $geofenceM, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWorkersTable extends LocalWorkers
    with TableInfo<$LocalWorkersTable, LocalWorker> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWorkersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _workerTypeMeta =
      const VerificationMeta('workerType');
  @override
  late final GeneratedColumn<String> workerType = GeneratedColumn<String>(
      'worker_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dayRatePaiseMeta =
      const VerificationMeta('dayRatePaise');
  @override
  late final GeneratedColumn<int> dayRatePaise = GeneratedColumn<int>(
      'day_rate_paise', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _contractorNameMeta =
      const VerificationMeta('contractorName');
  @override
  late final GeneratedColumn<String> contractorName = GeneratedColumn<String>(
      'contractor_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, code, name, workerType, dayRatePaise, contractorName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_workers';
  @override
  VerificationContext validateIntegrity(Insertable<LocalWorker> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('worker_type')) {
      context.handle(
          _workerTypeMeta,
          workerType.isAcceptableOrUnknown(
              data['worker_type']!, _workerTypeMeta));
    } else if (isInserting) {
      context.missing(_workerTypeMeta);
    }
    if (data.containsKey('day_rate_paise')) {
      context.handle(
          _dayRatePaiseMeta,
          dayRatePaise.isAcceptableOrUnknown(
              data['day_rate_paise']!, _dayRatePaiseMeta));
    } else if (isInserting) {
      context.missing(_dayRatePaiseMeta);
    }
    if (data.containsKey('contractor_name')) {
      context.handle(
          _contractorNameMeta,
          contractorName.isAcceptableOrUnknown(
              data['contractor_name']!, _contractorNameMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWorker map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWorker(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      workerType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}worker_type'])!,
      dayRatePaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}day_rate_paise'])!,
      contractorName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contractor_name']),
    );
  }

  @override
  $LocalWorkersTable createAlias(String alias) {
    return $LocalWorkersTable(attachedDatabase, alias);
  }
}

class LocalWorker extends DataClass implements Insertable<LocalWorker> {
  final String id;
  final String code;
  final String name;
  final String workerType;
  final int dayRatePaise;
  final String? contractorName;
  const LocalWorker(
      {required this.id,
      required this.code,
      required this.name,
      required this.workerType,
      required this.dayRatePaise,
      this.contractorName});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['worker_type'] = Variable<String>(workerType);
    map['day_rate_paise'] = Variable<int>(dayRatePaise);
    if (!nullToAbsent || contractorName != null) {
      map['contractor_name'] = Variable<String>(contractorName);
    }
    return map;
  }

  LocalWorkersCompanion toCompanion(bool nullToAbsent) {
    return LocalWorkersCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      workerType: Value(workerType),
      dayRatePaise: Value(dayRatePaise),
      contractorName: contractorName == null && nullToAbsent
          ? const Value.absent()
          : Value(contractorName),
    );
  }

  factory LocalWorker.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWorker(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      workerType: serializer.fromJson<String>(json['workerType']),
      dayRatePaise: serializer.fromJson<int>(json['dayRatePaise']),
      contractorName: serializer.fromJson<String?>(json['contractorName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'workerType': serializer.toJson<String>(workerType),
      'dayRatePaise': serializer.toJson<int>(dayRatePaise),
      'contractorName': serializer.toJson<String?>(contractorName),
    };
  }

  LocalWorker copyWith(
          {String? id,
          String? code,
          String? name,
          String? workerType,
          int? dayRatePaise,
          Value<String?> contractorName = const Value.absent()}) =>
      LocalWorker(
        id: id ?? this.id,
        code: code ?? this.code,
        name: name ?? this.name,
        workerType: workerType ?? this.workerType,
        dayRatePaise: dayRatePaise ?? this.dayRatePaise,
        contractorName:
            contractorName.present ? contractorName.value : this.contractorName,
      );
  LocalWorker copyWithCompanion(LocalWorkersCompanion data) {
    return LocalWorker(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      workerType:
          data.workerType.present ? data.workerType.value : this.workerType,
      dayRatePaise: data.dayRatePaise.present
          ? data.dayRatePaise.value
          : this.dayRatePaise,
      contractorName: data.contractorName.present
          ? data.contractorName.value
          : this.contractorName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorker(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('workerType: $workerType, ')
          ..write('dayRatePaise: $dayRatePaise, ')
          ..write('contractorName: $contractorName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, name, workerType, dayRatePaise, contractorName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWorker &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.workerType == this.workerType &&
          other.dayRatePaise == this.dayRatePaise &&
          other.contractorName == this.contractorName);
}

class LocalWorkersCompanion extends UpdateCompanion<LocalWorker> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> workerType;
  final Value<int> dayRatePaise;
  final Value<String?> contractorName;
  final Value<int> rowid;
  const LocalWorkersCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.workerType = const Value.absent(),
    this.dayRatePaise = const Value.absent(),
    this.contractorName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWorkersCompanion.insert({
    required String id,
    required String code,
    required String name,
    required String workerType,
    required int dayRatePaise,
    this.contractorName = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        code = Value(code),
        name = Value(name),
        workerType = Value(workerType),
        dayRatePaise = Value(dayRatePaise);
  static Insertable<LocalWorker> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? workerType,
    Expression<int>? dayRatePaise,
    Expression<String>? contractorName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (workerType != null) 'worker_type': workerType,
      if (dayRatePaise != null) 'day_rate_paise': dayRatePaise,
      if (contractorName != null) 'contractor_name': contractorName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWorkersCompanion copyWith(
      {Value<String>? id,
      Value<String>? code,
      Value<String>? name,
      Value<String>? workerType,
      Value<int>? dayRatePaise,
      Value<String?>? contractorName,
      Value<int>? rowid}) {
    return LocalWorkersCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      workerType: workerType ?? this.workerType,
      dayRatePaise: dayRatePaise ?? this.dayRatePaise,
      contractorName: contractorName ?? this.contractorName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (workerType.present) {
      map['worker_type'] = Variable<String>(workerType.value);
    }
    if (dayRatePaise.present) {
      map['day_rate_paise'] = Variable<int>(dayRatePaise.value);
    }
    if (contractorName.present) {
      map['contractor_name'] = Variable<String>(contractorName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkersCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('workerType: $workerType, ')
          ..write('dayRatePaise: $dayRatePaise, ')
          ..write('contractorName: $contractorName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalEstimateLinesTable extends LocalEstimateLines
    with TableInfo<$LocalEstimateLinesTable, LocalEstimateLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalEstimateLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _placeIdMeta =
      const VerificationMeta('placeId');
  @override
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
      'place_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _forDateMeta =
      const VerificationMeta('forDate');
  @override
  late final GeneratedColumn<String> forDate = GeneratedColumn<String>(
      'for_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _approvedAmountPaiseMeta =
      const VerificationMeta('approvedAmountPaise');
  @override
  late final GeneratedColumn<int> approvedAmountPaise = GeneratedColumn<int>(
      'approved_amount_paise', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _spentPaiseMeta =
      const VerificationMeta('spentPaise');
  @override
  late final GeneratedColumn<int> spentPaise = GeneratedColumn<int>(
      'spent_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        placeId,
        forDate,
        description,
        category,
        approvedAmountPaise,
        spentPaise
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_estimate_lines';
  @override
  VerificationContext validateIntegrity(Insertable<LocalEstimateLine> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('place_id')) {
      context.handle(_placeIdMeta,
          placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta));
    } else if (isInserting) {
      context.missing(_placeIdMeta);
    }
    if (data.containsKey('for_date')) {
      context.handle(_forDateMeta,
          forDate.isAcceptableOrUnknown(data['for_date']!, _forDateMeta));
    } else if (isInserting) {
      context.missing(_forDateMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('approved_amount_paise')) {
      context.handle(
          _approvedAmountPaiseMeta,
          approvedAmountPaise.isAcceptableOrUnknown(
              data['approved_amount_paise']!, _approvedAmountPaiseMeta));
    } else if (isInserting) {
      context.missing(_approvedAmountPaiseMeta);
    }
    if (data.containsKey('spent_paise')) {
      context.handle(
          _spentPaiseMeta,
          spentPaise.isAcceptableOrUnknown(
              data['spent_paise']!, _spentPaiseMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalEstimateLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalEstimateLine(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      placeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}place_id'])!,
      forDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}for_date'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      approvedAmountPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}approved_amount_paise'])!,
      spentPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}spent_paise'])!,
    );
  }

  @override
  $LocalEstimateLinesTable createAlias(String alias) {
    return $LocalEstimateLinesTable(attachedDatabase, alias);
  }
}

class LocalEstimateLine extends DataClass
    implements Insertable<LocalEstimateLine> {
  final String id;
  final String placeId;
  final String forDate;
  final String description;
  final String category;
  final int approvedAmountPaise;
  final int spentPaise;
  const LocalEstimateLine(
      {required this.id,
      required this.placeId,
      required this.forDate,
      required this.description,
      required this.category,
      required this.approvedAmountPaise,
      required this.spentPaise});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['place_id'] = Variable<String>(placeId);
    map['for_date'] = Variable<String>(forDate);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['approved_amount_paise'] = Variable<int>(approvedAmountPaise);
    map['spent_paise'] = Variable<int>(spentPaise);
    return map;
  }

  LocalEstimateLinesCompanion toCompanion(bool nullToAbsent) {
    return LocalEstimateLinesCompanion(
      id: Value(id),
      placeId: Value(placeId),
      forDate: Value(forDate),
      description: Value(description),
      category: Value(category),
      approvedAmountPaise: Value(approvedAmountPaise),
      spentPaise: Value(spentPaise),
    );
  }

  factory LocalEstimateLine.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalEstimateLine(
      id: serializer.fromJson<String>(json['id']),
      placeId: serializer.fromJson<String>(json['placeId']),
      forDate: serializer.fromJson<String>(json['forDate']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      approvedAmountPaise:
          serializer.fromJson<int>(json['approvedAmountPaise']),
      spentPaise: serializer.fromJson<int>(json['spentPaise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'placeId': serializer.toJson<String>(placeId),
      'forDate': serializer.toJson<String>(forDate),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'approvedAmountPaise': serializer.toJson<int>(approvedAmountPaise),
      'spentPaise': serializer.toJson<int>(spentPaise),
    };
  }

  LocalEstimateLine copyWith(
          {String? id,
          String? placeId,
          String? forDate,
          String? description,
          String? category,
          int? approvedAmountPaise,
          int? spentPaise}) =>
      LocalEstimateLine(
        id: id ?? this.id,
        placeId: placeId ?? this.placeId,
        forDate: forDate ?? this.forDate,
        description: description ?? this.description,
        category: category ?? this.category,
        approvedAmountPaise: approvedAmountPaise ?? this.approvedAmountPaise,
        spentPaise: spentPaise ?? this.spentPaise,
      );
  LocalEstimateLine copyWithCompanion(LocalEstimateLinesCompanion data) {
    return LocalEstimateLine(
      id: data.id.present ? data.id.value : this.id,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      forDate: data.forDate.present ? data.forDate.value : this.forDate,
      description:
          data.description.present ? data.description.value : this.description,
      category: data.category.present ? data.category.value : this.category,
      approvedAmountPaise: data.approvedAmountPaise.present
          ? data.approvedAmountPaise.value
          : this.approvedAmountPaise,
      spentPaise:
          data.spentPaise.present ? data.spentPaise.value : this.spentPaise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalEstimateLine(')
          ..write('id: $id, ')
          ..write('placeId: $placeId, ')
          ..write('forDate: $forDate, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('approvedAmountPaise: $approvedAmountPaise, ')
          ..write('spentPaise: $spentPaise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, placeId, forDate, description, category,
      approvedAmountPaise, spentPaise);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalEstimateLine &&
          other.id == this.id &&
          other.placeId == this.placeId &&
          other.forDate == this.forDate &&
          other.description == this.description &&
          other.category == this.category &&
          other.approvedAmountPaise == this.approvedAmountPaise &&
          other.spentPaise == this.spentPaise);
}

class LocalEstimateLinesCompanion extends UpdateCompanion<LocalEstimateLine> {
  final Value<String> id;
  final Value<String> placeId;
  final Value<String> forDate;
  final Value<String> description;
  final Value<String> category;
  final Value<int> approvedAmountPaise;
  final Value<int> spentPaise;
  final Value<int> rowid;
  const LocalEstimateLinesCompanion({
    this.id = const Value.absent(),
    this.placeId = const Value.absent(),
    this.forDate = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.approvedAmountPaise = const Value.absent(),
    this.spentPaise = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalEstimateLinesCompanion.insert({
    required String id,
    required String placeId,
    required String forDate,
    required String description,
    required String category,
    required int approvedAmountPaise,
    this.spentPaise = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        placeId = Value(placeId),
        forDate = Value(forDate),
        description = Value(description),
        category = Value(category),
        approvedAmountPaise = Value(approvedAmountPaise);
  static Insertable<LocalEstimateLine> custom({
    Expression<String>? id,
    Expression<String>? placeId,
    Expression<String>? forDate,
    Expression<String>? description,
    Expression<String>? category,
    Expression<int>? approvedAmountPaise,
    Expression<int>? spentPaise,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (placeId != null) 'place_id': placeId,
      if (forDate != null) 'for_date': forDate,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (approvedAmountPaise != null)
        'approved_amount_paise': approvedAmountPaise,
      if (spentPaise != null) 'spent_paise': spentPaise,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalEstimateLinesCompanion copyWith(
      {Value<String>? id,
      Value<String>? placeId,
      Value<String>? forDate,
      Value<String>? description,
      Value<String>? category,
      Value<int>? approvedAmountPaise,
      Value<int>? spentPaise,
      Value<int>? rowid}) {
    return LocalEstimateLinesCompanion(
      id: id ?? this.id,
      placeId: placeId ?? this.placeId,
      forDate: forDate ?? this.forDate,
      description: description ?? this.description,
      category: category ?? this.category,
      approvedAmountPaise: approvedAmountPaise ?? this.approvedAmountPaise,
      spentPaise: spentPaise ?? this.spentPaise,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<String>(placeId.value);
    }
    if (forDate.present) {
      map['for_date'] = Variable<String>(forDate.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (approvedAmountPaise.present) {
      map['approved_amount_paise'] = Variable<int>(approvedAmountPaise.value);
    }
    if (spentPaise.present) {
      map['spent_paise'] = Variable<int>(spentPaise.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalEstimateLinesCompanion(')
          ..write('id: $id, ')
          ..write('placeId: $placeId, ')
          ..write('forDate: $forDate, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('approvedAmountPaise: $approvedAmountPaise, ')
          ..write('spentPaise: $spentPaise, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMediaTable extends LocalMedia
    with TableInfo<$LocalMediaTable, LocalMediaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localPathMeta =
      const VerificationMeta('localPath');
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
      'local_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _thumbPathMeta =
      const VerificationMeta('thumbPath');
  @override
  late final GeneratedColumn<String> thumbPath = GeneratedColumn<String>(
      'thumb_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
      'sha256', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
      'lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
      'lng', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _accuracyMMeta =
      const VerificationMeta('accuracyM');
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
      'accuracy_m', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _isMockMeta = const VerificationMeta('isMock');
  @override
  late final GeneratedColumn<bool> isMock = GeneratedColumn<bool>(
      'is_mock', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_mock" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING_UPLOAD'));
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _capturedAtMeta =
      const VerificationMeta('capturedAt');
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
      'captured_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        localPath,
        thumbPath,
        kind,
        sha256,
        lat,
        lng,
        accuracyM,
        isMock,
        status,
        attempts,
        capturedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_media';
  @override
  VerificationContext validateIntegrity(Insertable<LocalMediaData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(_localPathMeta,
          localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta));
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('thumb_path')) {
      context.handle(_thumbPathMeta,
          thumbPath.isAcceptableOrUnknown(data['thumb_path']!, _thumbPathMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(_sha256Meta,
          sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta));
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('lat')) {
      context.handle(
          _latMeta, lat.isAcceptableOrUnknown(data['lat']!, _latMeta));
    }
    if (data.containsKey('lng')) {
      context.handle(
          _lngMeta, lng.isAcceptableOrUnknown(data['lng']!, _lngMeta));
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(_accuracyMMeta,
          accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta));
    }
    if (data.containsKey('is_mock')) {
      context.handle(_isMockMeta,
          isMock.isAcceptableOrUnknown(data['is_mock']!, _isMockMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('captured_at')) {
      context.handle(
          _capturedAtMeta,
          capturedAt.isAcceptableOrUnknown(
              data['captured_at']!, _capturedAtMeta));
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalMediaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMediaData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      localPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}local_path'])!,
      thumbPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}thumb_path']),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      sha256: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sha256'])!,
      lat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lat']),
      lng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lng']),
      accuracyM: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}accuracy_m']),
      isMock: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_mock'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      capturedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}captured_at'])!,
    );
  }

  @override
  $LocalMediaTable createAlias(String alias) {
    return $LocalMediaTable(attachedDatabase, alias);
  }
}

class LocalMediaData extends DataClass implements Insertable<LocalMediaData> {
  final String id;
  final String localPath;
  final String? thumbPath;
  final String kind;
  final String sha256;
  final double? lat;
  final double? lng;
  final double? accuracyM;
  final bool isMock;
  final String status;
  final int attempts;
  final DateTime capturedAt;
  const LocalMediaData(
      {required this.id,
      required this.localPath,
      this.thumbPath,
      required this.kind,
      required this.sha256,
      this.lat,
      this.lng,
      this.accuracyM,
      required this.isMock,
      required this.status,
      required this.attempts,
      required this.capturedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['local_path'] = Variable<String>(localPath);
    if (!nullToAbsent || thumbPath != null) {
      map['thumb_path'] = Variable<String>(thumbPath);
    }
    map['kind'] = Variable<String>(kind);
    map['sha256'] = Variable<String>(sha256);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    if (!nullToAbsent || accuracyM != null) {
      map['accuracy_m'] = Variable<double>(accuracyM);
    }
    map['is_mock'] = Variable<bool>(isMock);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    map['captured_at'] = Variable<DateTime>(capturedAt);
    return map;
  }

  LocalMediaCompanion toCompanion(bool nullToAbsent) {
    return LocalMediaCompanion(
      id: Value(id),
      localPath: Value(localPath),
      thumbPath: thumbPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbPath),
      kind: Value(kind),
      sha256: Value(sha256),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      accuracyM: accuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyM),
      isMock: Value(isMock),
      status: Value(status),
      attempts: Value(attempts),
      capturedAt: Value(capturedAt),
    );
  }

  factory LocalMediaData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMediaData(
      id: serializer.fromJson<String>(json['id']),
      localPath: serializer.fromJson<String>(json['localPath']),
      thumbPath: serializer.fromJson<String?>(json['thumbPath']),
      kind: serializer.fromJson<String>(json['kind']),
      sha256: serializer.fromJson<String>(json['sha256']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      accuracyM: serializer.fromJson<double?>(json['accuracyM']),
      isMock: serializer.fromJson<bool>(json['isMock']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localPath': serializer.toJson<String>(localPath),
      'thumbPath': serializer.toJson<String?>(thumbPath),
      'kind': serializer.toJson<String>(kind),
      'sha256': serializer.toJson<String>(sha256),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'accuracyM': serializer.toJson<double?>(accuracyM),
      'isMock': serializer.toJson<bool>(isMock),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
    };
  }

  LocalMediaData copyWith(
          {String? id,
          String? localPath,
          Value<String?> thumbPath = const Value.absent(),
          String? kind,
          String? sha256,
          Value<double?> lat = const Value.absent(),
          Value<double?> lng = const Value.absent(),
          Value<double?> accuracyM = const Value.absent(),
          bool? isMock,
          String? status,
          int? attempts,
          DateTime? capturedAt}) =>
      LocalMediaData(
        id: id ?? this.id,
        localPath: localPath ?? this.localPath,
        thumbPath: thumbPath.present ? thumbPath.value : this.thumbPath,
        kind: kind ?? this.kind,
        sha256: sha256 ?? this.sha256,
        lat: lat.present ? lat.value : this.lat,
        lng: lng.present ? lng.value : this.lng,
        accuracyM: accuracyM.present ? accuracyM.value : this.accuracyM,
        isMock: isMock ?? this.isMock,
        status: status ?? this.status,
        attempts: attempts ?? this.attempts,
        capturedAt: capturedAt ?? this.capturedAt,
      );
  LocalMediaData copyWithCompanion(LocalMediaCompanion data) {
    return LocalMediaData(
      id: data.id.present ? data.id.value : this.id,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      thumbPath: data.thumbPath.present ? data.thumbPath.value : this.thumbPath,
      kind: data.kind.present ? data.kind.value : this.kind,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      isMock: data.isMock.present ? data.isMock.value : this.isMock,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      capturedAt:
          data.capturedAt.present ? data.capturedAt.value : this.capturedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMediaData(')
          ..write('id: $id, ')
          ..write('localPath: $localPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('kind: $kind, ')
          ..write('sha256: $sha256, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('isMock: $isMock, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('capturedAt: $capturedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, localPath, thumbPath, kind, sha256, lat,
      lng, accuracyM, isMock, status, attempts, capturedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMediaData &&
          other.id == this.id &&
          other.localPath == this.localPath &&
          other.thumbPath == this.thumbPath &&
          other.kind == this.kind &&
          other.sha256 == this.sha256 &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.accuracyM == this.accuracyM &&
          other.isMock == this.isMock &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.capturedAt == this.capturedAt);
}

class LocalMediaCompanion extends UpdateCompanion<LocalMediaData> {
  final Value<String> id;
  final Value<String> localPath;
  final Value<String?> thumbPath;
  final Value<String> kind;
  final Value<String> sha256;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<double?> accuracyM;
  final Value<bool> isMock;
  final Value<String> status;
  final Value<int> attempts;
  final Value<DateTime> capturedAt;
  final Value<int> rowid;
  const LocalMediaCompanion({
    this.id = const Value.absent(),
    this.localPath = const Value.absent(),
    this.thumbPath = const Value.absent(),
    this.kind = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.isMock = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMediaCompanion.insert({
    required String id,
    required String localPath,
    this.thumbPath = const Value.absent(),
    required String kind,
    required String sha256,
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.isMock = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    required DateTime capturedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        localPath = Value(localPath),
        kind = Value(kind),
        sha256 = Value(sha256),
        capturedAt = Value(capturedAt);
  static Insertable<LocalMediaData> custom({
    Expression<String>? id,
    Expression<String>? localPath,
    Expression<String>? thumbPath,
    Expression<String>? kind,
    Expression<String>? sha256,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? accuracyM,
    Expression<bool>? isMock,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<DateTime>? capturedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localPath != null) 'local_path': localPath,
      if (thumbPath != null) 'thumb_path': thumbPath,
      if (kind != null) 'kind': kind,
      if (sha256 != null) 'sha256': sha256,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (isMock != null) 'is_mock': isMock,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMediaCompanion copyWith(
      {Value<String>? id,
      Value<String>? localPath,
      Value<String?>? thumbPath,
      Value<String>? kind,
      Value<String>? sha256,
      Value<double?>? lat,
      Value<double?>? lng,
      Value<double?>? accuracyM,
      Value<bool>? isMock,
      Value<String>? status,
      Value<int>? attempts,
      Value<DateTime>? capturedAt,
      Value<int>? rowid}) {
    return LocalMediaCompanion(
      id: id ?? this.id,
      localPath: localPath ?? this.localPath,
      thumbPath: thumbPath ?? this.thumbPath,
      kind: kind ?? this.kind,
      sha256: sha256 ?? this.sha256,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracyM: accuracyM ?? this.accuracyM,
      isMock: isMock ?? this.isMock,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      capturedAt: capturedAt ?? this.capturedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (thumbPath.present) {
      map['thumb_path'] = Variable<String>(thumbPath.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (isMock.present) {
      map['is_mock'] = Variable<bool>(isMock.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMediaCompanion(')
          ..write('id: $id, ')
          ..write('localPath: $localPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('kind: $kind, ')
          ..write('sha256: $sha256, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('isMock: $isMock, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
      'entity', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
      'op', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _idempotencyKeyMeta =
      const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
      'idempotency_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entity,
        op,
        payloadJson,
        idempotencyKey,
        status,
        attempts,
        lastError,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(Insertable<SyncOutboxData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(_entityMeta,
          entity.isAcceptableOrUnknown(data['entity']!, _entityMeta));
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
          _idempotencyKeyMeta,
          idempotencyKey.isAcceptableOrUnknown(
              data['idempotency_key']!, _idempotencyKeyMeta));
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      entity: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity'])!,
      op: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}op'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      idempotencyKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}idempotency_key'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final String id;
  final String entity;
  final String op;
  final String payloadJson;
  final String idempotencyKey;
  final String status;
  final int attempts;
  final String? lastError;
  final DateTime createdAt;
  const SyncOutboxData(
      {required this.id,
      required this.entity,
      required this.op,
      required this.payloadJson,
      required this.idempotencyKey,
      required this.status,
      required this.attempts,
      this.lastError,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity'] = Variable<String>(entity);
    map['op'] = Variable<String>(op);
    map['payload_json'] = Variable<String>(payloadJson);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      entity: Value(entity),
      op: Value(op),
      payloadJson: Value(payloadJson),
      idempotencyKey: Value(idempotencyKey),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory SyncOutboxData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      id: serializer.fromJson<String>(json['id']),
      entity: serializer.fromJson<String>(json['entity']),
      op: serializer.fromJson<String>(json['op']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entity': serializer.toJson<String>(entity),
      'op': serializer.toJson<String>(op),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncOutboxData copyWith(
          {String? id,
          String? entity,
          String? op,
          String? payloadJson,
          String? idempotencyKey,
          String? status,
          int? attempts,
          Value<String?> lastError = const Value.absent(),
          DateTime? createdAt}) =>
      SyncOutboxData(
        id: id ?? this.id,
        entity: entity ?? this.entity,
        op: op ?? this.op,
        payloadJson: payloadJson ?? this.payloadJson,
        idempotencyKey: idempotencyKey ?? this.idempotencyKey,
        status: status ?? this.status,
        attempts: attempts ?? this.attempts,
        lastError: lastError.present ? lastError.value : this.lastError,
        createdAt: createdAt ?? this.createdAt,
      );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      entity: data.entity.present ? data.entity.value : this.entity,
      op: data.op.present ? data.op.value : this.op,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('op: $op, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entity, op, payloadJson, idempotencyKey,
      status, attempts, lastError, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.entity == this.entity &&
          other.op == this.op &&
          other.payloadJson == this.payloadJson &&
          other.idempotencyKey == this.idempotencyKey &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<String> id;
  final Value<String> entity;
  final Value<String> op;
  final Value<String> payloadJson;
  final Value<String> idempotencyKey;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.entity = const Value.absent(),
    this.op = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String id,
    required String entity,
    required String op,
    required String payloadJson,
    required String idempotencyKey,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        entity = Value(entity),
        op = Value(op),
        payloadJson = Value(payloadJson),
        idempotencyKey = Value(idempotencyKey),
        createdAt = Value(createdAt);
  static Insertable<SyncOutboxData> custom({
    Expression<String>? id,
    Expression<String>? entity,
    Expression<String>? op,
    Expression<String>? payloadJson,
    Expression<String>? idempotencyKey,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entity != null) 'entity': entity,
      if (op != null) 'op': op,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith(
      {Value<String>? id,
      Value<String>? entity,
      Value<String>? op,
      Value<String>? payloadJson,
      Value<String>? idempotencyKey,
      Value<String>? status,
      Value<int>? attempts,
      Value<String?>? lastError,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      entity: entity ?? this.entity,
      op: op ?? this.op,
      payloadJson: payloadJson ?? this.payloadJson,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('op: $op, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<SyncStateData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateData extends DataClass implements Insertable<SyncStateData> {
  final String key;
  final String value;
  const SyncStateData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory SyncStateData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SyncStateData copyWith({String? key, String? value}) => SyncStateData(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  SyncStateData copyWithCompanion(SyncStateCompanion data) {
    return SyncStateData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateData &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<SyncStateData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SyncStateCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalAttendanceRecordsTable extends LocalAttendanceRecords
    with TableInfo<$LocalAttendanceRecordsTable, LocalAttendanceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAttendanceRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _placeCodeMeta =
      const VerificationMeta('placeCode');
  @override
  late final GeneratedColumn<String> placeCode = GeneratedColumn<String>(
      'place_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessDateMeta =
      const VerificationMeta('businessDate');
  @override
  late final GeneratedColumn<String> businessDate = GeneratedColumn<String>(
      'business_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _workerIdMeta =
      const VerificationMeta('workerId');
  @override
  late final GeneratedColumn<String> workerId = GeneratedColumn<String>(
      'worker_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _workerNameMeta =
      const VerificationMeta('workerName');
  @override
  late final GeneratedColumn<String> workerName = GeneratedColumn<String>(
      'worker_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _activityMeta =
      const VerificationMeta('activity');
  @override
  late final GeneratedColumn<String> activity = GeneratedColumn<String>(
      'activity', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _manualReasonMeta =
      const VerificationMeta('manualReason');
  @override
  late final GeneratedColumn<String> manualReason = GeneratedColumn<String>(
      'manual_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('MANUAL'));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        placeCode,
        businessDate,
        workerId,
        workerName,
        status,
        activity,
        manualReason,
        source,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_attendance_records';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalAttendanceRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('place_code')) {
      context.handle(_placeCodeMeta,
          placeCode.isAcceptableOrUnknown(data['place_code']!, _placeCodeMeta));
    } else if (isInserting) {
      context.missing(_placeCodeMeta);
    }
    if (data.containsKey('business_date')) {
      context.handle(
          _businessDateMeta,
          businessDate.isAcceptableOrUnknown(
              data['business_date']!, _businessDateMeta));
    } else if (isInserting) {
      context.missing(_businessDateMeta);
    }
    if (data.containsKey('worker_id')) {
      context.handle(_workerIdMeta,
          workerId.isAcceptableOrUnknown(data['worker_id']!, _workerIdMeta));
    } else if (isInserting) {
      context.missing(_workerIdMeta);
    }
    if (data.containsKey('worker_name')) {
      context.handle(
          _workerNameMeta,
          workerName.isAcceptableOrUnknown(
              data['worker_name']!, _workerNameMeta));
    } else if (isInserting) {
      context.missing(_workerNameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('activity')) {
      context.handle(_activityMeta,
          activity.isAcceptableOrUnknown(data['activity']!, _activityMeta));
    } else if (isInserting) {
      context.missing(_activityMeta);
    }
    if (data.containsKey('manual_reason')) {
      context.handle(
          _manualReasonMeta,
          manualReason.isAcceptableOrUnknown(
              data['manual_reason']!, _manualReasonMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalAttendanceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAttendanceRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      placeCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}place_code'])!,
      businessDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_date'])!,
      workerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}worker_id'])!,
      workerName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}worker_name'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      activity: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}activity'])!,
      manualReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}manual_reason']),
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalAttendanceRecordsTable createAlias(String alias) {
    return $LocalAttendanceRecordsTable(attachedDatabase, alias);
  }
}

class LocalAttendanceRecord extends DataClass
    implements Insertable<LocalAttendanceRecord> {
  final String id;
  final String placeCode;
  final String businessDate;
  final String workerId;
  final String workerName;
  final String status;
  final String activity;
  final String? manualReason;
  final String source;
  final DateTime updatedAt;
  const LocalAttendanceRecord(
      {required this.id,
      required this.placeCode,
      required this.businessDate,
      required this.workerId,
      required this.workerName,
      required this.status,
      required this.activity,
      this.manualReason,
      required this.source,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['place_code'] = Variable<String>(placeCode);
    map['business_date'] = Variable<String>(businessDate);
    map['worker_id'] = Variable<String>(workerId);
    map['worker_name'] = Variable<String>(workerName);
    map['status'] = Variable<String>(status);
    map['activity'] = Variable<String>(activity);
    if (!nullToAbsent || manualReason != null) {
      map['manual_reason'] = Variable<String>(manualReason);
    }
    map['source'] = Variable<String>(source);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalAttendanceRecordsCompanion toCompanion(bool nullToAbsent) {
    return LocalAttendanceRecordsCompanion(
      id: Value(id),
      placeCode: Value(placeCode),
      businessDate: Value(businessDate),
      workerId: Value(workerId),
      workerName: Value(workerName),
      status: Value(status),
      activity: Value(activity),
      manualReason: manualReason == null && nullToAbsent
          ? const Value.absent()
          : Value(manualReason),
      source: Value(source),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalAttendanceRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAttendanceRecord(
      id: serializer.fromJson<String>(json['id']),
      placeCode: serializer.fromJson<String>(json['placeCode']),
      businessDate: serializer.fromJson<String>(json['businessDate']),
      workerId: serializer.fromJson<String>(json['workerId']),
      workerName: serializer.fromJson<String>(json['workerName']),
      status: serializer.fromJson<String>(json['status']),
      activity: serializer.fromJson<String>(json['activity']),
      manualReason: serializer.fromJson<String?>(json['manualReason']),
      source: serializer.fromJson<String>(json['source']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'placeCode': serializer.toJson<String>(placeCode),
      'businessDate': serializer.toJson<String>(businessDate),
      'workerId': serializer.toJson<String>(workerId),
      'workerName': serializer.toJson<String>(workerName),
      'status': serializer.toJson<String>(status),
      'activity': serializer.toJson<String>(activity),
      'manualReason': serializer.toJson<String?>(manualReason),
      'source': serializer.toJson<String>(source),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalAttendanceRecord copyWith(
          {String? id,
          String? placeCode,
          String? businessDate,
          String? workerId,
          String? workerName,
          String? status,
          String? activity,
          Value<String?> manualReason = const Value.absent(),
          String? source,
          DateTime? updatedAt}) =>
      LocalAttendanceRecord(
        id: id ?? this.id,
        placeCode: placeCode ?? this.placeCode,
        businessDate: businessDate ?? this.businessDate,
        workerId: workerId ?? this.workerId,
        workerName: workerName ?? this.workerName,
        status: status ?? this.status,
        activity: activity ?? this.activity,
        manualReason:
            manualReason.present ? manualReason.value : this.manualReason,
        source: source ?? this.source,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalAttendanceRecord copyWithCompanion(
      LocalAttendanceRecordsCompanion data) {
    return LocalAttendanceRecord(
      id: data.id.present ? data.id.value : this.id,
      placeCode: data.placeCode.present ? data.placeCode.value : this.placeCode,
      businessDate: data.businessDate.present
          ? data.businessDate.value
          : this.businessDate,
      workerId: data.workerId.present ? data.workerId.value : this.workerId,
      workerName:
          data.workerName.present ? data.workerName.value : this.workerName,
      status: data.status.present ? data.status.value : this.status,
      activity: data.activity.present ? data.activity.value : this.activity,
      manualReason: data.manualReason.present
          ? data.manualReason.value
          : this.manualReason,
      source: data.source.present ? data.source.value : this.source,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAttendanceRecord(')
          ..write('id: $id, ')
          ..write('placeCode: $placeCode, ')
          ..write('businessDate: $businessDate, ')
          ..write('workerId: $workerId, ')
          ..write('workerName: $workerName, ')
          ..write('status: $status, ')
          ..write('activity: $activity, ')
          ..write('manualReason: $manualReason, ')
          ..write('source: $source, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, placeCode, businessDate, workerId,
      workerName, status, activity, manualReason, source, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAttendanceRecord &&
          other.id == this.id &&
          other.placeCode == this.placeCode &&
          other.businessDate == this.businessDate &&
          other.workerId == this.workerId &&
          other.workerName == this.workerName &&
          other.status == this.status &&
          other.activity == this.activity &&
          other.manualReason == this.manualReason &&
          other.source == this.source &&
          other.updatedAt == this.updatedAt);
}

class LocalAttendanceRecordsCompanion
    extends UpdateCompanion<LocalAttendanceRecord> {
  final Value<String> id;
  final Value<String> placeCode;
  final Value<String> businessDate;
  final Value<String> workerId;
  final Value<String> workerName;
  final Value<String> status;
  final Value<String> activity;
  final Value<String?> manualReason;
  final Value<String> source;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalAttendanceRecordsCompanion({
    this.id = const Value.absent(),
    this.placeCode = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.workerId = const Value.absent(),
    this.workerName = const Value.absent(),
    this.status = const Value.absent(),
    this.activity = const Value.absent(),
    this.manualReason = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalAttendanceRecordsCompanion.insert({
    required String id,
    required String placeCode,
    required String businessDate,
    required String workerId,
    required String workerName,
    required String status,
    required String activity,
    this.manualReason = const Value.absent(),
    this.source = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        placeCode = Value(placeCode),
        businessDate = Value(businessDate),
        workerId = Value(workerId),
        workerName = Value(workerName),
        status = Value(status),
        activity = Value(activity),
        updatedAt = Value(updatedAt);
  static Insertable<LocalAttendanceRecord> custom({
    Expression<String>? id,
    Expression<String>? placeCode,
    Expression<String>? businessDate,
    Expression<String>? workerId,
    Expression<String>? workerName,
    Expression<String>? status,
    Expression<String>? activity,
    Expression<String>? manualReason,
    Expression<String>? source,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (placeCode != null) 'place_code': placeCode,
      if (businessDate != null) 'business_date': businessDate,
      if (workerId != null) 'worker_id': workerId,
      if (workerName != null) 'worker_name': workerName,
      if (status != null) 'status': status,
      if (activity != null) 'activity': activity,
      if (manualReason != null) 'manual_reason': manualReason,
      if (source != null) 'source': source,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalAttendanceRecordsCompanion copyWith(
      {Value<String>? id,
      Value<String>? placeCode,
      Value<String>? businessDate,
      Value<String>? workerId,
      Value<String>? workerName,
      Value<String>? status,
      Value<String>? activity,
      Value<String?>? manualReason,
      Value<String>? source,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LocalAttendanceRecordsCompanion(
      id: id ?? this.id,
      placeCode: placeCode ?? this.placeCode,
      businessDate: businessDate ?? this.businessDate,
      workerId: workerId ?? this.workerId,
      workerName: workerName ?? this.workerName,
      status: status ?? this.status,
      activity: activity ?? this.activity,
      manualReason: manualReason ?? this.manualReason,
      source: source ?? this.source,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (placeCode.present) {
      map['place_code'] = Variable<String>(placeCode.value);
    }
    if (businessDate.present) {
      map['business_date'] = Variable<String>(businessDate.value);
    }
    if (workerId.present) {
      map['worker_id'] = Variable<String>(workerId.value);
    }
    if (workerName.present) {
      map['worker_name'] = Variable<String>(workerName.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (activity.present) {
      map['activity'] = Variable<String>(activity.value);
    }
    if (manualReason.present) {
      map['manual_reason'] = Variable<String>(manualReason.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAttendanceRecordsCompanion(')
          ..write('id: $id, ')
          ..write('placeCode: $placeCode, ')
          ..write('businessDate: $businessDate, ')
          ..write('workerId: $workerId, ')
          ..write('workerName: $workerName, ')
          ..write('status: $status, ')
          ..write('activity: $activity, ')
          ..write('manualReason: $manualReason, ')
          ..write('source: $source, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalPlacesTable localPlaces = $LocalPlacesTable(this);
  late final $LocalWorkersTable localWorkers = $LocalWorkersTable(this);
  late final $LocalEstimateLinesTable localEstimateLines =
      $LocalEstimateLinesTable(this);
  late final $LocalMediaTable localMedia = $LocalMediaTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $LocalAttendanceRecordsTable localAttendanceRecords =
      $LocalAttendanceRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        localPlaces,
        localWorkers,
        localEstimateLines,
        localMedia,
        syncOutbox,
        syncState,
        localAttendanceRecords
      ];
}

typedef $$LocalPlacesTableCreateCompanionBuilder = LocalPlacesCompanion
    Function({
  required String id,
  required String code,
  required String name,
  required String type,
  Value<double?> lat,
  Value<double?> lng,
  Value<int> geofenceM,
  Value<int> rowid,
});
typedef $$LocalPlacesTableUpdateCompanionBuilder = LocalPlacesCompanion
    Function({
  Value<String> id,
  Value<String> code,
  Value<String> name,
  Value<String> type,
  Value<double?> lat,
  Value<double?> lng,
  Value<int> geofenceM,
  Value<int> rowid,
});

class $$LocalPlacesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalPlacesTable> {
  $$LocalPlacesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get geofenceM => $composableBuilder(
      column: $table.geofenceM, builder: (column) => ColumnFilters(column));
}

class $$LocalPlacesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalPlacesTable> {
  $$LocalPlacesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get geofenceM => $composableBuilder(
      column: $table.geofenceM, builder: (column) => ColumnOrderings(column));
}

class $$LocalPlacesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalPlacesTable> {
  $$LocalPlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get geofenceM =>
      $composableBuilder(column: $table.geofenceM, builder: (column) => column);
}

class $$LocalPlacesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalPlacesTable,
    LocalPlace,
    $$LocalPlacesTableFilterComposer,
    $$LocalPlacesTableOrderingComposer,
    $$LocalPlacesTableAnnotationComposer,
    $$LocalPlacesTableCreateCompanionBuilder,
    $$LocalPlacesTableUpdateCompanionBuilder,
    (LocalPlace, BaseReferences<_$AppDatabase, $LocalPlacesTable, LocalPlace>),
    LocalPlace,
    PrefetchHooks Function()> {
  $$LocalPlacesTableTableManager(_$AppDatabase db, $LocalPlacesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalPlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> code = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<int> geofenceM = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalPlacesCompanion(
            id: id,
            code: code,
            name: name,
            type: type,
            lat: lat,
            lng: lng,
            geofenceM: geofenceM,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String code,
            required String name,
            required String type,
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<int> geofenceM = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalPlacesCompanion.insert(
            id: id,
            code: code,
            name: name,
            type: type,
            lat: lat,
            lng: lng,
            geofenceM: geofenceM,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalPlacesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalPlacesTable,
    LocalPlace,
    $$LocalPlacesTableFilterComposer,
    $$LocalPlacesTableOrderingComposer,
    $$LocalPlacesTableAnnotationComposer,
    $$LocalPlacesTableCreateCompanionBuilder,
    $$LocalPlacesTableUpdateCompanionBuilder,
    (LocalPlace, BaseReferences<_$AppDatabase, $LocalPlacesTable, LocalPlace>),
    LocalPlace,
    PrefetchHooks Function()>;
typedef $$LocalWorkersTableCreateCompanionBuilder = LocalWorkersCompanion
    Function({
  required String id,
  required String code,
  required String name,
  required String workerType,
  required int dayRatePaise,
  Value<String?> contractorName,
  Value<int> rowid,
});
typedef $$LocalWorkersTableUpdateCompanionBuilder = LocalWorkersCompanion
    Function({
  Value<String> id,
  Value<String> code,
  Value<String> name,
  Value<String> workerType,
  Value<int> dayRatePaise,
  Value<String?> contractorName,
  Value<int> rowid,
});

class $$LocalWorkersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWorkersTable> {
  $$LocalWorkersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get workerType => $composableBuilder(
      column: $table.workerType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dayRatePaise => $composableBuilder(
      column: $table.dayRatePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contractorName => $composableBuilder(
      column: $table.contractorName,
      builder: (column) => ColumnFilters(column));
}

class $$LocalWorkersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWorkersTable> {
  $$LocalWorkersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workerType => $composableBuilder(
      column: $table.workerType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayRatePaise => $composableBuilder(
      column: $table.dayRatePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contractorName => $composableBuilder(
      column: $table.contractorName,
      builder: (column) => ColumnOrderings(column));
}

class $$LocalWorkersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWorkersTable> {
  $$LocalWorkersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get workerType => $composableBuilder(
      column: $table.workerType, builder: (column) => column);

  GeneratedColumn<int> get dayRatePaise => $composableBuilder(
      column: $table.dayRatePaise, builder: (column) => column);

  GeneratedColumn<String> get contractorName => $composableBuilder(
      column: $table.contractorName, builder: (column) => column);
}

class $$LocalWorkersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalWorkersTable,
    LocalWorker,
    $$LocalWorkersTableFilterComposer,
    $$LocalWorkersTableOrderingComposer,
    $$LocalWorkersTableAnnotationComposer,
    $$LocalWorkersTableCreateCompanionBuilder,
    $$LocalWorkersTableUpdateCompanionBuilder,
    (
      LocalWorker,
      BaseReferences<_$AppDatabase, $LocalWorkersTable, LocalWorker>
    ),
    LocalWorker,
    PrefetchHooks Function()> {
  $$LocalWorkersTableTableManager(_$AppDatabase db, $LocalWorkersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWorkersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalWorkersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalWorkersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> code = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> workerType = const Value.absent(),
            Value<int> dayRatePaise = const Value.absent(),
            Value<String?> contractorName = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalWorkersCompanion(
            id: id,
            code: code,
            name: name,
            workerType: workerType,
            dayRatePaise: dayRatePaise,
            contractorName: contractorName,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String code,
            required String name,
            required String workerType,
            required int dayRatePaise,
            Value<String?> contractorName = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalWorkersCompanion.insert(
            id: id,
            code: code,
            name: name,
            workerType: workerType,
            dayRatePaise: dayRatePaise,
            contractorName: contractorName,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalWorkersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalWorkersTable,
    LocalWorker,
    $$LocalWorkersTableFilterComposer,
    $$LocalWorkersTableOrderingComposer,
    $$LocalWorkersTableAnnotationComposer,
    $$LocalWorkersTableCreateCompanionBuilder,
    $$LocalWorkersTableUpdateCompanionBuilder,
    (
      LocalWorker,
      BaseReferences<_$AppDatabase, $LocalWorkersTable, LocalWorker>
    ),
    LocalWorker,
    PrefetchHooks Function()>;
typedef $$LocalEstimateLinesTableCreateCompanionBuilder
    = LocalEstimateLinesCompanion Function({
  required String id,
  required String placeId,
  required String forDate,
  required String description,
  required String category,
  required int approvedAmountPaise,
  Value<int> spentPaise,
  Value<int> rowid,
});
typedef $$LocalEstimateLinesTableUpdateCompanionBuilder
    = LocalEstimateLinesCompanion Function({
  Value<String> id,
  Value<String> placeId,
  Value<String> forDate,
  Value<String> description,
  Value<String> category,
  Value<int> approvedAmountPaise,
  Value<int> spentPaise,
  Value<int> rowid,
});

class $$LocalEstimateLinesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalEstimateLinesTable> {
  $$LocalEstimateLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get placeId => $composableBuilder(
      column: $table.placeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get forDate => $composableBuilder(
      column: $table.forDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get approvedAmountPaise => $composableBuilder(
      column: $table.approvedAmountPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get spentPaise => $composableBuilder(
      column: $table.spentPaise, builder: (column) => ColumnFilters(column));
}

class $$LocalEstimateLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalEstimateLinesTable> {
  $$LocalEstimateLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get placeId => $composableBuilder(
      column: $table.placeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get forDate => $composableBuilder(
      column: $table.forDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get approvedAmountPaise => $composableBuilder(
      column: $table.approvedAmountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get spentPaise => $composableBuilder(
      column: $table.spentPaise, builder: (column) => ColumnOrderings(column));
}

class $$LocalEstimateLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalEstimateLinesTable> {
  $$LocalEstimateLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get placeId =>
      $composableBuilder(column: $table.placeId, builder: (column) => column);

  GeneratedColumn<String> get forDate =>
      $composableBuilder(column: $table.forDate, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get approvedAmountPaise => $composableBuilder(
      column: $table.approvedAmountPaise, builder: (column) => column);

  GeneratedColumn<int> get spentPaise => $composableBuilder(
      column: $table.spentPaise, builder: (column) => column);
}

class $$LocalEstimateLinesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalEstimateLinesTable,
    LocalEstimateLine,
    $$LocalEstimateLinesTableFilterComposer,
    $$LocalEstimateLinesTableOrderingComposer,
    $$LocalEstimateLinesTableAnnotationComposer,
    $$LocalEstimateLinesTableCreateCompanionBuilder,
    $$LocalEstimateLinesTableUpdateCompanionBuilder,
    (
      LocalEstimateLine,
      BaseReferences<_$AppDatabase, $LocalEstimateLinesTable, LocalEstimateLine>
    ),
    LocalEstimateLine,
    PrefetchHooks Function()> {
  $$LocalEstimateLinesTableTableManager(
      _$AppDatabase db, $LocalEstimateLinesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalEstimateLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalEstimateLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalEstimateLinesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> placeId = const Value.absent(),
            Value<String> forDate = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<int> approvedAmountPaise = const Value.absent(),
            Value<int> spentPaise = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalEstimateLinesCompanion(
            id: id,
            placeId: placeId,
            forDate: forDate,
            description: description,
            category: category,
            approvedAmountPaise: approvedAmountPaise,
            spentPaise: spentPaise,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String placeId,
            required String forDate,
            required String description,
            required String category,
            required int approvedAmountPaise,
            Value<int> spentPaise = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalEstimateLinesCompanion.insert(
            id: id,
            placeId: placeId,
            forDate: forDate,
            description: description,
            category: category,
            approvedAmountPaise: approvedAmountPaise,
            spentPaise: spentPaise,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalEstimateLinesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalEstimateLinesTable,
    LocalEstimateLine,
    $$LocalEstimateLinesTableFilterComposer,
    $$LocalEstimateLinesTableOrderingComposer,
    $$LocalEstimateLinesTableAnnotationComposer,
    $$LocalEstimateLinesTableCreateCompanionBuilder,
    $$LocalEstimateLinesTableUpdateCompanionBuilder,
    (
      LocalEstimateLine,
      BaseReferences<_$AppDatabase, $LocalEstimateLinesTable, LocalEstimateLine>
    ),
    LocalEstimateLine,
    PrefetchHooks Function()>;
typedef $$LocalMediaTableCreateCompanionBuilder = LocalMediaCompanion Function({
  required String id,
  required String localPath,
  Value<String?> thumbPath,
  required String kind,
  required String sha256,
  Value<double?> lat,
  Value<double?> lng,
  Value<double?> accuracyM,
  Value<bool> isMock,
  Value<String> status,
  Value<int> attempts,
  required DateTime capturedAt,
  Value<int> rowid,
});
typedef $$LocalMediaTableUpdateCompanionBuilder = LocalMediaCompanion Function({
  Value<String> id,
  Value<String> localPath,
  Value<String?> thumbPath,
  Value<String> kind,
  Value<String> sha256,
  Value<double?> lat,
  Value<double?> lng,
  Value<double?> accuracyM,
  Value<bool> isMock,
  Value<String> status,
  Value<int> attempts,
  Value<DateTime> capturedAt,
  Value<int> rowid,
});

class $$LocalMediaTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMediaTable> {
  $$LocalMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get thumbPath => $composableBuilder(
      column: $table.thumbPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sha256 => $composableBuilder(
      column: $table.sha256, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get accuracyM => $composableBuilder(
      column: $table.accuracyM, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isMock => $composableBuilder(
      column: $table.isMock, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMediaTable> {
  $$LocalMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get thumbPath => $composableBuilder(
      column: $table.thumbPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sha256 => $composableBuilder(
      column: $table.sha256, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get accuracyM => $composableBuilder(
      column: $table.accuracyM, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isMock => $composableBuilder(
      column: $table.isMock, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMediaTable> {
  $$LocalMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get thumbPath =>
      $composableBuilder(column: $table.thumbPath, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<bool> get isMock =>
      $composableBuilder(column: $table.isMock, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => column);
}

class $$LocalMediaTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalMediaTable,
    LocalMediaData,
    $$LocalMediaTableFilterComposer,
    $$LocalMediaTableOrderingComposer,
    $$LocalMediaTableAnnotationComposer,
    $$LocalMediaTableCreateCompanionBuilder,
    $$LocalMediaTableUpdateCompanionBuilder,
    (
      LocalMediaData,
      BaseReferences<_$AppDatabase, $LocalMediaTable, LocalMediaData>
    ),
    LocalMediaData,
    PrefetchHooks Function()> {
  $$LocalMediaTableTableManager(_$AppDatabase db, $LocalMediaTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> localPath = const Value.absent(),
            Value<String?> thumbPath = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> sha256 = const Value.absent(),
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<double?> accuracyM = const Value.absent(),
            Value<bool> isMock = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<DateTime> capturedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalMediaCompanion(
            id: id,
            localPath: localPath,
            thumbPath: thumbPath,
            kind: kind,
            sha256: sha256,
            lat: lat,
            lng: lng,
            accuracyM: accuracyM,
            isMock: isMock,
            status: status,
            attempts: attempts,
            capturedAt: capturedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String localPath,
            Value<String?> thumbPath = const Value.absent(),
            required String kind,
            required String sha256,
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<double?> accuracyM = const Value.absent(),
            Value<bool> isMock = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            required DateTime capturedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalMediaCompanion.insert(
            id: id,
            localPath: localPath,
            thumbPath: thumbPath,
            kind: kind,
            sha256: sha256,
            lat: lat,
            lng: lng,
            accuracyM: accuracyM,
            isMock: isMock,
            status: status,
            attempts: attempts,
            capturedAt: capturedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalMediaTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalMediaTable,
    LocalMediaData,
    $$LocalMediaTableFilterComposer,
    $$LocalMediaTableOrderingComposer,
    $$LocalMediaTableAnnotationComposer,
    $$LocalMediaTableCreateCompanionBuilder,
    $$LocalMediaTableUpdateCompanionBuilder,
    (
      LocalMediaData,
      BaseReferences<_$AppDatabase, $LocalMediaTable, LocalMediaData>
    ),
    LocalMediaData,
    PrefetchHooks Function()>;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  required String id,
  required String entity,
  required String op,
  required String payloadJson,
  required String idempotencyKey,
  Value<String> status,
  Value<int> attempts,
  Value<String?> lastError,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<String> id,
  Value<String> entity,
  Value<String> op,
  Value<String> payloadJson,
  Value<String> idempotencyKey,
  Value<String> status,
  Value<int> attempts,
  Value<String?> lastError,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entity => $composableBuilder(
      column: $table.entity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get op => $composableBuilder(
      column: $table.op, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entity => $composableBuilder(
      column: $table.entity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get op => $composableBuilder(
      column: $table.op, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncOutboxTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncOutboxTable,
    SyncOutboxData,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      SyncOutboxData,
      BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>
    ),
    SyncOutboxData,
    PrefetchHooks Function()> {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> entity = const Value.absent(),
            Value<String> op = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> idempotencyKey = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncOutboxCompanion(
            id: id,
            entity: entity,
            op: op,
            payloadJson: payloadJson,
            idempotencyKey: idempotencyKey,
            status: status,
            attempts: attempts,
            lastError: lastError,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String entity,
            required String op,
            required String payloadJson,
            required String idempotencyKey,
            Value<String> status = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncOutboxCompanion.insert(
            id: id,
            entity: entity,
            op: op,
            payloadJson: payloadJson,
            idempotencyKey: idempotencyKey,
            status: status,
            attempts: attempts,
            lastError: lastError,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncOutboxTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncOutboxTable,
    SyncOutboxData,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      SyncOutboxData,
      BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>
    ),
    SyncOutboxData,
    PrefetchHooks Function()>;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncStateTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncStateTable,
    SyncStateData,
    $$SyncStateTableFilterComposer,
    $$SyncStateTableOrderingComposer,
    $$SyncStateTableAnnotationComposer,
    $$SyncStateTableCreateCompanionBuilder,
    $$SyncStateTableUpdateCompanionBuilder,
    (
      SyncStateData,
      BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateData>
    ),
    SyncStateData,
    PrefetchHooks Function()> {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncStateCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncStateCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncStateTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncStateTable,
    SyncStateData,
    $$SyncStateTableFilterComposer,
    $$SyncStateTableOrderingComposer,
    $$SyncStateTableAnnotationComposer,
    $$SyncStateTableCreateCompanionBuilder,
    $$SyncStateTableUpdateCompanionBuilder,
    (
      SyncStateData,
      BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateData>
    ),
    SyncStateData,
    PrefetchHooks Function()>;
typedef $$LocalAttendanceRecordsTableCreateCompanionBuilder
    = LocalAttendanceRecordsCompanion Function({
  required String id,
  required String placeCode,
  required String businessDate,
  required String workerId,
  required String workerName,
  required String status,
  required String activity,
  Value<String?> manualReason,
  Value<String> source,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$LocalAttendanceRecordsTableUpdateCompanionBuilder
    = LocalAttendanceRecordsCompanion Function({
  Value<String> id,
  Value<String> placeCode,
  Value<String> businessDate,
  Value<String> workerId,
  Value<String> workerName,
  Value<String> status,
  Value<String> activity,
  Value<String?> manualReason,
  Value<String> source,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$LocalAttendanceRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalAttendanceRecordsTable> {
  $$LocalAttendanceRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get placeCode => $composableBuilder(
      column: $table.placeCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessDate => $composableBuilder(
      column: $table.businessDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get workerId => $composableBuilder(
      column: $table.workerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get workerName => $composableBuilder(
      column: $table.workerName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get activity => $composableBuilder(
      column: $table.activity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get manualReason => $composableBuilder(
      column: $table.manualReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalAttendanceRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalAttendanceRecordsTable> {
  $$LocalAttendanceRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get placeCode => $composableBuilder(
      column: $table.placeCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessDate => $composableBuilder(
      column: $table.businessDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workerId => $composableBuilder(
      column: $table.workerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workerName => $composableBuilder(
      column: $table.workerName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get activity => $composableBuilder(
      column: $table.activity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get manualReason => $composableBuilder(
      column: $table.manualReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalAttendanceRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalAttendanceRecordsTable> {
  $$LocalAttendanceRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get placeCode =>
      $composableBuilder(column: $table.placeCode, builder: (column) => column);

  GeneratedColumn<String> get businessDate => $composableBuilder(
      column: $table.businessDate, builder: (column) => column);

  GeneratedColumn<String> get workerId =>
      $composableBuilder(column: $table.workerId, builder: (column) => column);

  GeneratedColumn<String> get workerName => $composableBuilder(
      column: $table.workerName, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumn<String> get manualReason => $composableBuilder(
      column: $table.manualReason, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalAttendanceRecordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalAttendanceRecordsTable,
    LocalAttendanceRecord,
    $$LocalAttendanceRecordsTableFilterComposer,
    $$LocalAttendanceRecordsTableOrderingComposer,
    $$LocalAttendanceRecordsTableAnnotationComposer,
    $$LocalAttendanceRecordsTableCreateCompanionBuilder,
    $$LocalAttendanceRecordsTableUpdateCompanionBuilder,
    (
      LocalAttendanceRecord,
      BaseReferences<_$AppDatabase, $LocalAttendanceRecordsTable,
          LocalAttendanceRecord>
    ),
    LocalAttendanceRecord,
    PrefetchHooks Function()> {
  $$LocalAttendanceRecordsTableTableManager(
      _$AppDatabase db, $LocalAttendanceRecordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAttendanceRecordsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAttendanceRecordsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAttendanceRecordsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> placeCode = const Value.absent(),
            Value<String> businessDate = const Value.absent(),
            Value<String> workerId = const Value.absent(),
            Value<String> workerName = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> activity = const Value.absent(),
            Value<String?> manualReason = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalAttendanceRecordsCompanion(
            id: id,
            placeCode: placeCode,
            businessDate: businessDate,
            workerId: workerId,
            workerName: workerName,
            status: status,
            activity: activity,
            manualReason: manualReason,
            source: source,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String placeCode,
            required String businessDate,
            required String workerId,
            required String workerName,
            required String status,
            required String activity,
            Value<String?> manualReason = const Value.absent(),
            Value<String> source = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalAttendanceRecordsCompanion.insert(
            id: id,
            placeCode: placeCode,
            businessDate: businessDate,
            workerId: workerId,
            workerName: workerName,
            status: status,
            activity: activity,
            manualReason: manualReason,
            source: source,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalAttendanceRecordsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalAttendanceRecordsTable,
        LocalAttendanceRecord,
        $$LocalAttendanceRecordsTableFilterComposer,
        $$LocalAttendanceRecordsTableOrderingComposer,
        $$LocalAttendanceRecordsTableAnnotationComposer,
        $$LocalAttendanceRecordsTableCreateCompanionBuilder,
        $$LocalAttendanceRecordsTableUpdateCompanionBuilder,
        (
          LocalAttendanceRecord,
          BaseReferences<_$AppDatabase, $LocalAttendanceRecordsTable,
              LocalAttendanceRecord>
        ),
        LocalAttendanceRecord,
        PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalPlacesTableTableManager get localPlaces =>
      $$LocalPlacesTableTableManager(_db, _db.localPlaces);
  $$LocalWorkersTableTableManager get localWorkers =>
      $$LocalWorkersTableTableManager(_db, _db.localWorkers);
  $$LocalEstimateLinesTableTableManager get localEstimateLines =>
      $$LocalEstimateLinesTableTableManager(_db, _db.localEstimateLines);
  $$LocalMediaTableTableManager get localMedia =>
      $$LocalMediaTableTableManager(_db, _db.localMedia);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$LocalAttendanceRecordsTableTableManager get localAttendanceRecords =>
      $$LocalAttendanceRecordsTableTableManager(
          _db, _db.localAttendanceRecords);
}
