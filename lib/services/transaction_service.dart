import '../config/api_config.dart';
import '../models/transaction_model.dart';
import 'api_client.dart';

class TransactionService {
  TransactionService._();
  static final TransactionService instance = TransactionService._();

  final ApiClient _client = ApiClient.instance;

  Future<TransactionsResponse> getTransactions() async {
    final data = await _client.get(ApiConfig.transactions);
    return TransactionsResponse.fromJson(data as Map<String, dynamic>);
  }
}
