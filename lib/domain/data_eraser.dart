/// "Delete all data" (DR-05, FR-SET-01): removes everything the app stores, in
/// v4 and in what v3 left behind, so the next launch is a first session with
/// default settings. Implemented in `lib/data/`.
abstract class DataEraser {
  Future<void> eraseAll();
}
