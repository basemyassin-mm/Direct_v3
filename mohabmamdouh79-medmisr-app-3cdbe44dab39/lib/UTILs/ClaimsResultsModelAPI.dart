class ClaimsResultsModelAPI {
  String? status;
  List<Results>? results;

  ClaimsResultsModelAPI({this.status, this.results});

  ClaimsResultsModelAPI.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['results'] != null) {
      results = <Results>[];
      json['results'].forEach((v) {
        results!.add(new Results.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.results != null) {
      data['results'] = this.results!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Results {
  int? id;
  int? claimId;
  String? type;
  String? fileName;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  String? url;

  Results(
      {this.id,
        this.claimId,
        this.type,
        this.fileName,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.url});

  Results.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    claimId = json['claim_id'];
    type = json['type'];
    fileName = json['file_name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    url = json['url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['claim_id'] = this.claimId;
    data['type'] = this.type;
    data['file_name'] = this.fileName;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    data['url'] = this.url;
    return data;
  }
}