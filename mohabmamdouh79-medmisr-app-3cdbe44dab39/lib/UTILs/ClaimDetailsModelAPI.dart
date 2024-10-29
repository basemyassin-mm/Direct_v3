class ClaimDetailsModelAPI {
  Claim? claim;

  ClaimDetailsModelAPI({this.claim});

  ClaimDetailsModelAPI.fromJson(Map<String, dynamic> json) {
    claim = json['claim'] != null ? Claim.fromJson(json['claim']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (claim != null) {
      data['claim'] = claim!.toJson();
    }
    return data;
  }
}

class Claim {
  int? id;
  int? generalServiceId;
  int? patientId;
  String? claimSource;
  String? status;
  String? parentId;
  String? doctorName;
  int? doctorGradeId;
  int? doctorSpecialtyId;
  int? sproviderId;
  int? sproviderBranchId;
  int? isEmergency;
  int? isOpened;
  String? openedDate;
  int? openedBy;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  Patient? patient;
  List<ClaimTransactions>? claimTransactions;
  List<ClaimDiagnosis>? claimDiagnosis;
  List<ClaimDrugs>? claimDrugs;
  List<ClaimServices>? claimServices;
  List<ClaimDentalService>? claimDentalService;

  Claim({
    this.id,
    this.generalServiceId,
    this.patientId,
    this.claimSource,
    this.status,
    this.parentId,
    this.doctorName,
    this.doctorGradeId,
    this.doctorSpecialtyId,
    this.sproviderId,
    this.sproviderBranchId,
    this.isEmergency,
    this.isOpened,
    this.openedDate,
    this.openedBy,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.patient,
    this.claimTransactions,
    this.claimDiagnosis,
    this.claimDrugs,
    this.claimServices,
    this.claimDentalService,
  });

  Claim.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    generalServiceId = json['general_service_id'];
    patientId = json['patient_id'];
    claimSource = json['claim_source'];
    status = json['status'];
    parentId = json['parent_id'];
    doctorName = json['doctor_name'];
    doctorGradeId = json['doctor_grade_id'];
    doctorSpecialtyId = json['doctor_specialty_id'];
    sproviderId = json['sprovider_id'];
    sproviderBranchId = json['sprovider_branch_id'];
    isEmergency = json['is_emergency'];
    isOpened = json['is_opened'];
    openedDate = json['opened_date'];
    openedBy = json['opened_by'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    patient = json['patient'] != null
        ? new Patient.fromJson(json['patient'])
        : null;
    if (json['claim_transactions'] != null) {
      claimTransactions = <ClaimTransactions>[];
      json['claim_transactions'].forEach((v) {
        claimTransactions!.add(new ClaimTransactions.fromJson(v));
      });
    }
    if (json['claim_diagnosis'] != null) {
      claimDiagnosis = <ClaimDiagnosis>[];
      json['claim_diagnosis'].forEach((v) {
        claimDiagnosis!.add(new ClaimDiagnosis.fromJson(v));
      });
    }
    if (json['claim_drugs'] != null) {
      claimDrugs = <ClaimDrugs>[];
      json['claim_drugs'].forEach((v) {
        claimDrugs!.add(new ClaimDrugs.fromJson(v));
      });
    }
    if (json['claim_services'] != null) {
      claimServices = <ClaimServices>[];
      json['claim_services'].forEach((v) {
        claimServices!.add(new ClaimServices.fromJson(v));
      });
    }
    if (json['claim_dental_service'] != null) {
      claimDentalService = <ClaimDentalService>[];
      json['claim_dental_service'].forEach((v) {
        claimDentalService!.add(new ClaimDentalService.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['general_service_id'] = this.generalServiceId;
    data['patient_id'] = this.patientId;
    data['claim_source'] = this.claimSource;
    data['status'] = this.status;
    data['parent_id'] = this.parentId;
    data['doctor_name'] = this.doctorName;
    data['doctor_grade_id'] = this.doctorGradeId;
    data['doctor_specialty_id'] = this.doctorSpecialtyId;
    data['sprovider_id'] = this.sproviderId;
    data['sprovider_branch_id'] = this.sproviderBranchId;
    data['is_emergency'] = this.isEmergency;
    data['is_opened'] = this.isOpened;
    data['opened_date'] = this.openedDate;
    data['opened_by'] = this.openedBy;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    if (this.patient != null) {
      data['patient'] = this.patient!.toJson();
    }
    if (this.claimTransactions != null) {
      data['claim_transactions'] =
          this.claimTransactions!.map((v) => v.toJson()).toList();
    }
    if (this.claimDiagnosis != null) {
      data['claim_diagnosis'] =
          this.claimDiagnosis!.map((v) => v.toJson()).toList();
    }
    if (this.claimDrugs != null) {
      data['claim_drugs'] = this.claimDrugs!.map((v) => v.toJson()).toList();
    }
    if (this.claimServices != null) {
      data['claim_services'] =
          this.claimServices!.map((v) => v.toJson()).toList();
    }
    if (this.claimDentalService != null) {
      data['claim_dental_service'] =
          this.claimDentalService!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Patient {
  int? id;
  String? cardNumber;
  String? fname;
  String? mname;
  String? lname;
  String? email;
  bool? active;
  String? mobile;
  int? policyId;
  String? policyValueDate;
  String? expiryDate;
  int? externalInsuId;
  String? externalReference;
  int? customerId;
  int? groupId;
  String? group;
  String? benficiaryClass;
  String? benficiaryType;
  String? parentId;
  String? gender;
  String? nationality;
  String? nid;
  String? nidIssueDate;
  String? nidExpiryDate;
  String? image;
  String? mirtalStatus;
  String? birthdate;
  String? country;
  String? countryId;
  String? governorate;
  String? governorateId;
  String? city;
  String? cityId;
  String? area;
  String? areaId;
  String? employeeId;
  String? employeeTitle;
  String? departmentName;
  String? printingNote;
  String? externalService;
  String? additionalNote;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  String? district;
  String? fullName;
  String? balanceValue;
  String? imageUrl;

  Patient(
      {this.id,
        this.cardNumber,
        this.fname,
        this.mname,
        this.lname,
        this.email,
        this.active,
        this.mobile,
        this.policyId,
        this.policyValueDate,
        this.expiryDate,
        this.externalInsuId,
        this.externalReference,
        this.customerId,
        this.groupId,
        this.group,
        this.benficiaryClass,
        this.benficiaryType,
        this.parentId,
        this.gender,
        this.nationality,
        this.nid,
        this.nidIssueDate,
        this.nidExpiryDate,
        this.image,
        this.mirtalStatus,
        this.birthdate,
        this.country,
        this.countryId,
        this.governorate,
        this.governorateId,
        this.city,
        this.cityId,
        this.area,
        this.areaId,
        this.employeeId,
        this.employeeTitle,
        this.departmentName,
        this.printingNote,
        this.externalService,
        this.additionalNote,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.district,
        this.fullName,
        this.balanceValue,
        this.imageUrl});

  Patient.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    cardNumber = json['card_number'];
    fname = json['fname'];
    mname = json['mname'];
    lname = json['lname'];
    email = json['email'];
    active = json['active'];
    mobile = json['mobile'];
    policyId = json['policy_id'];
    policyValueDate = json['policy_value_date'];
    expiryDate = json['expiry_date'];
    externalInsuId = json['external_insu_id'];
    externalReference = json['external_reference'];
    customerId = json['customer_id'];
    groupId = json['group_id'];
    group = json['group'];
    benficiaryClass = json['benficiary_class'];
    benficiaryType = json['benficiary_type'];
    parentId = json['parent_id'];
    gender = json['gender'];
    nationality = json['nationality'];
    nid = json['nid'];
    nidIssueDate = json['nid_issue_date'];
    nidExpiryDate = json['nid_expiry_date'];
    image = json['image'];
    mirtalStatus = json['mirtal_status'];
    birthdate = json['birthdate'];
    country = json['country'];
    countryId = json['country_id'];
    governorate = json['governorate'];
    governorateId = json['governorate_id'];
    city = json['city'];
    cityId = json['city_id'];
    area = json['area'];
    areaId = json['area_id'];
    employeeId = json['employee_id'];
    employeeTitle = json['employee_title'];
    departmentName = json['department_name'];
    printingNote = json['printing_note'];
    externalService = json['external_service'];
    additionalNote = json['additional_note'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    district = json['district'];
    fullName = json['full_name'];
    balanceValue = json['balance_value']?.toString();
    imageUrl = json['image_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['card_number'] = this.cardNumber;
    data['fname'] = this.fname;
    data['mname'] = this.mname;
    data['lname'] = this.lname;
    data['email'] = this.email;
    data['active'] = this.active;
    data['mobile'] = this.mobile;
    data['policy_id'] = this.policyId;
    data['policy_value_date'] = this.policyValueDate;
    data['expiry_date'] = this.expiryDate;
    data['external_insu_id'] = this.externalInsuId;
    data['external_reference'] = this.externalReference;
    data['customer_id'] = this.customerId;
    data['group_id'] = this.groupId;
    data['group'] = this.group;
    data['benficiary_class'] = this.benficiaryClass;
    data['benficiary_type'] = this.benficiaryType;
    data['parent_id'] = this.parentId;
    data['gender'] = this.gender;
    data['nationality'] = this.nationality;
    data['nid'] = this.nid;
    data['nid_issue_date'] = this.nidIssueDate;
    data['nid_expiry_date'] = this.nidExpiryDate;
    data['image'] = this.image;
    data['mirtal_status'] = this.mirtalStatus;
    data['birthdate'] = this.birthdate;
    data['country'] = this.country;
    data['country_id'] = this.countryId;
    data['governorate'] = this.governorate;
    data['governorate_id'] = this.governorateId;
    data['city'] = this.city;
    data['city_id'] = this.cityId;
    data['area'] = this.area;
    data['area_id'] = this.areaId;
    data['employee_id'] = this.employeeId;
    data['employee_title'] = this.employeeTitle;
    data['department_name'] = this.departmentName;
    data['printing_note'] = this.printingNote;
    data['external_service'] = this.externalService;
    data['additional_note'] = this.additionalNote;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    data['district'] = this.district;
    data['full_name'] = this.fullName;
    data['balance_value'] = this.balanceValue;
    data['image_url'] = this.imageUrl;
    return data;
  }
}

class ClaimTransactions {
  int? id;
  String? growthAmount;
  String? discount;
  String? discountType;
  String? netAmount;
  String? patientShare;
  String? insuranceCompanyShare;
  int? generalServiceId;
  int? sproviderId;
  int? claimId;
  String? dispensedServices;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  String? receiptLink;

  ClaimTransactions({
    this.id,
    this.growthAmount,
    this.discount,
    this.discountType,
    this.netAmount,
    this.patientShare,
    this.insuranceCompanyShare,
    this.generalServiceId,
    this.sproviderId,
    this.claimId,
    this.dispensedServices,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.receiptLink,
  });

  ClaimTransactions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    growthAmount = json['growth_amount'];
    discount = json['discount'];
    discountType = json['discount_type'];
    netAmount = json['net_amount'];
    patientShare = json['patient_share'];
    insuranceCompanyShare = json['insurance_company_share'];
    generalServiceId = json['general_service_id'];
    sproviderId = json['sprovider_id'];
    claimId = json['claim_id'];
    dispensedServices = json['dispensed_services'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    receiptLink = json['receipt_link'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['growth_amount'] = this.growthAmount;
    data['discount'] = this.discount;
    data['discount_type'] = this.discountType;
    data['net_amount'] = this.netAmount;
    data['patient_share'] = this.patientShare;
    data['insurance_company_share'] = this.insuranceCompanyShare;
    data['general_service_id'] = this.generalServiceId;
    data['sprovider_id'] = this.sproviderId;
    data['claim_id'] = this.claimId;
    data['dispensed_services'] = this.dispensedServices;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    data['receipt_link'] = this.receiptLink;
    return data;
  }
}

class ClaimDiagnosis {
  int? id;
  int? claimId;
  int? diagnosisId;
  String? poolId;
  String? discountExpiryDate;
  String? limit;
  String? status;
  String? comment;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  Diagnosis? diagnosis;

  ClaimDiagnosis({
    this.id,
    this.claimId,
    this.diagnosisId,
    this.poolId,
    this.discountExpiryDate,
    this.limit,
    this.status,
    this.comment,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.diagnosis,
  });

  ClaimDiagnosis.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    claimId = json['claim_id'];
    diagnosisId = json['diagnosis_id'];
    poolId = json['pool_id'];
    discountExpiryDate = json['discount_expiry_date'];
    limit = json['limit'];
    status = json['status'];
    comment = json['comment'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    diagnosis = json['diagnosis'] != null
        ? Diagnosis.fromJson(json['diagnosis'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['claim_id'] = claimId;
    data['diagnosis_id'] = diagnosisId;
    data['pool_id'] = poolId;
    data['discount_expiry_date'] = discountExpiryDate;
    data['limit'] = limit;
    data['status'] = status;
    data['comment'] = comment;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    if (diagnosis != null) {
      data['diagnosis'] = diagnosis!.toJson();
    }
    return data;
  }
}

class Diagnosis {
  int? id;
  Name? name;
  String? code;
  String? icd;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;

  Diagnosis({
    this.id,
    this.name,
    this.code,
    this.icd,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  Diagnosis.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    code = json['code'];
    icd = json['icd'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (name != null) {
      data['name'] = name!.toJson();
    }
    data['code'] = code;
    data['icd'] = icd;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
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

class ClaimDrugs {
  int? id;
  int? claimId;
  int? drugId;
  int? poolId;
  String? discountExpireDate;
  String? limit;
  String? status;
  String? doseQuantity;
  String? doseTimes;
  String? doseTreatmentPeriod;
  String? doseFrequency;
  String? calculatedPrice;
  String? createdAt;
  String? updatedAt;
  int? calculatedQuantityPack;
  int? calculatedQuantityBox;
  int? dispensedQuantityPack;
  int? dispensedQuantityBox;
  String? deletedAt;
  Drug? drug;

  ClaimDrugs({
    this.id,
    this.claimId,
    this.drugId,
    this.poolId,
    this.discountExpireDate,
    this.limit,
    this.status,
    this.doseQuantity,
    this.doseTimes,
    this.doseTreatmentPeriod,
    this.doseFrequency,
    this.calculatedPrice,
    this.createdAt,
    this.updatedAt,
    this.calculatedQuantityPack,
    this.calculatedQuantityBox,
    this.dispensedQuantityPack,
    this.dispensedQuantityBox,
    this.deletedAt,
    this.drug,
  });

  ClaimDrugs.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    claimId = json['claim_id'];
    drugId = json['drug_id'];
    poolId = json['pool_id'];
    discountExpireDate = json['discount_expire_date'];
    limit = json['limit'];
    status = json['status'];
    doseQuantity = json['dose_quantity'];
    doseTimes = json['dose_times'];
    doseTreatmentPeriod = json['dose_treatment_period'];
    doseFrequency = json['dose_frequency'];
    calculatedPrice = json['calculated_price'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    calculatedQuantityPack = json['calculated_quantity_pack'];
    calculatedQuantityBox = json['calculated_quantity_box'];
    dispensedQuantityPack = json['dispensed_quantity_pack'];
    dispensedQuantityBox = json['dispensed_quantity_box'];
    deletedAt = json['deleted_at'];
    drug = json['drug'] != null ? Drug.fromJson(json['drug']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['claim_id'] = claimId;
    data['drug_id'] = drugId;
    data['pool_id'] = poolId;
    data['discount_expire_date'] = discountExpireDate;
    data['limit'] = limit;
    data['status'] = status;
    data['dose_quantity'] = doseQuantity;
    data['dose_times'] = doseTimes;
    data['dose_treatment_period'] = doseTreatmentPeriod;
    data['dose_frequency'] = doseFrequency;
    data['calculated_price'] = calculatedPrice;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['calculated_quantity_pack'] = calculatedQuantityPack;
    data['calculated_quantity_box'] = calculatedQuantityBox;
    data['dispensed_quantity_pack'] = dispensedQuantityPack;
    data['dispensed_quantity_box'] = dispensedQuantityBox;
    data['deleted_at'] = deletedAt;
    if (drug != null) {
      data['drug'] = drug!.toJson();
    }
    return data;
  }
}

class Drug {
  int? id;
  Name? name;
  String? code;
  int? drugCategoryId;
  int? drugFormId;
  int? drugPackingId;
  int? measurementUnitId;
  int? drugManufactureId;
  int? drugGroupId;
  int? drugActiveConstituentId;
  int? unitPackNum;
  int? packBoxNum;
  String? activeConstituent;
  int? concentrationNum;
  String? group;
  String? pricePack;
  String? priceBox;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;

  Drug({
    this.id,
    this.name,
    this.code,
    this.drugCategoryId,
    this.drugFormId,
    this.drugPackingId,
    this.measurementUnitId,
    this.drugManufactureId,
    this.drugGroupId,
    this.drugActiveConstituentId,
    this.unitPackNum,
    this.packBoxNum,
    this.activeConstituent,
    this.concentrationNum,
    this.group,
    this.pricePack,
    this.priceBox,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  Drug.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    code = json['code'];
    drugCategoryId = json['drug_category_id'];
    drugFormId = json['drug_form_id'];
    drugPackingId = json['drug_packing_id'];
    measurementUnitId = json['measurement_unit_id'];
    drugManufactureId = json['drug_manufacture_id'];
    drugGroupId = json['drug_group_id'];
    drugActiveConstituentId = json['drug_active_constituent_id'];
    unitPackNum = json['unit_pack_num'];
    packBoxNum = json['pack_box_num'];
    activeConstituent = json['active_constituent'];
    concentrationNum = json['concentration_num'];
    group = json['group'];
    pricePack = json['price_pack'];
    priceBox = json['price_box'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (name != null) {
      data['name'] = name!.toJson();
    }
    data['code'] = code;
    data['drug_category_id'] = drugCategoryId;
    data['drug_form_id'] = drugFormId;
    data['drug_packing_id'] = drugPackingId;
    data['measurement_unit_id'] = measurementUnitId;
    data['drug_manufacture_id'] = drugManufactureId;
    data['drug_group_id'] = drugGroupId;
    data['drug_active_constituent_id'] = drugActiveConstituentId;
    data['unit_pack_num'] = unitPackNum;
    data['pack_box_num'] = packBoxNum;
    data['active_constituent'] = activeConstituent;
    data['concentration_num'] = concentrationNum;
    data['group'] = group;
    data['price_pack'] = pricePack;
    data['price_box'] = priceBox;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}

class ClaimServices {
  int? id;
  int? claimId;
  int? serviceId;
  int? poolId;
  String? discountExpireDate;
  String? limit;
  String? status;
  String? quantity;
  String? comment;
  String? price;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  Service? service;

  ClaimServices({
    this.id,
    this.claimId,
    this.serviceId,
    this.poolId,
    this.discountExpireDate,
    this.limit,
    this.status,
    this.quantity,
    this.comment,
    this.price,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.service,
  });

  ClaimServices.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    claimId = json['claim_id'];
    serviceId = json['service_id'];
    poolId = json['pool_id'];
    discountExpireDate = json['discount_expire_date'];
    limit = json['limit'];
    status = json['status'];
    quantity = json['quantity'];
    comment = json['comment'];
    price = json['price'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    service =
    json['service'] != null ? Service.fromJson(json['service']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['claim_id'] = claimId;
    data['service_id'] = serviceId;
    data['pool_id'] = poolId;
    data['discount_expire_date'] = discountExpireDate;
    data['limit'] = limit;
    data['status'] = status;
    data['quantity'] = quantity;
    data['comment'] = comment;
    data['price'] = price;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    if (service != null) {
      data['service'] = service!.toJson();
    }
    return data;
  }
}

class Service {
  int? id;
  Name? name;
  Desc? desc;
  String? code;
  String? cpt;
  String? parentId;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;

  Service({
    this.id,
    this.name,
    this.desc,
    this.code,
    this.cpt,
    this.parentId,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  Service.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    desc = json['desc'] != null ? Desc.fromJson(json['desc']) : null;
    code = json['code'];
    cpt = json['cpt'];
    parentId = json['parent_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (name != null) {
      data['name'] = name!.toJson();
    }
    if (desc != null) {
      data['desc'] = desc!.toJson();
    }
    data['code'] = code;
    data['cpt'] = cpt;
    data['parent_id'] = parentId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}

class Desc {
  String? ar;
  String? en;

  Desc({this.ar, this.en});

  Desc.fromJson(Map<String, dynamic> json) {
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

class ClaimDentalService {
  int? id;
  int? claimId;
  int? serviceId;
  int? poolId;
  String? discountExpireDate;
  String? limit;
  String? status;
  int? toothNumber;
  String? comment;
  String? price;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  Service? service;

  ClaimDentalService({
    this.id,
    this.claimId,
    this.serviceId,
    this.poolId,
    this.discountExpireDate,
    this.limit,
    this.status,
    this.toothNumber,
    this.comment,
    this.price,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.service,
  });

  ClaimDentalService.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    claimId = json['claim_id'];
    serviceId = json['service_id'];
    poolId = json['pool_id'];
    discountExpireDate = json['discount_expire_date'];
    limit = json['limit'];
    status = json['status'];
    toothNumber = json['tooth_number'];
    comment = json['comment'];
    price = json['price'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    service =
    json['service'] != null ? Service.fromJson(json['service']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['claim_id'] = claimId;
    data['service_id'] = serviceId;
    data['pool_id'] = poolId;
    data['discount_expire_date'] = discountExpireDate;
    data['limit'] = limit;
    data['status'] = status;
    data['tooth_number'] = toothNumber;
    data['comment'] = comment;
    data['price'] = price;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    if (service != null) {
      data['service'] = service!.toJson();
    }
    return data;
  }
}