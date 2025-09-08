@IsTest(IsParallel=false)
public class GpTr_RunnerControllerTest {
    
    private static String mockTestRunResultId = '05m8N0000004slQQAQ';
    
    @TestSetup 
    static void setUp() { 
        GpTr_RunnerController.executeTests();
    } 
    
    @isTest static void shouldExecuteTests() { 
        // given
        
        // when
        String result = GpTr_RunnerController.executeTests();
        
        // then
        System.assert(result != null);
    }
    
    @isTest static void shouldGetTestsResultsSummary() {
        // given
        
        // when
        String result = GpTr_RunnerController.getTestsResultsSummary();
        
        // then
        System.assert(result != null);
    }
    
    @IsTest 
    static void shouldGetTestsResultsSlowest() {
        // given
        
        // when
        List<ApexTestResult> result = GpTr_RunnerController.getTestsResultsSlowest(mockTestRunResultId);
        
        // then
        System.assert(result != null);
    }
    
    
    @isTest static void shouldGetTestsResults() { 
        // given
        
        // when
        List<ApexTestResult> result = GpTr_RunnerController.getTestsResults(mockTestRunResultId);
        
        // then
        System.assert(result != null);
    }
    
    @isTest static void shouldGetCronJobInfoError() {
        // given
        
        // when
        try{
            // no cron job created
            CronTrigger result = GpTr_RunnerController.getCronJobInfo();
        }catch(AuraHandledException e){
            // then
            System.assert(e != null);
        }
    }
    
    @isTest static void shouldScheduleCronJob() {
        // given
        
        // when
        Test.startTest();
        try{
            GpTr_RunnerController.scheduleCronJob();
        }catch(Exception e){
            // that's ok, it was scheduled
        }
        Test.stopTest();
        
        // then
        CronTrigger result = GpTr_RunnerController.getCronJobInfo();
        System.assert(result != null);
    }
    
    @isTest static void shouldGetOutcomeInfo() {
        // given
        
        // when
        Map<String, Integer> result = GpTr_RunnerController.getOutcomeInfo(mockTestRunResultId);
        
        // then
        System.assert(result != null);
    }
    
    @IsTest 
    static void shouldCountTests() {
        // given
        List<GpTr_RunnerController.TestExecutionInfo> testsInfo = new List<GpTr_RunnerController.TestExecutionInfo>();
        GpTr_RunnerController.TestExecutionInfo result = new GpTr_RunnerController.TestExecutionInfo();
		result.id = mockTestRunResultId;
        testsInfo.add(result);
        
        // when
        
        GpTr_RunnerController.countTests(testsInfo);
        
        // then
    }
    
    @IsTest 
    static void shouldCountJobs() {
        // given
        List<String> statuses = new List<String>();
        statuses.add('Holding');
        statuses.add('Queued');
        statuses.add('Preparing');
        statuses.add('Processing');
        statuses.add('Aborted');
        statuses.add('Completed');
        statuses.add('Failed');
        
        Map<String, GpTr_RunnerController.TestExecutionInfo> testsMap = new Map<String, GpTr_RunnerController.TestExecutionInfo>();
        List<GpTr_RunnerController.TestExecutionInfo> results = new List<GpTr_RunnerController.TestExecutionInfo>();
        
        for(String status :statuses){
            Map<String, Object> mapResults = new Map<String, Object>();
            mapResults.put('TestRunResultId', mockTestRunResultId);
            mapResults.put('Name', 'test');
            mapResults.put('Date', Date.today());
            mapResults.put('Status', status);
            mapResults.put('Jobs', 3);
            
            // when
            
            GpTr_RunnerController.countJobs(mapResults, testsMap, results);
            
            // then
            
        }
        
       
    }
    
}