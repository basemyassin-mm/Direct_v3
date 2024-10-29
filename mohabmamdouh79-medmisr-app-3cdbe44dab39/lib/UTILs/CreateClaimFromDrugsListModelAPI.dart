class CreateClaimFromDrugsListModelAPI {
  Claim? claim;
  String? message;

  CreateClaimFromDrugsListModelAPI({this.claim, this.message});

  CreateClaimFromDrugsListModelAPI.fromJson(Map<String, dynamic> json) {
    claim = json['claim'] != null ? Claim.fromJson(json['claim']) : null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (claim != null) {
      data['claim'] = claim!.toJson();
    }
    data['message'] = message;
    return data;
  }
}

class Claim {
  int? generalServiceId;
  String? status;
  String? claimSource;
  int? patientId;
  String? updatedAt;
  String? createdAt;
  int? id;

  Claim(
      {this.generalServiceId,
        this.status,
        this.claimSource,
        this.patientId,
        this.updatedAt,
        this.createdAt,
        this.id});

  Claim.fromJson(Map<String, dynamic> json) {
    generalServiceId = json['general_Service_id'];
    status = json['status'];
    claimSource = json['claim_source'];
    patientId = json['patient_id'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['general_Service_id'] = generalServiceId;
    data['status'] = status;
    data['claim_source'] = claimSource;
    data['patient_id'] = patientId;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    return data;
  }
}