@IsTest(IsParallel=true)
public class Bo_CountTasksBatchableTest {

    
    @IsTest
    static void shouldRun() {
        Bo_CountTasksBatchable.run();
    }
    
    @IsTest
    static void shouldCountRecords() {
        // given
        List<Task_Archive__b> records = new List<Task_Archive__b>();
        Task_Archive__b bo1 = new Task_Archive__b(Original_Id__c = 'abc');
        records.add(bo1);
        
        // when
        Bo_CountTasksBatchable batch = new Bo_CountTasksBatchable('0', 0);
        batch.countRecords(records);
        
        // then
    }
    
    
    
    
}