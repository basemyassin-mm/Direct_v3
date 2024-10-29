class FinancialModelAPI {
  final List<Transactions>? transactions ;

  FinancialModelAPI({this.transactions});
  factory FinancialModelAPI.fromJson(Map<String, dynamic> parsedJson){

    var list = parsedJson['transactions'] as List;
    print(list.runtimeType);

    List<Transactions> transactionsList = list.map((i) => Transactions.fromJson(i)).toList();
    return FinancialModelAPI(
        transactions: transactionsList
    );
  }
}

class Transactions {
  final dynamic id;
  final dynamic amount;
  final dynamic createdAt;
  Transactions({this.id, this.amount , this.createdAt});
  factory Transactions.fromJson(Map<String, dynamic> parsedJson){
    return Transactions(
      id:parsedJson['id'],
      amount:parsedJson['amount'],
      createdAt:parsedJson['created_at'],
    );
  }
}