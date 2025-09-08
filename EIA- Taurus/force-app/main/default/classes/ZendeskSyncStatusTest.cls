@isTest(IsParallel=true)
public class ZendeskSyncStatusTest {
    @isTest
    static void ZendeskSyncStatusTest() {
        ZendeskSyncStatus zStatus = new ZendeskSyncStatus();
        zStatus.isSyncedVersion = true;
        zStatus.lastSync = Datetime.now();
        zStatus.show = true;
        zStatus.status = 1;
        zStatus.statusMessage = 'Test Message';
        zStatus.syncDataId = 'ka05Y000001nff4QAA';
        zStatus.syncedVersion = 1;
    }
}