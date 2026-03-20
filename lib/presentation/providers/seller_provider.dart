import 'package:flutter/foundation.dart';
import '../../../data/repositories/seller_repository_impl.dart';
import '../../domain/entities/seller_profile_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/seller/create_seller_usecase.dart';
import '../../domain/usecases/seller/deactivate_seller_usecase.dart';
import '../../domain/usecases/seller/get_all_sellers_usecase.dart';


enum SellerStatus { idle, loading, success, error }

class SellerProvider extends ChangeNotifier {
  final CreateSellerUsecase _createSellerUsecase;
  final GetAllSellersUsecase _getAllSellersUsecase;
  final DeactivateSellerUsecase _deactivateSellerUsecase;
  final SellerRepositoryImpl _sellerRepository;


  SellerProvider({
    required CreateSellerUsecase createSellerUsecase,
    required GetAllSellersUsecase getAllSellersUsecase,
    required DeactivateSellerUsecase deactivateSellerUsecase,
    required SellerRepositoryImpl sellerRepository,

  })  : _createSellerUsecase = createSellerUsecase,
        _getAllSellersUsecase = getAllSellersUsecase,
        _deactivateSellerUsecase = deactivateSellerUsecase,
      _sellerRepository = sellerRepository;

  SellerStatus _status = SellerStatus.idle;
  List<UserEntity> _sellers = [];
  String? _errorMessage;

  SellerStatus get status => _status;
  List<UserEntity> get sellers => _sellers;
  String? get errorMessage => _errorMessage;

  Future<void> loadSellers() async {
    _status = SellerStatus.loading;
    notifyListeners();
    try {
      _sellers = await _getAllSellersUsecase();
      _status = SellerStatus.success;
    } catch (_) {
      _status = SellerStatus.error;
      _errorMessage = 'Failed to load sellers.';
    }
    notifyListeners();
  }

  Future<bool> createSeller(String email, String password) async {
    _status = SellerStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final (success, failure) = await _createSellerUsecase(email, password);

    if (failure != null) {
      _status = SellerStatus.error;
      _errorMessage = failure.message;
      notifyListeners();
      return false;
    }

    await loadSellers();
    return success;
  }

  Future<bool> deactivateSeller(String sellerId) async {
    final (success, failure) = await _deactivateSellerUsecase(sellerId);
    if (success) await loadSellers();
    return success;
  }

  Future<bool> saveSellerProfile(SellerProfileEntity profile) async {
    final (success, failure) = await _sellerRepository.saveSellerProfile(profile);
    return success;
  }

  Future<SellerProfileEntity?> getSellerProfile(String userId) async {
    return await _sellerRepository.getSellerProfile(userId);
  }


  void resetStatus() {
    _status = SellerStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }
}