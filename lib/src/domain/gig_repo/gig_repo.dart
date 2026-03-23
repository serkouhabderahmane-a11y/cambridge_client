abstract class GigRepo {
  Future getGigs();
  Future getGigsFiltred(Map<String, dynamic> map);
  Future getCategories();

  String? getString({
    required String key,
  });
}
