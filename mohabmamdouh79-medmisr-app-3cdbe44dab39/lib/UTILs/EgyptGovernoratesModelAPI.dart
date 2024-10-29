class EgyptGovernoratesModelAPI {
  final List<Governorates>? governorates;

  EgyptGovernoratesModelAPI({this.governorates});

  factory EgyptGovernoratesModelAPI.fromJson(Map<String, dynamic> parsedJson) {
    var list = parsedJson['governorates'] as List?;
    List<Governorates> governoratesList =
        list?.map((i) => Governorates.fromJson(i)).toList() ?? [];
    return EgyptGovernoratesModelAPI(governorates: governoratesList);
  }
}

class Governorates {
  final int? id;
  final String? name;

  Governorates({this.id, this.name});

  factory Governorates.fromJson(Map<String, dynamic> parsedJson) {
    return Governorates(
      id: parsedJson['id'],
      name: parsedJson['name']?['ar'], // Use null-aware operator for name
    );
  }
}