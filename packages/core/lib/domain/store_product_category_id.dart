import 'package:uuid/uuid.dart';

typedef StoreProductCategoryId = String;

const _uuid = Uuid();

StoreProductCategoryId newStoreProductCategoryId() => _uuid.v4();