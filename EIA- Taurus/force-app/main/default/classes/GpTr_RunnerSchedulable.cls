global class GpTr_RunnerSchedulable implements Schedulable {
    public static final String JOB_NAME = 'GP Daily Test Runner';
    
    global void execute(SchedulableContext sc){
        System.debug('*** schedule: '+Date.today()); 
        String result = GpTr_RunnerService.executeTests();
        System.debug(result);
    }
    
    // GpTr_RunnerSchedulable.schedule();
    global static void schedule(){
        GpTr_RunnerSchedulable m = new GpTr_RunnerSchedulable();
        
        // Format: https://help.salesforce.com/s/articleView?id=sf.reports_subscription_reporting_cron.htm&type=5
        // every hours is the minimum. If we want every 15 minutes, we have to schedules 4 jobs with hour 00, 00:15,, etc
        //String sch = '0 0 * * * ?'; // every hour
        String sch = '0 0 23 * * ? *'; // every day at 11 PM
        String jobID = System.schedule(JOB_NAME, sch, m);
        System.debug('job id: '+jobID);
    }
    
}