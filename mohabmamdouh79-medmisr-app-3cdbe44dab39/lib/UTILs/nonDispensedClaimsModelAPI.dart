class NonDispensedClaimsModelAPI {
  List<Claims>? claims;

  NonDispensedClaimsModelAPI({this.claims});

  NonDispensedClaimsModelAPI.fromJson(Map<String, dynamic> json) {
    if (json['claims'] != null) {
      claims = <Claims>[];
      json['claims'].forEach((v) {
        claims!.add(Claims.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (claims != null) {
      data['claims'] = claims!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Claims {
  int? id;
  String? doctorName;
  int? itemsCount;
  String? status;
  String? statusTranslate;
  String? createdAt;

  Claims(
      {this.id,
        this.doctorName,
        this.itemsCount,
        this.status,
        this.statusTranslate,
        this.createdAt});

  Claims.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    doctorName = json['doctor_name'];
    itemsCount = json['items_count'];
    status = json['status'];
    statusTranslate = json['status_translate'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['doctor_name'] = doctorName;
    data['items_count'] = itemsCount;
    data['status'] = status;
    data['status_translate'] = statusTranslate;
    data['created_at'] = createdAt;
    return data;
  }
}