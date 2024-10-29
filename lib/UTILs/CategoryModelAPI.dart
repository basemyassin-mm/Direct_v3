
class CategoryModelAPI {
  List<ClaimCategories>? claimCategories;

  CategoryModelAPI({this.claimCategories});

  CategoryModelAPI.fromJson(Map<String, dynamic> json) {
    if (json['claim_categories'] != null) {
      claimCategories = <ClaimCategories>[];
      json['claim_categories'].forEach((v) {
        claimCategories!.add(new ClaimCategories.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.claimCategories != null) {
      data['claim_categories'] =
          this.claimCategories!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ClaimCategories {
  List<Items>? items;
  dynamic totalGrossPrice;
  dynamic totalNetPrice;
  dynamic totalFinalNetPrice;
  dynamic totalFinalPrice;
  String? type;
  Category? category;
  Provider? provider;
  bool check = true;

  ClaimCategories({
    this.items,
    this.totalGrossPrice,
    this.totalNetPrice,
    this.totalFinalNetPrice,
    this.totalFinalPrice,
    this.type,
    this.category,
    this.provider,
    this.check = true,
  });

  ClaimCategories.fromJson(Map<String, dynamic> json) {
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
    type = json['type'];
    category =
    json['category'] != null ? Category.fromJson(json['category']) : null;
    provider =
    json['provider'] != null ? Provider.fromJson(json['provider']) : null;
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
    data['type'] = type;
    if (category != null) {
      data['category'] = category!.toJson();
    }
    if (provider != null) {
      data['provider'] = provider!.toJson();
    }
    return data;
  }
}

class Items {
  dynamic pack;
  dynamic box;
  dynamic id;
  String? name;
  dynamic grossPrice;
  dynamic netPrice;
  dynamic discount;
  dynamic finalNetPrice;
  dynamic finalPrice;
  String? type;

  Items({
    this.pack,
    this.box,
    this.id,
    this.name,
    this.grossPrice,
    this.netPrice,
    this.discount,
    this.finalNetPrice,
    this.finalPrice,
    this.type,
  });

  Items.fromJson(Map<String, dynamic> json) {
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
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['pack'] = this.pack;
    data['box'] = this.box;
    data['id'] = this.id;
    data['name'] = this.name;
    data['gross_price'] = this.grossPrice;
    data['net_price'] = this.netPrice;
    data['discount'] = this.discount;
    data['final_net_price'] = this.finalNetPrice;
    data['final_price'] = this.finalPrice;
    data['type'] = this.type;
    return data;
  }
}

class Category {
  dynamic id;
  Name? name;
  dynamic defaultPricingProviderId;
  String? createdAt;
  String? updatedAt;
  dynamic iLft;
  dynamic iRgt;

  Category({
    this.id,
    this.name,
    this.defaultPricingProviderId,
    this.createdAt,
    this.updatedAt,
    this.iLft,
    this.iRgt,
  });

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    defaultPricingProviderId = json['default_pricing_provider_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    iLft = json['_lft'];
    iRgt = json['_rgt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (name != null) {
      data['name'] = name!.toJson();
    }
    data['default_pricing_provider_id'] = defaultPricingProviderId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['_lft'] = iLft;
    data['_rgt'] = iRgt;
    return data;
  }
}

class Name {
  String? ar;
  String? en;

  Name({this.ar, this.en});

  Name.fromJson(Map<String, dynamic> json) {
    ar = json['ar'];
    en = json['en'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ar'] = this.ar;
    data['en'] = this.en;
    return data;
  }
}

class Provider {
  dynamic id;
  String? offlineCode;
  Name? name;
  dynamic sproviderNum;
  dynamic sproviderCategoryId;
  String? hotline;
  String? telephone;
  String? contractDate;
  bool? active;
  dynamic acceptRoshetaClaim;
  dynamic acceptZeroBalanceDispense;
  String? createdAt;
  String? updatedAt;
  String? identifier;
  dynamic consultaionPeriodInDays;
  String? contactTitle;
  String? contactPhone;
  String? contactName;
  String? contractPricing;
  SproviderCategory? sproviderCategory;

  Provider({
    this.id,
    this.offlineCode,
    this.name,
    this.sproviderNum,
    this.sproviderCategoryId,
    this.hotline,
    this.telephone,
    this.contractDate,
    this.active,
    this.acceptRoshetaClaim,
    this.acceptZeroBalanceDispense,
    this.createdAt,
    this.updatedAt,
    this.identifier,
    this.consultaionPeriodInDays,
    this.contactTitle,
    this.contactPhone,
    this.contactName,
    this.contractPricing,
    this.sproviderCategory,
  });

  Provider.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    offlineCode = json['offline_code'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    sproviderNum = json['sprovider_num'];
    sproviderCategoryId = json['sprovider_category_id'];
    hotline = json['hotline'];
    telephone = json['telephone'];
    contractDate = json['contract_date'];
    active = json['active'];
    acceptRoshetaClaim = json['accept_rosheta_claim'];
    acceptZeroBalanceDispense = json['accept_zero_balance_dispense'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    identifier = json['identifier'];
    consultaionPeriodInDays = json['consultaion_period_in_days'];
    contactTitle = json['contact_title'];
    contactPhone = json['contact_phone'];
    contactName = json['contact_name'];
    contractPricing = json['contract_pricing'];
    sproviderCategory = json['sprovider_category'] != null
        ? new SproviderCategory.fromJson(json['sprovider_category'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['offline_code'] = this.offlineCode;
    if (this.name != null) {
      data['name'] = this.name!.toJson();
    }
    data['sprovider_num'] = this.sproviderNum;
    data['sprovider_category_id'] = this.sproviderCategoryId;
    data['hotline'] = this.hotline;
    data['telephone'] = this.telephone;
    data['contract_date'] = this.contractDate;
    data['active'] = this.active;
    data['accept_rosheta_claim'] = this.acceptRoshetaClaim;
    data['accept_zero_balance_dispense'] = this.acceptZeroBalanceDispense;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['identifier'] = this.identifier;
    data['consultaion_period_in_days'] = this.consultaionPeriodInDays;
    data['contact_title'] = this.contactTitle;
    data['contact_phone'] = this.contactPhone;
    data['contact_name'] = this.contactName;
    data['contract_pricing'] = this.contractPricing;
    if (this.sproviderCategory != null) {
      data['sprovider_category'] = this.sproviderCategory!.toJson();
    }
    return data;
  }
}

class SproviderCategory {
  dynamic id;
  Name? name;
  String? icon;
  String? identifier;
  dynamic hasDrug;
  String? createdAt;
  String? updatedAt;
  dynamic hasService;
  dynamic hasDentalService;
  String? iconUrl;
  String? mapIconUrl;
  List<GeneralServices>? generalServices;

  SproviderCategory({
    this.id,
    this.name,
    this.icon,
    this.identifier,
    this.hasDrug,
    this.createdAt,
    this.updatedAt,
    this.hasService,
    this.hasDentalService,
    this.iconUrl,
    this.mapIconUrl,
    this.generalServices,
  });

  SproviderCategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    icon = json['icon'];
    identifier = json['identifier'];
    hasDrug = json['has_drug'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    hasService = json['has_service'];
    hasDentalService = json['has_dental_service'];
    iconUrl = json['icon_url'];
    mapIconUrl = json['map_icon_url'];
    if (json['general_services'] != null) {
      generalServices = <GeneralServices>[];
      json['general_services'].forEach((v) {
        generalServices!.add(GeneralServices.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (name != null) {
      data['name'] = name!.toJson();
    }
    data['icon'] = icon;
    data['identifier'] = identifier;
    data['has_drug'] = hasDrug;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['has_service'] = hasService;
    data['has_dental_service'] = hasDentalService;
    data['icon_url'] = iconUrl;
    data['map_icon_url'] = mapIconUrl;
    if (generalServices != null) {
      data['general_services'] =
          generalServices!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GeneralServices {
  dynamic id;
  Name? name;
  Name? desc;
  String? code;
  String? updatedAt;
  Pivot? pivot;

  GeneralServices({
    this.id,
    this.name,
    this.desc,
    this.code,
    this.updatedAt,
    this.pivot,
  });

  GeneralServices.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    desc = json['desc'] != null ? Name.fromJson(json['desc']) : null;
    code = json['code'];
    updatedAt = json['updated_at'];
    pivot = json['pivot'] != null ? Pivot.fromJson(json['pivot']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    if (this.name != null) {
      data['name'] = this.name!.toJson();
    }
    if (this.desc != null) {
      data['desc'] = this.desc!.toJson();
    }
    data['code'] = this.code;
    data['updated_at'] = this.updatedAt;
    if (this.pivot != null) {
      data['pivot'] = this.pivot!.toJson();
    }
    return data;
  }
}

class Pivot {
  dynamic sproviderCategoryId;
  dynamic generalServiceId;

  Pivot({this.sproviderCategoryId, this.generalServiceId});

  Pivot.fromJson(Map<String, dynamic> json) {
    sproviderCategoryId = json['sprovider_category_id'];
    generalServiceId = json['general_service_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['sprovider_category_id'] = this.sproviderCategoryId;
    data['general_service_id'] = this.generalServiceId;
    return data;
  }
}
