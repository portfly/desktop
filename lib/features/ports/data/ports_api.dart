import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import 'port_models.dart';

const _tagResults = 10;

class PortsApi {
  const PortsApi(this._api);

  final ApiClient _api;

  Future<List<T>> _all<T>(String path, T Function(Json) parse, [Map<String, Object?> query = const {}]) async {
    final items = <T>[];
    for (var page = 1; ; page++) {
      final res = Page.fromJson(await _api.get<Json>(path, query: {...query, 'page': page, 'page_size': 100}), parse);
      items.addAll(res.items);
      if (!res.hasMore) return items;
    }
  }

  Future<Page<Port>> list({String role = 'team', String? status, String? search, int page = 1}) async =>
      Page.fromJson(await _api.get<Json>('/ports/', query: {'role': role, 'status': status, 'search': search, 'page': page, 'page_size': 20}), Port.new);

  Future<Port> get(String uid) async => Port(await _api.get<Json>('/ports/$uid/'));

  Future<List<PublicTask>> publicTasks(String uid) => _all('/ports/$uid/tasks/', PublicTask.new);

  Future<Port> create({
    required String name,
    required String desc,
    required String visibility,
    String? budget,
    String? deadline,
    List<String> roles = const [],
    List<PortTag> professions = const [],
    List<PortTag> skills = const [],
  }) async => Port(
    await _api.post<Json>('/ports/', {
      'name': name,
      'desc': desc,
      'visibility': visibility,
      'budget': budget,
      'deadline': deadline,
      'roles': roles,
      'profession_ids': [for (final tag in professions) tag.id],
      'skill_ids': [for (final tag in skills) tag.id],
    }),
  );

  Future<List<PortTag>> professions(String search) async => [
    for (final p in (await _api.get<List<Object?>>('/reference/professions/', query: {'search': search})).take(_tagResults))
      PortTag((p! as Map).cast<String, Object?>()),
  ];

  Future<List<PortTag>> skills(String search) async =>
      Page.fromJson(await _api.get<Json>('/reference/skills/', query: {'search': search, 'page_size': _tagResults}), PortTag.new).items;

  Future<Port> update(String uid, Json body) async => Port(await _api.patch<Json>('/ports/$uid/', body));

  Future<void> delete(String uid) => _api.delete<Object?>('/ports/$uid/');

  Future<void> join(String uid, {String? role, required String note, String? bid, int? days}) =>
      _api.post<Object?>('/ports/$uid/join/', {'role': role ?? '', 'note': note, 'bid': bid, 'days': days});

  Future<ClosePlan> closePlan(String uid) async => ClosePlan(await _api.get<Json>('/ports/$uid/close/'));

  Future<List<PortTransfer>> close(String uid) async => [
    for (final t in await _api.post<List<Object?>>('/ports/$uid/close/')) PortTransfer((t! as Map).cast<String, Object?>()),
  ];

  Future<List<PortTransfer>> transfers(int portId) => _all('/ports/transfers/', PortTransfer.new, {'port': portId});

  Future<List<PortMember>> members(int portId, {String? status}) => _all('/ports/members/', PortMember.new, {'port': portId, 'status': status});

  Future<void> invite({required int portId, required String username, required String title}) =>
      _api.post<Object?>('/ports/members/', {'port': portId, 'username': username, 'title': title});

  Future<List<PortMember>> invitations(int me) async => [
    for (final m in await _all('/ports/members/', PortMember.new, {'status': 'invited'}))
      if (m.user.id == me) m,
  ];

  Future<void> setAdmin(int memberId, bool admin) => _api.patch<Object?>('/ports/members/$memberId/', {'is_admin': admin});

  Future<void> setStatus(int memberId, String status) => _api.patch<Object?>('/ports/members/$memberId/', {'status': status});

  Future<void> removeMember(int memberId) => _api.delete<Object?>('/ports/members/$memberId/');

  Future<void> answerInvitation(int memberId, bool accept) => _api.post<Object?>('/ports/members/$memberId/${accept ? 'accept' : 'decline'}/');

  Future<List<PortDocument>> documents(int portId) => _all('/ports/documents/', PortDocument.new, {'port': portId});

  Future<PortDocument> upload(int portId, String path) async =>
      PortDocument(await _api.upload<Json>('/ports/documents/', fields: {'port': '$portId'}, files: {'file': path}));

  Future<void> deleteDocument(int id) => _api.delete<Object?>('/ports/documents/$id/');

  Future<List<PortPayment>> payments(int portId) => _all('/ports/payments/', PortPayment.new, {'port': portId});

  Future<void> startPayment(int portId) => _api.post<Object?>('/ports/payments/', {'port': portId});

  Future<HiringInfo> hiring(int memberId) async => HiringInfo(await _api.get<Json>('/ports/hiring/$memberId/'));

  Future<List<PortOffer>> offers(int memberId) async => [
    for (final o in await _api.get<List<Object?>>('/ports/hiring/$memberId/offers/')) PortOffer((o! as Map).cast<String, Object?>()),
  ];

  Future<void> sendOffer(int memberId, {required String amount, required String note}) =>
      _api.post<Object?>('/ports/hiring/$memberId/offer/', {'amount': amount, 'note': note});

  Future<void> answerOffer(int memberId, bool accept) => _api.post<Object?>('/ports/hiring/$memberId/offer/${accept ? 'accept' : 'decline'}/');

  Future<void> withdrawOffer(int memberId) => _api.post<Object?>('/ports/hiring/$memberId/offer/withdraw/');

  Future<List<PortTaskBrief>> tasks(int portId) => _all('/ports/tasks/', PortTaskBrief.new, {'port': portId});
}
