@isTest(IsParallel=false)
public class GpTr_RunnerSchedulableTest {
    
    @isTest static void shouldSchedule() {
        // given
        try{
            CronTrigger cron = [SELECT  Id FROM CronTrigger  where CronJobDetail.Name = 'GP Daily Test Runner'];
            System.abortJob(cron.Id);
        }catch(Exception e){}
        
        // when
        Test.startTest();
        try{
            GpTr_RunnerSchedulable.schedule();
        }catch(Exception e){
            // that's ok, the job was already scheduled
        }        
        Test.stopTest();
        
        // then
        CronTrigger job = GpTr_RunnerController.getCronJobInfo();
        System.assert(job != null);
    }
}