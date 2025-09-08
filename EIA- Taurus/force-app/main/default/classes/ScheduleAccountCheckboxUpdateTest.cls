@isTest
public class ScheduleAccountCheckboxUpdateTest {
    @isTest
    static void scheduleTest(){
        Test.StartTest();
        ScheduleAccountCheckboxUpdate sch = new ScheduleAccountCheckboxUpdate();
        String cronExp = '0 0 0 * * ?'; 
        String jobName = 'ScheduledAccountCheckboxUpdate'+Math.random();       
        Id jobId =  System.schedule(jobName, cronExp, sch);
        Test.stopTest(); 
        Assert.IsNotNull(jobId);
    }
}