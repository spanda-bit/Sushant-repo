// NOTE: it is recommended disabling test parallel execution, go to:
// - "Apex Test Execution" -> "Options" -> "Disable Parallel Apex Testing" -> Save
public class GpTr_RunnerService {
    
    public class ExecuteTestsResult{
        public Boolean executed {get; set;}
        public Integer size {get; set;}
    }
    
    private static  List<ApexClass> getApexClasses(){
        List<ApexClass> testClasses = new List<ApexClass>();
        if(Test.isRunningTest()){
            // when running unit tests, return a mock
            Id classId = [SELECT Id FROM ApexClass WHERE Name = 'SiteLoginController'].Id;
            ApexClass c = new ApexClass(Id = classId, Name = 'GpTr_RunnerServiceTest');
            testClasses.add(c);
        }else{
            // get all unit test classes (excluding managed package unit tests)
            // this query is not perfect, it will find classes with the word in comments also
            // however "running" a class without tests method doesn't have any effect
            testClasses = [FIND '@isTest' IN ALL FIELDS RETURNING ApexClass(Id,Name,Status,NamespacePrefix)][0];
        }
        return testClasses;
    }
    
    public static String executeTests(){
        
        List<ApexClass> testClasses = getApexClasses();
        
        // TODO have in mind Flow Coverage (use Tooling API)
        // SELECT FlowVersion.Definition.DeveloperName
		// FROM FlowTestCoverage
		// GROUP BY FlowVersion.Definition.DeveloperName
        
        ExecuteTestsResult result = new ExecuteTestsResult();
        result.size = testClasses.size();
        result.executed = false;
        
        
        if (testClasses.size() > 0) {
            List<ApexTestQueueItem> queueItems = new List<ApexTestQueueItem>();
            
            for (ApexClass testClass : testClasses) {
                // for now we only execute all the tests related to the integration. 
            	// In the future we are going to execute all the tests in the org
                //if(testClass.Name.startsWith('GpCrmI_') || testClass.Name.startsWith('GpTr_')){
                //if(testClass.Name.startsWith('GpTr_')){
                    queueItems.add(new ApexTestQueueItem(ApexClassId = testClass.Id, ShouldSkipCodeCoverage  = true));                          
                //}
                
            }
            
            if(!Test.isRunningTest()){
                insert queueItems;
                result.executed = true;
            }
        }
        return JSON.serialize(result);
    }
}