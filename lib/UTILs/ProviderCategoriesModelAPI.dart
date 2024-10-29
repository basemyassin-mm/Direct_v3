class ProviderCategoriesModelAPI {
  List<Categories>? categories;

  ProviderCategoriesModelAPI({this.categories});

  ProviderCategoriesModelAPI.fromJson(Map<String, dynamic> json) {
    if (json['categories'] != null) {
      categories = [];
      json['categories'].forEach((v) {
        categories!.add(new Categories.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.categories != null) {
      data['categories'] = this.categories!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Categories {
  int? id;
  NameProvider? name;
  String? icon;
  String? identifier;
  int? hasDrug;
  String? createdAt;
  String? updatedAt;
  int ?hasService;
  int ?hasDentalService;
  String? deletedAt;
  String? iconUrl;
  bool ?checked = false;
  Categories(
      {this.id,
        this.name,
        this.icon,
        this.identifier,
        this.hasDrug,
        this.createdAt,
        this.updatedAt,
        this.hasService,
        this.hasDentalService,
        this.deletedAt,
        this.iconUrl,
        this.checked
      });

  Categories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] != null ? new NameProvider.fromJson(json['name']) : null;
    icon = json['icon'];
    identifier = json['identifier'];
    hasDrug = json['has_drug'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    hasService = json['has_service'];
    hasDentalService = json['has_dental_service'];
    deletedAt = json['deleted_at'];
    iconUrl = json['icon_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    if (this.name != null) {
      data['name'] = this.name!.toJson();
    }
    data['icon'] = this.icon;
    data['identifier'] = this.identifier;
    data['has_drug'] = this.hasDrug;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['has_service'] = this.hasService;
    data['has_dental_service'] = this.hasDentalService;
    data['deleted_at'] = this.deletedAt;
    data['icon_url'] = this.iconUrl;
    return data;
  }
}

class NameProvider {
  String? ar;
  String? en;

  NameProvider({this.ar, this.en});

  NameProvider.fromJson(Map<String, dynamic> json) {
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
