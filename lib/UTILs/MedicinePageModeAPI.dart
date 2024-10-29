class MedicinePageModeAPI {
  Services? services;

  MedicinePageModeAPI({this.services});

  MedicinePageModeAPI.fromJson(Map<String, dynamic> json) {
    services =
    json['services'] != null ? Services.fromJson(json['services']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (services != null) {
      data['services'] = services!.toJson();
    }
    return data;
  }
}

class Services {
  int? currentPage;
  List<DrugsData>? data;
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

  Services(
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

  Services.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    if (json['data'] != null) {
      data = <DrugsData>[];
      json['data'].forEach((v) {
        data!.add(DrugsData.fromJson(v));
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

class DrugsData {
  int? id;
  String? name;
  String? gross;
  String? net;
  String? netFixed;
  String? grossFixed;

  bool add = false;
  dynamic pack = "0";
  dynamic box = "1";

  DrugsData(
      {this.id,
        this.name,
        this.gross,
        this.net,
        this.add = false,
        this.pack = "0",
        this.box = "1"});

  DrugsData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    gross = json['gross'];
    net = json['net'].toString();
    netFixed = json['net'].toString();
    grossFixed = json['gross'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['gross'] = gross;
    data['gross'] = grossFixed;
    data['net'] = net;
    data['net'] = netFixed;
    return data;
  }
}