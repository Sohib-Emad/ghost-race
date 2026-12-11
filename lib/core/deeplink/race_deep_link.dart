/// A race can be opened from a link, which is how a demo gets to the tense part
/// in one click: `?contest=2294&ghost=251643287&mirror=251673468&t=4200`.
class RaceDeepLink {
  const RaceDeepLink({
    this.contestId,
    this.ghostId,
    this.mirrorId,
    this.atSeconds,
    this.showReport = false,
  });

  final int? contestId;
  final int? ghostId;
  final int? mirrorId;
  final int? atSeconds;
  final bool showReport;

  bool get opensRace => contestId != null;

  static RaceDeepLink fromUri(Uri uri) {
    final Map<String, String> params = uri.queryParameters;
    int? number(String key) {
      final String? raw = params[key];
      return raw == null ? null : int.tryParse(raw);
    }

    return RaceDeepLink(
      contestId: number('contest'),
      ghostId: number('ghost'),
      mirrorId: number('mirror'),
      atSeconds: number('t'),
      showReport: params['report'] == '1',
    );
  }
}
