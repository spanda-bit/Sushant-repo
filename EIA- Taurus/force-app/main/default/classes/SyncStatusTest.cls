@isTest(IsParallel=true)
public class SyncStatusTest {
  @isTest
  static void SyncStatusTest() {
    SyncStatus dto = new SyncStatus();
    dto.isSyncedVersion = true;
    dto.lastSync = Datetime.now();
    dto.show = true;
    dto.status = 1;
    dto.statusMessage = 'Message';
    dto.syncDataId = 'ka05Y000001nff4QAA';
    dto.syncedVersion = 1;
  }
}