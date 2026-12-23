import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/secrets_transfer_entity.dart';
import 'secrets_direction_enum.dart';

class SecretsStore extends ChangeNotifier {
  SecretsDirectionEnum _direction = SecretsDirectionEnum.push;
  bool _isBusy = false;
  List<SecretsTransferEntity> _transfers = const [];
  Failure? _failure;

  SecretsDirectionEnum get direction => _direction;

  set direction(SecretsDirectionEnum direction) {
    _direction = direction;
    notifyListeners();
  }

  bool get isBusy => _isBusy;

  set isBusy(bool isBusy) {
    _isBusy = isBusy;
    notifyListeners();
  }

  List<SecretsTransferEntity> get transfers => _transfers;

  set transfers(List<SecretsTransferEntity> transfers) {
    _transfers = transfers;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? failure) {
    _failure = failure;
    notifyListeners();
  }
}
