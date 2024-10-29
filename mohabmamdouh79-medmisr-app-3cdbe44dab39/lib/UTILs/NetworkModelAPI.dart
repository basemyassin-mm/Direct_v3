class NetworkModelAPI {
  Branches? branches;

  NetworkModelAPI({this.branches});

  NetworkModelAPI.fromJson(Map<String, dynamic> json) {
    branches =
        json['branches'] != null ? Branches.fromJson(json['branches']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (branches != null) {
      data['branches'] = branches!.toJson();
    }
    return data;
  }
}

class Branches {
  int? currentPage;
  List<Data>? data;
  String? firstPageUrl;
  int? from;
  int? lastPage;
  String? lastPageUrl;
  String? nextPageUrl;
  String? path;
  String? perPage;
  String? prevPageUrl;
  int? to;
  int? total;

  Branches(
      {this.currentPage,
      this.data,
      this.firstPageUrl,
      this.from,
      this.lastPage,
      this.lastPageUrl,
      this.nextPageUrl,
      this.path,
      this.perPage,
      this.prevPageUrl,
      this.to,
      this.total});

  Branches.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
    firstPageUrl = json['first_page_url'];
    from = json['from'];
    lastPage = json['last_page'];
    lastPageUrl = json['last_page_url'];
    nextPageUrl = json['next_page_url'];
    path = json['path'];
    perPage = json['per_page'];
    prevPageUrl = json['prev_page_url'];
    to = json['to'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['current_page'] = currentPage;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['first_page_url'] = firstPageUrl;
    data['from'] = from;
    data['last_page'] = lastPage;
    data['last_page_url'] = lastPageUrl;
    data['next_page_url'] = nextPageUrl;
    data['path'] = path;
    data['per_page'] = perPage;
    data['prev_page_url'] = prevPageUrl;
    data['to'] = to;
    data['total'] = total;
    return data;
  }
}

class Data {
  int? id;
  String? offlineCode;
  Name? name;
  int? sproviderId;
  String? mail;
  String? provence;
  String? governorate;
  String? city;
  String? area;
  String? district;
  String? map;
  String? policyHolder;
  String? contactCode;
  String? contactName;
  String? contactTitle;
  String? contactEmail;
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
  String? deletedAt;
  Sprovider? sprovider;

  Data(
      {this.id,
      this.offlineCode,
      this.name,
      this.sproviderId,
      this.mail,
      this.provence,
      this.governorate,
      this.city,
      this.area,
      this.district,
      this.map,
      this.policyHolder,
      this.contactCode,
      this.contactName,
      this.contactTitle,
      this.contactEmail,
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
      this.sprovider});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    offlineCode = json['offline_code'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    sproviderId = json['sprovider_id'];
    mail = json['mail'];
    provence = json['provence'];
    governorate = json['governorate'];
    city = json['city'];
    area = json['area'];
    district = json['district'];
    map = json['map'];
    policyHolder = json['policy_holder'];
    contactCode = json['contact_code'];
    contactName = json['contact_name'];
    contactTitle = json['contact_title'];
    contactEmail = json['contact_email'];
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
    sprovider = json['sprovider'] != null
        ? Sprovider.fromJson(json['sprovider'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['offline_code'] = offlineCode;
    if (name != null) {
      data['name'] = name!.toJson();
    }
    data['sprovider_id'] = sproviderId;
    data['mail'] = mail;
    data['provence'] = provence;
    data['governorate'] = governorate;
    data['city'] = city;
    data['area'] = area;
    data['district'] = district;
    data['map'] = this.map;
    data['policy_holder'] = policyHolder;
    data['contact_code'] = contactCode;
    data['contact_name'] = contactName;
    data['contact_title'] = contactTitle;
    data['contact_email'] = contactEmail;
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
    if (sprovider != null) {
      data['sprovider'] = sprovider!.toJson();
    }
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ar'] = ar;
    data['en'] = en;
    return data;
  }
}

class Sprovider {
  int? id;
  String? offlineCode;
  Name? name;
  int? sproviderNum;
  String? logo;
  int? sproviderCategoryId;
  String? doctorSpecialtyId;
  String? website;
  String? hotline;
  String? telephone;
  String? fax;
  String? contractDate;
  bool? active;
  String? taxCardNum;
  String? taxFileNum;
  String? commercialRegisterNum;
  String? taxApplicable;
  int? acceptRoshetaClaim;
  int? acceptZeroBalanceDispense;
  String? createdAt;
  String? updatedAt;
  String? identifier;
  int? consultaionPeriodInDays;
  String? deletedAt;
  String? contactTitle;
  String? contactEmail;
  String? contactPhone;
  String? contactName;
  String? contractPricing;
  SproviderCategory? sproviderCategory;

  Sprovider(
      {this.id,
      this.offlineCode,
      this.name,
      this.sproviderNum,
      this.logo,
      this.sproviderCategoryId,
      this.doctorSpecialtyId,
      this.website,
      this.hotline,
      this.telephone,
      this.fax,
      this.contractDate,
      this.active,
      this.taxCardNum,
      this.taxFileNum,
      this.commercialRegisterNum,
      this.taxApplicable,
      this.acceptRoshetaClaim,
      this.acceptZeroBalanceDispense,
      this.createdAt,
      this.updatedAt,
      this.identifier,
      this.consultaionPeriodInDays,
      this.deletedAt,
      this.contactTitle,
      this.contactEmail,
      this.contactPhone,
      this.contactName,
      this.contractPricing,
      this.sproviderCategory});

  Sprovider.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    offlineCode = json['offline_code'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    sproviderNum = json['sprovider_num'];
    logo = json['logo'];
    sproviderCategoryId = json['sprovider_category_id'];
    doctorSpecialtyId = json['doctor_specialty_id'];
    website = json['website'];
    hotline = json['hotline'];
    telephone = json['telephone'];
    fax = json['fax'];
    contractDate = json['contract_date'];
    active = json['active'];
    taxCardNum = json['tax_card_num'];
    taxFileNum = json['tax_file_num'];
    commercialRegisterNum = json['commercial_register_num'];
    taxApplicable = json['tax_applicable'];
    acceptRoshetaClaim = json['accept_rosheta_claim'];
    acceptZeroBalanceDispense = json['accept_zero_balance_dispense'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    identifier = json['identifier'];
    consultaionPeriodInDays = json['consultaion_period_in_days'];
    deletedAt = json['deleted_at'];
    contactTitle = json['contact_title'];
    contactEmail = json['contact_email'];
    contactPhone = json['contact_phone'];
    contactName = json['contact_name'];
    contractPricing = json['contract_pricing'];
    sproviderCategory = json['sprovider_category'] != null
        ? SproviderCategory.fromJson(json['sprovider_category'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['offline_code'] = offlineCode;
    if (name != null) {
      data['name'] = name!.toJson();
    }
    data['sprovider_num'] = sproviderNum;
    data['logo'] = logo;
    data['sprovider_category_id'] = sproviderCategoryId;
    data['doctor_specialty_id'] = doctorSpecialtyId;
    data['website'] = website;
    data['hotline'] = hotline;
    data['telephone'] = telephone;
    data['fax'] = fax;
    data['contract_date'] = contractDate;
    data['active'] = active;
    data['tax_card_num'] = taxCardNum;
    data['tax_file_num'] = taxFileNum;
    data['commercial_register_num'] = commercialRegisterNum;
    data['tax_applicable'] = taxApplicable;
    data['accept_rosheta_claim'] = acceptRoshetaClaim;
    data['accept_zero_balance_dispense'] = acceptZeroBalanceDispense;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['identifier'] = identifier;
    data['consultaion_period_in_days'] = consultaionPeriodInDays;
    data['deleted_at'] = deletedAt;
    data['contact_title'] = contactTitle;
    data['contact_email'] = contactEmail;
    data['contact_phone'] = contactPhone;
    data['contact_name'] = contactName;
    data['contract_pricing'] = contractPricing;
    if (sproviderCategory != null) {
      data['sprovider_category'] = sproviderCategory!.toJson();
    }
    return data;
  }
}

class SproviderCategory {
  int? id;
  Name? name;
  String? identifier;
  int? hasDrug;
  String? createdAt;
  String? updatedAt;
  int? hasService;
  int? hasDentalService;
  String? deletedAt;

  SproviderCategory(
      {this.id,
      this.name,
      this.identifier,
      this.hasDrug,
      this.createdAt,
      this.updatedAt,
      this.hasService,
      this.hasDentalService,
      this.deletedAt});

  SproviderCategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    identifier = json['identifier'];
    hasDrug = json['has_drug'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    hasService = json['has_service'];
    hasDentalService = json['has_dental_service'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (name != null) {
      data['name'] = name!.toJson();
    }
    data['identifier'] = identifier;
    data['has_drug'] = hasDrug;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['has_service'] = hasService;
    data['has_dental_service'] = hasDentalService;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
