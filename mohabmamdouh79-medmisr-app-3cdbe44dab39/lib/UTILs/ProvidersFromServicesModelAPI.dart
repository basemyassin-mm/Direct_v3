class ProvidersFromTypeModelAPI {
  List<Providers>? providers;

  ProvidersFromTypeModelAPI({this.providers});

  ProvidersFromTypeModelAPI.fromJson(Map<String, dynamic> json) {
    if (json['providers'] != null) {
      providers = <Providers>[];
      json['providers'].forEach((v) {
        providers!.add(Providers.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (providers != null) {
      data['providers'] = providers!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Providers {
  int? id;
  String? name;
  int? totalItems;
  int? totalAvailableItems;
  dynamic totalGrossPrice;
  dynamic totalNetPrice;
  dynamic totalFinalNetPrice;
  String? lang;
  String? lat;

  Providers(
      {this.id,
        this.name,
        this.totalItems,
        this.totalAvailableItems,
        this.totalGrossPrice,
        this.totalNetPrice,
        this.totalFinalNetPrice,
        this.lang,
        this.lat});

  Providers.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    totalItems = json['total_items'];
    totalAvailableItems = json['total_available_items'];
    totalGrossPrice = json['total_gross_price'];
    totalNetPrice = json['total_net_price'];
    totalFinalNetPrice = json['total_final_net_price'];
    lang = json['lang'];
    lat = json['lat'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['total_items'] = totalItems;
    data['total_available_items'] = totalAvailableItems;
    data['total_gross_price'] = totalGrossPrice;
    data['total_net_price'] = totalNetPrice;
    data['total_final_net_price'] = totalFinalNetPrice;
    data['lang'] = lang;
    data['lat'] = lat;
    return data;
  }
}