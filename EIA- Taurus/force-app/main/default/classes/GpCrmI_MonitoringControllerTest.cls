@IsTest(IsParallel=true)
public class GpCrmI_MonitoringControllerTest {
    
    @testSetup static void setUp() { 
        //
    }
    
    @isTest static void shouldGetDtosOpportunity() {
        // NOTE: we just call this method for coverage. This functionality is already covered in the Opportunity Helper
        List<CrmIntegrationDto__c> dtos = GpCrmI_MonitoringController.getDtosOpportunity('abc');
    }
    
    @isTest static void shouldGetDtosAccount() {
        // NOTE: we just call this method for coverage. This functionality is already covered in the Account Helper
        List<CrmIntegrationDto__c> dtos = GpCrmI_MonitoringController.getDtosAccount('abc');
        
    }
    
     @isTest static void shouldGetLogs() {
        // NOTE: we just call this method for coverage. This functionality is already covered in the Account Helper
        List<GpCrmI_Log__c> logs = GpCrmI_MonitoringController.getLogs('abc');
        
    }
    
    
}