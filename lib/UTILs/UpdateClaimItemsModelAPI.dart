class UpdateClaimModelAPI {
  String? message;
  PricedClaim? pricedClaim;

  UpdateClaimModelAPI({this.message, this.pricedClaim});

  UpdateClaimModelAPI.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    pricedClaim = json['priced_claim'] != null
        ? PricedClaim.fromJson(json['priced_claim'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (pricedClaim != null) {
      data['priced_claim'] = pricedClaim!.toJson();
    }
    return data;
  }
}

class PricedClaim {
  List<PricedItems>? items;
  dynamic totalGrossPrice;
  dynamic totalNetPrice;
  dynamic totalFinalNetPrice;
  dynamic totalFinalPrice;

  PricedClaim(
      {this.items,
        this.totalGrossPrice,
        this.totalNetPrice,
        this.totalFinalNetPrice,
        this.totalFinalPrice});

  PricedClaim.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <PricedItems>[];
      json['items'].forEach((v) {
        items!.add(PricedItems.fromJson(v));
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

class PricedItems {
  String? pack;
  String? box;
  dynamic id;
  String? name;
  dynamic grossPrice;
  dynamic netPrice;
  dynamic discount;
  dynamic finalNetPrice;
  dynamic finalPrice;
  String? type;

  PricedItems(
      {this.pack,
        this.box,
        this.id,
        this.name,
        this.grossPrice,
        this.netPrice,
        this.discount,
        this.finalNetPrice,
        this.finalPrice,
        this.type});

  PricedItems.fromJson(Map<String, dynamic> json) {
    pack = json['pack'];
    box = json['box'];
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
    data['pack'] = pack;
    data['box'] = box;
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