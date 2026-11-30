class OpenShiftRequest {
  const OpenShiftRequest({required this.openingCashClp});

  final int openingCashClp;
}

class OpenShiftResponse {
  const OpenShiftResponse({
    required this.shiftId,
    required this.openingCashClp,
    required this.openedAt,
  });

  final String shiftId;
  final int openingCashClp;
  final String openedAt;
}

class OpenShiftStatusResponse {
  const OpenShiftStatusResponse({
    required this.shiftId,
    required this.openingCashClp,
    required this.openedAt,
  });

  final String shiftId;
  final int openingCashClp;
  final String openedAt;
}

class CloseShiftRequest {
  const CloseShiftRequest({required this.countedCashClp});

  final int countedCashClp;
}

class RecordShiftCashMovementRequest {
  const RecordShiftCashMovementRequest({
    required this.kind,
    required this.amountClp,
    this.note,
  });

  final String kind;
  final int amountClp;
  final String? note;
}

class ShiftCashMovementResponse {
  const ShiftCashMovementResponse({
    required this.id,
    required this.shiftId,
    required this.kind,
    required this.amountClp,
    required this.createdAt,
    required this.actorUserId,
    this.note,
  });

  final String id;
  final String shiftId;
  final String kind;
  final int amountClp;
  final String? note;
  final String createdAt;
  final String actorUserId;
}

class ListShiftCashMovementsResponse {
  const ListShiftCashMovementsResponse({required this.items});

  final List<ShiftCashMovementResponse> items;
}

class CloseShiftResponse {
  const CloseShiftResponse({
    required this.expectedCashClp,
    required this.countedCashClp,
    required this.differenceClp,
    required this.salesTotalClp,
    required this.paymentTotalsClp,
    required this.openedAt,
    required this.closedAt,
  });

  final int expectedCashClp;
  final int countedCashClp;
  final int differenceClp;
  final int salesTotalClp;
  final Map<String, int> paymentTotalsClp;
  final String openedAt;
  final String closedAt;
}