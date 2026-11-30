import 'package:uuid/uuid.dart';

typedef ShiftCashMovementId = String;

const _uuid = Uuid();

ShiftCashMovementId newShiftCashMovementId() => 'scm_${_uuid.v4()}';