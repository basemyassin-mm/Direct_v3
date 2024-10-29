class GetAvailableServiceProviderModel {
  List<Result>? result;

  GetAvailableServiceProviderModel({this.result});

  GetAvailableServiceProviderModel.fromJson(Map<String, dynamic> json) {
    if (json['results'] != null) {
      result = <Result>[];
      json['results'].forEach((v) {
        result!.add(Result.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (result != null) {
      data['results'] = result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Result {
  int? id;
  String? name;
  String? icon;
  dynamic growthPrice;
  dynamic netPrice;

  Result({this.id, this.name, this.growthPrice, this.netPrice, this.icon});

  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    growthPrice = json['gross_price'];
    netPrice = json['net_price'];
    icon = json['icon'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['gross_price'] = growthPrice;
    data['net_price'] = netPrice;
    data['icon'] = this.icon;
    return data;
  }
}