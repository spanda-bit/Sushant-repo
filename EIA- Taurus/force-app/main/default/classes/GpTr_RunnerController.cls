public class GpTr_RunnerController {
    
    public class TestExecutionInfo{
        public String id {get; set;}
        public Date createdDate {get; set;}
        public Integer countJobsCompleted {get; set;}
        public Integer countJobsFailed {get; set;}
        public Integer countJobsHolding {get; set;}
        public Integer countJobsQueued {get; set;}
        public Integer countJobsPreparing {get; set;}
        public Integer countJobsProcessing {get; set;}
        public Integer countJobsAborted {get; set;}
        public Integer countJobsTotal {get; set;}
        public String createdByName {get; set;}
        public String jobsStatus {get; set;}
        public String testsStatus {get; set;}
        
        public Integer countTestsTotal {get; set;}
        public Integer countTestsPassed {get; set;}
        public Integer countTestsFailed {get; set;}
    }
    
    @AuraEnabled
    public static String executeTests(){
        return GpTr_RunnerService.executeTests();
    }
    
    public static void countJobs(Map<String, Object> ar, Map<String, TestExecutionInfo> testsMap, List<TestExecutionInfo> results){
        String testId = (String) ar.get('TestRunResultId');
        TestExecutionInfo result = null;
        if(testsMap.containsKey(testId)){
            result = testsMap.get(testId);
        }else{
            result = new TestExecutionInfo();
            result.id = testId;
            result.countJobsCompleted = 0;
            result.countJobsFailed = 0;
            result.countJobsHolding = 0;
            result.countJobsQueued = 0;
            result.countJobsPreparing = 0;
            result.countJobsProcessing = 0;
            result.countJobsAborted = 0;
            result.countJobsTotal = 0;
            result.jobsStatus = 'Passed';
            result.createdByName = (String) ar.get('Name');
            result.createdDate = (Date) ar.get('Date');
            
            testsMap.put(testId, result);
            results.add(result);
        }
        String jobStatus = (String) ar.get('Status');
        Integer jobs = (Integer) ar.get('Jobs');
        if(jobStatus == 'Completed'){
            result.countJobsCompleted = jobs;
        }else if(jobStatus == 'Failed'){
            result.countJobsFailed = jobs;                
        }else if(jobStatus == 'Holding'){
            result.countJobsHolding = jobs;                
        }else if(jobStatus == 'Queued'){
            result.countJobsQueued = jobs;                
        }else if(jobStatus == 'Preparing'){
            result.countJobsPreparing = jobs;                
        }else if(jobStatus == 'Processing'){
            result.countJobsProcessing = jobs;                
        }else if(jobStatus == 'Aborted'){
            result.countJobsAborted = jobs;                
        }
        result.countJobsTotal = result.countJobsCompleted + result.countJobsFailed + 
            result.countJobsHolding + result.countJobsQueued + result.countJobsPreparing + result.countJobsProcessing + result.countJobsAborted; 
        
        
        if(result.countJobsFailed > 0){
            result.jobsStatus = 'Failed';
        }
        if(result.countJobsAborted > 0){
            result.jobsStatus = 'Aborted';
        }
        if(result.countJobsHolding > 0 || result.countJobsQueued > 0 || result.countJobsPreparing > 0 || result.countJobsProcessing > 0){
            result.jobsStatus = 'In progress';
        }
    }
    
    @AuraEnabled
    public static String getTestsResultsSummary(){
        
        List<AggregateResult> items = [SELECT TestRunResultId, Status, CreatedBy.Name, DAY_ONLY(CreatedDate) Date, Count(Id) Jobs
                                       FROM ApexTestQueueItem 
                                       WHERE ApexClass.NamespacePrefix = null
                                       GROUP BY TestRunResultId, Status, CreatedBy.Name, DAY_ONLY(CreatedDate)
                                       ORDER BY TestRunResultId DESC
                                       LIMIT 20];
        
        // key: the test id. Value: the test info
        Map<String, TestExecutionInfo> testsMap = new Map<String, TestExecutionInfo>();
        List<TestExecutionInfo> results = new List<TestExecutionInfo>();
        for(AggregateResult ar :items){
            countJobs(ar.getPopulatedFieldsAsMap(), testsMap, results);
        }
        
        countTests(results);
        
        return JSON.serialize(results);
    }
    
    public static void countTests(List<TestExecutionInfo> results){
        for(TestExecutionInfo result :results){            
            Map<String, Integer> mapOutcome = getOutcomeInfo(result.id);
            result.countTestsFailed = 0;
            result.countTestsPassed = 0;
            result.countTestsTotal = 0;
            if(mapOutcome.containsKey('Fail')){
                result.countTestsFailed += mapOutcome.get('Fail');
                result.countTestsTotal += result.countTestsFailed;
            }
            if(mapOutcome.containsKey('Pass')){
                result.countTestsPassed = mapOutcome.get('Pass');
                result.countTestsTotal += result.countTestsPassed;
            }
            if(mapOutcome.containsKey('CompileFail')){
                result.countTestsFailed += mapOutcome.get('CompileFail');
                result.countTestsTotal += result.countTestsFailed;
            }
            if(mapOutcome.containsKey('Skip')){
                result.countTestsTotal += mapOutcome.get('Skip');
            }
            result.testsStatus = 'Passed';
            if(result.countTestsFailed > 0){
                result.testsStatus = 'Failed';
            }
            if(result.jobsStatus == 'In Progress'){
                result.testsStatus = 'In Progress';
            }
        }
    }
    
    // returns only failures
    @AuraEnabled
    public static List<ApexTestResult> getTestsResults(Id testRunResultId){
        return [SELECT Id, TestTimestamp, RunTime,  StackTrace, ApexClass.Name, MethodName,
                ApexTestRunResultId,Message, Outcome, QueueItem.ParentJobId, QueueItem.Status, 
                QueueItem.ExtendedStatus, ApexClass.CreatedDate, 
                ApexClass.CreatedBy.Name, ApexClass.LastModifiedBy.Name, ApexClass.LastModifiedDate  
                FROM ApexTestResult 
                WHERE ApexTestRunResultId = :testRunResultId
                AND Outcome != 'Pass' AND Outcome != 'Skip'
                AND ApexClass.NamespacePrefix = null
                ORDER BY TestTimestamp DESC];
    }
    
    @AuraEnabled
    public static List<ApexTestResult> getTestsResultsSlowest(Id testRunResultId){
        Integer threshold = 10 * 1000;
        return [SELECT Id, TestTimestamp, RunTime,  StackTrace, ApexClass.Name, MethodName,
                ApexTestRunResultId,Message, Outcome, QueueItem.ParentJobId, QueueItem.Status, 
                QueueItem.ExtendedStatus, ApexClass.CreatedDate, 
                ApexClass.CreatedBy.Name, ApexClass.LastModifiedBy.Name, ApexClass.LastModifiedDate
                FROM ApexTestResult
                WHERE ApexTestRunResultId = :testRunResultId
                AND ApexClass.NamespacePrefix = null
                AND RunTime >= :threshold
                ORDER BY RunTime DESC];
    }
    
    @AuraEnabled
    public static CronTrigger getCronJobInfo(){
        List<CronTrigger> records = (List<CronTrigger>) [SELECT Id, TimesTriggered, NextFireTime, CreatedDate, CronExpression, CronJobDetail.Name,
                                                         CronJobDetail.JobType, EndTime, PreviousFireTime, State 
                                                         FROM CronTrigger 
                                                         WHERE CronJobDetail.Name = :GpTr_RunnerSchedulable.JOB_NAME
                                                         LIMIT 1];
        if(records.size() == 0)return null;
        else return records.get(0);
    }
    
    @AuraEnabled
    public static void scheduleCronJob(){
        GpTr_RunnerSchedulable.schedule();
    }
    
    public static Map<String, Integer> getOutcomeInfo(Id testRunResultId){
        List<AggregateResult> items = [SELECT Outcome, Count(id) qty FROM ApexTestResult 
                                       WHERE ApexTestRunResultId = :testRunResultId  
                                       AND ApexClass.NamespacePrefix = null
                                       GROUP BY Outcome];        
        Map<String, Integer> mapOutcome = new Map<String, Integer>();
        for(AggregateResult ar :items){            
            mapOutcome.put((String) ar.get('Outcome'), (Integer) ar.get('qty'));
        }
        return mapOutcome;
    }
   
}