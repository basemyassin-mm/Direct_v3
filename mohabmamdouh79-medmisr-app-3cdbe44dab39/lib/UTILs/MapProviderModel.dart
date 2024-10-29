class MapProviderModel {
  List<Branches>? branches;

  MapProviderModel({this.branches});

  MapProviderModel.fromJson(Map<String, dynamic> json) {
    if (json['branches'] != null) {
      branches = <Branches>[];
      json['branches'].forEach((v) {
        branches!.add(Branches.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (branches != null) {
      data['branches'] = branches!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Branches {
  int? id;
  String? offlineCode;
  int? sproviderId;
  String? contactPhone;
  String? branchPhone;
  String? lang;
  String? lat;
  int? isMain;
  int? active;
  int? areaId;
  int? cityId;
  int? governorateId;
  int? countryId;
  String? address;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  double? distance;
  String? provider;
  String? category;
  String? iconUrl;

  Branches(
      {this.id,
        this.offlineCode,
        this.sproviderId,
        this.contactPhone,
        this.branchPhone,
        this.lang,
        this.lat,
        this.isMain,
        this.active,
        this.areaId,
        this.cityId,
        this.governorateId,
        this.countryId,
        this.address,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.distance,
        this.provider,
        this.category,
        this.iconUrl});

  Branches.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    offlineCode = json['offline_code'];
    sproviderId = json['sprovider_id'];
    contactPhone = json['contact_phone'];
    branchPhone = json['branch_phone'];
    lang = json['lang'];
    lat = json['lat'];
    isMain = json['is_main'];
    active = json['active'];
    areaId = json['area_id'];
    cityId = json['city_id'];
    governorateId = json['governorate_id'];
    countryId = json['country_id'];
    address = json['address'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    distance = json['distance'];
    provider = json['provider'];
    category = json['category'];
    iconUrl = json['icon_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['offline_code'] = offlineCode;
    data['sprovider_id'] = sproviderId;
    data['contact_phone'] = contactPhone;
    data['branch_phone'] = branchPhone;
    data['lang'] = lang;
    data['lat'] = lat;
    data['is_main'] = isMain;
    data['active'] = active;
    data['area_id'] = areaId;
    data['city_id'] = cityId;
    data['governorate_id'] = governorateId;
    data['country_id'] = countryId;
    data['address'] = address;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    data['distance'] = distance;
    data['provider'] = provider;
    data['category'] = category;
    data['icon_url'] = iconUrl;
    return data;
  }
}