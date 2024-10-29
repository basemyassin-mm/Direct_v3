class GetPricedClaimCategoryWithProviderServices {
  List<Items>? items;
  String? totalGrossPrice;
  double? totalNetPrice;
  double? totalFinalNetPrice;
  double? totalFinalPrice;

  GetPricedClaimCategoryWithProviderServices(
      {this.items,
        this.totalGrossPrice,
        this.totalNetPrice,
        this.totalFinalNetPrice,
        this.totalFinalPrice});

  GetPricedClaimCategoryWithProviderServices.fromJson(
      Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
    totalGrossPrice = json['total_gross_price'];
    totalNetPrice = json['total_net_price'];
    totalFinalNetPrice = json['total_final_net_price'];
    totalFinalPrice = json['total_final_price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    data['total_gross_price'] = totalGrossPrice;
    data['total_net_price'] = totalNetPrice;
    data['total_final_net_price'] = totalFinalNetPrice;
    data['total_final_price'] = totalFinalPrice;
    return data;
  }
}

class Items {
  int? id;
  String? name;
  int? grossPrice;
  String? netPrice;
  double? discount;
  String? finalNetPrice;
  double? finalPrice;
  String? type;

  Items(
      {this.id,
        this.name,
        this.grossPrice,
        this.netPrice,
        this.discount,
        this.finalNetPrice,
        this.finalPrice,
        this.type});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    grossPrice = json['gross_price'];
    netPrice = json['net_price'];
    discount = json['discount'];
    finalNetPrice = json['final_net_price'];
    finalPrice = json['final_price'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['gross_price'] = grossPrice;
    data['net_price'] = netPrice;
    data['discount'] = discount;
    data['final_net_price'] = finalNetPrice;
    data['final_price'] = finalPrice;
    data['type'] = type;
    return data;
  }
}